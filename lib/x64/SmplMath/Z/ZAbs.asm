; #########################################################################
;
;                             ZAbs
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ;
  ;                           1/Src -> Dest
  ;           with polar coords      z = r , 0
  ;           with cartesian coords  z = sqrt(a*a + b*b) , 0
  ;
  ; This ZAbs function computes the absolute value of the complex number
  ; Src and returns the result as a complex number at the specified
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
  ;   If Src1 is on the FPU:  no other register is needed
  ;   Otherwise: ST(6) and ST(7) must be free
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

ZAbs proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local  lpSrc1:XWORD, lpDest:XWORD
    
    Size_Z
    LoadSrc1_Z

      test  uID,Z_POLAR             ;polar coordinates?
      .if   ZERO?
;==================
; sqrt(a^2+b^2) , 0
;==================
                              ;a    b
            fmul  st,st       ;a^2   b
            fxch              ;b    a^2
            fmul  st,st       ;b^2  a^2
            fadd              ;a^2+b^2
            fsqrt             ;sqrt(a^2+b^2)
            fldz              ;0    sqrt(a^2+b^2)
            fxch              ;sqrt(a^2+b^2)   0

      .else
        ;======
        ; r , 0
        ;======
                          ;r   t
        fstp  st(1)       ;r
        fabs              ;r must always be positive
        fldz              ;0    r
        fxch              ;r    0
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
    
ZAbs endp

; #########################################################################

end
