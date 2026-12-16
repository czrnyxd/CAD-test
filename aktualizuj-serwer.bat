@echo off
rem Aktualizacja BusBar CAD na serwerze (VPS 2.31.1.120): pobiera najnowszy kod z GitHuba i wdraza go.
rem Plik moze lezec w folderze repozytorium albo obok niego (np. na Pulpicie w folderze cad).
setlocal
set "IP=2.31.1.120"

rem Gdzie jest repozytorium: w folderze tego pliku, w podfolderze CAD-test albo w %USERPROFILE%\CAD-test.
set "REPO="
if exist "%~dp0.git" set "REPO=%~dp0"
if not defined REPO if exist "%~dp0CAD-test\.git" set "REPO=%~dp0CAD-test"
if not defined REPO if exist "%USERPROFILE%\CAD-test\.git" set "REPO=%USERPROFILE%\CAD-test"

where git >nul 2>nul
if errorlevel 1 (
  echo Brak programu Git. Zainstaluj go komenda:  winget install --id Git.Git -e
  echo i uruchom ten plik ponownie.
  goto :end
)

if not defined REPO (
  echo Nie znaleziono repozytorium - pobieram je do "%~dp0CAD-test" ...
  git clone https://github.com/czrnyxd/CAD-test.git "%~dp0CAD-test"
  if errorlevel 1 ( echo Pobranie repozytorium nie powiodlo sie. & goto :end )
  set "REPO=%~dp0CAD-test"
)

cd /d "%REPO%"
echo === Pobieram najnowsza wersje (master) ===
git checkout master
if errorlevel 1 goto :fail
git pull --ff-only
if errorlevel 1 goto :fail

echo.
echo === Wdrazam na serwer %IP% ===
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\deploy-vps.ps1" -Ip %IP%
if errorlevel 1 goto :fail

echo.
echo === GOTOWE ===
goto :end

:fail
echo.
echo !!! Cos poszlo nie tak - komunikat powyzej.

:end
echo.
pause
