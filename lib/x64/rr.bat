: いいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいい

@echo off

rem set assembler=""
set assembler=""

: delete any existing library
  if exist SmplMath.lib del SmplMath.lib

: assemble modules


cd SmplMath
del *.obj

rem for %%x in (const\*.asm) do jwasm15 /win64 /c /nologo %%x
rem mfor %%x in (procs\*.asm) do jwasm15 /win64 /c /nologo %%x
for %%x in (rr0\*.asm) do jwasm15 /win64 /c /nologo %%x
goto end1
for %%x in (rr1\*.asm) do jwasm15 /win64 /c /nologo %%x
for %%x in (rr2\*.asm) do jwasm15 /win64 /c /nologo %%x
:exp1
for %%x in (rr2\explog\*.asm) do jwasm15 /win64 /c /nologo %%x
for %%x in (Z\*.asm) do jwasm15 /win64 /c /nologo %%x
for %%x in (Z\slv\*.asm) do jwasm15 /win64 /c /nologo %%x
for %%x in (tnsr\*.asm) do jwasm15 /win64 /c /nologo %%x
rem goto end1
cd..
: redirect object files into a response file
  dir /s /b *.obj > obj.txt

: link the object modules into a library
  \masm32\bin64\lib /MACHINE:X64 /OUT:SmplMath.lib @obj.txt

: clean up the junk
if exist SmplMath.lib (
    cd SmplMath
  rem  del *.obj
    cd..
) else (
 rem   goto clean
)

: display the library at the console
  dir *.lib                                             

:end1
pause

: いいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいいい
