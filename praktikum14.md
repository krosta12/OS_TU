# Praktikum 14 — Skriptimine Windowsis

**Kostiantyn Iliushchenko** · Windows 11 Pro Education (VM `OS-Iliushchenko-W11`) · Windows PowerShell 5.1

Praktikumis kirjutasin PowerShelli skripti `kostiantyn_iliushchenko.ps1`, mis kogub WMI (`Get-WmiObject`) ja teiste cmdlet'ide abil testarvuti kohta kümme andmeplokki (ülesande 14-1 punktid 1–10) ning kirjutab tulemuse faili `kostiantyn_iliushchenko.out.txt`. Skript käivitati administraatori õigustes.

## Skript

[kostiantyn_iliushchenko.ps1](kostiantyn_iliushchenko.ps1)

Suuremad käsuosad on skriptis selgitatud kommentaaridega: masina nimi ja versioonid (`$env:COMPUTERNAME`, `$PSVersionTable`, `Win32_OperatingSystem`), võrguinfo (`Win32_NetworkAdapterConfiguration -Filter "IPEnabled='True'"`), protsessor ja RAM (`Win32_Processor`, `Win32_ComputerSystem`), graafikakaart (`Win32_VideoController`), kettad (`Get-Disk`, `Get-Volume`), PCI-seadmete draiverid (`Win32_PnPSignedDriver`), kasutajad (`Get-LocalUser`), protsesside arv ja 10 viimast protsessi (`Get-Process` + `StartTime`), kuupäev (`Get-Date -Format`).

![Skript Notepadis](img/14-1_skript.png)

## Käivitamine

![Skripti käivitamine administraatori õigustes](img/14-1_kaivitus1.png)

![Käivitamise lõpp](img/14-1_kaivitus2.png)

## Väljundfail

[kostiantyn_iliushchenko.out.txt](kostiantyn_iliushchenko.out.txt)

![Väljundfaili algus](img/14-1_valjund1.png)

![Väljundfaili lõpp](img/14-1_valjund2.png)
