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

    ; Assume that indices order is correct in resulting like-tensor object
    ;            TODO?    Can be automatic someday :) 

        Store_PointerM macro loop_pointer,number,letter
            lea   xax, &loop_pointer
            lea   xcx, puntero&number
            mov   edx, &letter
            inc   edx
            mov   xword ptr [xcx+xdx*xword], xax
        endm

        Jmp_PointerM macro number,letter
            lea   xcx, puntero&number
            mov   edx, &letter
            inc   edx
            mov   xax,[xcx+xdx*xword]
            ;DbgHex xax
            jmp   xax
        endm

        mul_core macro                
            .if dummyrank > 0
                fldz
                ForLpD m, 0, dummyrank, eax
                
                    lea   xdx, dummyindexs1
                    mov   edx, [xdx+xax*4]
                    mov   index_m, edx
                    ;DbgDec index_m
                     
                    lea   xdx, dummyindexs2
                    mov   edx, [xdx+xax*4]
                    mov   index_n, edx
                    ;DbgDec index_n
                     
                    lea   xdx, leveles1
                    mov   eax, index_m
                    mov   edx, [xdx+xax*4]    ; porque era ecx???
                    mov   levels_m, edx 
                    ForLpD o, 0, levels_m, eax
                    
                        mov   edx, index_m
                        lea   xcx, active1
                        mov   dword ptr[xcx+xdx*4], eax
                        
                        mov   edx, index_n
                        lea   xcx, active2
                        mov   dword ptr[xcx+xdx*4], eax

                        pointto rank1,1,xsi
                        fld   real8 ptr [xax]
                        
                        pointto rank2,2,xdi
                        fmul  real8 ptr [xax]
                        fadd
                        ;-------------------         
                    Next o    
                Next m
           .else
                pointto rank1,1,xsi
                fld   real8 ptr [xax]
                pointto rank2,2,xdi
                fmul  real8 ptr [xax]
            .endif
        endm
.code

mul_R8 proc uses xsi xbx xdi p1:POINTER, p2:POINTER, p3:POINTER
    local rank1 :dword, mtx_type1:dword, w1:POINTER
    local indexes1[MaxRankS]  : DWORD
    local leveles1[MaxRankS]  : DWORD
    local dlengths1[MaxRankS] : DWORD, plengths1:POINTER

    local rank2 :dword, mtx_type2:dword, w2:POINTER
    local indexes2[MaxRankS]  : DWORD
    local leveles2[MaxRankS]  : DWORD
    local dlengths2[MaxRankS] : DWORD, plengths2:POINTER

    local rank3 :dword, mtx_type3:dword, w3:POINTER
    local indexes3[MaxRankS]  : DWORD
    local leveles3[MaxRankS]  : DWORD
    local dlengths3[MaxRankS] : DWORD, plengths3:POINTER
    ;·······················
    local dindex_i: dword, dindex_j : dword
    local freeindexes1[MaxRankS] : DWORD, freerank1 : SDWORD
    local freeindexes2[MaxRankS] : DWORD, freerank2 : SDWORD
    local dummyindexes[MaxRankS] : DWORD, dummyrank : SDWORD
    local dummyindexs1[MaxRankS] : DWORD
    local dummyindexs2[MaxRankS] : DWORD;, dummyleveles[MaxRankS] : DWORD

    ;·······················
    local i : dword, j : dword, k : dword,l : dword, m : dword,o : dword
    local index_m : dword, index_n : dword
    local levels_i : dword, levels_j : dword,levels_m : dword

    ;------------------------------------------------------
    local active1[MaxRankS] : dword, active2[MaxRankS] : dword, active3[MaxRankS] : dword
    local q : dword, col_q : dword, freerank3 : dword
    local puntero[MaxRankS]  : POINTER, rankp : dword
    
    ;local counters1[MaxRankS] : DWORD
    ;local counters2[MaxRankS] : DWORD
    local fregTLS()
    ;------------------------------------------------------ Debug
    ;local buffer[248]:CHR, ib:dword
    
    ;TurnDebugging 0      
    ;DbgLine2
    ;DbgText " mul_R8  ---------------"

    ANNOTATION use:q col_q                      ; in pointto
    ANNOTATION use: k                           ; in infotensor
    ANNOTATION use:m o index_m index_n levels_m ; in mul_core
    ANNOTATION use:puntero                      ; in StorePointer 
    
    letters textequ <R8>    

    align ALIGN_CODE    
  begin1: 
    
    lea   xax, dlengths1
    mov   plengths1, xax
    lea   xax, dlengths2
    mov   plengths2, xax
    lea   xax, dlengths3
    mov   plengths3, xax
    
    infotensor w1,xdi,p1,rank1,mtx_type1,dlengths1,leveles1,indexes1
    infotensor w2,xdi,p2,rank2,mtx_type2,dlengths2,leveles2,indexes2
    infotensor w3,xdi,p3,rank3,mtx_type3,dlengths3,leveles3,indexes3

    ;----------------------------------
    if 0
    mov   xbx, plengths1 
    ForLpD i, 0, rank1, eax
        DbgDec dword ptr [xbx+xax*4]
    Next i
    DbgLine
    mov   xbx, plengths2 
    ForLpD i, 0, rank2, eax
        DbgDec dword ptr [xbx+xax*4]
    Next i
    DbgLine
    mov   xbx, plengths3 
    ForLpD i, 0, rank3, eax
        DbgDec dword ptr [xbx+xax*4]
    Next i
    DbgLine2
    ; Show indexes
    lea   xbx, indexes1 
    ForLpD i, 0, rank1, eax
        DbgDec dword ptr [xbx+xax*4]
    Next i
    DbgLine
    lea   xbx, indexes2 
    ForLpD i, 0, rank2, eax
        DbgDec dword ptr [xbx+xax*4]
    Next i
    DbgLine
    lea   xbx, plengths3 
    ForLpD i, 0, rank3, eax
