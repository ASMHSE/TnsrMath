; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
% include @Environ(OBJASM_PATH)\Code\Macros\Model.inc   ;Include & initialize standard modules
SysSetup NUI64, WIDE_STRING, DEBUG(WND,INFO)            ;Load OOP files and OS related objects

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
include /macros/TnsrMath/accs/WriteFTr.inc

fSlvSelectBackEnd Z

        
    .data
        problemx    Z_NUM {-2.44, 0.0}    
        problemy    Z_NUM { 3.99, 0.0}    
.code


Test1 proc
    local buffer[248]:CHR
    local solution : Z_NUM
    local fregTLS()         ;for Dbg macro
    local zTLS()            ; for Z stack

    zSTACK on

    fSlvZ solution = Pi
    lea xsi, buffer
    DbgWriteFr xsi," solution = ¦ZN3 ", problemx
    zSTACK off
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