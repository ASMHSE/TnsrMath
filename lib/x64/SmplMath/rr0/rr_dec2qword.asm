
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
       
CharReg equ al;$SubReg(xax, sizeof(CHR))

rr_dec2qwordA proc lpAdd:QWORD

  push rsi
  mov rsi, rcx                                        ;rsi -> String
  xor eax, eax
  xor ecx, ecx
  xor edx, edx                                          ;Sign buffer
  .repeat
     lodsb
  .until CharReg != " " && CharReg != 9                 ;Skip leading blanks
  cmp CharReg, "+"
  je @F                                                 ;Skip "+" 1 time
  .if CharReg == "-"
    not rdx
    jmp @F
  .endif

  .repeat
    sub CharReg, "0"
    .if CharReg > 9
      xor eax, eax
      mov ecx, -1                                       ;Failed => exit now
      pop rsi
      ret
    .endif
    lea rcx, [rcx + 4*rcx]
    lea rcx, [rax + 2*rcx]                              ;xcx = xax + 10*xcx
@@:
    lodsb
    or CharReg, CharReg                                 ;Check for ZTC
  .until ZERO?

  lea rax, [rdx + rcx]                                  ;Sign correction
  xor ecx, ecx                                          ;Success flag
  xor eax, edx
  pop rsi
  ret
rr_dec2qwordA endp

SmplMath ENDS
end
