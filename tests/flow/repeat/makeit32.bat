@echo off

    if exist "rep32.obj" del "rep32.obj"
    if exist "rep32.exe" del "rep32.exe"

    \masm32\bin\ml /c /coff "rep32.asm"
    if errorlevel 1 goto errasm

    \masm32\bin\PoLink /SUBSYSTEM:CONSOLE "rep32.obj"
    if errorlevel 1 goto errlink
    dir "rep32.*"
    goto TheEnd

  :errlink
    echo _
    echo Link error
    goto TheEnd

  :errasm
    echo _
    echo Assembly Error
    goto TheEnd
    
  :TheEnd

pause
