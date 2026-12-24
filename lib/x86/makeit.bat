: いいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいい

@echo off

rem set assembler=""
set assembler=""

: delete any existing library
  if exist SmplMath.lib del SmplMath.lib

: assemble modules


cd SmplMath
del *.obj

for %%x in (const\*.asm) do jwasm15 /c /nologo /coff %%x
for %%x in (procs\*.asm) do jwasm15 /c /nologo /coff %%x
for %%x in (\macros\TnsrMath\lib\x64\SmplMath\Z\*.asm) do jwasm15 /c /nologo /coff %%x
for %%x in (\macros\TnsrMath\lib\x64\SmplMath\Z\slv\*.asm) do jwasm15 /c /nologo /coff %%x
for %%x in (\macros\TnsrMath\lib\x64\SmplMath\tnsr\*.asm) do UASM64_58 /c /nologo /coff %%x
rem goto end1
cd..
: redirect object files into a response file
  dir /s /b *.obj > obj.txt

: link the object modules into a library
  lib /MACHINE:X86 /OUT:SmplMath.lib @obj.txt

: clean up the junk
if exist SmplMath.lib (
    cd SmplMath
    del *.obj
    cd..
    ) else (
    rem goto clean
)

: display the library at the console
  dir *.lib                                             

:end1
pause

: いいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいい
