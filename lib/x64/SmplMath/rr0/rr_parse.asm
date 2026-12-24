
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

    rr_szLen proto :qword
    rr_szMid proto :qword,:qword,:qword,:qword
    rr_atol  proto

SmplMath SEGMENT PUBLIC 'CODE'

    ; Converts a string representation of a real number into a DoubleDouble
    ; value. The format accepted is similar to the standard Java real number
    ; syntax. It is defined by the following regular expression:
    ; 
    ; [+|-] {digit} [ . {digit} ] [ ( e | E ) [+|-
    ; ] {digit}+
    ; 
    ; 
    ; @param str the string to parse
    ; @return the value of the parsed number
    ; is not a valid representation of a number
    
rr_parse proc FRAME str1 : qword 
    local val : rr
    local scale : rr
    local newd : rr
    local i : qword
    local strlen : qword
    local isNegative : qword
    local numDigits : qword
    local numBeforeDec : qword
    local exp : qword
    local numDecPlaces : qword
    local d2 : real8
    local expStr[32] : byte
    local explen : qword 
    local _r14:qword
   
    rr2rr val, pdd_const_rr_ZERO
    mov _r14, r14
    mov i, 0
    invoke rr_szLen, str1
    mov strlen, rax
    mov r14, str1

    ; skip leading whitespace
    loop1:
        mov dl, [r14]
        .if dl == " "
            inc r14
            inc i
            jmp loop1
        .endif

    ; check for sign
    mov isNegative, FALSE
    mov rax, i
    .if rax < strlen
        mov dl, [r14]
        .if dl == '-' || dl == '+'
            inc r14
            inc i
            .if dl == '-'
                mov isNegative, TRUE
            .endif
        .endif
    .endif
    
    ; scan all digits and accumulate into an integral value
    ; Keep track of the location of the decimal point (if any) to allow
    ; scaling later
    mov numDigits, 0
    mov numBeforeDec, 0
    mov exp, 0
while1:
    mov rax, i
    .if rax >= strlen
        jmp endwhile1
    .endif
    mov dl, [r14]
    inc i
    inc r14

    .if dl >= '0' && dl <= '9'
        mov cl, '0'
        sub dl, cl
        and rdx, 0FFh
        mov d2, rdx
        fild d2
        fstp d2
        push_rr val
        push_rr pdd_const_rr_TEN
        call rr_multiply
        pop_rr val 
        ; MD: need to optimize _this
        invoke rr_initS, d2
        call_rrself val, add
        inc numDigits
        jmp while1
    .endif
    .if dl == '.'
        mov rdx, numDigits
        mov numBeforeDec, rdx
        jmp while1
    .endif
    .if dl == 'e' || dl == 'E'
        mov r9, strlen
        sub r9, i
        invoke rr_szMid, str1, addr expStr, i, r9
        lea rcx, expStr
        call rr_atol
        mov exp, rax
        jmp endwhile1
    .endif
    
endwhile1:
    ;conout "endwhile1"
    ; scale the number correctly
    mov rdx, numDigits
    sub rdx, numBeforeDec
    sub rdx, exp
    mov numDecPlaces, rdx

    @if numDecPlaces eq 0
        push_rr val                                                                     
    @elseif numDecPlaces gt 0
        push_rr pdd_const_rr_TEN
        invoke rr_pows, numDecPlaces
        pop_rr scale
        push_rr val
        push_rr scale
        call rr_divide
    @elseif numDecPlaces lt 0
        neg numDecPlaces
        push_rr pdd_const_rr_TEN
        invoke rr_pows, numDecPlaces
        pop_rr scale
        push_rr val
        push_rr scale
        call rr_multiply
    @endif
    ;pop_rr val2 
    ; apply leading sign, if any
    ;push_rr val2   
    .if isNegative == 1
        call rr_negate
    .endif
    mov r14, _r14
    ret

rr_parse endp

SmplMath ENDS
end
