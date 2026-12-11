<#
  Instalacja / aktualizacja serwera RustDesk (zdalny pulpit do komputerow przy maszynach) na VPS.
  Uruchom na PC z folderu repozytorium:

    powershell -ExecutionPolicy Bypass -File deploy\deploy-rustdesk.ps1 -Ip 2.31.1.120

  Na koncu wypisuje adres serwera i klucz do wpisania w RustDesku. Klucz tworzy sie raz i zostaje
  przy kolejnych uruchomieniach. Wymaga ssh/scp (wbudowane w Windows 10/11) i klucza SSH do VPS.
#>
param(
  [string]$Ip = '2.31.1.120',
  [string]$User = 'root'
)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

$target = "$($User)@$($Ip)"
Write-Host "Wysylam konfiguracje RustDesk na $Ip ..."
scp deploy\rustdesk\docker-compose.yml "$($target):/tmp/rustdesk-compose.yml"
if ($LASTEXITCODE -ne 0) { throw 'Wyslanie (scp) nie powiodlo sie' }
scp deploy\rustdesk\install.sh "$($target):/tmp/rustdesk-install.sh"
if ($LASTEXITCODE -ne 0) { throw 'Wyslanie (scp) nie powiodlo sie' }

ssh $target "bash /tmp/rustdesk-install.sh $Ip; rc=`$?; rm -f /tmp/rustdesk-install.sh; exit `$rc"
if ($LASTEXITCODE -ne 0) { throw 'Instalacja na serwerze nie powiodla sie (komunikat powyzej)' }

Write-Host ''
Write-Host 'Gotowe. Jesli VPS ma zapore w panelu Hetznera, otworz tam porty (docs/RUSTDESK.md).'
