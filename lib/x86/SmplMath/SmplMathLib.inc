echo SmplMathLib32 loaded
            

    ;/********************************************************
    ; * This file is part of the TnsrMath macros-system.     *
    ; *                                                      *
    ; *          Copyright by qWord, 2011-2014               *
    ; *                                                      *
    ; *          SmplMath.Masm{at}gmx{dot}net                *
    ; *    http://sourceforge.net/projects/smplmath/         *
    ; *                                                      *
    ; *            Copyright by HSE, 2020-2027               *
    ; *                                                      *
    ; *          https://github.com/ASMHSE/TnsrMath/         *
    ; *                                                      *
    ; *  Further Copyright and Legal statements are located  *
    ; *  in the documentation (Documentation.pdf).           *
    ; *                                                      *
    ; ********************************************************/

;echo ------------------------------
;echo          SmplMathLib    
;echo ------------------------------

    ifndef POINTER
        POINTER textequ <DWORD>
    endif
    zPointerReg textequ <esi> 
    zAuxiliarReg textequ <eax> 
    zPass1Reg textequ <edx> 
    zPass2Reg textequ <edi> 

.686
.mmx
.xmm
 
ifdef __JWASM__
    option casemap :none
    option frame:auto
    option procalign:16
    
    JWASM_STORE_REGISTER_ARGUMENTS    EQU 1
    JWASM_STACK_SPACE_RESERVATION    EQU 2
    
;    option win64:JWASM_STORE_REGISTER_ARGUMENTS;JWASM_STACK_SPACE_RESERVATION
else
;    @WordSize equ 8
endif

if 0
    chr$ MACRO dbdata:VARARG
      LOCAL tname,ptxt
      .data
        tname db dbdata,0
        ptxt dq tname
      .code
      EXITM <ptxt>
    ENDM
endif

MAX_PRINT_DIGITS equ 32

SSE2_EXPD struct
    xMax    REAL8    ?
    xMin    REAL8    ?
    r_ln2_0 REAL8    ?
    mln2_0  REAL8    ?
    f1      REAL8    ?
    f2      REAL8    ?
    plusINF REAL8    ?
    NAN     REAL8    ?
    P       REAL8    4 dup (?)
    mln2_1  REAL8    ?
    tbl     REAL8    0 dup (?)
SSE2_EXPD ends

EXTERNDEF fpu_const_r4_one      :REAL4
EXTERNDEF fpu_const_r4_1div2    :REAL4
EXTERNDEF fpu_const_r8_pi_div_2 :REAL8
EXTERNDEF fpu_const_r10_2pi     :REAL10
EXTERNDEF fpu_const_r10_r2d     :REAL10
EXTERNDEF fpu_const_r10_d2r     :REAL10
EXTERNDEF fpu_const_r8_2pi      :REAL8
EXTERNDEF fpu_const_r4_2pi      :REAL4
EXTERNDEF fpu_const_r8_r2d      :REAL8
EXTERNDEF fpu_const_r4_r2d      :REAL4
EXTERNDEF fpu_const_r8_d2r      :REAL8
EXTERNDEF fpu_const_r4_d2r      :REAL4
EXTERNDEF fpu_const_r8_TEN      :REAL8
EXTERNDEF fpu_const_r8_HALF     :REAL8
EXTERNDEF fpu_const_r8_ZERO     :REAL8
EXTERNDEF fpu_const_r8_ONE      :REAL8
EXTERNDEF fpu_const_r8_DOS      :REAL8

EXTERNDEF sse2_sd_neg_msk       :OWORD
EXTERNDEF sse2_ss_neg_msk       :OWORD
EXTERNDEF sse2_ss_one           :REAL4
EXTERNDEF sse2_sd_one           :REAL8
EXTERNDEF sse2_sd_abs_msk       :OWORD
EXTERNDEF sse2_ss_abs_msk       :OWORD
EXTERNDEF sse2_sd_pi            :REAL8
EXTERNDEF sse2_ss_pi            :REAL4
EXTERNDEF sse2_sd_mpi           :REAL8
EXTERNDEF sse2_ss_mpi           :REAL4
;EXTERNDEF sse2_ExpD            :SSE2_EXPD    ;Epa

fpu_st1_pow_st0 proto STDCALL 
fpu_exp proto STDCALL
fpu_root proto STDCALL
fpu_root2 proto STDCALL
fpu_fit2pi proto STDCALL
fpu_is_integer proto STDCALL 
fpu_zero_test proto STDCALL :DWORD,:DWORD
fpu_hypot proto C args:VARARG

    NULL   equ  0    
    FALSE  equ  0
    TRUE   equ  1
    

EXTERNDEF vcfloat0              :BYTE
EXTERNDEF vcfloat1              :BYTE
EXTERNDEF vcfloat2              :BYTE
EXTERNDEF vcfloat3              :BYTE

EXTERNDEF SPLIT                 :REAL8
EXTERNDEF EPS                   :REAL8


indexOf         proto STDCALL pbuff:qword, char1:byte
magnitude       proto STDCALL  x : real8
stringOfChar    proto STDCALL pbuff:qword, location:qword, char1:byte, len1: qword

