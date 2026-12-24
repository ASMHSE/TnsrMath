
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

rr_isNaN proc FRAME
    local fSlvTLS()
    local _this : rr
    pop_rr _this

    @if _this.hi r8Is NotNaN 
        mov rax, 0    
    @else    
        mov rax, 1
    @endif
	ret
rr_isNaN endp

SmplMath ENDS
end
