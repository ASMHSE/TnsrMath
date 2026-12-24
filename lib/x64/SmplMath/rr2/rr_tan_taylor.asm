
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

rr_tan_taylor proc
    local _this : rr

    pop_rr _this
    call_rr _this, isZero
    @if rax eq 1
        ret_rr pdd_const_rr_ZERO
    @endif
    call_rr _this, sin_taylor
    call_rr _this, cos_taylor
    call rr_divide

    ret
rr_tan_taylor endp

SmplMath ENDS
end
