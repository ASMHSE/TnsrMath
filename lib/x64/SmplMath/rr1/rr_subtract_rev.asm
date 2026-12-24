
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

SmplMath SEGMENT PUBLIC 'CODE'
fSlvSelectBackEnd FPU

rr_subtract_rev proc FRAME
	local val1 : rr
	local val2 : rr
    
    pop_rr val1
    pop_rr val2

    call_rr val1, isNaN
    .if rax == 1
        ret_rr val1
    .endif
    push_rr val2
    call rr_negate
    push_rr val1
    call rr_add    

	ret
rr_subtract_rev endp

SmplMath ENDS
end