;        DbgDec dword ptr [xbx+xax*4]
    Next i
    endif
    ; Check dummy indexes and store them    
    mov   dummyrank, 0
    lea   xsi, indexes1         ; contain number identifications
    lea   xdi, indexes2
    ;lea   xbx, greekchars
    lea   xbx, dummyindexes     ; for posible checks 
    ForLpD i, 0, rank1, eax
        mov   edx, [xsi+xax*4]
        mov   dindex_i, edx     
        ForLpD j, 0, rank2, ecx
            mov   edx, [xdi+xcx*4]
            mov   dindex_j, edx
            .if edx == dindex_i
                mov   ecx, dummyrank
                inc   dummyrank
                mov   eax, dindex_i                    
                mov   dword ptr [xbx+xcx*4], eax    ; Store dummy index  
                mov   eax, i
                lea   xdx, dummyindexs1             ; Store dummy index position
                mov   dword ptr [xdx+xcx*4], eax 
                mov   eax, j                    
                lea   xdx, dummyindexs2
                mov   dword ptr [xdx+xcx*4], eax
                ExitFor j 
            .endif 
        Next j
    Next i

    lea   xsi, freeindexes1
    lea   xdi, freeindexes2
    .if dummyrank > 0
        lea   xbx, dummyindexs1
        mov    freerank1, 0
        ForLpD i, 0, rank1, eax
            ForLpD j, 0, dummyrank, ecx
                ;mov   edx, [xsi+xax*4]
                .if eax != [xbx+xcx*4]
                    mov   edx, freerank1
                    inc   freerank1
                    ;mov   eax, [xsi+xax*4]
                    mov   dword ptr [xsi+xdx*4], eax   ; Store Free index position   
                .endif
            Next j
        Next i
        
        lea   xbx, dummyindexs2
        mov   freerank2, 0
        ForLpD i, 0, rank2, eax
            ForLpD j, 0, dummyrank, ecx
                ;mov   edx, [xsi+xax*4]
                .if eax != [xbx+xcx*4]
                    mov   edx, freerank2
                    inc   freerank2
                    ;mov   eax, [xsi+xax*4]
                    mov   dword ptr [xdi+xdx*4], eax      
                .endif
            Next j
        Next i
    .else
        ForLpD i, 0, rank1, eax
            mov   dword ptr [xsi+xax*4], eax      
        Next i
        mov   eax, rank1
        mov   freerank1, eax

        ForLpD i, 0, rank2, eax
            mov   dword ptr [xdi+xax*4], eax
        Next i
        mov   eax, rank2
        mov   freerank2, eax
    .endif

    if 0
        ; Show indexes    
        DbgDec freerank1
        lea   xdi, freeindexes1
        ForLpD i, 0, freerank1, eax
            DbgDec dword ptr [xdi+xax*4]      
        Next i

        DbgDec freerank2
        lea   xdi, freeindexes2
        ForLpD i, 0, freerank2, eax
            DbgDec   dword ptr [xdi+xax*4]      
        Next i
    endif   
    
    lea   xcx, active1
    ForLpD i, 0, freerank1, eax
        mov   dword ptr[xcx+xax*4],0
    Next i
    
    lea   xcx, active2
    ForLpD j, 0, freerank2, eax
        mov   dword ptr[xcx+xax*4],0
    Next j
    
    lea   xcx, active3
    ForLpD j, 0, rank3, eax
        mov   dword ptr[xcx+xax*4],0
    Next j

    mov   edx, freerank1
    add   edx, freerank2
    mov   freerank3, edx

    ;DbgText " --------------------- go -------------"
    mov  xsi, w1
    mov  xdi, w2
    mov  xbx, w3
    ;int 3

    ;DbgText "Both freeranks"
    mov   i, 0
    mov   rankp, 0
    Store_Pointer @sale
    jmp   loopii
    align ALIGN_CODE    

  @sale:
    ret   

    ;------------------------------------------------------------------------------------------
    align ALIGN_CODE    
  loopii:
    
    mov   eax, i
    .if eax < freerank1         

        lea   xdx, freeindexes1
        mov   edx, [xdx+xax*4]
        lea   xax, leveles1
        mov   edx, [xax+xdx*4]
        mov   levels_i, edx 
        
        ForLpD k, 0, levels_i, eax

            mov   ecx, i
            lea   xdx, freeindexes1
            mov   edx, [xdx+xcx*4]
            ;mov   eax, k
            lea   xcx, active1
            mov   dword ptr[xcx+xdx*4], eax

            mov   edx, i
            lea   xcx, active3
            mov   dword ptr[xcx+xdx*4], eax

            inc   i
            inc   rankp
            Store_Pointer loopif
            jmp   loopii
          loopif:  
            dec   rankp
            dec   i

            mov   ecx, i
            lea   xdx, freeindexes1
            mov   edx, [xdx+xcx*4]
            lea   xcx, active1
            mov   eax, dword ptr[xcx+xdx*4]
            mov   k , eax

            lea   xcx, leveles1
            mov   eax, [xcx+xdx*4]
            mov   levels_i, eax
        Next k

    .else
        mov   j, 0
        inc   rankp
            Store_Pointer loopkf
            jmp   loopji
          loopkf:  
        dec   rankp

    .endif
    Jmp_Pointer
    
    ;------------------------------------------------------------------------------------------
    align ALIGN_CODE    
  loopji:
    mov   ecx, j
    .if ecx < freerank2
        lea   xdx, freeindexes2
        mov   edx, [xdx+xcx*4]
        lea   xcx, leveles2
        mov   edx, [xcx+xdx*4]
        mov   levels_j, edx 
    
        ForLpD l, 0, levels_j, eax
            
            mov   ecx, j
            lea   xdx, freeindexes2
            mov   edx, [xdx+xcx*4]
            mov   eax, l
            lea   xcx, active2
            mov   dword ptr[xcx+xdx*4], eax
            
            lea   xcx, active3
            mov   edx, j
            add   edx, freerank1
            mov   dword ptr[xcx+xdx*4], eax

            inc   j
            inc   rankp
            Store_Pointer loopjf
            jmp   loopji
          loopjf:  
            dec   rankp
            dec   j
            
            mov   ecx, j
            lea   xdx, freeindexes2
            mov   edx, [xdx+xcx*4]
            lea   xcx, active2
            mov   eax, dword ptr[xcx+xdx*4]
            mov   l , eax

            lea   xcx, leveles2
            mov   eax, [xcx+xdx*4]
            mov   levels_j, eax
        Next l
    .else
        if 0
            ; Action
            _push xdi
            _push xbx
            lea   xdi, buffer
            ForLpD ib, 0, freerank1, eax
                lea   xcx, active1
                mov   ebx, dword ptr [xcx+xax*4]
                WriteF xdi," ¦UD ", ebx
            Next ib
                WriteF xdi," || "
            ForLpD ib, 0, freerank2, eax
                lea   xcx, active2
                mov   ebx, dword ptr [xcx+xax*4]
                WriteF xdi," ¦UD ", ebx
            Next ib
            DbgStr buffer
            _pop  xbx
            _pop  xdi
        endif
    
        mul_core    

        pointto rank3,3, xbx
        fstp  real8 ptr [xax]
 ;       DbgFloat  real8 ptr [xax]
    .endif
    Jmp_Pointer
;    PopDebugging

mul_R8 endp

end