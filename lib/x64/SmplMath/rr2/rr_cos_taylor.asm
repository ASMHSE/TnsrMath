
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

rr_cos_taylor proc
    local _this:rr, x2:rr, a: rr, r:rr, t:rr, x:rr
    local i : qword, _ebx:qword

    pop_rr _this

    call_rr _this, isZero
    @if rax eq 1
        push_rr pdd_const_rr_ONE
        ret
    @endif

    call_rr2rr x2, _this, sqr
    rr2rr r, pdd_const_rr_ONE
    rr2rr a, pdd_const_rr_ONE
    mov _ebx, rbx
    lea rbx, inv_fact 
    ForLp i, 1, 30;:4:(nused_inv_fact-2)
        fSlvRR r = r * x2
        mov rax, i
        shl rax, 4
        add rax, rbx
        ;fld real8 ptr [rax]
        ;fld real8 ptr [rax+8]
        movdqu xmm5, oword ptr [rax]
        movdqu x, xmm5
        fSlvRR t = r * x  ;;nv_fact[i]
        fSlvRR a = a - t
        fSlvRR r = r * x2
        mov rax, i
        add rax, 2
        shl rax, 4
        add rax, rbx
        ;fld real8 ptr [rax]
        ;fld real8 ptr [rax+8]
        ;pop_rr x
        movdqu xmm5, oword ptr [rax]
        movdqu x, xmm5
        fSlvRR t = r * x;inv_fact[i+2]
        fSlvRR a = a + t
        mov rax, i
        add rax, 3
        mov i, rax

    Next i
    mov rbx, _ebx

    ret_rr a

rr_cos_taylor endp

SmplMath ENDS
end
