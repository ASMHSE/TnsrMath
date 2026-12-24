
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

rr_cos proc
    local _this : rr

    pop_rr _this
    call_rr _this, isNaN
    .if rax == 1
        ret_rr _this
    .endif
    ;isinf(x) && throw(DomainError("cos(x) only defined for finite x"))
    call_rr _this, abs
    push_rr pdd_const_rr_2pi
    call rr_lt  
    .if rax == 1 
        push_rr _this
    .else
    	push_rr _this
    	push_rr pdd_const_rr_2pi
        call rr_divide 
    	push_rr pdd_const_rr_2pi
        call rr_multiply
        call rr_negate
        push_rr _this
        call rr_add   
    .endif
    call rr_cos_kernel

    ret
rr_cos endp
end

SmplMath ENDS
end
