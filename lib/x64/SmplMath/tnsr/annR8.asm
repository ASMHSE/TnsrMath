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

include tnsr_lib.inc

    thefunction macro activname
        ifidn <activname>,<logistic>
            fSlv8 =  1 / (1 + exp(-1 * st0)) {stck:1} 
            ;fSlv8 =  1 / (1 + exp(-1 * real8 ptr [xsi+xax]))
        elseifidn <activname>,<tanh>
            fSlv8 = (exp(st0)-exp(-1*st0))/(exp(st0)+exp(-1*st0))  {stck:1}
        elseifidn <activname>,<hardswish>
            fcom menostres
            fstsw ax
            .if (ah & FP_LESSTHAN)
                fldz                
                jmp @HSwish0
            .endif
            fcom tres
            fstsw ax
            .if (ah & FP_LESSTHAN)
			    fld   st
			    fld   st
			    fadd  tres
			    fmul 
			    fdiv seis 
                jmp @HSwish0
            .endif
            fld   st
          @HSwish0:

        elseifidn <activname>,<relu>
            fcom  zero
            fstsw ax
            .if (ah & FP_LESSTHAN)
                fldz                
            .else
                fld   st    
            .endif
          @Relu0:
        endif
    endm

    thefunctionderiv macro activname
        ifidn <activname>,<logistic>
            fSlv8 =  st0 * (1 - st0) {stck:1} 
            ;fSlv8 =  real8 ptr [xsi+xax] * (1 - real8 ptr [xsi+xax])
            
        elseifidn <activname>,<tanh>
            fSlv8 = 1-((exp(st0)-exp(-1*st0))/(exp(st0)+exp(-1*st0)))^2  {stck:1}

        elseifidn <activname>,<hardswish>
            fcom menostres
            fstsw ax
            .if (ah & FP_LESSTHAN)
                fldz                
                jmp @HSwish0d
            .endif
            fcom tres
            fstsw ax
            .if (ah & FP_LESSTHAN)
			    fld   st
			    fmul  dos
			    fadd  tres
			    fdiv seis 
                jmp @HSwish0d
            .endif
            fld1
          @HSwish0d:
        elseifidn <activname>,<relu>
            fcom zero
            fstsw ax
            .if (ah & FP_LESSTHAN)
                fldz                
            .elseif (ah & FP_EQUALTO)
                fldz                
            .else
                fld1
            .endif
        endif
    endm

tensorslffunction macro letters,activname
    tnsr_slfscalar&activname,<_>,&letters proc uses xsi p1:POINTER
            local i : dword
            local s2: REAL8
            
            mov   xsi, p1
            mov   ecx, dword ptr [xsi+8]
            tensor_shr letters&,ecx
            mov   i, ecx
            mtx_data xsi
            
            mov   ecx, i
            mov   eax, 0
          @@:
            fld   real8 ptr [xsi+xax]
            thefunction &activname
            fstp  real8 ptr [xsi+xax]
            fstp st
            tensor_add letters&,eax
            ;add   eax, 8
            dec   ecx
            jnz   @B
        ret
    tnsr_slfscalar&activname,<_>,&letters endp

    tnsr_slfscalar&activname,<_deriv_>,&letters proc uses xsi p1:POINTER
            local i : dword
            local s2: REAL8
            
            mov   xsi, p1
            mov   ecx, dword ptr [xsi+8]
            tensor_shr letters,ecx
            ;shr   ecx, 3
            mov   i, ecx
            mtx_data xsi
            
            mov   ecx, i
            mov   eax, 0
          @@:
            fld   real8 ptr [xsi+xax]
            thefunctionderiv &activname
            fstp  real8 ptr [xsi+xax]
            fstp st
            tensor_add letters,eax
            dec   ecx
            jnz   @B
        ret
    tnsr_slfscalar&activname,<_>,&letters endp
endm

