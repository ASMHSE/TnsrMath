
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

rr_szAppend proc buffer:QWORD,addstr:QWORD,location:QWORD

  ; ----------------------------------------------------------
  ; rcx = buffer    the main buffer to append extra data to.
  ; rdx = addstr    the byte data to append to the main buffer
  ; r8  = location  current location pointer
  ; ----------------------------------------------------------
    mov   r9, rcx             ; buffer
    mov   rcx, rdx            ; addstr
    add   r9, r8              ; add offset pointer to source address

    mov   rax, -1
  @@:
    add   rax, 1
    movzx rdx, BYTE PTR [rcx+rax]
    mov   [r9+rax], dl
    test  rdx, rdx
    jnz   @B                  ; exit on written terminator

    add   rax, r8             ; return updated pointer offset

    ret

rr_szAppend endp

SmplMath ENDS
end
