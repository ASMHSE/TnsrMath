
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

;SmplMthC SEGMENT READONLY
;	tit_et db "rr_exp_taylor",13,10,0
;SmplMthC ENDS
SmplMath SEGMENT PUBLIC 'CODE'

rr_exp_taylor proc
	local x : rr, x2 : rr,x3 : rr,x4 : rr,x5 : rr,x10 : rr,x15 : rr,x20 : rr,x25 : rr
	local z : rr,z2 : rr,z3 : rr,z4 : rr,z5 : rr,z6 : rr,res: rr
	local _rbx:qword
	
	pop_rr x
	
;	invoke StdOut, addr tit_et	
    fSlvRR x2  =   x *   x
    fSlvRR x3  =   x *  x2    
    fSlvRR x4  =  x2 *  x2    
    fSlvRR x5  =  x2 *  x3    
    fSlvRR x10 =  x5 *  x5    
    fSlvRR x15 =  x5 * x10    
    fSlvRR x20 = x10 * x10    
    fSlvRR x25 = x10 * x15
    mov _rbx, rbx    
    lea rbx, inv_fact 

    push_term macro pos
		push_rr [rbx+&pos*16]
    endm
    mult_term macro pos, var1
    	push_rr &var1
		push_rr [rbx+&pos*16]
        call rr_multiply
	    call rr_add 
    endm
    
    push_rr x
    mult_term 1, x2
    mult_term 2, x3 
    mult_term 3, x4    
    pop_rr z
     
	push_term 4 
	mult_term 5, x 
	mult_term 6, x2
   	mult_term 7, x3
	mult_term 8, x4
	call_rr2rr z2, x5, multiply 
    
	push_term  9 
	mult_term 10, x 
	mult_term 11, x2
   	mult_term 12, x3
	mult_term 13, x4
	call_rr2rr z3, x10, multiply 

	push_term 14 
	mult_term 15, x 
	mult_term 16, x2
   	mult_term 17, x3
	mult_term 18, x4
	call_rr2rr z4, x15, multiply 

	push_term 19 
	mult_term 20, x 
	mult_term 21, x2
   	mult_term 22, x3
	mult_term 23, x4
	call_rr2rr z5, x20, multiply 

	push_term 24 
	mult_term 25, x 
	mult_term 26, x2
	call_rr2rr z6, x25, multiply 

	comment Ç
	    z = x + inv_fact[2]*x2 + inv_fact[3]*x3 + inv_fact[4]*x4
    fSlvRR z2 = x5 * (rr ptr [rbx+5*16] + x*rr ptr [rbx+6*16] + x2*rr ptr [rbx+7*16] +\  
           x3*rr ptr [rbx+8*16] + x4*rr ptr [rbx+9*16])    
    fSlvRR z3 = x10 * (rr ptr [rbx+10*16] + x*rr ptr [rbx+11*16] + x2*rr ptr [rbx+12*16] +\
             x3*rr ptr [rbx+13*16] + x4*rr ptr [rbx+14*16])    
    fSlvRR z4 = x15 * (rr ptr [rbx+15*16] + x*rr ptr [rbx+16*16] + x2*rr ptr [rbx+17*16] +\
             x3*rr ptr [rbx+18*16] + x4*rr ptr [rbx+19*16])    
    fSlvRR z5 = x20 * (rr ptr [rbx+20*16] + x*rr ptr [rbx+21*16] + x2*rr ptr [rbx+22*16] +\
             x3*rr ptr [rbx+23*16] + x4*rr ptr [rbx+24*16])    
    fSlvRR z6 = x25 * (rr ptr [rbx+25*16] + x*rr ptr [rbx+26*16] + x2*rr ptr [rbx+27*16])    
    Ç

    fSlvRR res = z6 + z5 + z4 + z3 + z2 + z + pdd_const_rr_ONE
    mov rbx, _rbx    
	
	ret_rr res
rr_exp_taylor endp


SmplMath ENDS
end
