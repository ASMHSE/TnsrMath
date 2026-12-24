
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

rr_isZero proc
    local fSlvTLS()
    local _this : rr
    pop_rr _this
    mov rax, 0
    @if _this.hi fEQ 0.0 && _this.lo fEQ 0.0
        mov rax, 1
    @endif
    ret
rr_isZero endp

SmplMath ENDS
end
