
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

rr_ln proc
    local _this : rr
    local y : rr, adj : rr, z : rr
    local fSlvTLS()

    pop_rr _this
    call_rr _this, isNaN
    .if rax == 1
        ret_rr _this
    .endif
    ;isinf(x) && !signbit(x) && return x    
    ;x === zero(DoubleFloat{T}) && return neginf(DoubleFloat{T})    
    call_rr _this, isZero
    @if rax eq 1
        ret_rr pdd_const_rr_NaN;ZERO
    @endif
    fSlv8 y.hi = ln(_this.hi)
    fSlv8 y.lo = 0
    call_rr2rr z, y, exp 
    ;fSlvRR adj = (z - _this)/(z + _this)
    push_rr z
    call_rr _this, subtract
    push_rr z
    call_rr _this, add
    call rr_divide
    push_rr pdd_const_rr_DOS
    call rr_multiply
    ;call rr_mul_by_two
    push_rr y
    call rr_subtract_rev	    
    ret
rr_ln endp

SmplMath ENDS
end
