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

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤

ifdef __JWASM__

    .x64
;    .model  flat, fastcall

    option casemap :none
    ;option frame:auto
    option procalign:16
       ;option language:C 
    
    JWASM_STORE_REGISTER_ARGUMENTS   EQU 1
    JWASM_STACK_SPACE_RESERVATION    EQU 2
    
    ;option win64:JWASM_STORE_REGISTER_ARGUMENTS;JWASM_STACK_SPACE_RESERVATION
        option win64:3
else
    @WordSize equ 8
endif

    include \masm32\include64\masm64rt.inc

   ; option language:fastcall 

    include \masm32\macros\real_math.inc
    include \masm32\macros\ceval.inc
    include \masm32\macros\mreal_rr.inc

    include \macros\TnsrMath\math.inc
    ;fSlvSelectBackEnd FPU
    ;include \macros\TnsrMath\compls\SmplRR.inc

    include \macros\TnsrMath\accs\macros.inc
;    IFNDEF __JWASM__
        include \macros\TnsrMath\accs\macros64g.inc
;    ENDIF
    AllowPromotions = 0
    xword textequ <qword>

    .data
        dd1 rr {}
        dd2 rr {}
        
        buffer   db 348 dup (0)

        circle   rr <360.0,0.0>
    
        r8result real8 0.0
        cien     rr  <100.0 , 0.0>
        cero75   rr  <  0.75, 0.0>
        d2       real8 0.0

    .code

  fSlvSelectBackEnd RR


entry_point proc
    local algo:real8
    local algo10:real10
    local t :rr
    local rrTLS()
    local procedure_call_real8:REAL8
    local cos_rest : rr
    local sin_rest : rr
    
    rrSTACK on
    
    fSlvRR dd1 = exp(cien)
    invoke_rr dd1, toSciNotation, addr buffer
    conout chr$("  exp(100.0) = "), addr buffer, lf, lf

    push_rr cien
    call rr_ln
    invoke rr_toStandardNotation, addr buffer
    conout "  ln(100.0) = ", addr buffer, lf, lf

    conout "--------------------------------------------------------",lf

    fSlvSelectBackEnd FPU
    
   ; fSlv8 algo = 350.0/4.31
    fSlv8 algo = pi+1
    conout chr$("   "), real8$(algo), lf, lf
    
   ; fSlv10 algo10 = 350.0/4.31
   ; conout chr$("   "), real10$(algo10), lf, lf

    invoke rr_parse,chr$("3.3e18")
    pop_rr dd1
    invoke_rr dd1, toSciNotation, addr buffer
    conout chr$("   "), addr buffer, lf, lf

    invoke rr_parse,chr$("4.31")
    pop_rr dd2

    fSlvSelectBackEnd RR


    invoke_rr dd1, dump, addr buffer
    conout chr$("   "), addr buffer, lf, lf
    invoke_rr dd2, dump, addr buffer
    conout chr$("   "), addr buffer, lf, lf
    
    fSlvRR dd2 = -350.0/ 4.31
    ;invoke_rr dd2, dump, addr buffer
    invoke_rr dd2, toSciNotation, addr buffer
    conout chr$("   "), addr buffer, lf, lf

    invoke rr_parse,chr$("350.0")
    invoke rr_parse,chr$("4.31")
    call rr_divide
    invoke rr_toSciNotation, addr buffer
    conout chr$("   "), addr buffer, lf, lf

    invoke rr_parse,chr$("4.31")
    call rr_reciprocal
    invoke rr_parse,chr$("350.0")
    call rr_multiply    
    invoke rr_toSciNotation, addr buffer
    conout chr$("   "), addr buffer, lf, lf

    invoke rr_parse,chr$("4.31")
    invoke rr_dump, addr buffer
    conout chr$("   "), addr buffer, lf, lf
 
    fSlvRR dd1 = 4.31
    ;fSlvRR dd1 = rad(45.0) + 1.0;pdd_const_rr_pi/180.0
    fSlvRR dd1 = PI ;/ 180.0
   ; fSlvRR dd1 = exp(PI)
    invoke_rr dd1, dump, addr buffer
    conout chr$("   "), addr buffer, lf, lf

    push_rr dd1 
    invoke rr_toStandardNotation, addr buffer
    conout "  dd1 = ", addr buffer, lf, lf


    fSlvRR dd1 = pi / 180.0
    invoke_rr dd1, dump, addr buffer
    conout chr$("   "), addr buffer, lf, lf

    rrSTACK off
    
    waitkey
    ;call wait_key


    mov rcx, 0
    call ExitProcess

    ret

entry_point endp

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤

    end


3.1415926535897e234