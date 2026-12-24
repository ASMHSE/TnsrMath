    ;/************************************************************
    ; * This file is an extension of the SmplMath macros-system. *
    ; *                                                          *
    ; *            Copyright by HSE, 2019-2027                   *
    ; *                                                          *
    ; *          https://github.com/ASMHSE/SmplMath/             *
    ; *                                                          *
    ; *    Further Copyright and Legal statements are located    *
    ; *    in the documentation (Documentation.pdf).             *
    ; *                                                          *
    ; ************************************************************/
            
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
;        Complex number functions library
;   Written with MASM32 by Raymond Filiatreault
;               February 15, 2005

    include \masm32\include\masm32rt.inc
    include \masm32\macros\macros.asm

    include \masm32\macros\real_math.inc
    include \masm32\macros\ceval.inc
    include \masm32\macros\mreal_rr.inc

    XWORD textequ <DWORD>
    xword textequ <dword>

    include \macros\TnsrMath\math.inc
    include \macros\TnsrMath\accs\macros.inc

    Z_NUM STRUCT
       real  REAL8 ?
       imag  REAL8 ?
    Z_NUM ENDS

    zPointerReg textequ <esi> 
    zAuxiliarReg textequ <edi> 
    zPass1Reg textequ <edx> 
    zPass2Reg textequ <edi> 

    rr struct
        hi  real8  0.0
        lo  real8  0.0
    rr ends

    real8$ MACRO r8value:req
        LOCAL buffer
        .data?
            buffer BYTE 320 dup(?)
        IFNDEF r8fmt    
        .data    
            ;r8fmt  BYTE "%lf", 0
            r8fmt  BYTE "%1.4e", 0
 
        ENDIF    
        .code
         ;   IFE issize(r8value, 8)
         ;       echo ------------------------
         ;       echo real8$ - requires REAL8
         ;       echo ------------------------
         ;       .ERR
         ;   ENDIF            
            mov    buffer[0], 0
            if @WordSize eq 4
                invoke crt_sprintf, ADDR buffer, ADDR r8fmt, r8value
            else
                invoke vc_sprintf, ADDR buffer, ADDR r8fmt, r8value
            endif
            ;invoke crt_vswprintf, ADDR buffer, ADDR r8fmt, r8value
            EXITM <OFFSET buffer>
    ENDM

    conout macro args:VARARG
        FOR arg, <args>
            print arg
        ENDM
    endm

comment * -----------------------------------------------------
                   Build this console app with
                "MAKEIT.BAT" on the PROJECT menu.
        HSE                                         August 2022
        ----------------------------------------------------- *

.data?
    value dd ?

.data
    problemx1   Z_NUM { 2.0 , 0.0}
    problemx2   Z_NUM {-2.4 , 0.0}
    problemy    Z_NUM { 3.99, 0.0}
    solution    Z_NUM {          }

    sol8 real8 0.0
    problem8 real8 4.0
    buffer  db 248 dup(0)
    pbuffer xword buffer
    ipar db "(",0
    fpar db ") ",0
    mas  db "+",0
    iz  db "i",0
    zero real8 0.0

    crlf db 13,10,0
    lf xword crlf

.code

    fSlvSelectBackEnd FPU

complex proc xbuffer: DWORD, pznumber: DWORD
    local lbuffer[32]:byte
    local lreal8:real8

    
    invoke szCopy, ADDR ipar, xbuffer
    mov eax, pznumber
    fld qword ptr [eax]
    fstp lreal8
    invoke szCatStr, xbuffer, real8$(lreal8)
    mov eax, pznumber
    add eax, 8
    fld qword ptr [eax]
    fstp lreal8
    mov ecx, dword ptr [eax+4]
    mov eax, 80000000h
    and ecx, eax
    ;conout lf, hex$(ecx), lf
    @if ecx eq 0
        invoke szCatStr, xbuffer, ADDR mas
    @endif

    invoke szCatStr, xbuffer, real8$(lreal8)
    invoke szCatStr, xbuffer, ADDR iz

    invoke szCatStr, xbuffer, ADDR fpar
 
    ret
complex endp

    align @WordSize
    showm macro var1, var2, dest1, op1
        push zPointerReg
        invoke complex, pbuffer, ADDR &var1
        conout pbuffer
        conout &op1
        invoke complex, pbuffer, ADDR &var2
        conout pbuffer
        conout "  =  "
        invoke complex, pbuffer, ADDR &dest1
        conout pbuffer,lf,lf
        pop zPointerReg
    endm

main proc
    local zTLS()
    
    zSTACK on
       
    conout "        Complex number functions library",lf
    conout "   Written with MASM32 by Raymond Filiatreault",lf
    conout "               February 15, 2005",lf,lf

    finit

    fSlvSelectBackEnd Z

    fld problemx2.imag
    fld problemx2.real
    fld problemy.imag
    fld problemy.real
    invoke ZPower, SRC12_FPU or DEST_FPU or Z_DBL
    fstp solution.real
    fstp solution.imag
    ;showm problemx2, problemy, solution, "^"

    push_z problemx2
    push_z problemy
    invoke ZPower, Z_DBL
    pop_z solution
    ;showm problemx2, problemy, solution, "^"

    fSlvZ solution = problemx2 ^ problemy
    ;showm problemx2, problemy, solution, "^"

    fSlvZ solution = (-2.4+0.0i)^(3.99+0.0i)

    conout "(-2.4+0.0i)^(3.99+0.0i)  =  "
    invoke complex, pbuffer, ADDR solution
    conout pbuffer, lf, lf

    fld problemy.imag
    fld problemy.real
    invoke ZNeg, SRC1_FPU or DEST_FPU or Z_DBL
    fstp solution.real
    fstp solution.imag

    invoke complex, pbuffer, ADDR problemy
    conout "  Zneg ", pbuffer, "  =  "
    invoke complex, pbuffer, ADDR solution
    conout pbuffer, lf, lf

    fld problemx2.imag
    fld problemx2.real
    invoke ZNeg, SRC1_FPU or DEST_FPU or Z_DBL
    fstp solution.real
    fstp solution.imag

    invoke complex, pbuffer, ADDR problemx2
    conout "  Zneg ", pbuffer, "  =  "
    invoke complex, pbuffer, ADDR solution
    conout pbuffer, lf, lf

    zSTACK off

    ret

main endp

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤

entry_point proc

    call main
    if @WordSize eq 8
        waitkey
    else
        inkey
    endif
    invoke ExitProcess,0
    ret

entry_point endp

end