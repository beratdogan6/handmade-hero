@echo off

REM Always run from this file's folder (code\), wherever it is called from
cd /d "%~dp0"

mkdir ..\build 2>nul
pushd ..\build
REM -FC: full file paths in diagnostics (so the editor can jump to errors)
cl -Zi -FC ..\code\win32_handmade.cpp user32.lib gdi32.lib
popd
