# Desktop des angemeldeten Benutzers wie im fertigen Raum einrichten (fuer das Raumkonto Sitzungszimmer5).
# Als der Benutzer ausfuehren, der eingerichtet werden soll (kein Administrator noetig):
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\Raum5\tools\desktop-einrichten.ps1
# Rueckgaengig:  ... -File C:\Raum5\tools\desktop-einrichten.ps1 -Zurueck
# Bricht ab, wenn ein anderer Benutzer an der Konsole angemeldet ist; -Trotzdem richtet dann den ausfuehrenden Benutzer ein.
#
# Macht: Hintergrundbild "Bitte ueber das Tablet bedienen", aufgeraeumter Desktop (alte Symbole kommen in einen
# Sicherungsordner, nichts wird geloescht), wenige klare Verknuepfungen, Taskleiste ohne Suche/Widgets/Chat/Copilot,
# keine Windows-Benachrichtigungen (wuerden beim Bildschirm-Teilen fuer alle sichtbar), Papierkorb ausgeblendet.
param([switch]$Zurueck, [switch]$Trotzdem)
$ErrorActionPreference = 'Stop'
$ordner = 'C:\Raumsteuerung'
$sicherung = Join-Path $env:LOCALAPPDATA 'Raumsteuerung-Desktop-Sicherung'
$merk = Join-Path $sicherung 'werte.json'
$desktop = [Environment]::GetFolderPath('Desktop')

Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Hg { [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a, int b, string c, int d); }
"@

# Registry-Werte, die gesetzt werden (Pfad, Name, Wert)
$werte = @(
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Search', 'SearchboxTaskbarMode', 0),        # Suche in der Taskleiste aus
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'ShowTaskViewButton', 0), # Aktive Anwendungen-Knopf aus
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'TaskbarDa', 0),          # Widgets aus
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'TaskbarMn', 0),          # Chat aus
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'ShowCopilotButton', 0),  # Copilot aus
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications', 'ToastEnabled', 0),       # keine Benachrichtigungen
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel', '{645FF040-5081-101B-9F08-08002B27F2B3}', 1)  # Papierkorb aus
)

function Wert-Lesen($p, $n) { try { (Get-ItemProperty -Path $p -Name $n -ErrorAction Stop).$n } catch { $null } }
function Hintergrund($bild) { [void][Hg]::SystemParametersInfo(0x14, 0, $bild, 3) }   # SPI_SETDESKWALLPAPER, speichern + melden
# Nur den Explorer des ausfuehrenden Benutzers neu starten. Nach Besitzer filtern, nicht nach Sitzung:
# ein als Admin gestartetes Programm kann in der Konsolensitzung des Raumkontos laufen.
function Eigene-Explorer {
  $ich = [Security.Principal.WindowsIdentity]::GetCurrent().Name
  Get-CimInstance Win32_Process -Filter "Name='explorer.exe'" | Where-Object {
    $o = Invoke-CimMethod -InputObject $_ -MethodName GetOwner; "$($o.Domain)\$($o.User)" -eq $ich }
}
function Explorer-Neu {
  $eigene = @(Eigene-Explorer)
  if (-not $eigene) { Write-Host 'Kein eigener Explorer - Taskleiste wird bei der naechsten Anmeldung aktualisiert.'; return }
  $eigene | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }; Start-Sleep 2
  if (-not @(Eigene-Explorer)) { Start-Process explorer.exe }
}

if ($Zurueck) {
  if (-not (Test-Path $merk)) { Write-Host 'Keine Sicherung gefunden - nichts zurueckzusetzen.' -ForegroundColor Yellow; exit 1 }
  $alt = Get-Content $merk -Raw | ConvertFrom-Json
  foreach ($w in $werte) {
    $v = $alt.werte."$($w[0])|$($w[1])"
    if ((Wert-Lesen $w[0] $w[1]) -eq $v) { continue }   # unveraendert (TaskbarDa ist durch UCPD schreibgeschuetzt)
    try {
      if ($null -eq $v) { Remove-ItemProperty -Path $w[0] -Name $w[1] -ErrorAction Stop }
      else { Set-ItemProperty -Path $w[0] -Name $w[1] -Value $v -Type DWord }
    } catch { Write-Host "nicht zurueckgesetzt: $($w[1]) ($($_.Exception.Message))" -ForegroundColor Yellow }
  }
  # eigene Verknuepfungen weg, alte Desktop-Dateien zurueck
  foreach ($n in $alt.verknuepfungen) { Remove-Item (Join-Path $desktop $n) -ErrorAction SilentlyContinue }
  $dateien = Join-Path $sicherung 'Desktop'
  if (Test-Path $dateien) { Get-ChildItem $dateien -Force | Move-Item -Destination $desktop -ErrorAction SilentlyContinue }
  if ($alt.hintergrund) { Hintergrund $alt.hintergrund }
  Remove-Item $merk
  Explorer-Neu
  Write-Host 'Desktop zurueckgesetzt.' -ForegroundColor Green
  exit 0
}

