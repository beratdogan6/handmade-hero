@echo off

REM Nereden cagrilirsa cagrilsin once bu dosyanin klasorune (code\) gec
cd /d "%~dp0"

mkdir ..\build 2>nul
pushd ..\build
REM -FC: hata mesajlarinda tam dosya yolu (editor hataya atlayabilsin)
cl -Zi -FC ..\code\win32_handmade.cpp user32.lib gdi32.lib
popd
