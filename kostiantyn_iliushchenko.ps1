<#
    Praktikum 14 - Skriptimine Windowsis
    Kostiantyn Iliushchenko

    Ülesanne 14-1: kogub testarvuti kohta info ja kirjutab selle faili
    kostiantyn_iliushchenko.out.txt (samase kataloogi, kus skript asub).

    NB! Käivita skript administraatori õigustes, et iga protsessi StartTime
    oleks loetav (muidu ei saa osade süsteemiprotsesside käivitamisaega kätte).
#>

# Väljundfaili tee: skripti kataloog + failinimi
$outFile = Join-Path -Path $PSScriptRoot -ChildPath "kostiantyn_iliushchenko.out.txt"

# Kui vana fail on olemas, kustutame selle, et algaks puhas fail
if (Test-Path $outFile) { Remove-Item $outFile }

# Abifunktsioon: kirjutab rea nii ekraanile kui väljundfaili
function Write-Info {
    param([string]$Text)
    Write-Host $Text
    Add-Content -Path $outFile -Value $Text -Encoding UTF8
}

# Päis
Write-Info "======================================================================"
Write-Info "PRAKTIKUM 14 - SKRIPTIMINE WINDOWSIS"
Write-Info "Kostiantyn Iliushchenko"
Write-Info "======================================================================"

# --- 1. Masina nimi, PowerShelli versioon ja Windowsi versioon ---
# Masina nimi tuleb keskkonnamuutujast, Windowsi versioon WMI klassist.
$os = Get-WmiObject Win32_OperatingSystem
Write-Info ""
Write-Info "[1] Masina nimi: $env:COMPUTERNAME"
Write-Info "    PowerShelli versioon: $($PSVersionTable.PSVersion)"
Write-Info "    Windowsi versioon: $($os.Caption) ($($os.Version))"

# --- 2. Võrgukonfiguratsioon ---
# Võtame ainult aktiivse (IPEnabled='True') võrguadapteri konfiguratsiooni.
$nic = Get-WmiObject Win32_NetworkAdapterConfiguration -Filter "IPEnabled='True'" | Select-Object -First 1
# IPAddress massiivis võib olla ka IPv6-aadresse: otsime välja IPv4-aadressi ja sama indeksiga maski.
$ipIdx = -1
for ($i = 0; $i -lt $nic.IPAddress.Count; $i++) {
    if ($nic.IPAddress[$i] -match '^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$') { $ipIdx = $i; break }
}
$ipv4 = if ($ipIdx -ge 0) { $nic.IPAddress[$ipIdx] } else { ($nic.IPAddress -join ', ') }
$mask = if ($ipIdx -ge 0) { $nic.IPSubnet[$ipIdx] } else { '' }
$gw = ($nic.DefaultIPGateway | Where-Object { $_ -match '^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$' }) -join ', '
Write-Info ""
Write-Info "[2] Võrgukonfiguratsioon"
Write-Info "    IP-aadress: $ipv4"
Write-Info "    Võrgumask: $mask"
Write-Info "    Vaikelüüs: $gw"
Write-Info "    DHCP lubatud: $($nic.DHCPEnabled)"
Write-Info "    MAC-aadress: $($nic.MACAddress)"

# --- 3. Protsessori kirjeldus ja põhimälu kogus ---
# Protsessor: Win32_Processor.Name; RAM: Win32_ComputerSystem.TotalPhysicalMemory
$cpu = Get-WmiObject Win32_Processor | Select-Object -First 1
$cs = Get-WmiObject Win32_ComputerSystem
$ramGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
Write-Info ""
Write-Info "[3] Protsessor: $($cpu.Name.Trim())"
Write-Info "    Põhimälu (RAM): $ramGB GB"

