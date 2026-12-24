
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

    rr_szCopy proto :qword,:qword
    sprintf proto :qword,:qword,:vararg
    rr_szCatStr proto :qword,:qword
    rr_szLen proto :qword
    rr_szMid proto :qword,:qword,:qword,:qword
    rr_q2a proto 


SmplMath SEGMENT PUBLIC 'CODE'

    ; Returns the string representation of _this value in scientific notation.
    ; 
    ; @return the string representation in scientific notation

rr_toSciNotation proc uses rsi rdi pstr : qword
    local trailingDigits[32]:byte
    local expStr[32]:byte
    local firstchar[2]:byte
    local sigDigits[32]:byte
    local lbuf[32]:byte
    local digits : qword
    local _this : rr
    local fregTLS()

    ;_push xsi
    ;_push xdi

    pop_rr _this

    mov rax, pstr
    mov byte ptr [rax],0

    ; special case zero, to allow as
    call_rr _this, isZero
    .if rax == 1
        invoke rr_szCopy, addr SCI_NOT_ZERO, pstr
        ret
    .endif
	
    call_rr _this, getSpecialNumberString
    @if rax ne NULL
        invoke rr_szCopy, rax, pstr
        ret
    @endif

    lea   rax, sigDigits
    mov   byte ptr [rax],0
    mov   byte ptr [rax+1],0
    push_rr _this
    invoke rr_extractSignificantDigits, FALSE, addr sigDigits
    mov   digits, rax

    invoke rr_szCopy, addr SCI_NOT_EXPONENT_CHAR, addr expStr
    mov   rdx, digits
    lea   rcx, lbuf
    call  rr_SqwordToAscii
    invoke rr_szCatStr, addr expStr, rdi;addr lbuf

    mov   trailingDigits, 0
    invoke rr_szLen, addr sigDigits
    .if rax > 1
        sub   rax, 2
        mov   r10, rax
        invoke rr_szMid, addr sigDigits, addr trailingDigits, 1, r10
    .endif
    mov   rax, pstr
    mov   byte ptr [rax], 0
    call_rr _this, isNegative
    .if rax == 1
        invoke rr_szCatStr, pstr, addr rr_minus$
    .endif
    invoke rr_szMid, addr sigDigits, addr firstchar, 0, 1
    invoke rr_szCatStr, pstr, addr firstchar
    invoke rr_szCatStr, pstr, addr rr_point$
    invoke rr_szCatStr, pstr, addr trailingDigits
    invoke rr_szCatStr, pstr, addr expStr

    ;_pop rdi
    ;_pop rsi
    ret
rr_toSciNotation endp

SmplMath ENDS
end
