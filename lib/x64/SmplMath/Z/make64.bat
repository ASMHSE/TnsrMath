@echo off
cls
echo.
echo        Assembling the COMPLEX library.
echo.
dir /b /s *.asm > zlib.rsp
REM \masm32\bin64\ML64 /c /D@WordSize=8 @zlib.rsp
REM \masm32\bin64\UASM64 -win64 -c -q -less -nomlib -FwNUL -DISABLE_DEBUG -Zp8  @zlib.rsp
JWASM15 -win64 -c -q -FwNUL -DISABLE_DEBUG -Zp8  @zlib.rsp
\masm32\bin64\link -lib *.obj /out:zlib64.lib
echo.
rem del *.obj
REM copy        zlib.lib \masm32\lib\zlib.lib
REM copy        zlib.inc \masm32\include\zlib.inc
REM echo.
REM echo        ZLIB.LIB and ZLIB.INC have been copied
REM echo        to the LIB and INCLUDE directories.
echo.
dir zlib64.lib
del zlib.rsp
pause
