# Praktikum 13 — Skriptimine Linuxis

**Kostiantyn Iliushchenko** · Ubuntu 26.10 virtuaalmasin · VirtualBox 7.2.16

## 13-1 … 13-3: esimene.sh

```bash
#!/bin/bash
# 13-1 / 13-2 / 13-3: tervitus + interaktiivne sisend

# 13-2: tervitus käsurea argumendile
echo "Tere, $1!"

# 13-3: küsib kasutajalt andmeid
echo "Sisesta nimi:"
read -r nimi
echo "Sisesta eriala:"
read -r eriala
echo "Sisesta matriklinumber:"
read -r matriklinumber

echo "Nimi: $nimi"
echo "Eriala: $eriala"
echo "Matriklinumber: $matriklinumber"
```

Väljund:

```
$ ./esimene.sh "Kostiantyn"
Tere, Kostiantyn!
Sisesta nimi:
Kostiantyn Iliushchenko
Sisesta eriala:
Informaatika
Sisesta matriklinumber:
123456
Nimi: Kostiantyn Iliushchenko
Eriala: Informaatika
Matriklinumber: 123456
```

## 13-4: nimeta.sh

Nimetab aktiivses kataloogis olevad failid laiendiga `$1` ümber laiendiks `$2`.

```bash
#!/bin/bash
# 13-4: nimetab aktiivses kataloogis olevad failid laiendiga $1 ümber laiendiks $2

laiend1="$1"
laiend2="$2"

if [ -z "$laiend1" ] || [ -z "$laiend2" ]; then
    echo "Kasutus: $0 <vana laiend> <uus laiend>"
    exit 1
fi

for fail in *
do
    # jäta vahele kataloogid
    [ -f "$fail" ] || continue

    #kontrolli laiendit
    if [ "${fail##*.}" = "$laiend1" ]; then
        uus="${fail%.*}.$laiend2"
        mv -- "$fail" "$uus"
        echo "Nimetati: $fail -> $uus"
    fi
done
```

Väljund:

```
$ ls
a.txt  b.txt  c.md  minu fail.txt
$ ./nimeta.sh txt csv
Nimetati: a.txt -> a.csv
Nimetati: b.txt -> b.csv
Nimetati: minu fail.txt -> minu fail.csv
$ ls
a.csv  b.csv  c.md  minu fail.csv
```

## 13-5: protsessid.sh

Otsib `ps -A` väljundist protsessid, mille nimi on `$1`, ja väljastab PID ning nime.

```bash
#!/bin/bash
# 13-5: otsib protsessid käsurea argumendiks antud nime järgi ja väljastab PID + nime

nimi="$1"

if [ -z "$nimi" ]; then
    echo "Kasutus: $0 <protsessi nimi>"
    exit 1
fi

IFS=$'\n'
for line in $(ps -A)
do
    pid=$(echo " $line" | tr -s ' ' | cut -d ' ' -f2)
    cmd=$(echo " $line" | tr -s ' ' | cut -d ' ' -f5)
    if [ "$cmd" = "$nimi" ] || [ "$cmd" = "[$nimi]" ]; then
        echo "PID: $pid  Nimi: $cmd"
    fi
done
```

Väljund:

```
$ ./protsessid.sh bash
PID: 3952  Nimi: bash
```

## 13-6: astendaja.sh

Astendamine ainult korrutamise ja rekursiooni abil (operaatorit `**` ei kasutata).

```bash
#!/bin/bash
# 13-6: astendamine ainult korrutamise tehtega (rekursioon)

astenda () {
    baas=$1
    aste=$2

    if [ "$aste" -eq 0 ]; then
        echo 1
        return
    fi

    eelmine=$(astenda "$baas" $((aste - 1)))
    echo $((baas * eelmine))
}

tulemus=$(astenda 9 5)
echo "9^5 = $tulemus"
```

Väljund:

```
$ ./astendaja.sh
9^5 = 59049
```

## 13-7: AI lahendab ülesande 13-6

Kasutasin keskkonda **ChatGPT** (veebilehitseja aken). Küsimus oli:

> Kirjuta bash skript, mis sisaldab funktsiooni astendamiseks, kasutades ainult korrutamistehet (** ei tohi kasutada), ja väljastab 9^5 väärtuse.

Vastus oli `astenda` funktsioon, mis korrutab tsüklis `$1` väärtust `$2` korda ja väljastab tulemuse käsuga `echo`:

![AI vastus](img/13-7_ai.png)

## 13-8: shellcheck

Algne vigane skript andis shellcheckis järgmised vead:

* `SC3010` — `[[ ... ]]` ei ole POSIX `sh`-is lubatud
* `SC2115` — `rm -rf $sihtkaust/*` võib tühja muutuja korral laieneda `/*`-ks, tuleb kasutada `${var:?}`
* `SC2086` — muutujad on jutumärkideta

Parandatud skript (`vigane_varukoopia.sh`):

```bash
#!/bin/bash
sihtkaust=$1
if [ -z "$sihtkaust" ]; then
    echo "Sihtkaust on määramata!"
    exit 1
fi
if [ ! -d "$sihtkaust" ]; then
    echo "Sihtkaust puudub: $sihtkaust"
    exit 1
fi
rm -rf -- "${sihtkaust:?}"/*
for fail in *.txt
do
    [ -f "$fail" ] || continue
    cp -- "$fail" "$sihtkaust"/
done
```

Parandatud skripti hinnang shellcheckis on tühi ja skript töötab ka tühikut sisaldava katalooginimega:

![shellcheck ja käivitamine](img/13-8_shellcheck.png)

## 13-9: Ollama kohalik mudel

Paigaldatud `Ollama` ja mudel `qwen2.5-coder:1.5b`. Küsimus ja mudeli vastus vestlusaknas:

![Ollama küsimus ja vastus](img/13-9_ollama.png)

Mudeli pakutud skript salvestatud faili `lokaalne_ai.sh`:

```bash
#!/bin/bash

# Check if the script is called with exactly one argument
if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <directory>"
  exit 1
fi

# Assign the provided argument to a variable
directory=$1

# Check if the directory exists
if [ ! -d "$directory" ]; then
  echo "Error: The provided directory does not exist."
  exit 1
fi

# Use find command to count the number of files in the directory
file_count=$(find "$directory" -type f | wc -l)

# Print the number of files
echo "Number of files in $directory: $file_count"
```

Skripti testimine tühikut sisaldava kataloogiga ja `shellcheck` puhas väljund:

![lokaalne_ai.sh testimine](img/13-9_skript.png)
