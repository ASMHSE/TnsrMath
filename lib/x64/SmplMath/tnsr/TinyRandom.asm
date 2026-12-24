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
;
;       From RNG ObjAsm-C.1 
;
;--------------------------------------------------------------

include tnsr_lib.inc

    ; from ObjAsm-C.2 fMath.inc
    OAT_REGISTER      equ 0000000000010000b   ;Symbol is a register
    fldReg macro RegName:req
      if (opattr RegName) and OAT_REGISTER                  ;;is RegName a register?
        ??RegSize = type(RegName)
        if ??RegSize eq @WordSize
          push RegName
          fld XWORD ptr [xsp]
        else
          sub xsp, @WordSize
          mov [xsp], RegName
          if ??RegSize eq 4
            fld DWORD ptr [xsp]
          elseif ??RegSize eq 2
            fld WORD ptr [xsp]
          elseif ??RegSize eq 1
            fld BYTE ptr [xsp]
          endif
        endif
        add xsp, @WordSize
      else
        .err <fldReg - argument is not a register>
      endif
    endm

	Tiny_Random proto :DWORD
	.data
	    
	    TinyRNG_x   dd  0
	    TinyRNG_a   dd  100711433
	    TinyRNG_r   dd  99999999
	.code
;	invoke Tiny_Random, 10				;Returns a random number from 0-9 in eax
	Tiny_RandomF proc uses xax xdx
	   rdtsc
	   adc eax, edx
	   adc eax, TinyRNG_x
	   mul TinyRNG_a
	   adc eax, edx
	   mov TinyRNG_x, eax   
	   mul TinyRNG_r
	   push xdx
	   fild DWORD ptr [xsp]
	   fidiv TinyRNG_r
	   pop xdx
	   ret
	Tiny_RandomF endp
	

        RNG_Get macro
       	   rdtsc
		   adc eax, edx
		   adc eax, TinyRNG_x
		   mul TinyRNG_a
		   adc eax, edx
		   mov TinyRNG_x, eax   
		   mul TinyRNG_r
        endm	
	
    ;Return (on FPU) a random value in the range 0 thru +1.0
    RNG_Real_Unsigned_Normal proc uses xax xdx
        RNG_Get
	 and eax, 3FFFFFFFh        ;instead of 7FFFFFFFh
	 or eax, 3F800000h         ; fix the exponent to 1
	 fldReg eax
	 fld1
	 fsubp st(1), st(0)
        ret        
    RNG_Real_Unsigned_Normal endp

    ;Return (on FPU) a random value in the range -1.0 thru +1.0
    RNG_Real_Signed_Normal proc
        call RNG_Real_Unsigned_Normal
        call RNG_Real_Unsigned_Normal
        fsub
        ret        
    RNG_Real_Signed_Normal endp

    RNG_Real_Ranged proc fmin:REAL8,fmax:REAL8
        fld fmax
        fsub fmin
        call RNG_Real_Unsigned_Normal
        fmul
        fadd fmin
        ret
    RNG_Real_Ranged endp

    ; BoxMuller
    RNG_Real_Normal_Gauss proc
        local r1:real8, r2: real8
        call RNG_Real_Unsigned_Normal
        fstp r1
        call RNG_Real_Unsigned_Normal
        fstp r2
        fSlv8 = sqrt ( - 2.0 * log ( r1 ) ) * cos ( 2.0 * PI * r2 )
        ret
    RNG_Real_Normal_Gauss endp

end