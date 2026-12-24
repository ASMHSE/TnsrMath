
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

rr_mul_by_two proc
    local _this : rr
    local a:rr, b:rr

    pop_rr _this
	fld _this.hi
	call rr_frexp
	pop_rr a
	fld _this.lo
	call rr_frexp
	pop_rr b
    fSlv8 a.lo = sqword ptr a.lo + fpu_const_r8_ONE
    fSlv8 b.lo = sqword ptr b.lo + fpu_const_r8_ONE
    fSlv8 _this.hi = a.hi*fpu_const_r8_DOS ^ a.lo
    fSlv8 _this.lo = b.hi*fpu_const_r8_DOS ^ b.lo
    ret_rr _this

rr_mul_by_two endp

SmplMath ENDS
end
