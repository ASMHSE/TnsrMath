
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

rr_tan_circle proc
    local _this : rr

    local x : rr, pipart:rr,rest:rr
    local sin_part:rr, cos_part: rr
    local sin_rest : rr , cos_rest: rr
    local sin_result:rr, sin_result1:rr, sin_result2:rr
    local cos_result:rr, cos_result1:rr, cos_result2:rr
    local res : rr
    local idx : qword
    
    pop_rr  x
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
        fSlvRR cos_rest = sqrt(pdd_const_rr_ONE - sin_rest * sin_rest)
    .endif
    fSlvRR sin_result1 = sin_part * cos_rest
    fSlvRR sin_result2 = cos_part * sin_rest
    fSlvRR sin_result  = sin_result1 + sin_result2
    fSlvRR cos_result1 = cos_part * cos_rest
    fSlvRR cos_result2 = sin_part * sin_rest
    fSlvRR cos_result  = cos_result1 - cos_result2
    push_rr sin_result
    push_rr cos_result
    call rr_divide

    ret
rr_tan_circle endp

SmplMath ENDS
end
