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

;       Just for types  x|0  and 0|x

;       for types x|x unify stairs, transpose and restore stairs 

        Store_PointerI macro loop_pointer
            lea   xax, &loop_pointer
            lea   xcx, puntero
            mov   edx, i
            mov   xword ptr [xcx+xdx*xword], xax
        endm

        Jmp_PointerI macro
            lea   xcx, puntero
            mov   edx, i
            mov   xax,[xcx+xdx*xword]
            jmp   xax
        endm
.code

transpose_R8 proc uses xsi xbx xdi p1:POINTER, p2:POINTER
    
    local rank1 :dword, mtx_type1:dword, w1:POINTER
    local indexes1[MaxRankS]  : DWORD
    local leveles1[MaxRankS]  : DWORD
    local dlengths1[MaxRankS] : DWORD, plengths1:POINTER
 ;   local puntero1[MaxRankS]  : POINTER

    local rank2 :dword, mtx_type2:dword, w2:POINTER
    local indexes2[MaxRankS]  : DWORD
    local leveles2[MaxRankS]  : DWORD
    local dlengths2[MaxRankS] : DWORD, plengths2:POINTER
;    local puntero2[MaxRankS]  : POINTER

    local order[MaxRankS]: dword
    
    local i:dword, j:dword, k :dword
    local levels_i : dword
    local active1[MaxRankS]:dword, active2[MaxRankS]:dword
    local q : dword, col_q : dword
    local puntero[MaxRankS]  : POINTER

;    ANNOTATION use:puntero                      ; in StorePointerI 
;    ANNOTATION use:q col_q                      ; in pointto

    letters textequ <R8>    
    
;    local cuenta :xword
;    mov cuenta, 0

    lea   xax, dlengths1
    mov   plengths1, xax
    lea   xax, dlengths2
    mov   plengths2, xax
    
    infotensor w1,xdi,p1,rank1,mtx_type1,dlengths1,leveles1,indexes1
    infotensor w2,xdi,p2,rank2,mtx_type2,dlengths2,leveles2,indexes2

    ; new order calculation
    lea   xsi, indexes1
    lea   xdi, indexes2
    lea   xbx, order
    ForLpD i, 0, rank1, eax
        mov   edx, [xsi+xax*4]
        ForLpD j, 0, rank2, ecx
            .if edx == [xdi+xcx*4]
                mov   dword ptr [xbx+xax*4], ecx
                CutFor j
            .endif
        Next j
    Next i

    mov  xsi, w1
    mov  xdi, w2

    mov   i, 0
    Store_PointerI @sale
    jmp   loopii
    align ALIGN_CODE    

  @sale:
    ret   
    ;------------------------------------------------------------------------------------------
    align ALIGN_CODE    
  loopii:

    mov   eax, i
    .if eax < rank1         

        lea   xdx, leveles1
        mov   edx, [xdx+xax*4]
        mov   levels_i, edx 
        
        ForLpD k, 0, levels_i, eax

            mov   ecx, i
            lea   xdx, active1
            mov   dword ptr[xdx+xcx*4], eax

            lea   xdx, order
            mov   edx, [xdx+xcx*4]
            lea   xcx, active2
            mov   dword ptr[xcx+xdx*4], eax

            inc   i
            Store_PointerI loopif
            jmp   loopii
          loopif:  
            dec   i

            mov   ecx, i
            lea   xdx, active1
            mov   eax, dword ptr[xdx+xcx*4]
            mov   k , eax

            lea   xdx, leveles1
            mov   eax, [xdx+xcx*4]
            mov   levels_i, eax
        Next k
    .else
        pointto rank1,1,xsi
        fld   real8 ptr [xax]
        pointto rank2,2,xdi
        fstp  real8 ptr [xax]
    .endif
    Jmp_PointerI

    ret
transpose_R8 endp

end