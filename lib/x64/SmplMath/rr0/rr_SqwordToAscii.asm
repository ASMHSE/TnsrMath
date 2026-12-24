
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

; Input:  RCX = SQWORD value to convert
; Output: RDI = pointer to resulting ASCII string

rr_SqwordToAscii PROC pBuffer:QWORD, sqValue:SQWORD   
 
    mov   rsi, rcx
    add   rsi, 21  ; Start at the end of the buffer
    mov   byte ptr [rsi], 0         ; Null terminator
    dec   rsi

    mov   rax, rdx 
    xor   rcx, rcx                  ; Flag for negative sign (0 = positive, 1 = negative)
    test  rax, rax
    jns   positive_val
    neg   rax                       ; Make positive
    mov   rcx, 1                    ; Set negative flag

  positive_val:
    mov   r8, 10                    ; Divisor

  convert_loop:
    xor   rdx, rdx                  ; Clear rdx for sign extension/division
    cqo                             ; Sign-extend rax into rdx:rax
    idiv  r8                        ; rax = quotient, rdx = remainder (0-9)
    
    add   dl, '0'                   ; Convert remainder to ASCII character
    mov   [rsi], dl                 ; Store character in buffer
    dec   rsi
    
    test  rax, rax                  ; Are we done?
    jnz   convert_loop

    test  rcx, rcx                  ; Was it negative?
    jz    finish_string
    mov   byte ptr [rsi], '-'         ; Add negative sign
    dec   rsi

  finish_string:
    lea   rdi, [rsi + 1]              ; Return pointer to beginning of string
    ret
rr_SqwordToAscii ENDP

SmplMath ENDS
end
