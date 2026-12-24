IFNDEF __JWASM__
    include \masm32\include64\masm64rt.inc
    ifndef @WordSize
        @WordSize equ 8
    endif
ELSE
    option casemap :none
    option frame:auto
    option procalign:16
    option fieldalign:8
    
    JWASM_STORE_REGISTER_ARGUMENTS    EQU 1
    JWASM_STACK_SPACE_RESERVATION    EQU 2
    
    option win64:JWASM_STACK_SPACE_RESERVATION
    
    UNICODE             EQU 1
    WIN32_LEAN_AND_MEAN     EQU 1
    _WIN64             EQU 1
    NOMINMAX             EQU 1            ; needed to avoid name conflicts with the fSlv-Functions min()/max()
    include \masm32\bin\hjwasm\WinInc\include\windows.inc      ; Japheths WinInc
    includelib \masm32\bin\hjwasm\WinInc\lib64\Kernel32.Lib     ; WSDK        
    includelib \masm32\bin\hjwasm\WinInc\lib64\User32.Lib      ;
    includelib \masm32\bin\hjwasm\WinInc\lib64\Shell32.Lib      ;
    includelib \masm32\bin\hjwasm\WinInc\lib64\ComCtl32.Lib      ;
    includelib \masm32\bin\hjwasm\WinInc\lib64\ComDlg32.Lib      ;
    includelib \masm32\bin\hjwasm\WinInc\lib64\msvcrt.lib        ; VC
    includelib \masm32\bin\hjwasm\WinInc\lib64\ole32.Lib      ;
    includelib \masm32\bin\hjwasm\WinInc\lib64\oleaut32.Lib      ;
    includelib \masm32\bin\hjwasm\WinInc\lib64\AdvApi32.Lib      ;


;    includelib \masm32\bin\hjwasm\WinInc\lib64\libcmt.lib    


    ;include \masm32\macros\macros.inc

ENDIF

include \macros\TnsrMath\math.inc
include \macros\TnsrMath\accs\macros.inc
IFNDEF __JWASM__
    include \macros\TnsrMath\accs\macros64g.inc
ENDIF
;include \masm32\macros\macros.inc


IFDEF UNICODE
    EXTERNDEF swprintf: proto buffer:ptr WCHAR,frmt:ptr WCHAR,args:VARARG
    EXTERNDEF wprintf: proto frmt:ptr WCHAR,args:VARARG
    EXTERNDEF wscanf: proto frmt:ptr WCHAR,args:VARARG
    EXTERNDEF _getwch: proto
       IFDEF __JWASM__
    _getch EQU _getwch
       ENDIF
    sprintf EQU swprintf
    printf EQU wprintf
    scanf EQU wscanf
ELSE
    EXTERNDEF sprintf: proto buffer:ptr CHAR,frmt:ptr CHAR,args:VARARG
    EXTERNDEF printf: proto frmt:ptr CHAR,args:VARARG
    EXTERNDEF scanf: proto frmt:ptr CHAR,args:VARARG
       IFDEF __JWASM__
    EXTERNDEF _getch: proto
       ENDIF 
ENDIF

fSlvSelectBackEnd RR

.const
    c_2 rr <2.0,0.0>

.data
    a1 rr {}
    a2 rr {}
    a3 rr  <3.141592653589793116e+00,1.224646799147353207e-16>

    a4 rr  <3.0,0.0>
    a5 rr  <1.5,0.0>
    a6 rr  <7.0,0.0>
    circle rr  <360.0,0.0>

    r8result real8 0.0


    buffer db 348 dup (0)

    ang1 real8 45.0

.code


szMid proc src:QWORD,dst:QWORD,stp:QWORD,ln:QWORD

    mov rcx, ln             ; ln        length in ECX
    mov rdx, src            ; src       source address
    add rdx, rcx            ; add required length
    add rdx, stp            ; stp       add starting position
    mov rax, dst            ; dst       destination address
    add rax, rcx            ; add length and set terminator position
    neg rcx                 ; invert sign

    push rbx

  @@:
    movzx rbx, BYTE PTR [rdx+rcx]
    mov [rax+rcx], bl
    add rcx, 1
    jnz @B

    pop rbx

    mov BYTE PTR [rax], 0   ; write terminator

    ret 16

