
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
include ..\..\..\..\..\math.inc
fSlvSelectBackEnd RR

SmplMath SEGMENT PUBLIC 'CODE'

rr_pow_rev proc
	local a:rr,b:rr
	pop_rr a
	pop_rr b
	
	push_rr a
	call rr_ln
	push_rr b
	call rr_multiply
	call rr_exp
	
	ret
	
rr_pow_rev endp


SmplMath ENDS
end
