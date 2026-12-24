; #########################################################################
;
;                             ZDiv_rev
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; Zsub writed by Raymond Filiatreault, February 2005
  ; -----------------------------------------------------------------------
  ; This procedure was adapted by Héctor S. Enrique, April 2023
  ; -----------------------------------------------------------------------
  ;                     Src2/Src1 -> Dest
  ; with polar coords      = (r2/r1) , (t2 - t1)
  ; with cartesian coords  = (a2*a1+b2*b1)/(a1*a1+b1*b1) , (b2*a1-a2*b1)/(a1*a1+b1*b1)
  ;
  ; This ZDiv function divides the complex numbers Src1 by the complex
  ; number Src2 with the FPU and returns the result as a complex number at
  ; the specified destination (the FPU itself or a memory location), unless
  ; an invalid operation is detected or the definition of the parameters
  ; (with uID) is invalid.
  ;
  ; The source can be either in cartesian or polar coordinates. The result
  ; will be returned in the same coordinates.
  ;
  ; Either of the two sources can be a complex number already on the FPU
  ; itself or from memory. If on the FPU, the REAL coefficient must be in
  ; the ST(0) register and the IMAGINARY coefficient in the ST(1) register.
  ; Memory variables must have the two coefficients at adjacent memory
  ; addresses, the REAL coefficient being at the lower address. All memory
  ; sources and destinations must have the same declared size as specified
  ; in the uID parameter.
  ;
  ; None of the sources are checked for validity. This is the programmer's
  ; responsibility. The programmer is also responsible to insure that all
  ; the FPU data registers necessary for performing the function are FREE.
  ;   If either Src1 or Src2 is on the FPU:  ST(3), ST(4), ST(5), ST(6)
  ;    and ST(7) must be free
  ;   If both sources are on the FPU:  ST(5), ST(6) and ST(7) must be free
  ;   Otherwise: ST(1), ST(2), ST(3), ST(4), ST(5), ST(6) and ST(7) must be
  ;    free
  ; Three fewer registers need to be free if sources are in polar coordinates
  ;
  ; Only EAX is used to return error (0) or success (!0). All other CPU
  ; registers are preserved.
  ;
  ; If a valid operand size is present in the uID, any source data on the
  ; FPU will be modified; otherwise, if an invalid operand size is present
  ; in the uID, all FPU registers are preserved and the location of the
  ; destination is not altered.
  ;
  ; If an invalid operation is detected, the modified data would be
  ; considered useless and the top two registers would be popped; also, if
  ; a memory location is specified as the destination, it would not be
  ; modified.
  ;
  ; -----------------------------------------------------------------------

    include ..\ZLIB.inc

    .code

;###########################################################################

ZDiv_rev proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local  lpSrc1:XWORD, lpSrc2:XWORD, lpDest:XWORD
    
    Size_Z

   @@:
    test  uID,SRC12_FPU            ;check if both Src on FPU
    .if !ZERO?
                      fxch  st(2)       ;real2   imag1    real1    imag2
                  fxch              ;imag1   real2    real1    imag2
                  fxch  st(3)       ;imag2   real2    real1    imag1
                  fxch              ;real2   imag2    real1    imag1
    
    .else    

      test  uID,SRC2_FPU            ;check if Src1 in on FPU
      .if   ZERO?                   ;Src1 not on FPU
            z_pop_d lpSrc2
            mov   xax,lpSrc2
            .if   __ecx == 4
                  fld   dword ptr [xax+_ecx]     ;imag1
                  fld   dword ptr [xax]         ;real1   imag1
            .elseif __ecx == 8
                  fld   qword ptr [xax+_ecx]
                  fld   qword ptr [xax]
            .elseif __ecx == 10
                  fld   tbyte ptr [xax+_ecx]
                  fld   tbyte ptr [xax]
            .endif
      .endif

      test  uID,SRC1_FPU            ;check if Src2 in on FPU
      .if   ZERO?                   ;Src2 not on FPU
            z_pop_d lpSrc1
            mov   xax,lpSrc1
            .if   __ecx == 4
                  fld   dword ptr [xax+_ecx]     ;imag2   real1   imag1
                  fld   dword ptr [xax]         ;real2   imag2   real1   imag1
            .elseif __ecx == 8
                  fld   qword ptr [xax+_ecx]
                  fld   qword ptr [xax]
            .else
                  fld   tbyte ptr [xax+_ecx]
                  fld   tbyte ptr [xax]
            .endif
      .else                         ;Src2 was on FPU before loading Src1
            test  uID,SRC2_FPU
            .if   !ZERO?                   ;Src1 also on FPU, make copy
                  fld   st(1)       ;imag2   real1   imag1
                  fld   st(1)       ;real2   imag2   real1   imag1
            .else             ;inverse them
                                    ;real1   imag1    real2    imag2
            .endif
      .endif

    .endif
      test  uID,Z_POLAR             ;polar coordinates?
      .if   ZERO?
