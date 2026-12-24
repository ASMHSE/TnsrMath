BASE textequ <\masm32/projects/agF>
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
% include @Environ(OBJASM_PATH)\Code\Macros\Model.inc   ;Include & initialize standard modules
SysSetup NUI64, ANSI_STRING, DEBUG(WND,INFO)            ;Load OOP files and OS related objects

% include &MacPath&\fMath.inc

;% include &IncPath&Windows\stdio.inc
;% includelib &LibPath&\Windows\crtdll.lib
;% includelib &LibPath&\Windows\msvcrt.lib
;tnsr_identity_R8 PROTO :POINTER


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

    mu              equ 0
    nu              equ 1
    rho             equ 2
    sigma           equ 3
    tau             equ 4
    phi             equ 5
    kappa           equ 6
    
    mu_levels       equ 4
    nu_levels       equ 4
    rho_levels      equ 3
    sigma_levels    equ 5
    tau_levels      equ 2
    phi_levels      equ 2
    kappa_levels    equ 3

    mu_char         equ 0
    nu_char         equ 1
    rho_char        equ 2
    sigma_char      equ 3
    tau_char        equ 4
    phi_char        equ 5
    kappa_char      equ 6
        
    i1              equ 0
    i2              equ 1
    i3              equ 2
    i4              equ 3 
    i5              equ 4
    i6              equ 5 
    i7              equ 7
    
    i1_levels       equ 3
    i2_levels       equ 3
    i3_levels       equ 3
    i5_levels       equ 5
    i4_levels       equ 4
    i6_levels       equ 4
    i7_levels       equ 2
        
.data
    
    ; for wide chars
    greekchars  dw 03bch,03bdh,03c1h,03c3h,03c4h,03c6h,03bah

    TENSORM lorentz_boost_x , Real8, MTX_TENSOR, 2,^mu,_nu    
    TENSORM lorentz_input   , Real8, MTX_VECTOR, 1,^nu
    TENSORM lorentz_output  , Real8, MTX_VECTOR, 1,^mu

    TENSORM lorentz_boost_xT , Real8, MTX_TENSOR, 2,_nu,^mu    
    
    TENSORM Delta5  , Real8, MTX_KRONECKER, 2,^i5,_sigma

    TENSORM A1  , Real8, MTX_VECTOR, 1,^mu
    TENSORM B1  , Real8, MTX_VECTOR, 1,^mu
    TENSORM C1  , Real8, MTX_VECTOR, 1,^mu
    TENSORM D1  , Real8, MTX_VECTOR, 1,^mu
    TENSORM E1  , Real8, MTX_SCALAR, 0,10.0
    
    TENSORM A2     , Real8, MTX_VECTOR, 1,^i1
    TENSORM B2     , Real8, MTX_VECTOR, 1,^i2
    TENSORM C2     , Real8, MTX_VECTOR, 1,^i3
    TENSORM Epsilon, Real8, MTX_LEVICIVITA,3,_i1,_i2,_i3

    TENSORM A3     , Real8, MTX_VECTOR, 1,^i1
    TENSORM B3     , Real8, MTX_VECTOR, 1,^i2
    TENSORM C3     , Real8, MTX_VECTOR, 1,^i3
    TENSORM D3     , Real8, MTX_SCALAR, 0
    
    TENSORM A4     , Real8, MTX_TENSOR, 2,^i7,_i7
    TENSORM B4     , Real8, MTX_SCALAR, 0

    TENSORM B5     , Real8, MTX_SCALAR, 0,3.0


.code

    ;  Functions to test
    include ..\..\..\lib\x64\SmplMath\tnsr\showR8.inc
    if 0
    include ..\..\..\lib\x64\SmplMath\tnsr\scalprodR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\identityR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\epsilonR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\contractionR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\transposeR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\simplesR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\mulR8.inc
    include ..\..\..\lib\x64\SmplMath\tnsr\vecprodR8.inc
    endif
    ;  Here we go to problems
    fSlvSelectBackEnd FPU
    include SRfunc.inc

Test1 proc uses xsi
    local buffer[248]:CHR
    local fSlvTLS()
    
    fSlvSelectBackEnd FPU

    fSlv8 velrel = 0.8                       ; relative velocity between reference frames    
    fSlv8 gamma  = lorentz_gamma(velrel,1.0)
    fSlv8 beta   = lorentz_beta(velrel,1.0)

    lorentz_boost_x_Init        
    lorentz_input_Init
    lorentz_output_Init

    lorentz_boost_x_Aim
    fSlv8 lorentz_boost_x(0,0) = gamma
    fSlv8 lorentz_boost_x(1,1) = gamma
    fSlv8 lorentz_boost_x(0,1) = @fSlv8(-1*gamma*beta)
    fSlv8 lorentz_boost_x(1,0) = @fSlv8(-1*gamma*beta)
    fSlv8 lorentz_boost_x(2,2) = 1
    fSlv8 lorentz_boost_x(3,3) = 1
    invoke_tR8 show, lorentz_boost_x

    lorentz_input_Aim
    fSlv8 lorentz_input(0) = 1
    fSlv8 lorentz_input(1) = 1
    fSlv8 lorentz_input(2) = 1
    fSlv8 lorentz_input(3) = 1
    invoke_tR8 show, lorentz_input

;    invoke_tR8 mul, lorentz_boost_x, lorentz_input, lorentz_output
;    invoke_tR8 show, lorentz_output

