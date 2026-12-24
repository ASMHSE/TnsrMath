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

;include tnsr_lib.inc
include tnsrCore.inc

.code
show_R8 proc uses xsi xbx xdi p1:POINTER
    local rank1 :dword, mtx_type1:dword
    local dColumns : DWORD, dRows : DWORD;, dItemSize : DWORD
    local i : dword, j : dword, k :dword, l:dword
    local rankt:dword, rankp:dword;, oldrankp:dword
    local indexes1[MaxRankS] : DWORD
    local leveles1[MaxRankS] : DWORD
    local dlengths1[MaxRankS] : DWORD
    local puntero[MaxRankS] : POINTER
    local bases[MaxRankS] : POINTER
    local pbases : POINTER, pdlengths:POINTER
    local base_to_show : POINTER, w1:POINTER
    local with_j : dword, levels_i : dword

    local buffer[248] : CHR
    local fregTLS()

    local active1[MaxRankS]:dword, wletter:word ;dlevel:dword,
    local plengths1 : XWORD, col_q : dword, q : dword
    local n1 : POINTER
    
    ANNOTATION use:puntero                      ; in StorePointer 
    ANNOTATION use: k                           ; in infotensor
    ANNOTATION use:q col_q                      ; in pointto

    letters textequ <R8>    

    DbgLine2
;    DbgText " show_R8  ---------------"

    lea   xax, dlengths1
    mov   plengths1, xax
    mov   ax, 0
    mov   word ptr buffer, ax
    
    jmp begin1    

    ;------------------------------------------------------
    align ALIGN_CODE    
loopm:
    mov  ecx, rankp
    .if ecx < rankt

        lea   xdx, leveles1
        mov   edx, [xdx+xcx*4]
        mov   levels_i, edx
            
        ForLpD l, 0, levels_i, eax

                lea   xcx, active1
                mov   edx, rankp
                mov   eax, l
                mov   dword ptr[xcx+xdx*4], eax

                lea   xbx, greekchars
                lea   xcx, indexes1
                mov   edx, rankp
                mov   edx, dword ptr[xcx+xdx*4]
                mov   cx, word ptr [xbx+xdx*2]
                and   xcx,0FFFFh
                mov   wletter, cx
                mov   eax, l
                and   xax,0FFFFh
                DbgWriteF ,," ¦CW  ¦UD --   ------------", cx, eax 

                inc   rankp
                    pointto rankp, 1, xsi

                    mov   base_to_show, xax
                    Store_Pointer loopm1
                    jmp   loopm
                  loopm1:  
    
                dec   rankp

                lea   xcx, active1
                mov   edx, rankp
                mov   eax, dword ptr[xcx+xdx*4]
                mov   l , eax

                lea   xcx, leveles1
                mov   eax, [xcx+xdx*4]
                mov   levels_i, eax
        Next l
    .else
        inc   rankp
        Store_Pointer loopm2
        jmp   loopf
      loopm2:  
        dec   rankp
    .endif
    Jmp_Pointer
    
    ;------------------------------------------------------
    align ALIGN_CODE    
loopf:
    ForLpD j, 0, dRows, eax
        xor   xdx, xdx
        mov   eax, j
        mov   ecx, dColumns
        mul   xcx
        mov   with_j, eax

        lea   xdi, buffer
        ForLpD i, 0, dColumns, eax
            add   eax, with_j
            shl   xax, 3
            add   xax, base_to_show
            WriteFr xdi," ¦E33 ", real8 ptr [xax]
        Next i
        DbgStr buffer
    Next j
    Jmp_Pointer

    ;------------------------------------------------------
    align ALIGN_CODE    
  begin1:

    DbgText "ShowR8" 
    
    infotensor w1,xsi,p1,rank1,mtx_type1,dlengths1,leveles1,indexes1, n1
    DbgStrA n1
    DbgHex w1
    lea   xdi, buffer
        mov   xbx, p1
        add   xbx, 12
    WriteF xdi," indices "
    ForLpD i, 0, rank1, eax
        shl   xax, 4
        WriteF xdi," ¦UD ", dword ptr [xbx+xax];+12+xax]
    Next i
        DbgStr buffer
    
    .if mtx_type1 == MTX_SCALAR
        DbgFloat real8 ptr [xsi]
        ret
    .endif
    ;----------------------------------
    mov   base_to_show, xsi
    lea   xbx, leveles1
    
    mov   rankp, 0
    mov   eax, rank1
    .if eax < 3
        .if rank1 == 1
            .if mtx_type1 == MTX_VECTOR
                mov   edx, [xbx]
                mov   ecx, 1
            .else    
                mov   edx, 1
                mov   ecx, [xbx]
            .endif
        .elseif rank1 == 0
            lea   xdi, buffer
            WriteFr xdi," ¦F84 ", real8 ptr [xsi]
            DbgStr buffer
            ret        
        .else    
            mov   edx, [xbx]
            mov   ecx, [xbx+4]
        .endif
        mov   dRows, edx
        mov   dColumns, ecx
        Store_Pointer loopb1
        jmp   loopf
      loopb1:  
    .else
        dec   eax
        lea   xdx, leveles1
        mov   ecx, [xdx+xax*4]
        dec   eax
        mov   edx, [xdx+xax*4]
        mov   dRows, edx
        mov   dColumns, ecx
        mov   rankt, eax

        lea   xcx, active1
        ForLpD i, 0, rank1, eax
            mov   dword ptr[xcx+xax*4],0
        Next i

        lea   xax, bases
        mov   pbases, xax
        lea   xax, dlengths1
        mov   pdlengths, xax
        mov   bases, xsi   

        Store_Pointer loopb2
        jmp  loopm
      loopb2:  
    .endif
    ret
    
show_R8 endp    
;end
