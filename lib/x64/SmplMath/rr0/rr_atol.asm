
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

rr_atol proc lpSrc:DWORD
    mov rdx, rcx
    xor eax, eax
    xor eax, eax                ; zero EAX
    movzx ecx, BYTE PTR [rdx]
    add rdx, 1
    cmp ecx, "-"                ; test for sign
    jne lbl0
    add eax, 1                  ; set EAX if sign
    movzx ecx, BYTE PTR [rdx]
    add rdx, 1

  lbl0:
    push rax                    ; store sign on stack
    xor eax, eax                ; so eax*10 will be 0 for first digit

  lbl1:
    sub ecx, 48
    jc  lbl2
    lea rax, [rax+rax*4]        ; mul eax by 5
    lea rax, [rcx+rax*2]        ; mul eax by 2 and add digit value
    movzx ecx, BYTE PTR [rdx]   ; get next digit
    add rdx, 1
    jmp lbl1

  lbl2:
    pop rcx                     ; retrieve sign
    test ecx, ecx
    jnz lbl3
    ret 

  lbl3:
    neg rax                     ; negative return value is sign set
    ret

rr_atol endp

SmplMath ENDS
end
