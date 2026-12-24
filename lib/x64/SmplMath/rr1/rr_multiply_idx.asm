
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

rr_multiply_idx proc FRAME
    local _this : rr, tmpy : rr, res : rr
    local hx : real8, tx : real8, hy : real8, ty : real8, _C : real8, _c : real8
    
	local _rcx:qword
	mov _rcx, rcx

    load_rr tmpy, rcx
    load_rr _this, rdx

    fSlv8 _C = SPLIT * _this.hi
    fSlv8 hx = _C - _this.hi
    fSlv8 _c = SPLIT * tmpy.hi
    fSlv8 hx = _C - hx
    fSlv8 tx = _this.hi - hx
    fSlv8 hy = _c - tmpy.hi
    fSlv8 _C = _this.hi * tmpy.rr.hi
    fSlv8 hy = _c - hy
    fSlv8 ty = tmpy.hi - hy
    fSlv8 _c = hx * hy - _C + hx * ty + tx * hy + tx * ty + (_this.hi * tmpy.lo + _this.lo * tmpy.hi)
    fSlv8 res.hi = _C + _c
    fSlv8 hx = _C - res.hi
    fSlv8 res.lo = _c + hx
		mov rcx, _rcx
    store_rr res, rcx
    ret

rr_multiply_idx endp

SmplMath ENDS
end
