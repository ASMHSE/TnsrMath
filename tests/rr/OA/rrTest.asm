BASE textequ <\masm32/projects/agF>
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
% include @Environ(OBJASM_PATH)\Code\Macros\Model.inc   ;Include & initialize standard modules
SysSetup NUI64, ANSI_STRING, DEBUG(WND,INFO)            ;Load OOP files and OS related objects

% include &MacPath&\fMath.inc

% include &IncPath&Windows\stdio.inc
;% includelib &LibPath&\Windows\crtdll.lib
% includelib &LibPath&\Windows\msvcrt.lib

include \macros\TnsrMath\Math.inc
include \macros\TnsrMath\accs\macros.inc

    @reg32_64 ecx, r10
    @reg32_64 edx, r11
    @reg32_64 eax, r12

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
    
comment * -----------------------------------------------------
                     Build this console app with
                  "MAKEIT.BAT" on the PROJECT menu.
        ----------------------------------------------------- *

        
    .data
        dd1     rr {}   
        cien    rr  <100.0 , 0.0>

.code

include /macros/TnsrMath/accs/WriteFTr.inc

fSlvSelectBackEnd RR

Test1 proc
    local buffer[248]:CHR
    local solution :rr
    local rrTLS()

    rrSTACK on

    fSlvRR dd1 = exp(cien)
    invoke_rr dd1, toSciNotation, addr buffer
    DbgStr buffer
    lea xsi, buffer
    DbgWriteFr xsi,"  exp(100.0) = ¦RRE" , dd1

    fSlvRR solution = pi

    invoke_rr solution, toStandardNotation, addr buffer
    DbgStr buffer

    invoke_rr solution, dump, addr buffer
    DbgStr buffer

    rrSTACK off
    ret
Test1 endp

start proc
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
    SysInit                                         ;Runtime initialization of the OOP model

    DbgClear
    DbgText "Double-Double Presicion"
    call Test1

    SysDone                                         ;Runtime finalization of the OOP model
    
    invoke ExitProcess,eax
start endp

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
end 