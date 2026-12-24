@echo off

set appname=ComplexPow32

if exist %appname%.obj del %appname%.obj
if exist %appname%.exe del %appname%.exe

rem ml /c %appname%.asm
jwasm15 /c /coff %appname%.asm


link.exe /SUBSYSTEM:CONSOLE /MACHINE:X86 /ENTRY:entry_point /nologo /LARGEADDRESSAWARE %appname%.obj

dir %appname%.*

pause
