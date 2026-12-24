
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

rr_szCopy proc src:QWORD, dst:QWORD
  ; rcx = src address
  ; rdx = dst address

    mov   r10, rdx
    mov   r11, -1
  lbl0:
  REPEAT 3
    add   r11, 1
    movzx rax, BYTE PTR [rcx+r11]
    mov   [rdx+r11], al
    test  rax, rax
    jz    lbl1
  ENDM

    add   r11, 1
    movzx rax, BYTE PTR [rcx+r11]
    mov   [rdx+r11], al
    test  rax, rax
    jnz   lbl0

  lbl1:
    mov   rax, r10

    ret

rr_szCopy endp

SmplMath ENDS
end
