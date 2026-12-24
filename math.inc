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


IFDEF __SMPLMATH__
    .err <SmplMath: double inclusion of math.inc>
    fslv_glb_error = 1
ELSE
    __SMPLMATH__ TEXTEQU <030002>
ENDIF

IF @WordSize EQ 4
    include lib\x86\SmplMath\SmplMathLib.inc
    includelib \macros\TnsrMath\lib\x86\SmplMath.lib
ELSEIF @WordSize EQ 8
    include lib\x64\SmplMath\SmplMathLib.inc
    includelib \macros\TnsrMath\lib\x64\SmplMath.lib
ELSE
    .err <The SimplMath System only supports the x86-32 and x86-64 architecture>
    fslv_glb_error = 1
ENDIF

    Z_NUM STRUCT
       real  REAL8 ?
       imag  REAL8 ?
    Z_NUM ENDS

    rr struct
        hi  real8  0.0
        lo  real8  0.0
    rr ends

include core\SmplMath.inc
include core\misc.inc
include core\linked_list.inc
include core\math_tokenizer.inc
include core\tnsr_tokenizer.inc
include core\backends.inc
include core\code_generator.inc
include core\math_functions.inc

include backends\x86_32_64_Z.inc
include backends\x86_32_64_fpu.inc
include backends\x86_32_64_sse2_fpu.inc
include backends\x86_32_64.inc
include backends\x86_32_64_rr.inc

include compls\compounds.inc
include compls\SmplReg.inc
include compls\SmplRR.inc
include compls\ForLp.inc
include compls\FlowControl.inc
include compls\translation3264.inc
include compls\tnsr.inc
include compls\mtx.inc


LOAD_DEFAULT_BACKEND

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
;        USER
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤

; round to integer in current rounding mode
fslv_fnc_rndint macro
    ;echo usando FPU rndint
    frndint
endm
default_fnc_dscptr2 <rndint>,nArgs=1,fpu=-1,x64=-1

; fraccional part of a real8
fslv_fnc_fracc macro
    IFE fslv_volatile_gprs AND FSVGPR_EAX
        T_EXPR(<push eax>,<mov [rsp+8],rax>)
    ENDIF
    fstcw WORD ptr T_EXPR([esp-2],[rsp])
    movzx eax,WORD ptr T_EXPR([esp-2],[rsp])
    or    ax,0c00h
    mov   T_EXPR([esp-4],[rsp+2]), ax
    fldcw T_EXPR([esp-4],[rsp+2])
    fld   st(0)                                             ;;Duplicate st0
    frndint    
    fsubp st(1), st(0)                                    ;;Frac(x) = x - Int(x)
    fldcw WORD ptr T_EXPR([esp-2],[rsp])
    IFE fslv_volatile_gprs AND FSVGPR_EAX
        T_EXPR(<pop eax>,<mov rax,[rsp+8]>)
    ENDIF
endm
default_fnc_dscptr2 <fracc>,nArgs=1,fpu=-1,x64=-1

        matrix macro x, y , xlarge
            xor   xdx, xdx
            mov   xax , x
            mov   xcx , xlarge
            mul   xcx
            add   xax, y
        endm 
