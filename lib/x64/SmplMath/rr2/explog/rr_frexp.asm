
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
include ..\..\..\..\..\math.inc
fSlvSelectBackEnd FPU

SmplMthC SEGMENT READONLY
	const2pow52 qword 4503599627370496
SmplMthC ENDS


SmplMath SEGMENT PUBLIC 'CODE'

rr_frexp proc
    local _this : rr
	local sign:qword, p : real8
	    
	fstp real8 ptr p
	
	mov rax, p
	shr rax, 63
	mov sign, rax
	
	mov rcx, p
	shr rcx, 52
	.if qword ptr rax == 0
		sub rcx, 1022
	.else
		sub rcx, 3070
	.endif
	mov _this.lo, rcx

    mov rcx, 0FFFFFFFFFFFFFFFFh
    shr rcx, 12      
	mov rax, p
	and rax, rcx
    mov p, rax
    fSlv8 _this.hi = -fpu_const_r8_ONE^sign*((p/const2pow52)+fpu_const_r8_ONE)/fpu_const_r8_DOS
    push_rr _this
	ret
rr_frexp endp

SmplMath ENDS
end
