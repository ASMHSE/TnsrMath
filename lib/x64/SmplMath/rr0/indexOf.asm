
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

indexOf proc pbuff:qword, char1:byte
    local i :qword, len1 : qword, encontrado:qword
    
	;mov pbuff, rcx
	;mov char1, dl    
    
    invoke rr_szLen, pbuff
    mov len1, rax
    mov pbuff, rcx    
    ForLpD i, 0, len1
        mov pbuff, rcx    
        mov dl, [rcx+rax]
        .if dl == char1
            mov encontrado, 1
            ExitFor i
        .endif
    Next i
    .if encontrado == 1
        mov rax, i
    .else
        mov rax, -1    
    .endif
    ret
indexOf endp

SmplMath ENDS
end
