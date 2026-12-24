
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

rr_divide_idx proc FRAME
    local _this : rr, tmpy : rr, res : rr 
    local hc:real8, tc:real8, hy:real8, ty:real8, C1:real8, c2:real8, U:real8, u:real8
    local _rcx:qword
  	mov _rcx, rcx

    load_rr tmpy, rdx
    load_rr _this, rcx

    fSlv8 C1 = _this.hi / tmpy.hi
    fSlv8 c2 = SPLIT * C1
    fSlv8 hc = c2 - C1
    fSlv8 u = SPLIT * tmpy.hi
    fSlv8 hc = c2 - hc
    fSlv8 tc = C1 - hc
    fSlv8 hy = u - tmpy.hi
    fSlv8 U = C1 * tmpy.hi
    fSlv8 hy = u - hy
    fSlv8 ty = tmpy.hi - hy
    fSlv8 u = hc * hy - U + hc * ty + tc * hy + tc * ty
    fSlv8 c2 = (_this.hi - U - u + _this.lo - C1 * tmpy.lo) / tmpy.hi

    fSlv8 res.hi = C1 + c2
    fSlv8 res.lo = C1 - res.hi + c2
	mov rcx, _rcx
    store_rr res, rcx
    ret
rr_divide_idx endp

SmplMath ENDS
end
