echo SmplMatLib64
            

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


ifdef @WordSize
    ifdef __JWASM__
        option casemap :none
        option frame:auto
        option procalign:16
        
        JWASM_STORE_REGISTER_ARGUMENTS   EQU 1
        JWASM_STACK_SPACE_RESERVATION    EQU 2
        
        ;option win64:JWASM_STORE_REGISTER_ARGUMENTS;JWASM_STACK_SPACE_RESERVATION
        option win64:3
    endif
else
   @WordSize equ 8
endif

if @WordSize eq 4
    echo 32 bits
    zPointerReg textequ <esi> 
    zAuxiliarReg textequ <eax> 
    zPass1Reg textequ <edx> 
    zPass2Reg textequ <edi> 
else
    echo 64 bits
    zPointerReg textequ <r15> 
    zAuxiliarReg textequ <r10> 
    zPass1Reg textequ <rdx> 
    zPass2Reg textequ <r8>
    ifndef POINTER
        POINTER textequ <QWORD>
    endif 
endif

Z_NUM STRUCT
    real  REAL8 ?
    imag  REAL8 ?
Z_NUM ENDS


IFNDEF __SMPLRR__
    include \macros\TnsrMath\compls\SmplRR.inc
    __SMPLRR__ TEXTEQU <010001>
ENDIF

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
;EXTERNDEF sse2_ExpD             :SSE2_EXPD    ;Epa

fpu_st1_pow_st0 proto 
fpu_exp proto 
fpu_root proto 
fpu_root2 proto 
fpu_fit2pi proto
fpu_is_integer proto 
fpu_zero_test proto exp_diff:DWORD,bPop:DWORD

    NULL   equ  0    
    FALSE  equ  0
    TRUE   equ  1
    
    rr struct
        hi  real8  0.0
        lo  real8  0.0
    rr ends
    p_rr typedef ptr rr

    return macro arg1
        mov rax, &arg1
        ret
    endm

if 0    
    push_rr macro rr1
        fld &rr1.hi
        fld &rr1.lo
    endm
    pop_rr macro rr1
        fstp &rr1.lo
        fstp &rr1.hi
    endm
	peek_rr macro rr1
	    pop_rr &rr1
	    push_rr &rr1
	endm
	
	rr2rr macro dest, orig
	    push_rr &orig
	    pop_rr &dest
	endm
endif

call_rr macro var1, func1
    push_rr &var1
    call rr_&func1
endm
call_rr2rr macro var0,var1, func1
    push_rr &var1
    call rr_&func1
    pop_rr &var0
endm
call_rrself macro var1, func1
    push_rr &var1
    call rr_&func1
    pop_rr &var1
endm
invoke_rr macro var1, func1, args:VARARG
    push_rr &var1
    invoke rr_&func1, args
endm
invoke_rr2rr macro var0, var1, func1, args:VARARG
    push_rr &var1
    invoke rr_&func1, args
    pop_rr &var0
endm
invoke_rrself macro var1, func1, args:VARARG
    push_rr &var1
    invoke rr_&func1, <args>
    pop_rr &var1
endm
invoke_2rr macro var1, func1, args:VARARG
    invoke rr_&func1, args
    pop_rr &var1
endm

ret_rr macro var1
    push_rr &var1
    ret
endm


EXTERNDEF vcfloat0              :BYTE
EXTERNDEF vcfloat1              :BYTE
EXTERNDEF vcfloat2              :BYTE
EXTERNDEF vcfloat3              :BYTE

EXTERNDEF SPLIT                   :REAL8
EXTERNDEF EPS                     :REAL8

EXTERNDEF pdd_const_rr_NaN        :rr
EXTERNDEF pdd_const_rr_ONE        :rr
EXTERNDEF pdd_const_rr_DOS        :rr
EXTERNDEF pdd_const_rr_ZERO       :rr
EXTERNDEF pdd_const_rr_TEN        :rr
EXTERNDEF pdd_const_rr_64         :rr
EXTERNDEF pdd_const_rr_2pi        :rr
EXTERNDEF pdd_const_rr_pi         :rr
EXTERNDEF pdd_const_rr_pi2        :rr

EXTERNDEF pdd_const_rr_pi4        :rr
EXTERNDEF pdd_const_rr_pi16       :rr
EXTERNDEF pdd_const_rr_pi30       :rr
EXTERNDEF pdd_const_rr_pi316      :rr

EXTERNDEF pdd_const_rr_e          :rr
EXTERNDEF pdd_const_rr_eminus     :rr
EXTERNDEF pdd_const_rr_ehalf      :rr

EXTERNDEF pdd_const_rr_r2d 		:rr
EXTERNDEF pdd_const_rr_d2r 		:rr


