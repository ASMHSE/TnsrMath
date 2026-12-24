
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

rr_q2a proc lpAdd:QWORD
  push rsi
  push rdi
  mov rsi, lpAdd
  add rsi, 32
  lea rdi, [rsi-32]
  FBSTP REAL10 ptr [rsi]
  
  push REAL10
  pop rdx
  mov r8, 0
@@:
		movzx ecx, byte ptr [rsi+rdx]
              add r8, rcx
             ; test r8, r8
        	je NoNumber
              mov r8, 1
		mov eax, ecx
		shr al, 4
		or al, "0"
		stosw
		mov al, cl
		and al, 15
		or al, "0"
		stosw
NoNumber:
	dec rdx
	jns @B
  pop rdi
  pop rsi
  ret

rr_q2a endp

SmplMath ENDS
end
