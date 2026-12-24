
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

SmplMthC SEGMENT READONLY
    t0$ db "sin_taylor",13,10,0
    t1$ db " 1 ",0
SmplMthC ENDS

SmplMath SEGMENT PUBLIC 'CODE'

rr_sin_taylor proc
    local i :qword
    local _this:rr, x:rr, r:rr, t:rr
    local fSlvTLS()
    local fregTLS()
    local Threshhold : real8
    
    pop_rr _this 

    call_rr _this, isZero
    .if rax == 1
        ret_rr _this
    .endif 

    push_rr _this
    call rr_sqr 
    call rr_negate
    pop_rr x
    rr2rr r, _this
    lea rbx, inv_fact 
    ForLpD i, 1, 31;nused_inv_fact_half
        inc i
           push_rr r
        call_rr x, multiply
        pop_rr r
        push_rr r
        mov rax, i
        shl rax, 4
        add rax, rbx
        ;fld real8 ptr [rax]
        ;fld real8 ptr [rax+8]
        push_rr oword ptr [rax]
        call rr_multiply
        call_rr _this, add
        pop_rr _this
    Next i

    ;_pop rbx 
    push_rr _this
    ret
rr_sin_taylor endp                

SmplMath ENDS
end



        Threshhold = 0.5 .* abs( v.v1(:) ) .* DoubleDouble.eps.v1;
        x = - v .* v;
        r = v;            
        for i = 1 : 2 : DoubleDouble.NInverseFactorial      
            r = r .* x; 
            t = r .* DoubleDouble.Make( DoubleDouble.InverseFactorial( i, 1 ), DoubleDouble.InverseFactorial( i, 2 ) );
            v = v + t;
            if all( abs( t.v1(:) ) <= Threshhold )
                break
            end
        end
        