# ---------- Einrichten ----------
# Schutz: das Skript richtet nur den Benutzer ein, der es ausfuehrt. Ist ein anderer an der Konsole angemeldet
# (z. B. Skript als Admin gestartet, Raumkonto Sitzungszimmer5 angemeldet), abbrechen statt das falsche Profil zu aendern.
$ich = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$konsole = (Get-CimInstance Win32_ComputerSystem).UserName
if ($konsole -and $konsole -ne $ich -and -not $Trotzdem) {
  Write-Host "Abbruch: ausgefuehrt als $ich, an der Konsole angemeldet ist $konsole." -ForegroundColor Red
  Write-Host "Skript als $konsole ausfuehren (oder mit -Trotzdem fuer $ich)." -ForegroundColor Red
  exit 2
}
New-Item -ItemType Directory -Force -Path (Join-Path $sicherung 'Desktop') | Out-Null
if (-not (Test-Path $merk)) {
  # Vorher-Zustand nur beim ersten Mal merken (ein zweiter Lauf soll den Originalzustand nicht ueberschreiben)
  $vorher = @{}
  foreach ($w in $werte) { $vorher["$($w[0])|$($w[1])"] = Wert-Lesen $w[0] $w[1] }
  $hg = Wert-Lesen 'HKCU:\Control Panel\Desktop' 'WallPaper'
  @{ werte = $vorher; hintergrund = $hg; verknuepfungen = @() } | ConvertTo-Json -Depth 4 | Set-Content $merk -Encoding UTF8
}

# 1) Hintergrund
$bild = Join-Path $ordner 'desktop-hintergrund.png'
if (-not (Test-Path $bild)) { $bild = Join-Path $PSScriptRoot '..\Raumsteuerung\desktop-hintergrund.png' }
if (Test-Path $bild) { Hintergrund (Resolve-Path $bild).Path; Write-Host "Hintergrund: $bild" }
else { Write-Host 'desktop-hintergrund.png nicht gefunden (installieren.ps1 ausfuehren)' -ForegroundColor Yellow }

# 2) Desktop aufraeumen: alles (ausser unseren Verknuepfungen) in die Sicherung verschieben
$eigene = @('Microsoft Teams.lnk', 'Meeting-Link (Just Social).lnk', 'USB-Stick und Dateien.lnk')
Get-ChildItem $desktop -Force | Where-Object { $eigene -notcontains $_.Name -and $_.Name -ne 'desktop.ini' } |
  ForEach-Object { Move-Item $_.FullName -Destination (Join-Path $sicherung 'Desktop') -Force; Write-Host "verschoben: $($_.Name)" }

# 3) Verknuepfungen
$sh = New-Object -ComObject WScript.Shell
function Verknuepfung($name, $ziel, $argumente, $symbol) {
  $l = $sh.CreateShortcut((Join-Path $desktop $name)); $l.TargetPath = $ziel
  if ($argumente) { $l.Arguments = $argumente }; if ($symbol) { $l.IconLocation = $symbol }; $l.Save()
}
# Teams-Symbol aus dem installierten Paket (ohne Angabe zeigt die Verknuepfung das Explorer-Ordnersymbol).
# Der Paketpfad enthaelt die Version: nach einem Teams-Update Skript erneut ausfuehren, sonst Standardsymbol.
$teams = Get-AppxPackage -Name MSTeams -ErrorAction SilentlyContinue | Select-Object -First 1
$teamsSymbol = if ($teams -and (Test-Path (Join-Path $teams.InstallLocation 'ms-teams.exe'))) { (Join-Path $teams.InstallLocation 'ms-teams.exe') + ',0' } else { $null }
Verknuepfung 'Microsoft Teams.lnk' 'explorer.exe' 'shell:AppsFolder\MSTeams_8wekyb3d8bbwe!MSTeams' $teamsSymbol
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($edge) { Verknuepfung 'Meeting-Link (Just Social).lnk' $edge '--inprivate https://kreisverwaltung.emsland.social' "$edge,0" }
Verknuepfung 'USB-Stick und Dateien.lnk' 'explorer.exe' 'shell:MyComputerFolder' 'imageres.dll,-35'   # Wechseldatentraeger (Ressourcen-ID, stabil; Index 109 ist je nach Build ein Zahnrad)
$m = Get-Content $merk -Raw | ConvertFrom-Json; $m.verknuepfungen = $eigene; $m | ConvertTo-Json -Depth 4 | Set-Content $merk -Encoding UTF8

# 4) Taskleiste, Benachrichtigungen, Papierkorb
foreach ($w in $werte) {
  if (-not (Test-Path $w[0])) { New-Item -Path $w[0] -Force | Out-Null }
  # Schon richtig? Dann nicht schreiben (TaskbarDa ist durch den Windows-Treiber UCPD gegen Schreiben geschuetzt)
  if ((Wert-Lesen $w[0] $w[1]) -eq $w[2]) { continue }
  try { Set-ItemProperty -Path $w[0] -Name $w[1] -Value $w[2] -Type DWord } catch { Write-Host "nicht gesetzt: $($w[1]) ($($_.Exception.Message))" -ForegroundColor Yellow }
}
Explorer-Neu
Write-Host ''
Write-Host "Fertig. Alte Desktop-Dateien liegen in $sicherung\Desktop" -ForegroundColor Green
Write-Host 'Rueckgaengig: desktop-einrichten.ps1 -Zurueck'
