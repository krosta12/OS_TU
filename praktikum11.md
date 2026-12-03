# Praktikum 11 — sissejuhatus võrgutehnoloogiasse

**Kostiantyn Iliushchenko** · VirtualBox 7.2.16 · matriklinumbri kaks viimast numbrit **X = 92**

Kolm masinat (Ubuntu 13.10, kasutaja `kasutaja`): `Iliushchenko-ruuter1`, `Iliushchenko-ruuter2`, `Iliushchenko-klient` — tehtud baasmasinast `net` linked clone'idena.

Võrgud: kaks Host-only võrku (DHCP välja lülitatud) ja `NatNetwork` `10.0.92.0/24` (IPv6 väljas).

* `ruuter1`: adapter1 = NatNetwork, adapter2 = host-only A
* `ruuter2`: adapter1 = host-only A, adapter2 = host-only B
* `klient`: adapter1 = host-only B, adapter2 = väljas

## 11-1 Võrguaadressid ja liideste seadistamine

Arvutatud X = 92 põhjal:

**ruuter1**

* `eth0`: DHCP (NatNetwork) → sai **10.0.92.3/24**, võrk 10.0.92.0, leviaadress 10.0.92.255, mask 255.255.255.0
* `eth1`: **192.168.92.1/24** — võrk 192.168.92.0, mask 255.255.255.0, leviaadress 192.168.92.255

**ruuter2**

* `eth0`: **192.168.92.2/24** — võrk 192.168.92.0, mask 255.255.255.0, leviaadress 192.168.92.255
* `eth1`: **192.168.93.65/26** — võrk 192.168.93.64, mask 255.255.255.192, leviaadress 192.168.93.127

**klient**

* `eth0`: **192.168.93.66/26** — võrk 192.168.93.64, mask 255.255.255.192, leviaadress 192.168.93.127

Seadistus failis `/etc/network/interfaces` (ilma `gateway` realt esialgu), rakendatud `ifdown`/`ifup` käskudega.

![ruuter1 ip addr](img/11-1_ruuter1_ip.png)
![ruuter2 ip addr](img/11-1_ruuter2_ip.png)
![klient ip addr](img/11-1_klient_ip.png)

## 11-2 Neli ping-testi

* Test 1: `ruuter1` → 192.168.92.2 — 3 pakki, 3 vastust, 0% kadu
* Test 2: `ruuter1` → 8.8.8.8 — 3 pakki, 3 vastust, 0% kadu
* Test 3: `ruuter2` → 192.168.93.66 — 3 pakki, 3 vastust, 0% kadu
* Test 4: `ruuter2` → 8.8.8.8 — **connect: Network is unreachable**

![testid 1-2](img/11-2_ping_ruuter1.png)
![testid 3-4](img/11-2_ping_ruuter2.png)

Miks test 4 ebaõnnestub: masinas `ruuter2` olid marsruutimistabelis ainult otse ühendatud võrgud (192.168.92.0/24 ja 192.168.93.64/26), kuid vaikelüüsi (`default`) veel ei olnud. Paketile aadressiga 8.8.8.8 ei leidunud ühtegi marsruuti, seega tuum ei saatnud paketti üldse välja ja vastas kohe veaga `Network is unreachable`.

## 11-3 Miks oli NAT vajalik

Kui `ruuter1`-l oli IP forwarding ja marsruudid paigas, jõudsid `ruuter2`/`klient` paketid küll 8.8.8.8-ni, aga vastuspaketid saadeti aadressile 192.168.93.66 (kliendi privaatne aadress), mida ükski interneti ruuter ei tea — need visati teel minema. `MASQUERADE` reegel asendab väljuvate pakettide allika-aadressi `ruuter1` välisliidese aadressiga (10.0.92.3), seega tulevad vastused `ruuter1`-le ja conntrack-tabeli järgi edastatakse need õigele sisemisele hostile.

![enne ja pärast NAT-i](img/11-3_nat.png)

## 11-4 `mtr www.neti.ee` masinast `klient`

```
HOST: klient                  Loss%   Snt   Last   Avg  Best  Wrst StDev
  1.|-- 192.168.93.65          0.0%    10    3.4   4.1   2.2   5.6   0.7
  2.|-- 192.168.92.1           0.0%    10    5.2   5.3   2.7   6.8   1.2
  3.|-- ???                   100.0    10    0.0   0.0   0.0   0.0   0.0
  4.|-- ???                   100.0    10    0.0   0.0   0.0   0.0   0.0
  5.|-- 53-221-154-185.eestimeedi  0.0%  10  16.4  15.8  13.8  17.7   0.8
```

![mtr klient](img/11-4_mtr_klient.png)

Märkus hüpete 3 ja 4 kohta: VirtualBox 7.2.16 `NatNetwork` ei vasta TTL-exceeded pakettidele, seega kuvatakse vahepealseid hüppeid `???`-na. Kontrollisin ka `ruuter1` pealt — sealt näeb `mtr 8.8.8.8` samuti ainult sihtkohta. Aadressi 10.0.92.4 selles võrgus ei ole (ping annab `Destination Host Unreachable`), NatNetworki lüüs on 10.0.92.1.
