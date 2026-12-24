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

    pointtosimple macro int1, MainReg
        mov   eax, int1
        shl   eax, 3
        add   xax, &MainReg
    endm
    pointtosimpleloc macro int1, locMain
        mov   eax, int1
        shl   eax, 3
        mov   xdx, &locMain
        add   xax, xdx
    endm

.code

scalprod_R8 proc uses xsi xbx xdi p1:POINTER, p2:POINTER, p3:POINTER, p4:POINTER, p5:POINTER
    local rank1 :dword, mtx_type1:dword, w1:POINTER
    local rank2 :dword, mtx_type2:dword, w2:POINTER
    local rank3 :dword, mtx_type3:dword, w3:POINTER
    local rank4 :dword, mtx_type4:dword, w4:POINTER
    local rank5 :dword, mtx_type5:dword, w5:POINTER

    local indexes1[MaxRankS]  : DWORD
    local leveles1[MaxRankS]  : DWORD
    local dlengths1[MaxRankS] : DWORD

    local indexes2[MaxRankS]  : DWORD
    local leveles2[MaxRankS]  : DWORD
    local dlengths2[MaxRankS] : DWORD, plengths2:POINTER

    local indexes3[MaxRankS]  : DWORD
    local leveles3[MaxRankS]  : DWORD
    local dlengths3[MaxRankS] : DWORD

    local indexes4[MaxRankS]  : DWORD
    local leveles4[MaxRankS]  : DWORD
    local dlengths4[MaxRankS] : DWORD

    local i : dword, j : dword, k : dword,q : dword;, m : dword, n : dword,o : dword, p : dword
    local active2[MaxRankS ]:dword, col_q:dword

    ANNOTATION use:q col_q                      ; in pointto

    letters textequ <R8>    

    lea   xax, dlengths2
    mov   plengths2, xax
    
    infotensor w1,xdi,p1,rank1,mtx_type1,dlengths1,leveles1,indexes1
    infotensor w2,xdi,p2,rank2,mtx_type2,dlengths2,leveles2,indexes2
    infotensor w3,xdi,p3,rank3,mtx_type3,dlengths3,leveles3,indexes3
    infotensor w4,xdi,p4,rank4,mtx_type4,dlengths4,leveles4,indexes4

    lea   xcx, active2
    ForLpD i, 0, rank2, eax
        mov   dword ptr[xcx+xax*4],0
    Next i

    ;DbgText " --------------------- go -------------"
    mov  xsi, w2
    mov  xdi, w3
    mov  xbx, w4
    
    fldz
    ForLpD i, 0, leveles1, eax
        lea   xcx, active2
        mov   dword ptr[xcx], eax

        ForLpD j, 0, leveles1, eax
            lea   xcx, active2
            mov   dword ptr[xcx+4], eax
            ForLpD k, 0, leveles1, eax
                lea   xcx, active2
                mov   dword ptr[xcx+8], eax
                
                pointto rank2,2,xsi
                fld   real8 ptr [xax]
                pointtosimple j,xdi
                fmul  real8 ptr [xax]
                pointtosimple k,xbx
                fmul  real8 ptr [xax]
                pointtosimpleloc i,w1
                fmul  real8 ptr [xax]
                fadd
            Next k
        Next j
    Next i
    mov   xcx, p5
    add   xcx, 12
    fstp  real8 ptr [xcx]
    
    ret
scalprod_R8 endp
end