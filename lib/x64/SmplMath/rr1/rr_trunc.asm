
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

rr_trunc proc
    local _this : rr
    pop_rr _this

    call_rr _this, isNaN
    .if rax == 1
        ret_rr pdd_const_rr_NaN
    .endif
    call_rr _this, isPositive
    push_rr _this
    .if rax == 1
        call rr_floor
    .else
        call rr_ceil
    .endif 
    ret
rr_trunc endp


SmplMath ENDS
end
