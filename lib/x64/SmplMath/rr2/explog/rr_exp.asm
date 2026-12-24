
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
align 8
	r8_709 	real8 709.0
SmplMthC ENDS	

SmplMath SEGMENT PUBLIC 'CODE'

rr_exp proc
    local a : rr
    local isone:qword
    local tp:real8, tp2:real8
    local fSlvTLS(Exp,)
	
    pop_rr a
    call_rr a, isNaN
    .if rax == 1
        ret_rr a
    .endif
	;   isinf(a) && return(signbit(a) ? zero(DoubleFloat{T}) : a)
	fSlv8 tp = abs(a.hi)
	@if tp fEQ 1
		mov isone, 1
	@else
		mov isone, 0
	@endif
	
	@if a.hi fEQ 0.0
	    ret_rr pdd_const_rr_ONE   
	@elseif isone eq 1 && a.lo fEQ 0.0
	    @if a.hi fGE fpu_const_r8_ZERO
            ret_rr pdd_const_rr_e
	    @else 		; isone(-HI(a)) && iszero(LO(a))        
            ret_rr pdd_const_rr_eminus
	    @endif
	@elseif tp fGE r8_709
	    @if a.hi fLT fpu_const_r8_ZERO
	        ret_rr pdd_const_rr_ZERO
		@else 
	        ret_rr pdd_const_rr_NaN   ; inf
	    @endif
	@endif
	call_rr a, calc_exp        
	ret 
rr_exp endp

SmplMath ENDS
end
