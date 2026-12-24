; #########################################################################
;
;                             ZNeg
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ;
  ;                          0 - Src -> Dest
  ;           with polar coords      z = r , t+pi
  ;           with cartesian coords  z = -a , -b
  ;
  ; This ZNeg function computes the negative of the complex number Src
  ; and returns the result as a complex number at the specified destination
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
  ;   If Src1 is on the FPU:  no other register is needed
  ;   Otherwise: ST(6) and ST(7) must be free
  ; One more register needs to be free if source is in polar coordinates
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

ZNeg proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local  lpSrc1:XWORD, lpDest:XWORD

    Size_Z
    LoadSrc1_Z

      test  uID,Z_POLAR             ;polar coordinates?
      .if   ZERO?
;========
; -a , -b
;========
                              ; a    b
            fchs              ;-a    b
            fxch              ; b   -a
            fchs              ;-b   -a
            fxch              ;-a   -b

    .else
        ;===========
        ; r , t+/-pi
        ;===========
        CheckPolar_Z
            fldpi                   ;pi   r    t
            fxch  st(2)             ;t    r    pi
            push  xax               ;reserve space on CPU stack
          % fst   XWORD ptr[xsp]    ;get a copy in x-bit format
            pop   xax
            shl   xax,1             ;transfer the sign bit to the C flag
            .if   CARRY?            ;if negative
                  faddp st(2),st    ;r   t+pi
            .else                   ;if positive
                  fsubrp st(2),st   ;r   t-pi
            .endif
        CheckPolar_Z
    .endif

zneg1:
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
    
ZNeg endp

; #########################################################################

end
