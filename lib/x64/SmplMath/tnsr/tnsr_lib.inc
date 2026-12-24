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

if @WordSize eq 8
    include \masm32\include64\masm64rt.inc
    AllowPromotions equ 0
    XWORD textequ <QWORD>
    xword textequ <QWORD>
    POINTER textequ <QWORD>
    
    xax textequ <rax>
    xbx textequ <rbx>
    xcx textequ <rcx>
    xdx textequ <rdx>
    xsp textequ <rsp>
    xsi textequ <rsi>
    xdi textequ <rdi>
        ifdef __JWASM__
            option casemap :none
            option frame:auto
            option procalign:16
            
            JWASM_STORE_REGISTER_ARGUMENTS   EQU 1
            JWASM_STACK_SPACE_RESERVATION    EQU 2
            
            ;option win64:JWASM_STORE_REGISTER_ARGUMENTS;JWASM_STACK_SPACE_RESERVATION
            option win64:7
        endif

else
;    .model flat, stdcall  ; 32 bit memory model
    option casemap :none  ; case sensitive
    include \masm32\include\masm32rt.inc
    .686
    .mmx
    .xmm
    XWORD textequ <DWORD>
    xword textequ <DWORD>
    POINTER textequ <DWORD>
    xax textequ <eax>
    xbx textequ <ebx>
    xcx textequ <ecx>
    xdx textequ <edx>
    xsp textequ <esp>
    xsi textequ <esi>
    xdi textequ <edi>
endif

ANNOTATION macro a1:VARARG
endm    

include \macros\TnsrMath\math.inc
include \macros\TnsrMath\compls\SmplZ.inc

ALIGN_CODE = @WordSize

include tnsrCore.inc
include infosR8.inc

@reg32_64  ecx,  r10
@reg32_64d ecx, r10d
