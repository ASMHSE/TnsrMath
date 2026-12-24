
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
include ..\..\..\..\..\math.inc
fSlvSelectBackEnd RR

SmplMath SEGMENT PUBLIC 'CODE'

rr_divrem proc
 	local x:rr, y:rr
 	local dv:rr, rm:rr
    
	;  	(!isfinite(x) || isnan(y)) && return nan(DoubleFloat{T})
  	;	!isfinite(y) && return zero(DoubleFloat{T})
  	pop_rr y
  	pop_rr x
    call_rr x, isNaN
    mov rcx, rax
    call_rr y, isNaN
    .if rax == 1 || rcx == 1
        push_rr pdd_const_rr_NaN
        ret
    .endif
    push_rr x
    call_rr y, divide
    call rr_trunc
    pop_rr dv
    ;fSlvRR dv = trunc(x/y)    

    fSlvRR rm = x - dv * y
    fSlvLoadBackEnd <x86-32/64,FPU>
    fSlv8 = trunc(dv.hi)
    fSlv8 = trunc(rm.hi)
    ret
rr_divrem endp

SmplMath ENDS
end
