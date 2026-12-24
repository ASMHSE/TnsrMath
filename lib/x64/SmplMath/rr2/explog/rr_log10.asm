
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
	logten rr <2.302585092994046, -2.1707562233822494e-16>
SmplMthC ENDS

SmplMath SEGMENT PUBLIC 'CODE'
rr_log proc
	local x : rr
	
	pop_rr x
    call_rr x, isNaN
    .if rax == 1
        ret_rr x
    .endif
	;isnan(x) && return x    
    ;isinf(x) && !signbit(x) && return x    
    call_rr x, ln
    call_rr logten, divide
    ret    
rr_log endp

SmplMath ENDS
end
