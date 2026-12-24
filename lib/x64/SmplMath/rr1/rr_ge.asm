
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

rr_ge proc FRAME
 
    local fSlvTLS()
    local _this : rr, tmpy : rr
    
    pop_rr tmpy
    pop_rr _this
 
    @if _this.hi fGT tmpy.hi
        mov rax, 1
    @elseif _this.hi fEQ tmpy.hi && _this.lo fGE tmpy.lo
        mov rax, 1
    @else
        mov rax, 0
    @endif
 
    ret
rr_ge endp

SmplMath ENDS
end
