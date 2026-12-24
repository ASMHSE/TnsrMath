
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
fSlvSelectBackEnd RR

SmplMath SEGMENT PUBLIC 'CODE'

rr_tangent_0_qrtrpi proc
    local _this : rr
    local c1 : rr

    pop_rr _this
       fSlvRR c1 = cos(_this)                ;#  c = cos(x); cc = c*c; return sqrt((1-cc)/cc)
       call_rr c1, sqr
       call_rr pdd_const_rr_ONE, subtract_rev
       call rr_sqrt
       push_rr c1
    call rr_divide
    ret
rr_tangent_0_qrtrpi endp

SmplMath ENDS
end
