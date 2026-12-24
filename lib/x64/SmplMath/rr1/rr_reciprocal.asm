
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

rr_reciprocal proc
	
    local _this : rr, res : rr
    local hc : real8, tc : real8, hy : real8, ty : real8
    local m1 : real8, C1 : real8, c2 : real8, U1 : real8, u2 : real8

    pop_rr _this

    fSlv8 C1 = 1.0 / _this.hi
    fSlv8 c2 = SPLIT * C1
    fSlv8 hc = c2 - C1
    fSlv8 u2 = SPLIT * _this.hi
    fSlv8 hc = c2 - hc
    fSlv8 tc = C1 - hc
    fSlv8 hy = u2 - _this.hi
    fSlv8 U1 = C1 * _this.hi
    fSlv8 hy = u2 - hy
    fSlv8 ty = _this.hi - hy
    fSlv8 u2 = hc * hy - U1 + hc * ty + tc * hy + tc * ty
    fSlv8 c2 = (1.0 - U1 - u2 - C1 * _this.lo) / _this.hi

    fSlv8 res.hi = C1 + c2
    fSlv8 res.lo = C1 - res.hi + c2

    ret_rr res
rr_reciprocal endp

SmplMath ENDS
end