szMid endp



IFNDEF __JWASM__
    entry_point proc
ELSE
    entry_point proc FRAME
ENDIF
    LOCAL x:REAL8,y:REAL8
    LOCAL sz[128]:CHAR
    LOCAL fSlvTLS()
    local _rax: qword
    local angle : rr
    local angleS : real8
    local angleR : real8
    local dd1 : rr
    local rrTLS()

    rrSTACK on

if 1
    invoke rr_parse, "3.14159265358979323846264338327950e1"
    pop_rr dd1
    ;push_rr pdd_const_rr_pi
    push_rr dd1
    invoke rr_toStandardNotation, addr buffer
    conout addr buffer, lf, lf

    push_rr dd1
    invoke rr_toSciNotation, addr buffer
    conout addr buffer, lf, lf

    push_rr dd1
    invoke rr_dump, addr buffer
    conout addr buffer, lf, lf
endif    

if 0
    fSlvRR a1 = 5

    conout chr$("running"), lf, lf

    invoke_rr a1, dump, addr buffer
    conout addr buffer, lf, lf
    
    invoke_rr a4, dump, addr buffer
    conout "a4 = ", addr buffer, lf, lf
    invoke_rr a5, dump, addr buffer
    conout "a5 = ", addr buffer, lf, lf
    ;int 3

    ;int 3
    fSlvRR a1 = a4 - a5
    invoke_rr a1, dump, addr buffer
    conout "a1 = a4 - a5 = ", addr buffer, lf, lf
    
    ;int 3
    fSlvRR a1 = a4 - a5 * a6
    invoke_rr a1, dump, addr buffer
    conout "a1 = a4 - a5 * a6 = ", addr buffer, lf, lf

;    int 3
    fSlvRR a1 = (a4 - a5 * a6) / c_2
    invoke_rr a1, dump, addr buffer
    conout "a1 = (a4 - a5 * a6)/ 2 = ", addr buffer, lf, lf
endif

if 0
    call_rr2rr a1,c_2, sqrt
    invoke_rr a1, toSciNotation, addr buffer
    conout "a1 = sqrt(c_2) = ", addr buffer, lf, lf

    ;fSlvRR a1 = sqrt(2)
    ;invoke_rr a1, dump, addr buffer
    ;conout "a1 = sqrt(c_2) = ", addr buffer, lf, lf

endif

if 1

    ;int 3
    ;invoke rr_initS, FP8(90.0)
    ;push_rr pdd_const_rr_pi2
    ;pop_rr dd1

    fSlvLoadBackEnd <x86-32/64,FPU>
    fSlv8 angleS = 45
    fSlv8 angleR = angleS*fpu_const_r8_2pi/360
    fSlv8 r8result= sin(angleR)
    ;fSlvLoadBackEnd <x86-32/64,FPU,RR>
    fSlvSelectBackEnd RR
    conout "angle = ",real8$(angleS),"  ",real8$(angleR),"  ",real8$(r8result),"  "


;    invoke rr_initS, angleS
;    invoke rr_dump, addr buffer
;    conout "angle : ", addr buffer, lf, lf



    invoke rr_initS, angleS
    call_rr pdd_const_rr_2pi, multiply
    call_rr circle, divide
    call rr_sin 
    invoke rr_toStandardNotation, addr buffer
    conout addr buffer, lf, lf


    ;int 3    
    ;call index_npio32
    ;mov _rax, rax
    ;conout " result = ", str$(_rax), lf, lf

endif

if 0
    push_rr pdd_const_rr_pi2
    invoke rr_toStandardNotation, addr buffer
    conout "pi2 = ", addr buffer, lf, lf

    push_rr pdd_const_rr_pi2
    call rr_sin 
    invoke rr_toStandardNotation, addr buffer
    conout addr buffer, lf, lf
endif

    rrSTACK off

    IFNDEF __JWASM__
        waitkey
    ELSE
        invoke _getch
    ENDIF

    invoke ExitProcess,0
    
entry_point endp

end
