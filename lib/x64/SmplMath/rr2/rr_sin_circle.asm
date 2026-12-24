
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
fSlvSelectBackEnd RR

SmplMath SEGMENT PUBLIC 'CODE'
rr_sin_circle proc FRAME 
    local x : rr, pipart:rr,rest:rr
    local sin_part:rr, cos_part: rr
    local sin_rest : rr , cos_rest: rr
    local result:rr, result1:rr, result2:rr
    local idx : qword
    
    pop_rr x
    push_rr x
    call index_npio32
    mov idx, rax
    lea rcx, npio32
    shl rax, 16
    movdqu xmm5, oword ptr [rcx+rax]  
    movdqu pipart, xmm5     ; = npio32[idx]
    lea rcx, sin_npio32
    movdqu xmm5, oword ptr [rcx+rax]  
    movdqu sin_part, xmm5 
    lea rcx, cos_npio32 
    movdqu xmm5, oword ptr [rcx+rax]  
    movdqu cos_part, xmm5 

    fSlvRR rest = x - pipart

;    sin_rest, cos_rest = sincos_taylor(rest)
     call_rr rest, isZero
    .if rax == 1
        fSlvRR sin_rest = pdd_const_rr_ZERO
        fSlvRR cos_rest = pdd_const_rr_ONE
    .else
        fSlvRR sin_rest = sin_taylor(rest)
        fSlvRR cos_rest = sqrt( pdd_const_rr_ONE - sin_rest * sin_rest )
    .endif
    fSlvRR result1 = sin_part * cos_rest
    fSlvRR result2 = cos_part * sin_rest
    fSlvRR result  = result1 + result2
    ret_rr result
    
rr_sin_circle endp

SmplMath ENDS
end
