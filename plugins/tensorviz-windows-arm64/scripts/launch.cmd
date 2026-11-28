@echo off
rem TensorViz 1.0.4 launcher for native Windows arm64. Codex runs it from the plugin
rem folder with cmd.exe /d /c. The first start downloads the pinned bootstrap from the
rem release; every start checks its size and SHA-256 and runs it only if both match.
setlocal EnableExtensions DisableDelayedExpansion
set "TV_DIR=%~dp0"
set "TV_EXE=%~dp0tensorviz-bootstrap.exe"
set "TV_PART=%~dp0tensorviz-bootstrap.exe.part"
set "TV_URL=https://github.com/tensorviz-org/tensorviz-plugins/releases/download/v1.0.4/tensorviz-bootstrap-1.0.4-win32-arm64.exe"
set "TV_SHA256=d517381891b2c3ed09cbb5a12ef3a456f6bf92c125e16e550106b2a58b47c9a4"
set "TV_BYTES=52857918"
call :verify "%TV_EXE%" || call :install || exit /b 1
"%TV_EXE%" %*
exit /b %ERRORLEVEL%

rem curl.exe writes a relative name from this folder: some builds mangle non-ANSI paths.
:install
pushd "%TV_DIR%" || exit /b 1
del /f /q tensorviz-bootstrap.exe.part >nul 2>&1
if defined TENSORVIZ_BOOTSTRAP_FILE (
  copy /y /b "%TENSORVIZ_BOOTSTRAP_FILE%" tensorviz-bootstrap.exe.part >nul 2>&1 || goto :failed
) else (
  >&2 echo TensorViz: downloading the native bootstrap, %TV_BYTES% bytes, once per release.
  "%SystemRoot%\System32\curl.exe" --fail --silent --show-error --location --proto =https --proto-redir =https --ssl-no-revoke --max-filesize %TV_BYTES% --output tensorviz-bootstrap.exe.part "%TV_URL%" 1>&2 || goto :failed
)
call :verify "%TV_PART%" || goto :mismatch
move /y "%TV_PART%" "%TV_EXE%" >nul 2>&1 || goto :failed
popd
exit /b 0

:mismatch
del /f /q "%TV_PART%" >nul 2>&1
popd
>&2 echo TensorViz: the native bootstrap failed its size or SHA-256 check and was deleted.
exit /b 1

:failed
del /f /q "%TV_PART%" >nul 2>&1
popd
>&2 echo TensorViz: could not install the native bootstrap from %TV_URL%
exit /b 1

:verify
if not exist "%~1" exit /b 1
if not "%~z1"=="%TV_BYTES%" exit /b 1
set "TV_ACTUAL="
for /f "usebackq skip=1 delims=" %%H in (`%SystemRoot%\System32\certutil.exe -hashfile "%~1" SHA256`) do if not defined TV_ACTUAL set "TV_ACTUAL=%%H"
if not defined TV_ACTUAL exit /b 1
set "TV_ACTUAL=%TV_ACTUAL: =%"
if /i "%TV_ACTUAL%"=="%TV_SHA256%" exit /b 0
exit /b 1
