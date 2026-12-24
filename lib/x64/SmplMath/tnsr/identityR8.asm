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
    ;tensoridentity macro letters
    ;tnsr_identity_&letters proc uses xsi xbx p1:POINTER

    tnsr_identity_R8 proc uses xsi xbx p1:POINTER

        ANNOTATION use:q col_q  ; in pointto
        ANNOTATION use: k       ; in infotensor

        letters textequ <R8>    

        local i: dword, j: dword, k : dword
        local q: dword, col_q : dword 
        local rank1 :dword, mtx_type1:dword, w1:POINTER
        local indexes1[MaxRankS]  : DWORD
        local leveles1[MaxRankS]  : DWORD
        local dlengths1[MaxRankS] : DWORD, plengths1:POINTER
        local active1[MaxRankS]   : DWORD
            
        lea   xax, dlengths1
        mov   plengths1, xax

        infotensor w1,xsi,p1,rank1,mtx_type1,dlengths1,leveles1,indexes1

        lea   xbx, active1
        fld1 
        fst   real8 ptr [xsi]
        ForLpD i, 1, leveles1, eax
            xor   xdx, xdx
            ;mov   xax, i
            ForLpD j, 0, rank1, ecx
                mov   dword ptr[xbx+xcx*4], eax
            Next j
            pointto rank1, 1, xsi
            fst   REAL8 ptr [xax]
        Next i
        fstp st
    
        ret
    tnsr_identity_R8 endp
;    tnsr_identity_&letters endp
;    endm
    
   
.code    
 ; %  tensoridentity R8    
end