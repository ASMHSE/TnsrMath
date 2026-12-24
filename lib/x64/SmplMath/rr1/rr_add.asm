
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

rr_add proc FRAME
	local val2 : rr
	local val1 : rr
	
    local H:real8, h:real8, T:real8, t:real8, S:real8, s:real8, e:real8, f:real8
    local z:rr
    
    pop_rr val1
    pop_rr val2

    fSlv8 S = val1.hi + val2.hi
    fSlv8 T = val1.lo + val2.lo
    fSlv8 e = S - val1.hi
    fSlv8 f = T - val1.lo
    fSlv8 s = S - e
    fSlv8 t = T - f
    fSlv8 s = val2.hi - e + (val1.hi - s)
    fSlv8 t = val2.lo - f + (val1.lo - t)
    fSlv8 e = s + T
    fSlv8 H = S + e
    fSlv8 h = e + (S - H)
    fSlv8 e = t + h

    fSlv8 z.hi = H + e
    fSlv8 z.lo = e + (H - z.hi)
    
    ret_rr z
rr_add endp

SmplMath ENDS
end
