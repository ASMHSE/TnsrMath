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

        contract_core macro                
            ;.if dummyrank > 0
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
                    mov   edx, [xdx+xax*4]   
                    mov   levels_m, edx 
                    ForLpD o, 0, levels_m, eax
                        mov   edx, index_m
                        lea   xcx, active1
                        mov   dword ptr[xcx+xdx*4], eax
                       
                        mov   edx, index_n
                        lea   xcx, active1
                        mov   dword ptr[xcx+xdx*4], eax

                        ;DbgHex xsi
                        pointto rank1,1,xsi
                        fadd   real8 ptr [xax]
                        ;-------------------         
                    Next o
;                    mov eax, 0    
;                    lea   xcx, active1
;                    mov   dword ptr[xcx+xdx*4], eax
                Next m
           ;.else
           ;     pointto rank1,1,xsi
           ;     fld   real8 ptr [xax]
           ;     pointto rank3,3,xdi
           ;     fstp  real8 ptr [xax]
           ; .endif
        endm
.code
contraction_R8 proc uses xsi xbx xdi p1:POINTER, p3:POINTER
    
    local rank1 :dword, mtx_type1:dword, w1:POINTER
    local indexes1[MaxRankS]  : DWORD
    local leveles1[MaxRankS]  : DWORD
    local dlengths1[MaxRankS] : DWORD, plengths1:POINTER, plengths2:POINTER

    local rank3 :dword, mtx_type3:dword, w3:POINTER
    local indexes3[MaxRankS]  : DWORD
    local leveles3[MaxRankS]  : DWORD
    local dlengths3[MaxRankS] : DWORD, plengths3:POINTER
    ;·······················
    local dindex_i: dword, dindex_j : dword
    local freeindexes1[MaxRankS] : DWORD, freerank1 : SDWORD

    local dummyindexes[MaxRankS] : DWORD, dummyrank : SDWORD
    local dummyindexs1[MaxRankS] : DWORD
    local dummyindexs2[MaxRankS] : DWORD

    ;·······················
    local i : dword, j : dword, k : dword, m : dword, o : dword
    local index_m : dword, index_n : dword
    local levels_i : dword, levels_m : dword

    ;------------------------------------------------------
    local active1[MaxRankS] : dword, active2[MaxRankS] : dword, active3[MaxRankS] : dword
    local q : dword, col_q : dword, freerank3 : dword
    local puntero[MaxRankS]  : POINTER, rankp : dword
    
    local fregTLS()
    local rankt: dword

    local usados[MaxRankS] : DWORD
    local vacio : DWORD
    
    ANNOTATION use:q col_q                      ; in pointto
    ANNOTATION use:m o index_m index_n levels_m ; in contract_core
    ANNOTATION use:puntero                      ; in StorePointer 

    letters textequ <R8>    

    align ALIGN_CODE    
  begin1: 
    
    lea   xax, dlengths1
    mov   plengths1, xax
    mov   plengths2, xax
    lea   xax, dlengths3
    mov   plengths3, xax
    
    infotensor w1,xdi,p1,rank1,mtx_type1,dlengths1,leveles1,indexes1
    infotensor w3,xdi,p3,rank3,mtx_type3,dlengths3,leveles3,indexes3

    ;DbgHex w1

    ; Check dummy indexes and store them
    lea   xcx, usados
    ForLpD i, 0, rank1, eax
        mov   dword ptr[xcx+xax*4],0
    Next i
    
    mov   dummyrank, 0
    mov   eax, rank1
    add   eax, 1
    mov   rankt, eax
    lea   xsi, indexes1         ; contain number identifications
    ;lea   xbx, greekchars
    lea   xbx, dummyindexes     ; for posible checks 
    ForLpD i, 0, rank1, eax
        ;DbgDec i
        mov   edx, [xsi+xax*4]
        mov   dindex_i, edx
        ;DbgDec dindex_i
        add   eax, 1     
        lea   xdx, usados
        mov   edi, i
        .if dword ptr[xdx+xdi*4] == 0
            ForLpD j, eax, rank1, ecx
            
	            mov   edx, [xsi+xcx*4]
	            mov   dindex_j, edx
	            ;DbgDec dindex_j
	            .if edx == dindex_i
	                lea   xdx, usados
	                mov   dword ptr[xdx+xcx*4],1
	                mov   ecx, dummyrank
	                inc   dummyrank
	                mov   eax, dindex_i                    
	                mov   dword ptr [xbx+xcx*4], eax    ; Store dummy index  
	                mov   eax, i
	                lea   xdx, dummyindexs1             ; Store dummy index position
	                mov   dword ptr [xdx+xcx*4], eax 
	                mov   eax, j
	                lea   xdx, dummyindexs2             ; Store dummy index position
	                mov   dword ptr [xdx+xcx*4], eax 
	                ExitFor j 
	            .endif
            Next j
        .endif     
    Next i

    ;DbgDec dummyrank
    mov freerank1, 0
    lea   xdi, dummyindexs1
    lea   xsi, dummyindexs2
    .if dummyrank > 0
        mov    freerank1, 0
        ForLpD i, 0, rank1, eax
            mov vacio, 0
     ;       DbgDec eax
            ForLpD j, 0, dummyrank, ecx
                ;DbgDec j
                ;mov   edx, [xsi+xax*4]
                ;DbgDec dword ptr [xbx+xcx*4]
                .if eax == dword ptr [xdi+xcx*4] ; compare indeces positions
                    mov vacio, 1
                .endif
            Next j
            ForLpD j, 0, dummyrank, ecx
                ;DbgDec j
                ;mov   edx, [xsi+xax*4]
                ;DbgDec dword ptr [xsi+xcx*4]
                .if eax == dword ptr [xsi+xcx*4] ; compare indeces positions
                    mov vacio, 1
                .endif
            Next j
            .if vacio == 0
                mov   edx, freerank1
                inc   freerank1
                ;mov   eax, [xsi+xax*4]
                lea   xsi, freeindexes1
                mov   dword ptr [xsi+xdx*4], eax   ; Store Free index position   
            .endif
        Next i
    .else
        ;.err no repeated indices
    .endif

    ;DbgDec freerank1
    lea   xcx, active1
    ForLpD i, 0, rank1, eax
        mov   dword ptr[xcx+xax*4],0
    Next i
    
    lea   xcx, active3
    ForLpD j, 0, rank3, eax
        mov   dword ptr[xcx+xax*4],0
    Next j

    mov   edx, freerank1
    mov   freerank3, edx

    ;DbgText " --------------------- go -------------"
    mov  xsi, w1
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
            lea   xcx, active2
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
        fldz
        contract_core    
        pointto rank3,3, xbx
        fstp  real8 ptr [xax]
     ;   DbgFloat real8 ptr [xax]
    .endif
    Jmp_Pointer

    ret
contraction_R8 endp
end