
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

rr_mul_by_half proc
    local _this:rr, r : rr
    local a:rr, b:rr
    local fSlvTLS()
    
    push_rr pdd_const_rr_DOS
    call rr_divide 
ret
    pop_rr r


	fld r.hi
 	call rr_frexp
 	pop_rr a    
 	fld r.lo
 	call rr_frexp
 	pop_rr b    
    fSlv8 real8 ptr a.lo = sqword ptr a.lo - fpu_const_r8_ONE
    fSlv8 real8 ptr b.lo = sqword ptr b.lo - fpu_const_r8_ONE
    fSlv8 _this.hi = a.hi*fpu_const_r8_DOS^a.lo
    fSlv8 _this.lo = b.hi*fpu_const_r8_DOS^b.lo
    ret_rr _this
 
rr_mul_by_half endp
 
SmplMath ENDS
end
