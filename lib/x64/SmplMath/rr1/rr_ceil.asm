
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

rr_ceil proc
    local _this : rr, res : rr
    local fSlvTLS()
    
    pop_rr _this
    
    call_rr _this, isNaN
    .if rax == 1
        ret_rr pdd_const_rr_NaN
    .endif
    fSlv8 res.hi = ceil(_this.hi)
    fSlv8 res.lo = 0.0;
    ; Hi is already integral. Ceil the low word
    @if res.hi fEQ _this.hi
        fSlv8 res.lo = ceil(_this.lo);
        ; do we need to renormalize here?
    @endif
    ret_rr res
rr_ceil endp

SmplMath ENDS
end
