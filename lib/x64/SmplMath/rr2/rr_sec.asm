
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

rr_sec proc
    local _this : rr

    pop_rr _this
    call_rr _this, isNaN
    .if rax == 1
        ret_rr _this
    .endif
    ;isinf(x) && throw(DomainError("sec(x) only defined for finite x"))
    call_rr _this, cos
    call rr_reciprocal
    ret
rr_sec endp
SmplMath ENDS
end
