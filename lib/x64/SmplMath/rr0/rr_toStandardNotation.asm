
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

SmplMath SEGMENT PUBLIC 'CODE'

    ; Returns the string representation of _this value in standard notation.
    ; 
    ; @return the string representation in standard notation

rr_toStandardNotation proc pstr : qword
    local _this : rr
    local numZeroes : qword
    local sigDigits[248] : byte
    local zeroes[248] : byte
    local decimalPointPos : sqword
    local location : qword
    
    pop_rr _this

	mov rax, pstr
    mov byte ptr [rax],0
    
    call_rr _this, getSpecialNumberString
    @if rax ne NULL
        invoke rr_szCopy, rax, pstr
        ret
    @endif

    lea rax, sigDigits
    mov byte ptr [rax],0
    mov byte ptr [rax+1],0
    push_rr _this
    invoke rr_extractSignificantDigits, TRUE, addr sigDigits
    mov decimalPointPos, rax

    call_rr _this, isNegative
    .if rax == 1
        invoke rr_szCopy, addr rr_minus$, pstr
    .else
        invoke rr_szCopy, addr rr_space$, pstr
    .endif
 
    invoke indexOf, addr sigDigits, '.'
    lea rcx, sigDigits      
    .if byte ptr [rcx] == '.'
        ; add a leading 0 if the decimal point is the first char
        invoke rr_szCatStr, pstr, addr rr_zero$
        invoke rr_szCatStr, pstr, addr sigDigits
    .elseif sqword ptr decimalPointPos < 0
	        invoke rr_szCatStr, pstr, addr rr_zeropoint$
	        mov r9, decimalPointPos
	        neg r9
	        invoke stringOfChar, addr zeroes, 0, '0', r9
	        invoke rr_szCatStr, pstr, addr zeroes
	        invoke rr_szCatStr, pstr, addr sigDigits
    .elseif rax == -1 
        ; no point inserted - sig digits must be smaller than magnitude of
        ; number
        ; add zeroes to end to make number the correct size
        invoke rr_szLen, addr sigDigits
        mov rcx, decimalPointPos
        sub rcx, rax
        mov numZeroes, rcx
        ;conout "numz", str$(numZeroes)
        invoke stringOfChar, addr zeroes, 0, '0', numZeroes
        invoke rr_szCatStr, pstr, addr sigDigits
        invoke rr_szCatStr, pstr, addr zeroes
        invoke rr_szCatStr, pstr, addr rr_pointzero$
    .else
	    invoke rr_szCatStr, pstr, addr sigDigits
    .endif

    ret
rr_toStandardNotation endp

SmplMath ENDS
end