EXTERNDEF npio32        : rr
EXTERNDEF inv_fact      : rr
EXTERNDEF sin_npio32    : rr
EXTERNDEF cos_npio32    : rr
EXTERNDEF exp_int       : rr

    defProto macro name, args:VARARG
        ifdef __JWASM__
            &name& proto args
        else        
	        externdef __imp_&name&:PPROC
	        &name& equ <__imp_&name&>
        endif
    endm

    rr_abs          proto
    rr_add          proto
    rr_add_idx      proto
    rr_ceil         proto
    rr_floor        proto
    rr_init         proto :real8, :real8
    defProto rr_initS,:real8
    rr_ge           proto
    rr_gt           proto
    rr_le           proto
    rr_lt           proto
    rr_isNaN        proto
    rr_negate       proto
    rr_dump         proto :qword
    rr_multiply     proto
    rr_multiply_idx proto
    rr_pows         proto :sqword
    rr_divide       proto
    rr_divide_idx   proto
    rr_divide_idxr  proto
    rr_divide_rev   proto
    rr_isNegative   proto
    rr_isPositive   proto
    rr_isZero        proto
    rr_reciprocal    proto
    rr_sqr           proto
    rr_sqrt          proto
    rr_subtract      proto
    rr_subtract_idx  proto
    rr_subtract_idxr proto
    rr_subtract_rev  proto
    rr_trunc         proto
    rr_xch           proto
    rr_xch_idx       proto
    
    
    indexOf proto pbuff:qword, char1:byte
    magnitude proto  x : real8
    stringOfChar proto pbuff:qword, location:qword, char1:byte, len1: qword
    
    rr_getSpecialNumberString proto
    rr_extractSignificantDigits proto insertDecimalPoint: qword, pbuff : qword
    rr_toSciNotation proto :qword
    rr_toStandardNotation proto :qword
    rr_toString proto :qword
    rr_parse proto :qword
    
    index_npio32  proto
    rr_sin        proto
    rr_cos        proto
    rr_tan        proto
    rr_cot        proto
    rr_sec        proto
    rr_csc        proto
    rr_sin_kernel proto
    rr_cos_kernel proto
    rr_sin_taylor proto
    rr_cos_taylor proto
    rr_tan_taylor proto
    rr_cot_taylor proto
    rr_sec_taylor proto
    rr_csc_taylor proto
    rr_sin_circle proto
    rr_cos_circle proto
    rr_tan_circle proto
    rr_tangent          proto
    rr_tangent_0_qrtrpi proto
        
    rr_two_sum      proto a: real8, b:real8
    rr_calc_exp     proto
    rr_exp_taylor   proto
    rr_exp          proto
    rr_mul_by_two   proto
    rr_mul_by_half  proto
    rr_frexp        proto
    r8_modf         proto
    rr_modf         proto
    rr_ln           proto    
    rr_log2         proto    
    rr_log          proto
    rr_divrem       proto    
    rr_pow          proto
    rr_pow_rev      proto
    
    StdOut   proto :qword
    StrLen   proto :qword
    szappend proto :qword, :qword, :qword
    rr_szLen    proto :qword
    rr_szMid    proto :qword, :qword, :qword, :qword

	rr_szCatStr proto src:QWORD, lpAdd:QWORD
	rr_szCopy proto src:QWORD, lpAdd:QWORD
    rr_dec2qwordA proto lpAdd:QWORD
    rr_szAppend proto :QWORD,:QWORD,:QWORD
    rr_SqwordToAscii proto :QWORD,:SQWORD
    
ifdef __JWASM__
    vc__ltoa equ <__imp__ltoa>
    vc__atoi64 equ <__imp__atoi64>
endif

externdef __imp__atoi64:PTR PROC
externdef __imp__ltoa: PTR PROC

EXTERNDEF rr_minus$     : byte
EXTERNDEF rr_space$     : byte
EXTERNDEF rr_zero$      : byte
EXTERNDEF rr_point$     : byte
EXTERNDEF rr_zeropoint$ : byte
EXTERNDEF rr_pointzero$ : byte
EXTERNDEF rr_zerozero$  : byte
EXTERNDEF rr_nan$       : byte
EXTERNDEF rr_lf$        : byte                
EXTERNDEF SCI_NOT_EXPONENT_CHAR : byte
EXTERNDEF SCI_NOT_ZERO          : byte

; for Complex Numbers
IFNDEF __SMPLZ__
    include \macros\TnsrMath\compls\SmplZ.inc
    __SMPLZ__ TEXTEQU <010001>
ENDIF
ALIGN_CODE = @WordSize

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

EXTERNDEF cn_const_Z_NaN        :Z_NUM
EXTERNDEF cn_const_Z_ONE        :Z_NUM
EXTERNDEF cn_const_Z_DOS        :Z_NUM
EXTERNDEF cn_const_Z_ZERO       :Z_NUM
EXTERNDEF cn_const_Z_TEN        :Z_NUM
EXTERNDEF cn_const_Z_64         :Z_NUM
EXTERNDEF cn_const_Z_2pi        :Z_NUM
EXTERNDEF cn_const_Z_pi         :Z_NUM
EXTERNDEF cn_const_Z_pi2        :Z_NUM

