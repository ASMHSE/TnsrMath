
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

rr_two_sum proc a: real8, b:real8
	
    local x : rr
    local a1:real8, b1:real8

    fSlv8 x.hi = a + b
    fSlv8 a1 = x.hi - b
    fSlv8 b1 = x.hi - a1
    fSlv8 x.lo = a - a1 + b - b1
    ret_rr x
rr_two_sum endp

SmplMath ENDS
end
