;/************************************************************
; * This file is an extension of the TnsrMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2019-2027                   *
; *                                                          *
; *          https://github.com/ASMHSE/TnsrMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/

include tnsr_lib.inc

.code

epsilon_R8 proc uses xbx xdi xsi p1:POINTER
    local w1:POINTER, plengths1:POINTER, rank1:DWORD
    local i:dword, k:dword, l:dword
    local active1[MaxRankS]:dword
    local dlengths1[MaxRankS] : DWORD
    local puntero[MaxRankS]:POINTER
    local rankp:dword
    local col_q : dword, q : dword

    ANNOTATION use:puntero                      ; in StorePointer 
    
    letters textequ <R8>    

    jmp begin1

    align ALIGN_CODE    
    ;------------------------------------------------------
loopm:
    mov  ecx, rankp
    .if ecx < rank1
	        
        ForLpD l, 0, rank1, eax
            lea   xcx, active1
            mov   edx, rankp
            mov   eax, l
            mov   dword ptr[xcx+xdx*4], eax

            inc   rankp
            Store_Pointer loopm1
            jmp   loopm
          loopm1:  
    	    dec   rankp

            lea   xcx, active1
            mov   edx, rankp
            mov   eax, dword ptr[xcx+xdx*4]
            mov   l , eax
        Next l
    .else
        mov   esi, 1
        ForLpD k, 0, rank1, eax
            inc   eax
            ForLpD l, eax, rank1, ecx
                mov   eax, k
                mov   eax, [xbx+xax*4]
                inc   eax
                mov   ecx, [xbx+xcx*4]
                inc   ecx
                sub   ecx, eax
                mov   eax, ecx
                mov   ecx, esi
                mul   ecx
                mov   esi, eax
            Next l                
        Next k
        .if esi == 0
            fldz
        .else
            fld1
            cmp   esi, 0
            jg    @dd2
            fchs
          @dd2:  
        .endif
        mov   col_q, 0
        ForLpD q, 0, rank1, ecx
            mov   eax, [xbx+xcx*4]
            mov   xdx, plengths1
            mov   ecx, [xdx+xcx*4]
            xor   edx, edx
            mul   ecx
            add   col_q, eax
        Next q
        mov   eax, col_q
        ;tensor_shl eax
        shl   eax, 3
        add   xax, xdi
        fstp  real8 ptr [xax]
    .endif
    Jmp_Pointer

    align ALIGN_CODE    
     ;----------------------------------------   
  begin1:

    infotensorLC w1,xdi,p1,rank1,dlengths1
    
    lea   xax, dlengths1
    mov   plengths1, xax
    lea   xbx, active1
    ForLpD i, 0, rank1, eax
        mov   dword ptr[xbx+xax*4], 0
    Next i
    
    mov   rankp, 0

    Store_Pointer loopb2
    jmp  loopm
  loopb2:  
      
    ret
epsilon_R8 endp

end
