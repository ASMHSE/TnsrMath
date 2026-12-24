
;/************************************************************
; * This file is an extension of the SmplMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2020-2023                   *
; *                                                          *
; *          https://github.com/ASMHSE/SmplMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/

include SmplMathLib.inc
include ..\..\..\..\math.inc

SmplMath SEGMENT PUBLIC 'CODE'
fSlvSelectBackEnd FPU

rr_subtract_idxr proc FRAME
	local val1 : rr
	local val2 : rr
	local z : rr
	local _rcx:qword
	mov _rcx, rcx
    
    load_rr val2, rcx 
    load_rr val1, rdx

    call_rr val1, isNaN
    .if rax == 1
		mov rcx, _rcx
		store_rr val1, rcx
		ret
    .endif
    push_rr val2
    call rr_negate
    push_rr val1
    call rr_add
    pop_rr z    
	mov rcx, _rcx
	store_rr z, rcx
	ret
rr_subtract_idxr endp

SmplMath ENDS
end
