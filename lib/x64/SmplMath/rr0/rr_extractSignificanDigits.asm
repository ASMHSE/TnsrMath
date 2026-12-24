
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

    rr_szCopy proto :qword,:qword
    sprintf proto :qword,:qword,:vararg
    rr_szCatStr proto :qword,:qword
    rr_szAppend proto :qword,:qword,:qword


SmplMath SEGMENT PUBLIC 'CODE'

    ; Extracts the significant digits in the decimal representation of the
    ; argument. A decimal point may be optionally inserted in the string of
    ; digits (as long as its position lies within the extracted digits - if
    ; not, the caller must prepend or append the appropriate zeroes and decimal
    ; point).
    ; 
    ; @param y
    ;            the number to extract ( >= 0)
    ; @param decimalPointPos
    ;            the position in which to insert a decimal point
    ; @return the string containing the significant digits and possibly a
    ;         decimal point

rr_extractSignificantDigits proc insertDecimalPoint: qword, pbuff : qword 
    local scale : rr, y : rr, temprr : rr
    local mag : qword
    local decimalPointPos : qword
    local numDigits : qword
    local i : qword
    local remMag : qword
    local rebiasBy10 : qword
    local digitChar[4] : byte
    local continueExtractingDigits : qword
    local _this : rr
    local digit : sqword
    local location : qword
    local r8temp : real8
    local magexp: qword
    
    pop_rr _this

    call_rr2rr y, _this, abs
    
    ; compute *correct* magnitude of y
    invoke magnitude, y.hi
    mov mag, rax
    .if insertDecimalPoint == FALSE
        .if sqword ptr mag < 0
        ;dec mag 
        .endif
        push_rr pdd_const_rr_TEN
        invoke rr_pows, mag
        pop_rr scale
       ; .if sqword ptr mag }= 0
            push_rr y
            push_rr  scale
            call rr_divide
            pop_rr y
       ; .else
         ;   invoke_rrself y, multiply, addr scale
      ;  .endif
    .else 
        .if sqword ptr mag >= 0
            push_rr pdd_const_rr_TEN
            invoke rr_pows, mag
            pop_rr scale
            push_rr y
            push_rr  scale
            call rr_divide
            pop_rr y
        .else
            mov mag, 0
        .endif    
    .endif

    ; fix magnitude if off by one
    @if y rrGT pdd_const_rr_TEN
        push_rr y
        push_rr pdd_const_rr_TEN
        call rr_divide 
        pop_rr y
        inc mag
    @endif
    @if y rrLT pdd_const_rr_ONE
        push_rr y
        push_rr pdd_const_rr_TEN
        call rr_multiply 
        pop_rr y
        dec mag
    @endif
    
    mov rax, pbuff
    mov byte ptr [rax],0
    mov byte ptr [rax+1],0
    
    mov location, 0
    lea rax, digitChar
    inc rax
    mov byte ptr [rax],"."
    inc rax
    mov byte ptr [rax],"0"
    inc rax
    mov byte ptr [rax], 0
    mov rax, mag
    inc rax
    mov decimalPointPos, rax
    mov numDigits, MAX_PRINT_DIGITS - 1
    
    ForLp i, 0, numDigits
        .if insertDecimalPoint == TRUE && rax == decimalPointPos
            invoke rr_szAppend, pbuff, addr rr_point$, location
            mov location, rax
        .endif
        fSlv8 = trunc(y.hi)
        fistp sqword ptr digit
        ;fSlv digit = trunc(y.hi)
        if 0
        conout chr$("printDump: ["), str$(i), chr$( "] digit: "),str$(digit),chr$("  y: ")
        push_rr y
        invoke rr_dump, addr buffer
        conout addr buffer, chr$("  buf: "), pbuff, lf
        endif
        ; This should never happen, due to heuristic checks on remainder
        ; below
        ;@if digit lt 0 || digit gt 9
         ;   conout chr$("digit > 10 : "), str$( digit), lf
            ; throw new
            ; IllegalStateException("Internal errror: found digit = " +
            ; digit);
        ;@endif
        ; If a negative remainder is encountered, simply terminate the
        ; extraction. This is robust, but maybe slightly inaccurate. My
        ; current hypothesis is that negative remainders only occur for
        ; very small lo components, so the inaccuracy is tolerable
        @if digit ub 0
            ExitFor i
            ; throw new
            ; IllegalStateException("Internal errror: found digit = " +
            ; digit);
        @endif
        mov rebiasBy10, FALSE
        mov digitChar, 0
        @if digit ua 9
            ; set flag to re-bias after next 10-shift
            mov rebiasBy10, TRUE
            ; output digit will end up being '9'
            mov digitChar, '9'
        @else
            mov rax, digit
            add rax, '0'
            mov digitChar, al
        @endif

        ;conout chr$("digitChar"), addr digitChar,lf
        invoke rr_parse, addr digitChar
        pop_rr temprr
            lea rax, digitChar
            mov byte ptr [rax+1], 0
        invoke rr_szAppend, pbuff, addr digitChar, location
        mov location, rax
            lea rax, digitChar
            mov byte ptr [rax+1],"."

    ;invoke_rr temprr, dump, addr buffer
    ;conout addr buffer, lf, lf
        
        ;conout chr$("pbuff = "),pbuff,lf
        push_rr y
        push_rr temprr
        call rr_subtract
        push_rr pdd_const_rr_TEN  
        call rr_multiply
        .if rebiasBy10 == TRUE
            push_rr pdd_const_rr_TEN
            call rr_add
        .endif
        pop_rr y
        mov continueExtractingDigits, TRUE

        ; Heuristic check: if the remaining portion of y is non-positive,
        ; assume that output is complete
        ; if (y.hi <= 0.0)
        ; if (y.hi < 0.0)
        ; continueExtractingDigits = false;
        
        ; Check if remaining digits will be 0, and if so don't output them.
        ; Do _this by comparing the magnitude of the remainder with the
        ; expected precision.
        invoke magnitude, y.hi
        mov rcx, numDigits
        sub rcx, i
        mov remMag, rax
        mov rdx, 7FFFFFFFh
        shl rdx, 32
        and rax, rdx
        and rax, 0FFFFFFFh 
        @if remMag lt 0 && rax ae rcx
            mov continueExtractingDigits, FALSE
        @endif
        @if continueExtractingDigits eq FALSE
            ExitFor i
        @endif
    Next i
    return mag
rr_extractSignificantDigits endp


SmplMath ENDS
end
