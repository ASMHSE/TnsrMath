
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
include ..\..\..\..\math.inc
fSlvSelectBackEnd FPU

SmplMath SEGMENT PUBLIC 'CODE'

rr_tangent proc
    local _this : rr

    pop_rr _this
    ;signbit(x) && return -tangent(abs(x))
    @if _this rrLT pdd_const_rr_ZERO
        call_rr _this, abs
        call rr_tangent
        call rr_negate
        ret
    @endif 
    @if _this rrGT pdd_const_rr_pi2
        push_rr _this
        push_rr pdd_const_rr_pi2
        call rr_divide 
        push_rr pdd_const_rr_pi2
        call rr_multiply
        call rr_negate
        push_rr _this
        call rr_add
        call rr_tangent
        ret   
    @endif
    @if _this rrGT pdd_const_rr_pi4
        push_rr pdd_const_rr_pi2
        call_rr _this, subtract
        call rr_tangent_0_qrtrpi
        call rr_reciprocal
        ret
    @endif

    call_rr _this, sin
    call_rr _this, cos
    call rr_divide
    ret
rr_tangent endp

SmplMath ENDS
end