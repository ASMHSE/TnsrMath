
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
fSlvSelectBackEnd RR

SmplMath SEGMENT PUBLIC 'CODE'

rr_sin_kernel proc
    local _this:rr, z :rr
    pop_rr _this

;    signbit(x) && return -sin(abs(x))
    @if _this rrLT pdd_const_rr_ZERO
        call_rr _this, abs
        call rr_sin
        call rr_negate
        ret
    @endif 
;    iszero(x) && return zero(typeof(x))
    call_rr _this, isZero
    .if rax == 1
        ret_rr _this
    .endif
;    !isfinite(x) && return nan(typeof(x))
    call_rr _this, isNaN
    .if rax == 1
        ret_rr pdd_const_rr_NaN
    .endif
    
    @if _this rrGE pdd_const_rr_2pi
          push_rr _this
        push_rr pdd_const_rr_2pi
        call rr_divide 
        push_rr pdd_const_rr_2pi
        call rr_multiply
        call rr_negate
        push_rr _this
        call rr_add   
        pop_rr _this
    @endif
    push_rr _this
  ;%  invoke StdOut, offset rr_zerozero$
    @if _this rrGE pdd_const_rr_pi
        push_rr pdd_const_rr_pi
        call rr_subtract
        call rr_sin_circle
        call rr_negate 
       ;z = -sin_circle(x_minus_onepi(x))
    @elseif _this rrGE pdd_const_rr_pi2 ; halfpi
        push_rr pdd_const_rr_pi2
        call rr_subtract
        call rr_cos_circle
        ;z = cos_circle(x_minus_halfpi(x))
    @elseif _this rrLE pdd_const_rr_pi2
        call rr_sin_taylor
    @else
        call rr_sin_circle
    @endif
    ;ret_rr z
    ret
rr_sin_kernel endp

SmplMath ENDS
end
