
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

rr_xch proc FRAME
	local val2 : rr
	local val1 : rr
	
	mov r10, 1
	mov r11, 0
    load_rr val1, r10
    load_rr val2, r11
	mov r10, 1
	mov r11, 0
    store_rr val2, r10
    store_rr val1, r11
    ret
rr_xch endp

SmplMath ENDS
end
