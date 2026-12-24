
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

    ; Creates a string of a given length containing the given character
    ; 
    ; @param ch
    ;            the character to be repeated
    ; @param len
    ;            the len of the desired string
    ; @return the string

stringOfChar proc pbuff:qword, location:qword, char1:byte, len1: qword
    local i :qword
    local str1[2]:byte
    local _rbx: qword
    
    ;mov pbuff, rcx
    ;mov location, rdx
    ;mov char1, r8b
    ;mov len1, r9
    	
    mov _rbx, rbx
    lea rax, str1
    mov dl, char1
    mov byte ptr [rax], dl
    inc rax
    mov byte ptr [rax], 0    
    ForLpD i, 0, len1
        invoke rr_szAppend, pbuff, addr str1, location
        mov   location, rax
    Next i 
    mov   rbx, _rbx
    ret
stringOfChar endp

SmplMath ENDS
end
