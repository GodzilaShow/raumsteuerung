# Screenshots der Tablet-Seite (1280 x 800, doppelte Auflösung) für Doku und Präsentation.
# Startet das nachgebaute Companion (test/mock-companion.js, Ports 8100/8180), stellt Zustände ein und
# fotografiert die Seite mit dem installierten Edge (headless). Ergebnis: docs/screenshots/*.png
# Aufruf: powershell -NoProfile -ExecutionPolicy Bypass -File tools\screenshots.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$ziel = Join-Path $root 'docs\screenshots'; New-Item -ItemType Directory -Force $ziel | Out-Null
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge nicht gefunden' }
$api = 'http://127.0.0.1:8100'; $seite = 'http://127.0.0.1:8180'
$info = Join-Path $root 'Raumsteuerung\teams-info.json'; $shot = Join-Path $root 'Raumsteuerung\_shot.html'
$profil = Join-Path $env:TEMP ('raum5-shots-' + [guid]::NewGuid())

$env:API_PORT = '8100'; $env:PAGE_PORT = '8180'
$mock = Start-Process node -ArgumentList 'test/mock-companion.js', '--config', 'Raum5_Companion.companionconfig' -WorkingDirectory $root -WindowStyle Hidden -PassThru
try {
  Start-Sleep -Seconds 2
  function Set-V([string]$n, [string]$w) { Invoke-RestMethod -Method Post ("$api/api/custom-variable/$n/value?value=" + [Uri]::EscapeDataString($w)) | Out-Null }
  function Push([string]$loc) { Invoke-RestMethod -Method Post "$api/api/location/$loc/press" | Out-Null }
  function Info([string]$json) { [IO.File]::WriteAllText($info, $json, (New-Object Text.UTF8Encoding $false)) }
  function Foto([string]$name, [string]$screen) {
    # Hilfsseite setzt den gespeicherten Bildschirm (localStorage) und leitet auf die Tablet-Seite weiter
    [IO.File]::WriteAllText($shot, "<script>localStorage.setItem('raum5', JSON.stringify({screen:'$screen'}));location.href='/?companion=" + [Uri]::EscapeDataString($api) + "';</script>")
    $datei = Join-Path $ziel "$name.png"
    $ErrorActionPreference = 'Continue'   # Edge meldet "bytes written" auf stderr - kein Fehler
    & $edge --headless=new --disable-gpu --hide-scrollbars "--user-data-dir=$profil-$name" --force-device-scale-factor=2 --window-size=1280,800 --virtual-time-budget=8000 "--screenshot=$datei" "$seite/_shot.html" 2>$null | Out-Null
    Start-Sleep -Milliseconds 500
    Write-Host "  $name.png"
  }
  Info '{"link":"","wait":0,"locked":false,"selftest":""}'
  Set-V 'r5_t_mode' 'teilen'; Set-V 'r5_t_in' '0'; Set-V 'r5_t_status' ''
  Foto '1-startseite' 'start'
  Push '1/0/1'; Start-Sleep -Seconds 1                      # Raum an
  Push '1/1/4'                                              # wie im echten Betrieb: Start mit „Nur Redner“
  Foto '2-raum-an-ohne-meeting' 'main'
  Set-V 'r5_t_in' '1'; Set-V 'r5_t_video' '1'; Set-V 'r5_t_mute' '0'; Set-V 'r5_t_share' '0'
  Info '{"link":"https://teams.microsoft.com/meet/123","wait":0,"locked":false,"selftest":""}'
  Foto '3-im-meeting' 'main'
  Set-V 'r5_t_share' '1'
  Foto '4-praesentation-wird-gezeigt' 'main'
  Set-V 'r5_t_share' '0'
  Foto '5-kamera' 'kamera'
  Foto '6-hilfe' 'hilfe'
  Set-V 'r5_t_in' '0'; Set-V 'r5_t_status' 'fehler: Teams reagiert nicht'
  Foto '7-teams-start-fehlgeschlagen' 'main'
  Set-V 'r5_t_status' ''
  Info '{"link":"","wait":0,"locked":true,"selftest":""}'
  Foto '8-raum-pc-gesperrt' 'main'
  Push '1/0/2'; Start-Sleep -Seconds 1                      # Raum aus
  Info '{"link":"","wait":0,"locked":false,"selftest":"Neues Teams-Meeting"}'
  Foto '9-startseite-it-hinweis' 'start'
} finally {
  Stop-Process -Id $mock.Id -Force -ErrorAction SilentlyContinue
  Remove-Item $shot, $info -Force -ErrorAction SilentlyContinue
  Get-ChildItem $env:TEMP -Directory -Filter 'raum5-shots-*' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "Fertig: $ziel"
