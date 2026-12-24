; #########################################################################
;
;                             ZAcos
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ;
  ;      acos(Src) -> Dest   = -i * ln(z + i*sqrt(1-z*z))
  ;
  ; This ZAcos function computes the arccos of the complex number Src and
  ; returns the result as a complex number at the specified destination
  ; (the FPU itself or a memory location), unless an invalid operation is
  ; detected or the definition of the parameters (with uID) is invalid.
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

ZAcos proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local lpSrc1:XWORD, lpDest:XWORD
    
    Size_Z
    LoadSrc1_Z

; The addition and subtraction functions will need cartesian coordinates

      test  uID,Z_POLAR             ;polar coordinates?
      .if   !ZERO?
            invoke ZPtoC,SRC1_FPU or DEST_FPU     ;->cartesian
      .endif

; Make a copy of the source
                              ;a    b
      fld   st(1)             ;b    a     b
      fld   st(1)             ;a    b     a     b

;==========
; z*z = z*z
;==========
      fmul  st,st             ;a^2    b     a     b
      fxch                    ;b     a^2    a     b
      fmul  st,st             ;b^2     a^2    a     b
      fsub                    ;(a^2-b^2)    a     b
      fld   st(1)             ;a    (a^2-b^2)    a     b
      fmul  st,st(3)          ;a*b   (a^2-b^2)    a     b
      fadd  st,st             ;2a*b   (a^2-b^2)    a     b
      fchs                    ;-2a*b   (a^2-b^2)    a     b
      fxch                    ;(a^2-b^2)   -2a*b   a     b

;============
; sqrt(1-z*z) ->z1(a,b)
;============
      fld1                    ;1    (a^2-b^2)    -2a*b   a     b
      fsubr                   ;1-(a^2-b^2)    -2a*b   a     b
      invoke ZSqrt,SRC1_FPU or DEST_FPU

;==============
; i*sqrt(1-z*z)
;==============
                              ;z1a  z1b   a     b
      fxch                    ;z1b  z1a*i   a     b
      fchs                    ;z1b*i  z1a*i   a     b

;====================
; (z + i*sqrt(1-z*z))
;====================
      faddp st(2),st          ;z1a*i   a+z1b*i     b
      faddp st(2),st          ;a+z1b*i     b+za*i

;===============================================
; ln(r) , t  (must start with polar coordinates)
;===============================================
      invoke ZCtoP,SRC1_FPU or DEST_FPU
                              ;r    t
      fldln2                  ;ln(2)   r    t
      fxch                    ;r    ln(2)   t
      fyl2x                   ;ln(r)    t

;================================
; ends with cartesian coordinates
;
; -i * ln(z + i*sqrt(1-z*z))
;================================
                              ;a     b
      fchs                    ;a*(-i)     b
      fxch                    ;b*(-i)     a*(-i)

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
    
ZAcos endp

; #########################################################################

end
