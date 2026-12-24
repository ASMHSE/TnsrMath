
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

rr_abs proc
    local _this : rr
    pop_rr _this
    
    call_rr _this, isNaN
    .if rax == 1
        push_rr pdd_const_rr_NaN
        ret
    .endif
    call_rr _this, isNegative
    .if rax == 1
        call_rr _this, negate
        ret    
    .endif
    push_rr _this
    ret
rr_abs endp

SmplMath ENDS
end