;==========================================================
; (a1*a2+b1*b2)/(a2*a2+b2*b2) , (b1*a2-a1*b2)/(a2*a2+b2*b2)
;==========================================================
                              ;a2   b2    a1   b1
            fld   st(1)       ;b2   a2   b2    a1   b1
            fmul  st,st       ;b2*b2   a2   b2    a1   b1
            fld   st(1)       ;a2   b2*b2   a2   b2    a1   b1
            fmul  st,st       ;a2*a2   b2*b2   a2   b2    a1   b1
            fadd              ;(a2*a2+b2*b2)   a2   b2    a1   b1
            fxch  st(4)       ;b1   a2   b2    a1   (a2*a2+b2*b2)
            fld   st          ;b1   b1   a2   b2    a1   (a2*a2+b2*b2)
            fmul  st,st(3)    ;b1*b2   b1   a2   b2    a1   (a2*a2+b2*b2)
            fld   st(2)       ;a2   b1*b2   b1   a2   b2    a1   (a2*a2+b2*b2)
            fmul  st,st(5)    ;a1*a2   b1*b2   b1   a2   b2    a1   (a2*a2+b2*b2)
            fadd              ;a1*a2+b1*b2   b1   a2   b2    a1   (a2*a2+b2*b2)
            fxch  st(4)       ;a1   b1   a2   b2    a1*a2+b1*b2   (a2*a2+b2*b2)
            fmulp st(3),st    ;b1   a2   a1*b2    a1*a2+b1*b2   (a2*a2+b2*b2)
            fmul              ;b1*a2   a1*b2    a1*a2+b1*b2   (a2*a2+b2*b2)
            fsubr             ;b1*a2-a1*b2    a1*a2+b1*b2   (a2*a2+b2*b2)
            fxch  st(2)       ;(a2*a2+b2*b2)   (a2*a1+b2*b1)   (b1*a2-a1*b2)
            fdiv  st(2),st    ;(a2*a2+b2*b2)   (a2*a1+b2*b1)   (b1*a2-a1*b2)/(a2*a2+b2*b2)
            fdiv              ;(a2*a1+b2*b1)/(a2*a2+b2*b2)   (b1*a2-a1*b2)/(a2*a2+b2*b2)

     .else
;=====================
;  (r1/r2) , (t1 - t2)
;=====================

            fdivp st(2),st    ;t2    r1/r2   t1
            fsubp st(2),st    ;r1/r2   t1-t2
        CheckPolar_Z
    .endif

      fstsw ax                      ;get exception flags
      fwait
      shr   al,1                    ;test for invalid operation
      .if   CARRY?                  ;indicates invalid operation
            fstp  st                ;pop top register
            fstp  st                ;pop second register
            xor   eax,eax           ;error return code
            ret
      .endif

    StoreDest_Z
    or    al,1                    ;to insure EAX!=0
    ret
    
ZDiv_rev endp

; #########################################################################

end
 