# --- 4. Graafikakaart, draiver ja ekraani eraldusvõime ---
# WMI annab draiveri kuupäeva WMI-kuupäeva formaadis, teisendame selle loetavaks.
$gpu = Get-WmiObject Win32_VideoController | Select-Object -First 1
$drvDate = [Management.ManagementDateTimeConverter]::ToDateTime($gpu.DriverDate).ToString('dd.MM.yyyy')
Write-Info ""
Write-Info "[4] Graafikakaart: $($gpu.Name)"
Write-Info "    Draiveri versioon: $($gpu.DriverVersion)"
Write-Info "    Draiveri kuupäev: $drvDate"
Write-Info "    Ekraani eraldusvõime: $($gpu.CurrentHorizontalResolution) x $($gpu.CurrentVerticalResolution)"

# --- 5. Kõvakettad: partitsioonitabel, kogumaht, C: vaba ruum ---
# Get-Disk annab ketaste partitsioonitabeli (GPT/MBR) ja suuruse.
$disks = Get-Disk
$totalGB = [math]::Round(($disks | Measure-Object Size -Sum).Sum / 1GB, 1)
$cvol = Get-Volume -DriveLetter C
Write-Info ""
Write-Info "[5] Kõvakettad"
foreach ($d in $disks) {
    Write-Info "    Ketas $($d.Number): $([math]::Round($d.Size / 1GB, 1)) GB, partitsioonitabel $($d.PartitionStyle)"
}
Write-Info "    Kõvaketaste kogumaht: $totalGB GB"
Write-Info "    C: ketta vaba ruum: $([math]::Round($cvol.SizeRemaining / 1GB, 1)) GB (kogumaht $([math]::Round($cvol.Size / 1GB, 1)) GB)"

# --- 6. PCI-siinil olevate seadmete draiverid ---
# Win32_PnPSignedDriver sisaldab draiveri infot; DeviceID algab PCI-seadmetel "PCI\".
$pci = Get-WmiObject Win32_PnPSignedDriver | Where-Object { $_.DeviceID -like 'PCI\*' } | Sort-Object DeviceName
Write-Info ""
Write-Info "[6] PCI-siinil olevate seadmete draiverid ($($pci.Count) seadet)"
foreach ($d in $pci) {
    Write-Info "    $($d.DeviceName) | tootja: $($d.Manufacturer) | versioon: $($d.DriverVersion)"
}

# --- 7. Arvuti kasutajad ---
# Get-LocalUser: PrincipalSource näitab, kas konto on lokaalne.
Write-Info ""
Write-Info "[7] Arvuti kasutajad"
foreach ($u in Get-LocalUser) {
    $local = ($u.PrincipalSource -eq 'Local')
    $keelatud = -not $u.Enabled
    Write-Info "    $($u.Name) | kirjeldus: $($u.Description) | lokaalne kasutaja: $local | keelatud: $keelatud"
}

# --- 8. Käimasolevate protsesside arv ---
Write-Info ""
Write-Info "[8] Käimasolevate protsesside arv: $((Get-Process).Count)"

# --- 9. 10 viimasena käivitatud protsessi ---
# StartTime ei pruugi olla kõigile protsessidele loetav -> võtame try/catch-iga.
$protsessid = @()
foreach ($p in Get-Process) {
    try {
        $protsessid += [PSCustomObject]@{
            Nimi      = $p.Name
            PID       = $p.Id
            StartTime = $p.StartTime
        }
    } catch {
        # süsteemiprotsesside käivitamisaeg pole ilma administraatori õigusteta loetav
    }
}
Write-Info ""
Write-Info "[9] 10 viimasena käivitatud protsessi (sorteeritud StartTime järgi):"
$protsessid | Sort-Object StartTime -Descending | Select-Object -First 10 | ForEach-Object {
    Write-Info "    $($_.Nimi) | PID $($_.PID) | $($_.StartTime.ToString('dd.MM.yyyy HH:mm:ss'))"
}

# --- 10. Kuupäev ja kellaaeg ---
Write-Info ""
Write-Info "[10] Kuupäev ja kellaaeg: $(Get-Date -Format 'dd.MM.yyyy HH:mm:ss')"

Write-Info ""
Write-Info "======================================================================"
Write-Info "Valmis. Väljundfail: $outFile"
Write-Info "======================================================================"