;  fSlvSelectBackEnd TNSR
    lorentz_boost_xT_Init

    tSlv8 lorentz_output = lorentz_boost_x @ lorentz_input

    invoke_tR8 show, lorentz_output

;    tSlv8 lorentz_output = lorentz_boost_x + + lorentz_boost_input

    ;tSlv8 lorentz_output = lorentz_boost_x

    echo ttt --------------------------------
    tSlv8 lorentz_output = lorentz_input
    invoke_tR8 show, lorentz_output

    echo transpose --------------------------------
    lorentz_boost_x_Aim
    fSlv8 lorentz_boost_x(2,3) = 8

    SetTensorNumber R8
    tSlv8 lorentz_boost_xT = lorentz_boost_x
    invoke_tR8 show, lorentz_boost_x

    invoke_tR8 show, lorentz_boost_xT

    Delta5_Init
    invoke_tR8 show, Delta5

    A1_Init
    B1_Init
    C1_Init
    D1_Init

    invoke tnsr_all_R8, addr A1_tensor, FP8(1.0)
    invoke tnsr_all_R8, addr B1_tensor, FP8(2.0)
    invoke tnsr_all_R8, addr C1_tensor, FP8(3.0)

    tSlv8 D1 = A1 + B1
    invoke_tR8 show, D1

    tSlv8 D1 = A1 + B1 + C1
    invoke_tR8 show, D1

    tSlv8 D1 = A1 + B1 + C1 * E1
    invoke_tR8 show, D1

    DbgText "--------------"
    tSlv8 A1 += E1
    invoke_tR8 show, A1

    tSlv8 E1 *= B5
    invoke_tR8 show, E1
    
    echo +++++++++++++++++++++++++++++++++++
    DbgText "Test selfelem"
    invoke_tR8 show, A1
     
    %tSlv8 A1 -= B1
    invoke_tR8 show, A1

    %tSlv8 A1 += B1
    invoke_tR8 show, A1

    echo ***********************************
     ;invoke_tR8 lorentz
    A1_Aim
    fSlv8 A1(0) = 1
    fSlv8 A1(1) = 2
    fSlv8 A1(2) = 3
    fSlv8 A1(3) = 4

    B1_Aim
    fSlv8 B1(0) = 5
    fSlv8 B1(1) = 6
    fSlv8 B1(2) = 7
    fSlv8 B1(3) = 8
  
    tSlv8 A1 -= B1
    invoke_tR8 show, A1

    SetTensorSpace Minkowski, PP
    tSlv8 E1 = A1 · B1
    invoke_tR8 show, E1

    A1_Done
    B1_Done
    C1_Done
    D1_Done

    Epsilon_Init
    ;invoke_tR8 show, Epsilon
    ;ret

    A2_Init
    B2_Init
    C2_Init

    A2_Aim
    fSlv8 A2(0) =  2
    fSlv8 A2(1) = -3
    fSlv8 A2(2) =  0
    invoke_tR8 show, A2

    B2_Aim
    fSlv8 B2(0) =  1
    fSlv8 B2(1) =  5
    fSlv8 B2(2) =  4
    invoke_tR8 show, B2

    tSlv8 C2 = Epsilon * A2 * B2
    invoke_tR8 show, C2

    A3_Init
    B3_Init
    C3_Init

    A3_Aim
    fSlv8 A3(0) =  1
    fSlv8 A3(1) =  4
    fSlv8 A3(2) = -7
    
    B3_Aim
    fSlv8 B3(0) =  2
    fSlv8 B3(1) = -1
    fSlv8 B3(2) =  4

    C3_Aim
    fSlv8 C3(0) =  0
    fSlv8 C3(1) = -9
    fSlv8 C3(2) = 18

    tSlv8 D3 = A3 * Epsilon * B3 * C3
    invoke_tR8 show, D3

    ; https://www.varsitytutors.com/practice/subjects/ap-physics-1/lessons/scalar-triple-product

    A3_Aim
    fSlv8 A3(0) =  2
    fSlv8 A3(1) =  1
    fSlv8 A3(2) =  0
    
    B3_Aim
    fSlv8 B3(0) =  1
    fSlv8 B3(1) =  0
    fSlv8 B3(2) =  3

    C3_Aim
    fSlv8 C3(0) =  0
    fSlv8 C3(1) =  1
    fSlv8 C3(2) =  2

    ;D3 = -8

    tSlv8 D3 = A3 * Epsilon * B3 * C3
    invoke_tR8 show, D3

    A4_Init
    A4_Aim
    fSlv8 A4(0,0) = 5
    fSlv8 A4(0,1) = 2
    fSlv8 A4(1,0) = 3
    fSlv8 A4(1,1) = 7

    ; 5  2
    ; 3  7
    ;b5 = 12

    tSlv8 B4 = A4
    invoke_tR8 show, B4

    A4_Done

    A3_Done
    B3_Done
    C3_Done

    A2_Done
    B2_Done
    C2_Done

    lorentz_boost_x_Done
    lorentz_input_Done
    lorentz_output_Done

    ret
Test1 endp

start proc
; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
    SysInit                                         ;Runtime initialization of the OOP model

    DbgClear
    DbgText "Tensors"

    _push xsi
    call Test1
    _pop xsi

    DbgText "terminado"    

    SysDone                                         ;Runtime finalization of the OOP model
    
    invoke ExitProcess,eax
    ret
start endp

; ¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤¤
end 