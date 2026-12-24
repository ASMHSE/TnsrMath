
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

SmplMath SEGMENT PUBLIC 'CODE'

rr_calc_exp proc
    local a : rr, xabs : rr, mod1 : rr, mod2:rr
    local is_sign:qword, qint : sqword
    local xintpart: rr
    local xint : rr, xfrac:rr
    local zint : rr, zfrac:rr 
    local signbit1 : qword
    local dv:sqword, rm:sqword
    local fSlvTLS()
    local fregTLS()
    local lbuffer[248]:byte
    
    pop_rr a

    mov rax, a.hi
    shr rax, 63
    mov is_sign, rax
    push_rr a
    .if is_sign == 1    
        call rr_negate
    .endif
    pop_rr xabs
    
    call_rr xabs, modf
    pop_rr mod2
    pop_rr xintpart
    
    fSlv8 xint.hi = round(xintpart.hi+xintpart.lo)
    fSlv8 xint.lo = 0    
    fSlvLoadBackEnd <x86-32/64,RR>
    fSlvRR xfrac = xabs - xint

    _push rbx
    lea rbx, exp_int

    fld   xint.hi
    fistp qint
            
    @if qint ua 0 && qint be 64
        mov rax, qint
        dec rax
        shl rax, 4 
        push_rr  [rbx+rax]
    @elseif qint eq 0        
        push_rr pdd_const_rr_ZERO    
    @else
        push_rr xint
        push_rr pdd_const_rr_64
        call rr_divrem
        fistp rm
        fistp dv     
        ;dv, rm = divrem(xint, 64)

        mov rax, 63;qint
        shl rax, 4 
        push_rr  [rbx+rax]
        invoke rr_pows, dv
        ;fSlvRR zint = rr ptr[rbx+64*16]^dv        
        @if rm gt 0            
            mov rax, rm
            dec rax
            shl rax, 4
                  push_rr [rbx+rax]
            call rr_multiply
        @endif    
    @endif    ;# exp(xfrac)
 
     pop_rr zint
     _pop rbx

    fSlvLoadBackEnd <x86-32/64,FPU>

    @if xfrac.hi fEQ fpu_const_r8_ZERO
        push_rr pdd_const_rr_ONE
    @elseif xfrac.hi fLT fpu_const_r8_HALF
        call_rr xfrac, exp_taylor        
    @elseif xfrac.hi fGT fpu_const_r8_HALF
        call_rr xfrac, mul_by_half
        call rr_exp_taylor
        call rr_sqr
;        zfrac = exp_half_one(xfrac)    
    @else        
        mov rax, xfrac.lo
        shr rax, 63
        mov signbit1, rax
        @if xfrac.lo fGE fpu_const_r8_ZERO
            push_rr pdd_const_rr_ehalf        
        @elseif signbit1 gt 0
            call_rr xfrac, exp_taylor        
        @else
            call_rr xfrac, mul_by_half
            call rr_exp_taylor
            call rr_sqr
            ;zfrac = exp_half_one(xfrac)        
        @endif
    @endif

    @if zint.hi fNE fpu_const_r8_ZERO
        call_rr zint, multiply
    @endif 
    ;pop_rr z
    @if is_sign eq 1        
        ;fSlvRR z = inv(z)
        call rr_reciprocal    
    @endif
    ;ret_rr z
    ret    
rr_calc_exp endp

SmplMath ENDS
end
