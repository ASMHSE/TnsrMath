;/************************************************************
; * This file is an extension of the SmplMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2019-2023                   *
; *                                                          *
; *          https://github.com/ASMHSE/SmplMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/

    Z_NUM STRUCT
       real  REAL8 ?
       imag  REAL8 ?
    Z_NUM ENDS

EXTERNDEF cn_const_Z_pi_div_2   :Z_NUM
EXTERNDEF cn_const_Z_2pi        :Z_NUM
EXTERNDEF cn_const_Z_r2d        :Z_NUM
EXTERNDEF cn_const_Z_d2r        :Z_NUM
EXTERNDEF cn_const_Z_TEN        :Z_NUM	
EXTERNDEF cn_const_Z_HALF       :Z_NUM	
EXTERNDEF cn_const_Z_ZERO       :Z_NUM	
EXTERNDEF cn_const_Z_ONE        :Z_NUM
EXTERNDEF cn_const_Z_DOS        :Z_NUM	


if @WordSize eq 4

ZCtoP       PROTO STDCALL :DWORD
ZPtoC       PROTO STDCALL :DWORD

ZAdd        PROTO STDCALL :DWORD
ZSub        PROTO STDCALL :DWORD
ZMul        PROTO STDCALL :DWORD
ZDiv        PROTO STDCALL :DWORD
ZRecip      PROTO STDCALL :DWORD
ZSqrt       PROTO STDCALL :DWORD
ZPower      PROTO STDCALL :DWORD
ZRoot       PROTO STDCALL :DWORD
ZAbs        PROTO STDCALL :DWORD
ZConj       PROTO STDCALL :DWORD
ZNeg        PROTO STDCALL :DWORD

ZExp        PROTO STDCALL :DWORD
ZLn         PROTO STDCALL :DWORD

ZSin        PROTO STDCALL :DWORD
ZAsin       PROTO STDCALL :DWORD
ZCos        PROTO STDCALL :DWORD
ZAcos       PROTO STDCALL :DWORD
ZTan        PROTO STDCALL :DWORD
ZAtan       PROTO STDCALL :DWORD
ZCot        PROTO STDCALL :DWORD
ZAcot       PROTO STDCALL :DWORD
ZSec        PROTO STDCALL :DWORD
ZAsec       PROTO STDCALL :DWORD
ZCsc        PROTO STDCALL :DWORD
ZAcsc       PROTO STDCALL :DWORD

ZSinh       PROTO STDCALL :DWORD
ZAsinh      PROTO STDCALL :DWORD
ZCosh       PROTO STDCALL :DWORD
ZAcosh      PROTO STDCALL :DWORD
ZTanh       PROTO STDCALL :DWORD
ZAtanh      PROTO STDCALL :DWORD
ZCoth       PROTO STDCALL :DWORD
ZAcoth      PROTO STDCALL :DWORD
ZSech       PROTO STDCALL :DWORD
ZAsech      PROTO STDCALL :DWORD
ZCsch       PROTO STDCALL :DWORD
ZAcsch      PROTO STDCALL :DWORD

ZAdd        PROTO STDCALL :DWORD
ZPower_rev  PROTO STDCALL :DWORD
ZXch        PROTO STDCALL
ZXch_idx    PROTO STDCALL
ZMul_idx    PROTO STDCALL :DWORD
ZSqr        PROTO STDCALL :DWORD
ZSub_idx    PROTO STDCALL :DWORD
ZDiv_idx    PROTO STDCALL :DWORD
ZSub_idxr   PROTO STDCALL :DWORD
ZDiv_idxr   PROTO STDCALL :DWORD
ZDiv_rev    PROTO STDCALL :DWORD
ZSub_rev    PROTO STDCALL :DWORD


endif

SRC1_FPU    EQU   1
SRC1_MEM    EQU   0

SRC2_FPU    EQU   256
SRC2_MEM    EQU   0
SRC12_FPU   EQU   512

DEST_FPU    EQU   128
DEST_MEM    EQU   0

Z_SINGLE    EQU   4
Z_DBL       EQU   8
Z_XDBL      EQU   0

Z_POLAR     EQU   64
Z_CARTESIAN EQU   0

CheckPolar_Z macro
    local @@1, @@2
    fldz                    ;0    r    t
    fcomip st,st(1)         ;r    t
    jbe   @@2               ;jump if r is positive or 0
    fabs                    ;make r positive
    fldpi                   ;pi   r    t
    fcomi st,st(1)         ;r    t
    jbe   @@1               ;jump if r is greater or pi
    faddp st(2),st          ;r    t+pi        adjust angle
    jmp   @@2
  @@1:  
    fsubp st(2),st          ;r    t-pi        adjust angle
  @@2:
endm

Size_Z macro
    mov   __ecx,uID
    and   __ecx,Z_SINGLE or Z_DBL   ;check uID for operand size
    .if ZERO?
        mov   __ecx,10
        jmp   @F
    .elseif __ecx == 4
        jmp   @F
    .elseif __ecx == 8
        jmp   @F
    .endif
    xor   eax,eax                 ;error code
    ret                           ;no valid operand size
    @@:
endm

LoadSrc1_Z macro
    test  uID,SRC1_FPU            ;check if Src1 in on FPU
    .if ZERO?                     ;Src1 not on FPU
        z_pop_d lpSrc1
        mov   xax,lpSrc1
        .if __ecx == 4
            fld   dword ptr [xax+_ecx]     ;imag1
            fld   dword ptr [xax]          ;real1   imag1
        .elseif __ecx == 8
            fld   qword ptr [xax+_ecx]
            fld   qword ptr [xax]
        .elseif __ecx == 10
            fld   tbyte ptr [xax+_ecx]
            fld   tbyte ptr [xax]
        .endif
    .endif
endm

StoreDest_Z macro
    test  uID,DEST_FPU            ;check destination of result
    .if ZERO?                   ;to be stored in memory
        z_push_d lpDest
        mov   xax,lpDest
        .if __ecx == 4
            fstp  dword ptr [xax]         ;store REAL first
            fstp  dword ptr [xax+_ecx]    ;then store IMAG
        .elseif __ecx == 8
            fstp  qword ptr [xax]
            fstp  qword ptr [xax+_ecx]
        .else
            fstp  tbyte ptr [xax]
            fstp  tbyte ptr [xax+_ecx]
        .endif
    .endif
endm

LoadIdx_Z macro index:req
    test  uID,SRC1_FPU            ;check if Src1 in on FPU
    .if ZERO?                   ;Src1 not on FPU
        z_pop_d lpSrc1
        mov   xax,lpSrc1
        .if __ecx == 4
            fld   dword ptr [xax+_ecx]     ;imag1
            fld   dword ptr [xax]         ;real1   imag1
        .elseif __ecx == 8
            fld   qword ptr [xax+_ecx]
            fld   qword ptr [xax]
        .elseif __ecx == 10
            fld   tbyte ptr [xax+_ecx]
            fld   tbyte ptr [xax]
        .endif
    .endif
endm

StoreIdx_Z macro
    mov xax, _xcx
    z_index_d xax

    .if __ecx == 4
        fstp  dword ptr [xax]         ;store REAL first
        fstp  dword ptr [xax+_ecx]     ;then store IMAG
    .elseif __ecx == 8
        fstp  qword ptr [xax]
        fstp  qword ptr [xax+_ecx]
    .else
        fstp  tbyte ptr [xax]
        fstp  tbyte ptr [xax+_ecx]
    .endif
endm