tensorfunction macro letters, activname
    %tnsr_elem&activname&_&letters proc uses xsi xdi p1:POINTER, p2:POINTER
        local i : dword
        local s2: REAL8
        
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr &letters,ecx
        mov   i, ecx
        mtx_data xsi

        mov   xdi, p2
        add   xdi, xax
        mov   xdi, POINTER ptr [xdi]
        
        mov   ecx, i
        mov   eax, 0
        
      @@:
        fld   real8 ptr [xsi+xax]
        thefunction &activname
        fstp  real8 ptr [xdi+xax]
        fstp st
        tensor_add &letters,eax
        dec   ecx
        jnz   @B
        ret
    %tnsr_elem&activname&_&letters endp

    tnsr_elem&activname&_deriv_&letters proc uses xsi xdi p1:POINTER, p2:POINTER
        local i : dword
        local s2: REAL8
        
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr &letters,ecx
        mov   i, ecx
        mtx_data xsi

        mov   xdi, p2
        add   xdi, xax
        mov   xdi, POINTER ptr [xdi]
        
        mov   ecx, i
        mov   eax, 0
      @@:
        fld   real8 ptr [xsi+xax]
        thefunctionderiv &activname
        fstp  real8 ptr [xdi+xax]
        fstp st
        tensor_add &letters,eax
        dec   ecx
        jnz   @B
        ret
    tnsr_elem&activname&_deriv_&letters endp
    
    %tnsr_slfelem&activname&_&letters proc uses xsi p1:POINTER
        local i : dword
        local s2: REAL8
        
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        ;DbgDec ecx
        tensor_shr &letters,ecx
        mov   i, ecx
        mtx_data xsi

 
        mov   ecx, i
        mov   eax, 0
        ;int 3
      @@:
        fld   real8 ptr [xsi+xax]
        thefunction &activname
        fstp  real8 ptr [xsi+xax]
        fstp st
        tensor_add &letters,eax
        dec   ecx
        jnz   @B
        ret
    %tnsr_slfelem&activname&_&letters endp

    tnsr_slfelem&activname&_deriv_&letters proc uses xsi p1:POINTER
        local i : dword
        local s2: REAL8
        
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr &letters,ecx
        mov   i, ecx
        mtx_data xsi

        mov   ecx, i
        mov   eax, 0
      @@:
        fld   real8 ptr [xsi+xax]
        thefunctionderiv &activname
        fstp  real8 ptr [xsi+xax]
        fstp st
        tensor_add &letters,eax
        dec   ecx
        jnz   @B
        ret
    tnsr_slfelem&activname&_deriv_&letters endp

endm

.data
    zero    real8 0.0
    dos     real8 2.0
    tres    real8 3.0
    menostres    real8 -3.0
    seis    real8 6.0


.code
;tensorslffunction R8, logistic
;tensorslffunction R8, hardswish

% tensorfunction R8, logistic
% tensorfunction R8, hardswish
% tensorfunction R8, relu
% tensorfunction R8, tanh

.data
    cero5  REAL8 0.5
    cero25 REAL8 0.25
.code
    tensorinit macro letters
    tnsr_InitRandom_&letters proc uses xsi p1:POINTER
        local i : dword
        ;DbgText "tnsr_all_&letters"    
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr &letters,ecx
        mov   i, ecx
        mtx_data xsi
        
        mov   ecx, i        

      @@:
      
 ;       invoke Tiny_RandomF
 ;       fmul  cero5
;        fadd  cero25
        call  RNG_Real_Signed_Normal
 
        fstp   real8 ptr [xsi]
        ;DbgFloat real8 ptr [xsi]
        tensor_add &letters,xsi
        ;add xsi, 8
        dec   ecx
        jnz   @B
        ret
    tnsr_InitRandom_&letters endp

    tnsr_InitKaiming_&letters proc uses xsi p1:POINTER,unitsm:dword
        local i : dword, factor:REAL8
        fSlv8 factor = 2/unitsm 
        ;DbgText "tnsr_all_&letters"    
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr &letters&,ecx
        mov   i, ecx
        mtx_data xsi
        mov   ecx, i        

      @@:
	 call  RNG_Real_Unsigned_Normal
	 fmul  factor
        fstp  real8 ptr [xsi]
        tensor_add letters&,xsi
        dec   ecx
        jnz   @B
        ret
    tnsr_InitKaiming_&letters endp

    tnsr_InitXavier_&letters proc uses xsi p1:POINTER, iunits: dword, ounits:dword
        local i : dword, unitsm : dword
        local factor : real8
        
        mov   eax, iunits
        mov   ecx, ounits
        add   eax, ecx
        mov   unitsm, eax
        fSlv8 factor = (2/unitsm)^0.5 
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr letters,ecx
        mov   i, ecx
        mtx_data xsi
        mov   ecx, i        

      @@:
	 call RNG_Real_Signed_Normal
	 fmul  factor
        fstp  real8 ptr [xsi]
        tensor_add letters,xsi
        dec   ecx
        jnz   @B
        ret
    tnsr_InitXavier_&letters endp
    endm

%tensorinit R8

tnsr_setdistance proc uses xsi xdi mtnsr:POINTER
    local i :dword;, rank :dword
    mov   xsi, mtnsr
    mov   ecx, [xsi]
    dec   ecx
    mov   edi, 1
    ForLpN i, 0, ecx, eax
        shl   xax, 4
        mov   dword ptr [xsi+xax+24], edi
        xor   edx, edx
        mov   eax, dword ptr [xsi+xax+20]
        mul   edi
    NextN i
    ret
tnsr_setdistance endp
end
