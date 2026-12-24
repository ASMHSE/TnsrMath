@echo off

    if exist "mabm2a.obj" del "mabm2a.obj"
    if exist "mabm2a.exe" del "mabm2a.exe"

    \masm32\bin\ml /c /coff "mabm2a.asm"
    if errorlevel 1 goto errasm

    \masm32\bin\PoLink /SUBSYSTEM:CONSOLE "mabm2a.obj"
    if errorlevel 1 goto errlink
    dir "mabm2a.*"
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
