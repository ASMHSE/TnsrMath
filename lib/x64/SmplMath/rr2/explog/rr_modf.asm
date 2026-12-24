
;/************************************************************
; * This file is an extension of the TnsrMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2020-2027                   *
; *                                                          *
; *          https://github.com/ASMHSE/TnsrMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/

include SmplMathLib.inc
include ..\..\..\..\..\math.inc
fSlvSelectBackEnd FPU

SmplMath SEGMENT PUBLIC 'CODE'

rr_modf proc
    local x : rr
    local hi : rr, lo : rr
    local ihi : real8, fhi : real8
    local ilo : real8, flo : real8
    local fSlvTLS()
	
    pop_rr x
    fld x.hi
	call r8_modf
	fstp ihi
	fstp fhi 
	fld x.lo
	call r8_modf
	fstp ilo
	fstp flo 
    invoke rr_two_sum, fhi, flo    
    invoke rr_two_sum, ihi, ilo    
    ret
    
rr_modf endp
    
SmplMath ENDS
end
