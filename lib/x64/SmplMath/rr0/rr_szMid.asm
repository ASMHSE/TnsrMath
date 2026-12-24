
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

rr_szMid proc src:QWORD,dst:QWORD,stp:QWORD,ln:QWORD

    mov   rcx, ln             ; ln        length in ECX
    mov   rdx, src            ; src       source address
    add   rdx, rcx            ; add required length
    add   rdx, stp            ; stp       add starting position
    mov   rax, dst            ; dst       destination address
    add   rax, rcx            ; add length and set terminator position
    neg   rcx                 ; invert sign

  @@:
    movzx r11, BYTE PTR [rdx+rcx]
    mov   [rax+rcx], r11b
    add   rcx, 1
    jnz   @B

    mov BYTE PTR [rax], 0   ; write terminator

    ret; 16

rr_szMid endp

SmplMath ENDS
end
