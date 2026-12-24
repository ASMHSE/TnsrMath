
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

rr_csc proc
    local _this : rr

    call_rr _this, isNaN
    .if rax == 1
        ret_rr _this
    .endif
    ;isinf(x) && throw(DomainError("csc(x) only defined for finite x"))
    call_rr _this, sin
    call rr_reciprocal
    ret
rr_csc endp
end
SmplMath ENDS
end
