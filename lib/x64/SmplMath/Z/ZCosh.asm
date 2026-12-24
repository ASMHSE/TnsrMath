; #########################################################################
;
;                             ZCosh
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ;
  ;           cosh(Src) -> Dest  = 1/2 (e^(z) + e^(-z))
  ;
  ; This ZCosh function computes the hyperbolic cosine of the complex number
  ; Src1 and returns the result as a complex number at the specified
  ; destination (the FPU itself or a memory location), unless an invalid
  ; operation is detected or the definition of the parameters (with uID)
  ; is invalid.
  ;
  ; The source can be either in cartesian or polar coordinates. The result
  ; will be returned in the same coordinates.
  ;
  ; The source can be a complex number already on the FPU or from memory. If
  ; on the FPU, the REAL coefficient must be in the ST(0) register and the
  ; IMAGINARY coefficient in the ST(1) register. Memory variables must have
  ; the two coefficients at adjacent memory addresses, the REAL coefficient
  ; being at the lower address. All memory sources and destinations must
  ; have the same declared size as specified in the uID parameter.
  ;
  ; The source is not checked for validity. This is the programmer's
  ; responsibility. The programmer is also responsible to insure that all
  ; the FPU data registers necessary for performing the function are FREE.
  ;   If either Src1 or Src2 is on the FPU:  ST(4), ST(5), ST(6) and ST(7)
  ;    must be free
  ;   Otherwise: ST(2), ST(3), ST(4), ST(5), ST(6) and ST(7) must be free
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

    include ZLIB.inc

    .code

;#######################################################################

ZCosh proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local lpSrc1:XWORD, lpDest:XWORD
    
    Size_Z
    LoadSrc1_Z

      test  uID,Z_POLAR             ;polar coordinates?
      .if   !ZERO?
            invoke ZPtoC,SRC1_FPU or DEST_FPU     ;->cartesian
      .endif

                              ;a    b
      fld   st(1)             ;b    a     b
      fld   st(1)             ;a    b     a     b

;======
; e^(z)
;======
      invoke ZExp,SRC1_FPU or DEST_FPU
                              ;A    B     a     b

;======
; e^(-z)
;======
                              ;A    B     a     b
      fxch  st(2)             ;a    B     A     b
      fxch                    ;B    a     A     b
      fxch  st(3)             ;-b    a     A     B
      fchs                    ;b    a     A     B
      fxch                    ;a    -b    A     B
      fchs                    ;-a    -b    A     B
      invoke ZExp,SRC1_FPU or DEST_FPU
                              ;a    b    A     B

;===============
; e^(z) + e^(-z)
;===============
      faddp st(2),st          ;b    A+a     B
      faddp st(2),st          ;A+a     B+b

;=====================
; 1/2 (e^(z) + e^(-z))
;=====================
      fld1                    ;1    A+a     B+b
      fchs                    ;-1    A+a     B+b
      fxch                    ;A+a    -1    B+b
      fscale                  ;(A+a)/2    -1    B+b
      fxch  st(2)             ;B+b   -1   (A+a)/2
      fscale                  ;(B+b)/2   -1   (A+a)/2
      fstp  st(1)             ;(B+b)/2   (A+a)/2
      fxch                    ;(A+a)/2   (B+b)/2

      test  uID,Z_POLAR             ;polar coordinates?
      .if   !ZERO?
            invoke ZCtoP,SRC1_FPU or DEST_FPU     ;->polar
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
    
ZCosh endp

; #########################################################################

end
