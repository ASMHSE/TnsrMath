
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
fSlvSelectBackEnd FPU

SmplMath SEGMENT PUBLIC 'CODE'

r8_modf proc
	local fSlvTLS()
	
	fstcw WORD ptr T_EXPR([esp-2],[rsp])
	movzx eax,WORD ptr T_EXPR([esp-2],[rsp])
	or    ax,0c00h
	mov   T_EXPR([esp-4],[rsp+2]), ax
	fldcw T_EXPR([esp-4],[rsp+2])
    fld   st(0)                                             ;;Duplicate st0
	frndint
	fld   st(0)	
    fsubp st(2), st(0)                                    ;;Frac(x) = x - Int(x)
    fxch
	fldcw WORD ptr T_EXPR([esp-2],[rsp])
	ret
r8_modf endp

SmplMath ENDS
end