;/********************************************************
; * This file is part of the SmplMath macros-system.     *
; *                                                      *
; *          Copyright by qWord, 2011-2014               *
; *                                                      *
; *          SmplMath.Masm{at}gmx{dot}net                *
; *    http://sourceforge.net/projects/smplmath/         *
; *                                                      *
; *  Further Copyright and Legal statements are located  *
; *  in the documentation (Documentation.pdf).           *
; *                                                      *
; ********************************************************/

include SmplMathLib.inc

include \masm32\include64\masm32rt.inc
.686
.mmx
.xmm
;.model flat, stdcall

SmplMthC SEGMENT READONLY

;	align 4
;	fpu_const_r4_one 		REAL4 1.0
;	fpu_const_r4_1div2		REAL4 0.5

SmplMthC ENDS
end