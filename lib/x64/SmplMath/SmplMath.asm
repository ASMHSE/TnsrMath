    ;/********************************************************
    ; * This file is part of the TnsrMath macros-system.     *
    ; *                                                      *
    ; *          Copyright by qWord, 2011-2014               *
    ; *                                                      *
    ; *          SmplMath.Masm{at}gmx{dot}net                *
    ; *    http://sourceforge.net/projects/smplmath/         *
    ; *                                                      *
    ; *            Copyright by HSE, 2020-2027               *
    ; *                                                      *
    ; *          https://github.com/ASMHSE/TnsrMath/         *
    ; *                                                      *
    ; *  Further Copyright and Legal statements are located  *
    ; *  in the documentation (Documentation.pdf).           *
    ; *                                                      *
    ; ********************************************************/

ANNOTATION macro
    
endm    
include SmplMathLib.inc

    include \masm32\include64\masm64rt.inc
    ifndef @WordSize
        @WordSize equ 8
    endif

SmplMthC SEGMENT READONLY


SmplMthC ENDS

end


