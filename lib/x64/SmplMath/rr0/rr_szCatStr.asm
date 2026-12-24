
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

SmplMath SEGMENT PUBLIC 'CODE'

rr_szCatStr proc src:QWORD, lpAdd:QWORD

    invoke rr_szLen,src                ; get source length
    mov r10, src
    mov r11, r10
    mov rcx, lpAdd
    add r11, rax                    ; set write starting position
    xor rdx, rdx                    ; zero index

  @@:
    movzx rax, BYTE PTR [rcx+rdx]   ; write append string to end of source
    mov [r11+rdx], al
    add rdx, 1
    test rax, rax                   ; exit when terminator is written
    jne @B

    mov rax, r10                    ; return start address of source

    ret

rr_szCatStr endp

SmplMath ENDS
end
