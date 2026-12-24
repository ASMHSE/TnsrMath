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

    MaxRankS = 12*4  ; Maximun Rank * DWORD size storage

    fSlvSelectBackEnd FPU

 include infosR8.inc
   
        Store_Pointer macro loop_pointer
            lea   xax, &loop_pointer
            lea   xcx, puntero
            mov   edx, rankp
            mov   xword ptr [xcx+xdx*xword], xax
        endm
        Jmp_Pointer macro
            lea   xcx, puntero
            mov   edx, rankp
            mov   xax,[xcx+xdx*xword]
            ;DbgHex xax
            jmp   xax
        endm

        tensor_add macro letters, UsedReg
            ifidn <letters>,<R8>
                add   &UsedReg, 8
            elseifidn <letters>,<R4>
                add   &UsedReg, 4
            endif
        endm
        atensor_shl macro UsedReg
            shl   &UsedReg, 3

            if 0
            ifidn letters,<R8>
                shl   &UsedReg, 3
            elseifidn letters,<R4>
                shl   &UsedReg, 2
            endif
            endif
        endm
        tensor_shr macro letters, UsedReg
            ifidn <letters>,<R8>
                shr   &UsedReg, 3
            elseifidn <letters>,<R4>
                shr   &UsedReg, 2
            endif
        endm
        pointto macro rankx, number, MainReg
            mov   col_q, 0
            ForLpD q, 0, &rankx, ecx
                lea   xdx, active&number
                mov   eax, [xdx+xcx*4]
                ;DbgDec eax
                mov   xdx, plengths&number
                mov   ecx, [xdx+xcx*4]
                xor   edx, edx
                mul   ecx
                add   col_q, eax
            Next q
            mov   eax, col_q
            ;DbgDec col_q
            ;tensor_shl eax
            shl   eax, 3
            add   xax, &MainReg
        endm

		invoke_tR8 macro func1, args:VARARG
		    local sale
		    args2 textequ <>
		    for arg, <args>
		        ifidn <arg>, <show>
		            if NetShort eq 0
		                goto sale
		            endif
		        endif
		        args2 CATSTR args2,<,addr >,<arg>,<_tensor>
		    endm
		    ;%echo     invoke &func1&_R8 args2
		    invoke &func1&_R8 args2
		    :sale
		endm

		invoke_tR4 macro func1, args:VARARG
		    args2 textequ <>
		    for arg, <args>
		        args2 CATSTR args2,<,addr >,<arg>,<_tensor>
		    endm
		    ;%echo     invoke &func1&_R8 args2
		    invoke &func1&_R4 args2
		endm

        SetTensorNumber macro letters:req
            ifidn <letters>, <R8>
                $$TensorTypeOfNumber textequ <Real8>
            elseifidn <letters>, <R4>
                $$TensorTypeOfNumber textequ <Real4>
            elseifidn <letters>, <RR>
                $$TensorTypeOfNumber textequ <tipo>
            else
                .err Tensor type incorrect
            endif
            $$TensorTypeLetters textequ <&Letters>
        endm