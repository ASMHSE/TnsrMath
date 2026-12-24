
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

rr_pows proc exp:sqword
    local r : rr
    local s : rr
    local n : sqword

    mov exp, rcx    
    pop_rr r
    
    .if exp == 0
        ret_rr pdd_const_rr_ONE
    .endif

    rr2rr s, pdd_const_rr_ONE
    mov rax, exp
    @if rax lt 0
        neg rax
    @endif
    mov n, rax
    
    @if n gt 1
        ; Use binary exponentiation 
      while2:
        mov rax, n
        and rax, 1    ; n % 2
        .if rax == 1
            push_rr s
            push_rr r
            call rr_multiply
            pop_rr s
        .endif
        mov rax, n
        shr rax, 1
        
        mov n, rax    ; n /= 2;
        @if n gt 0
            call_rrself r, sqr
        @endif
        @if n gt 0
            jmp while2
        @endif
    @else 
        rr2rr s, r
    @endif

    ; Compute the reciprocal if n is negative. 
    @if exp lt 0
        call_rr s, reciprocal
        ret
    @endif
    ret_rr s            
rr_pows endp

SmplMath ENDS
end
