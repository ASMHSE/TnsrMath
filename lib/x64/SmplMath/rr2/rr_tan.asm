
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

rr_tan proc
    local _this : rr, t:rr, res:rr
    local fSlvTLS()

    pop_rr _this
    call_rr _this, isNaN
    .if rax == 1
        ret_rr _this
    .endif
    call_rr _this, isZero
    @if rax eq 1
        ret_rr pdd_const_rr_ZERO
    @endif
    @if _this rrLT pdd_const_rr_ZERO
        call_rr _this, abs
        call rr_tan
        call rr_negate
        ret
    @endif
    
    fSlvLoadBackEnd <x86-32/64,FPU>
    @if _this.hi fLE EPS
    	ret_rr _this
    @endif 
    fSlvLoadBackEnd <x86-32/64,RR>

    push_rr _this
    @if _this rrGE pdd_const_rr_pi
    	push_rr pdd_const_rr_pi
        call rr_divide 
    	push_rr pdd_const_rr_pi
        call rr_multiply
        call rr_negate
        push_rr _this
        call rr_add   
    @endif

    push_rr _this
    @if _this rrGE pdd_const_rr_pi2
        call_rr pdd_const_rr_pi, subtract   
        call rr_tan
        ret
    @elseif _this rrGE pdd_const_rr_pi4
        call_rr pdd_const_rr_pi4, subtract   
    @elseif _this rrGE pdd_const_rr_pi316
        call_rr pdd_const_rr_pi4, subtract   
        call rr_negate
    @else 
        call rr_tan_circle                      
        ret
    @endif
    call rr_tan
    pop_rr t
    push_rr pdd_const_rr_ONE
    call_rr t, add
    push_rr pdd_const_rr_ONE
    call_rr t, subtract
    call rr_divide
    ;pop_rr res
    ;fSlvRR res = (pdd_const_rr_ONE+t)/(pdd_const_rr_ONE-t)
    ;ret_rr res
    ret
rr_tan endp

SmplMath ENDS
end
