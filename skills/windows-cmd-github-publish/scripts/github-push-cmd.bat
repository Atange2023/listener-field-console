@echo off
setlocal

set "GIT_EXE=C:\Program Files\Git\cmd\git.exe"
if exist "%GIT_EXE%" goto :git_found
where git >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Git not found. Tried "%GIT_EXE%" and PATH.
  echo Install Git only after confirming no Git process is already running.
  exit /b 2
)
set "GIT_EXE=git"

:git_found
set HTTP_PROXY=
set HTTPS_PROXY=
set ALL_PROXY=
set http_proxy=
set https_proxy=
set all_proxy=

for /f "delims=" %%b in ('"%GIT_EXE%" branch --show-current') do set "BRANCH=%%b"
if "%BRANCH%"=="" set "BRANCH=main"

echo [INFO] Git: %GIT_EXE%
echo [INFO] Branch: %BRANCH%
"%GIT_EXE%" remote -v
"%GIT_EXE%" log --oneline -3
"%GIT_EXE%" status --short --branch --untracked-files=no

if /I "%~1"=="--dry-run" (
  echo [INFO] Dry run only. No push executed.
  exit /b 0
)

echo [INFO] Pushing origin %BRANCH% ...
"%GIT_EXE%" push origin "%BRANCH%"
if errorlevel 1 exit /b %errorlevel%

echo [INFO] Verifying origin/%BRANCH% ...
"%GIT_EXE%" log --oneline -3
endlocal