EXTERNDEF cn_const_Z_pi4        :Z_NUM
EXTERNDEF cn_const_Z_pi16       :Z_NUM
EXTERNDEF cn_const_Z_pi30       :Z_NUM
EXTERNDEF cn_const_Z_pi316      :Z_NUM

if @WordSize eq 8
    ifdef __JWASM__
        ZCtoP       PROTO :DWORD
        ZPtoC       PROTO :DWORD
        
        ZAdd        PROTO :DWORD
        ZSub        PROTO :DWORD
        ZMul        PROTO :DWORD
        ZDiv        PROTO :DWORD
        ZRecip      PROTO :DWORD
        ZSqrt       PROTO :DWORD
        ZPower      PROTO :DWORD
        ZRoot       PROTO :DWORD
        ZAbs        PROTO :DWORD
        ZConj       PROTO :DWORD
        ZNeg        PROTO :DWORD
        
        ZExp        PROTO :DWORD
        ZLn         PROTO :DWORD
        
        ZSin        PROTO :DWORD
        ZAsin       PROTO :DWORD
        ZCos        PROTO :DWORD
        ZAcos       PROTO :DWORD
        ZTan        PROTO :DWORD
        ZAtan       PROTO :DWORD
        ZCot        PROTO :DWORD
        ZAcot       PROTO :DWORD
        ZSec        PROTO :DWORD
        ZAsec       PROTO :DWORD
        ZCsc        PROTO :DWORD
        ZAcsc       PROTO :DWORD
        
        ZSinh       PROTO :DWORD
        ZAsinh      PROTO :DWORD
        ZCosh       PROTO :DWORD
        ZAcosh      PROTO :DWORD
        ZTanh       PROTO :DWORD
        ZAtanh      PROTO :DWORD
        ZCoth       PROTO :DWORD
        ZAcoth      PROTO :DWORD
        ZSech       PROTO :DWORD
        ZAsech      PROTO :DWORD
        ZCsch       PROTO :DWORD
        ZAcsch      PROTO :DWORD
        
        ; Slv
        
        ZAdd_idx    PROTO :DWORD
        ZDiv_rev    PROTO :DWORD
        ZDiv_idx    PROTO :DWORD
        ZDiv_idxr   PROTO :DWORD
        ZMul_idx    PROTO :DWORD
        ZPower_rev  PROTO :DWORD
        ZSqr        PROTO :DWORD
        ZSub_rev    PROTO :DWORD
        ZSub_idx    PROTO :DWORD
        ZSub_idxr   PROTO :DWORD
        ZXch        PROTO
        ZXch_idx    PROTO
    else
        ZCtoP       PROTO
        ZPtoC       PROTO
        
        ZAdd        PROTO
        ZSub        PROTO
        ZMul        PROTO
        ZDiv        PROTO
        ZRecip      PROTO
        ZSqrt       PROTO
        ZPower      PROTO
        ZRoot       PROTO
        ZAbs        PROTO
        ZConj       PROTO
        ZNeg        PROTO
        
        ZExp        PROTO
        ZLn         PROTO
        
        ZSin        PROTO
        ZAsin       PROTO
        ZCos        PROTO
        ZAcos       PROTO
        ZTan        PROTO
        ZAtan       PROTO
        ZCot        PROTO
        ZAcot       PROTO
        ZSec        PROTO
        ZAsec       PROTO
        ZCsc        PROTO
        ZAcsc       PROTO
        
        ZSinh       PROTO
        ZAsinh      PROTO
        ZCosh       PROTO
        ZAcosh      PROTO
        ZTanh       PROTO
        ZAtanh      PROTO
        ZCoth       PROTO
        ZAcoth      PROTO
        ZSech       PROTO
        ZAsech      PROTO
        ZCsch       PROTO
        ZAcsch      PROTO
        
        ; Slv
        
        ZAdd_idx    PROTO
        ZDiv_rev    PROTO
        ZDiv_idx    PROTO
        ZDiv_idxr   PROTO
        ZMul_idx    PROTO
        ZPower_rev  PROTO
        ZSqr        PROTO
        ZSub_rev    PROTO
        ZSub_idx    PROTO
        ZSub_idxr   PROTO
        ZXch        PROTO
        ZXch_idx    PROTO
    endif
endif

    defProtoR8 macro name, args:VARARG
        ifdef __JWASM__
            &name&_R8 proto args
        else        
	        externdef __imp_&name&_R8:PPROC
	        &name&_R8 equ <__imp_&name&_R8>
        endif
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
    
    defProto macro name, args:VARARG
        ifdef __JWASM__
            &name proto args
        else        
	        externdef __imp_&name:PPROC
	        &name equ <__imp_&name>
        endif
    endm

    defProto RNG_Real_Signed_Normal
    defProto RNG_Real_Unsigned_Normal