;StdOut      proto STDCALL :qword
;StrLen      proto STDCALL :qword
;szappend    proto STDCALL :qword, :qword, :qword
;szLen       proto STDCALL :qword
;szMid       proto STDCALL :qword, :qword, :qword, :qword

ifdef __JWASM__
    vc__ltoa equ <__imp__ltoa>
    vc__atoi64 equ <__imp__atoi64>
endif

externdef __imp__atoi64:PTR PROC
externdef __imp__ltoa: PTR PROC

EXTERNDEF   SCI_NOT_EXPONENT_CHAR : byte
EXTERNDEF   SCI_NOT_ZERO          : byte

; for Complex Numbers
IFNDEF __SMPLZ__
    include \macros\TnsrMath\compls\SmplZ.inc
    __SMPLZ__ TEXTEQU <010001>
ENDIF

;ALIGN_CODE = @WordSize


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

SRC1_FPU    EQU     1
SRC1_MEM    EQU     0

SRC2_FPU    EQU   256
SRC2_MEM    EQU     0
SRC12_FPU   EQU   512

DEST_FPU    EQU   128
DEST_MEM    EQU     0

Z_SINGLE    EQU     4
Z_DBL       EQU     8
Z_XDBL      EQU     0

Z_POLAR     EQU    64
Z_CARTESIAN EQU     0

    defProtoR8 macro name, args:VARARG
        &name&_R8 proto STDCALL args
    endm

    ;defProtoR8 show,:QWORD
    defProtoR8 mul,:POINTER,:POINTER,:POINTER
    
    defProtoR8 tnsr_scalarsub,:POINTER,:POINTER,:POINTER
    defProtoR8 tnsr_scalarsum,:POINTER,:POINTER,:POINTER
    defProtoR8 tnsr_scalarmul,:POINTER,:POINTER,:POINTER
    defProtoR8 tnsr_elemsub,:POINTER,:POINTER,:POINTER
    defProtoR8 tnsr_elemsum,:POINTER,:POINTER,:POINTER
    defProtoR8 tnsr_elemmul,:POINTER,:POINTER,:POINTER

    defProtoR8 tnsr_slfscalarsub,:POINTER,:POINTER
    defProtoR8 tnsr_slfscalarsum,:POINTER,:POINTER
    defProtoR8 tnsr_slfscalarmul,:POINTER,:POINTER
    defProtoR8 tnsr_slfelemsub,:POINTER,:POINTER
    defProtoR8 tnsr_slfelemsum,:POINTER,:POINTER
    defProtoR8 tnsr_slfelemmul,:POINTER,:POINTER

    defProtoR8 tnsr_slfscasub,:POINTER,:POINTER
    defProtoR8 tnsr_slfscasum,:POINTER,:POINTER
    defProtoR8 tnsr_slfscamul,:POINTER,:POINTER


    defProtoR8 tnsr_identity,:POINTER

    defProtoR8 tnsr_copy,:POINTER,:POINTER

    defProtoR8 tnsr_all, :POINTER, :REAL8

    defProtoR8 contraction,:POINTER,:POINTER
    defProtoR8 dotquat,:POINTER,:POINTER,:POINTER
    defProtoR8 dotquatPP,:POINTER,:POINTER,:POINTER  ; ???? Cambiar a PP
    defProtoR8 dotquatSR,:POINTER,:POINTER,:POINTER
    defProtoR8 epsilon,:POINTER
    defProtoR8 vecprod,:POINTER,:POINTER,:POINTER,:POINTER
    defProtoR8 scalprod,:POINTER,:POINTER,:POINTER,:POINTER,:POINTER
    defProtoR8 transpose,:POINTER,:POINTER

    defProto macro name, args:VARARG
        &name proto args
    endm

    defProto RNG_Real_Signed_Normal
    defProto RNG_Real_Unsigned_Normal
    
    defProtoR8 tnsr_slfelemlogistic,:POINTER
    defProtoR8 tnsr_slfelemlogistic_deriv,:POINTER
    defProtoR8 tnsr_slfelemhardswish,:POINTER
    defProtoR8 tnsr_slfelemhardswish_deriv,:POINTER
    defProtoR8 tnsr_slfelemrelu,:POINTER
    defProtoR8 tnsr_slfelemrelu_deriv,:POINTER
    defProtoR8 tnsr_slfelemtanh,:POINTER
    defProtoR8 tnsr_slfelemtanh_deriv,:POINTER

    defProtoR8 tnsr_elemlogistic,:POINTER,:POINTER
    defProtoR8 tnsr_elemlogistic_deriv,:POINTER,:POINTER
    defProtoR8 tnsr_elemhardswish,:POINTER,:POINTER
    defProtoR8 tnsr_elemhardswish_deriv,:POINTER,:POINTER
    defProtoR8 tnsr_elemrelu,:POINTER,:POINTER
    defProtoR8 tnsr_elemrelu_deriv,:POINTER,:POINTER
    defProtoR8 tnsr_elemtanh,:POINTER,:POINTER
    defProtoR8 tnsr_elemtanh_deriv,:POINTER,:POINTER

    defProtoR8 tnsr_InitRandom,:POINTER
    defProtoR8 tnsr_InitXavier,:POINTER,:DWORD,:DWORD
    defProtoR8 tnsr_InitKaiming,:POINTER,:DWORD
    