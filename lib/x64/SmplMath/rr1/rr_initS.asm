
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

SmplMath SEGMENT PUBLIC 'CODE'

rr_init proc hi : real8, lo : real8
	local rrtemp: rr
	movsd rrtemp.hi, xmm0
	movsd rrtemp.lo, xmm1
    push_rr rrtemp
    ret
rr_init endp

rr_initS proc x : real8
	local r8temp: real8
	local z:rr
	;movsd r8temp, xmm0
	mov rax, x
	mov z.hi, rax
	mov z.lo, 0
    ret_rr z
rr_initS endp

SmplMath ENDS
end
