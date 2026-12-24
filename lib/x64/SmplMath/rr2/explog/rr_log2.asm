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
fSlvSelectBackEnd FPU

SmplMthC SEGMENT READONLY
	logtwo rr <0.6931471805599453, 2.3190468138462996e-17>
SmplMthC ENDS

SmplMath SEGMENT PUBLIC 'CODE'

rr_log2 proc
   	local x : rr
   	pop_rr x
    ;isnan(x) && return x    
    ;isinf(x) && !signbit(x) && return x
    call_rr x, isNaN
    .if rax == 1
        ret_rr x
    .endif
    call_rr x, ln
    call_rr logtwo, divide    
	ret
rr_log2 endp

SmplMath ENDS
end
