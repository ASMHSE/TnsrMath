BASE textequ <\masm32/projects/agF>
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
% include @Environ(OBJASM_PATH)\Code\Macros\Model.inc   ;Include & initialize standard modules
SysSetup NUI64, ANSI_STRING, DEBUG(WND,INFO)            ;Load OOP files and OS related objects

% include &MacPath&\fMath.inc

include \macros\TnsrMath\Math.inc
include \macros\TnsrMath\accs\macros.inc

    fSlvSelectBackEnd FPU

    @reg32_64 ecx, r10
    @reg32_64 edx, r11
    @reg32_64 eax, r12

;%include BASE/random\TinyRandom.inc

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
    
comment * -----------------------------------------------------
                     Build this console app with
                  "MAKEIT.BAT" on the PROJECT menu.
        ----------------------------------------------------- *
include /macros/TnsrMath/accs/WriteFTr.inc
       
    i1              equ 0
    i2              equ 1
    i3              equ 2
    
    i1_levels       equ 3
    i2_levels       equ 4
    i3_levels       equ 2

include shallow.inc
            
.data
    shallow_formulation i1, i2, i3, 0.1
    greekchars  dw 03bch,03bdh,03c1h,03c3h,03c4h,03c6h,03bah

.code

    ;  Functions to test
    include ..\..\..\lib\x64\SmplMath\tnsr\showR8.inc

    ;  Here we go to problems
    fSlvSelectBackEnd FPU
 
%shallow_procs
    
Test2 proc uses xsi
    local buffer[248]:CHR
    local i : xword
    local fSlvTLS()
    
    shallow_init
    
    inputs_Aim
    fSlv8 inputs(0) = 0.1
    fSlv8 inputs(1) = 0.9
    fSlv8 inputs(2) = 0.5

    target_Aim
    fSlv8 target(0) = 0.75
    fSlv8 target(1) = 0.3
    
    ForLpD i, 0, 25    
        call tnsr_shallow_train_R8
        invoke_tR8 show, outputs
    Next i
    
    shallow_done

    ret
Test2 endp

start proc
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
    SysInit                                         ;Runtime initialization of the OOP model

    DbgClear
    DbgText "Tensors"

    _push xsi
    call Test2
    _pop xsi

    DbgText "terminado"    

    SysDone                                         ;Runtime finalization of the OOP model
    
    invoke ExitProcess,eax
    ret
start endp

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
end 