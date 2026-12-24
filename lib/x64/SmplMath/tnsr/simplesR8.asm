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

    ;letters textequ <R8>    

.code
    tensorscalar macro letters,operation
        tnsr_scalar&operation&_&letters proc uses xsi xdi xbx p1:POINTER, p2:POINTER, p3:POINTER
            local i : dword
            local s2: REAL8
            
            mov   xsi, p1
            mov   ecx, dword ptr [xsi+8]
            tensor_shr letters,ecx
            ;shr ecx, 3
            mov   i, ecx
            mtx_data xsi
            
            mov   xax, p2
            add   xax, 12
            fld   REAL8 ptr [xax]
            fstp  s2        
            
            mov   xdi, p3
            add   xdi, xax
            mov   xdi, POINTER ptr [xdi]
    
            mov   ecx, i
            mov   eax, 0
          @@:
            fld   real8 ptr [xsi+xax]
            ifidn <operation>,<sub>
                fsub  s2
            elseifidn <operation>,<sum>
                fadd  s2
            elseifidn <operation>,<mul>
                fmul  s2
            endif                            
            fstp  real8 ptr [xdi+xax]
            tensor_add letters, eax
            ;add   eax, 8
            dec   ecx
            jnz   @B
    
            ret
        tnsr_scalar&operation&_&letters endp
    endm

    tensorslfscalar macro letters,operation
        tnsr_slfscalar&operation&_&letters proc uses xsi xbx p1:POINTER, p2:POINTER
            local i : dword
            local s2: REAL8
            
            mov   xsi, p1
            mov   ecx, dword ptr [xsi+8]
            tensor_shr letters,ecx
            ;shr   ecx, 3
            mov   i, ecx
            mtx_data xsi
            
            mov   xax, p2
            add   xax, 12
            fld   REAL8 ptr [xax]
            fstp  s2        
    
            mov   ecx, i
            mov   eax, 0
          @@:
            fld   real8 ptr [xsi+xax]
            ifidn <operation>,<sub>
                fsub  s2
            elseifidn <operation>,<sum>
                fadd  s2
            elseifidn <operation>,<mul>
                fmul  s2
            endif                            
            fstp  real8 ptr [xsi+xax]
            tensor_add letters,eax
            ;add   eax, 8
            dec   ecx
            jnz   @B
    
            ret
        tnsr_slfscalar&operation&_&letters endp
    endm
    
tensorscalar R8,sub
tensorscalar R8,sum
tensorscalar R8,mul
tensorslfscalar R8,sub
tensorslfscalar R8,sum
tensorslfscalar R8,mul
    
    tensorelem macro letters,operation
        tnsr_elem&operation&_&letters proc uses xsi xdi xbx p1:POINTER, p2:POINTER, p3:POINTER
            local i : dword

            mov   xsi, p1
            mov   ecx, dword ptr [xsi+8]
            tensor_shr letters,ecx
            ;shr ecx, 3
            mov   i, ecx
            mtx_data xsi        
            
            mov   xbx, p2
            add   xbx, xax
            mov   xbx, POINTER ptr [xbx]
    
            mov   xdi, p3
            add   xdi, xax
            mov   xdi, POINTER ptr [xdi]
    
            mov   ecx, i
            mov   eax, 0
          @@:
            fld   real8 ptr [xsi+xax]
            ifidn <operation>,<sub>
                fsub  real8 ptr [xbx+xax]
            elseifidn <operation>,<sum>
                fadd  real8 ptr [xbx+xax]
            elseifidn <operation>,<mul>
                fmul  real8 ptr [xbx+xax]
            endif                            
            fstp  real8 ptr [xdi+xax]
            tensor_add letters,eax
            ;add   eax, 8
            dec   ecx
            jnz   @B

            ret
        tnsr_elem&operation&_&letters endp
    endm
    tensorslfelem macro letters,operation
        tnsr_slfelem&operation&_&letters proc uses xsi xbx p1:POINTER, p2:POINTER
            local i : dword
    
            mov   xsi, p1
            mov   ecx, dword ptr [xsi+8]
            tensor_shr letters,ecx
            ;shr ecx, 3
            mov   i, ecx
            mtx_data xsi        
            
            mov   xbx, p2
            add   xbx, xax
            mov   xbx, POINTER ptr [xbx]

            mov   ecx, i
            mov   eax, 0
          @@:
            fld   real8 ptr [xsi+xax]
            ifidn <operation>,<sub>
                fsub  real8 ptr [xbx+xax]
            elseifidn <operation>,<sum>
                fadd  real8 ptr [xbx+xax]
            elseifidn <operation>,<mul>
                fmul  real8 ptr [xbx+xax]
            endif                            
            fstp  real8 ptr [xsi+xax]
            
            tensor_add letters,eax
            ;add   eax, 8
            dec   ecx
            jnz   @B
    
            ret
        tnsr_slfelem&operation&_&letters endp
    endm
    
