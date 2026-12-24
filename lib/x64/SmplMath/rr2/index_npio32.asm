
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


SmplMthC SEGMENT READONLY
    tit1 db "index_npio32",13,10,13,10,0
SmplMthC ENDS

SmplMath SEGMENT PUBLIC 'CODE'
index_npio32 proc
    local x:rr
    align 16
    local rrtemp:rr
    local result: qword
    local fSlvTLS()
    
    local fregTLS()
    local buffer1[248]:byte
    
    pop_rr x
    
    ;invoke StdOut, addr tit1    

    lea rcx, npio32
    add rcx, 16*63
    movdqu xmm5 , rr ptr [rcx]
    movdqu rrtemp, xmm5  
    @if x rrGE rrtemp 
        return 64
    @endif

    lea rcx, npio32
    movdqu xmm5 , rr ptr [rcx]
    movdqu rrtemp, xmm5  

    comment Ç
    invoke StdOut, addr rr_lf$    
    push_rr x
    invoke rr_dump, addr buffer1
    invoke StdOut, addr buffer1    
    invoke StdOut, addr rr_lf$    
    push_rr rrtemp
    invoke rr_dump, addr buffer1
    invoke StdOut, addr buffer1    
    invoke StdOut, addr rr_lf$    
    invoke StdOut, addr rr_lf$    
    Ç
    @if x rrLE rrtemp 
        return 0
    @endif


    mov result, 0
    lea rcx, npio32
    @while x rrGE rrtemp
        inc result
        add rcx, 16
        movdqu xmm5 , rr ptr [rcx]
        movdqu rrtemp, xmm5
    if 1
        _push rcx
        push_rr rrtemp
        invoke rr_dump, addr buffer1
        invoke StdOut, addr buffer1
        invoke StdOut, addr rr_lf$
            
        _pop rcx
    endif  
    @endw
    mov rax, result
    dec rax
    @if rax lt 1
        mov rax, 1
    @endif
    lea rcx, buffer1
    call vc__atoi64
    invoke StdOut, addr buffer1

    ret;urn max(1,result-1)
index_npio32 endp

SmplMath ENDS
end
