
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
.data

    tex1 db "rr_cos_circle",0

SmplMath SEGMENT PUBLIC 'CODE'

rr_cos_circle proc
    local x : rr, pipart:rr,rest:rr
    local sin_part:rr, cos_part: rr
    local sin_rest : rr , cos_rest: rr
    local result:rr, result1:rr, result2:rr
    local idx : qword
    
    local buffer[348]:byte

    pop_rr x
    comment Ç
    invoke StdOut, addr tex1
    invoke StdOut, addr rr_lf$
    push_rr x
    invoke rr_toStandardNotation, addr buffer
    invoke StdOut, addr buffer
    invoke StdOut, addr rr_lf$
    Ç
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
    fSlvRR sin_rest = sin_taylor(rest)
    fSlvRR cos_rest = sqrt( pdd_const_rr_ONE - sin_rest * sin_rest )
    fSlvRR result1 = cos_part * cos_rest
    fSlvRR result2 = sin_part * sin_rest
    fSlvRR result  = result1 - result2
    ret_rr result
rr_cos_circle endp

SmplMath ENDS
end