tensorelem R8, sub
tensorelem R8, sum
tensorelem R8, mul

tensorslfelem R8, sub
tensorslfelem R8, sum
tensorslfelem R8, mul

    tensorsca macro letters,operation
        tnsr_sca&operation&_&letters proc p1:POINTER, p2:POINTER, p3:POINTER
            
            mov   xcx, p1
            add   xcx, 12
            fld   REAL8 ptr [xcx]
                    
            mov   xax, p2
            add   xax, 12
            ifidn <operation>,<sub>
                fsub  real8 ptr [xax]
            elseifidn <operation>,<sum>
                fadd  real8 ptr [xax]
            elseifidn <operation>,<mul>
                fmul  real8 ptr [xax]
            endif                            
           
            mov   xcx, p3
            add   xcx, 12
            fstp  real8 ptr [xcx]
    
        ret
        tnsr_sca&operation&_&letters endp
    endm
    tensorslfsca macro letters,operation
        tnsr_slfsca&operation&_&letters proc p1:POINTER, p2:POINTER
           
            mov   xcx, p1
            add   xcx, 12
            fld   REAL8 ptr [xcx]
                    
            mov   xax, p2
            add   xax, 12
            ifidn <operation>,<sub>
                fsub  real8 ptr [xax]
            elseifidn <operation>,<sum>
                fadd  real8 ptr [xax]
            elseifidn <operation>,<mul>
                fmul  real8 ptr [xax]
            endif                            
            fstp real8 ptr [xcx]    
            ret
        tnsr_slfsca&operation&_&letters endp
    endm
    
tensorsca R8,sub
tensorsca R8,sum
tensorsca R8,mul
tensorslfsca R8,sub
tensorslfsca R8,sum
tensorslfsca R8,mul


tensorcopy macro letters
    tnsr_copy_&letters proc uses xsi xbx p1:POINTER, p2:POINTER
        local i : dword

        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        tensor_shr letters,ecx
        ;shr   ecx, 3
        mov   i, ecx
        mtx_data xsi        
        
        mov   xbx, p2
        add   xbx, xax
        mov   xbx, POINTER ptr [xbx]
        
        mov   ecx, i
        mov   eax, 0
      @@:
        fld   real8 ptr [xsi+xax]
        fstp  real8 ptr [xbx+xax]
        tensor_add letters,eax
        ;add   eax, 8
        dec   ecx
        jnz   @B

        ret
    tnsr_copy_&letters endp
    endm

tensorcopy R8

    tensorall macro letters
    tnsr_all_&letters proc uses xsi p1:POINTER, n1:Real8
        local i : dword
        ;DbgText "tnsr_all_&letters"    
        mov   xsi, p1
        mov   ecx, dword ptr [xsi+8]
        ;DbgDec ecx
        ;int 3
        tensor_shr letters,ecx
        ;shr   ecx, 3
        mov   i, ecx
        mtx_data xsi
        
        mov   ecx, i        
	 fld   n1
      @@:
        fst   real8 ptr [xsi]
        tensor_add letters,xsi
        ;add xsi, 8
        dec   ecx
        jnz   @B
        fstp  st   
        ret
    tnsr_all_&letters endp
    endm

tensorall R8    


end
