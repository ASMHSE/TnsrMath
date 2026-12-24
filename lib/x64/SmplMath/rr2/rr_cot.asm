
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

rr_cot proc
    local _this : rr

    pop_rr _this

    call_rr _this, isNaN
    .if rax == 1
        ret_rr _this
    .endif
    ;isinf(x) && throw(DomainError("cot(x) only defined for finite x"))


   ; abs(mod1pi(x)) <= eps(one(DoubleFloat{T})) && return DoubleFloat{T}(Inf)
    call_rr _this, tan
	call rr_reciprocal
    ret
rr_cot endp


SmplMath ENDS
end
