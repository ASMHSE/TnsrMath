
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
SmplMthC SEGMENT READONLY
    fpu_const_r8_half   REAL8  0.5
SmplMthC ENDS

SmplMath SEGMENT PUBLIC 'CODE'

rr_sqrt proc public
    local _this : rr
    local x : real8
    local a1x : real8
    local dd2:real8, a2 : rr
    local axdd : rr
    local dif1 : rr
    local rrtemp : rr

    pop_rr _this
    call_rr _this, isZero
    @if rax eq 1
        ret_rr pdd_const_rr_ZERO
    @endif
    push_rr _this
    call rr_isNegative
    @if rax eq 1
        ret_rr pdd_const_rr_NaN
    @endif
    fSlv8 x = 1.0/_this.hi^fpu_const_r8_half
    fSlv8 a1x = _this.hi * x
    invoke rr_initS, a1x
    pop_rr  axdd
    push_rr axdd
    call rr_sqr
    pop_rr  rrtemp
    push_rr _this
    push_rr rrtemp
    call rr_subtract
    pop_rr dif1 
    fSlv8 dd2 = dif1.hi * fpu_const_r8_half * x 
    invoke rr_initS, dd2
    pop_rr  a2
    push_rr axdd
    push_rr a2
    call rr_add
    ret
rr_sqrt endp

SmplMath ENDS
end
