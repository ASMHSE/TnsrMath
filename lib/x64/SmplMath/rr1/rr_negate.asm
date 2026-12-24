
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

rr_negate proc FRAME
    local _this : rr, res: rr
    
    pop_rr _this
    call_rr _this, isNaN
    @if rax eq 1
        push_rr _this
        ret
    @endif
    fSlv8 res.hi = _this.hi * -1
    fSlv8 res.lo = _this.lo * -1
    ret_rr res
rr_negate endp

SmplMath ENDS
end
