; #########################################################################
;
;                             ZTan
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ;
  ;                     tan(Src) -> Dest
  ;  starting with cartesian coordinates
  ;   = sin(2a)/[cos(2a)+cosh(2b)] , sinh(2b)/[cos(2a)+cosh(2b)]
  ;              Note: (faster than sin/cos)
  ;
  ; This ZTan function computes the tangent of the complex number Src and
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
  ;   If either Src1 or Src2 is on the FPU:  ST(5), ST(6) and ST(7)
  ;    must be free
  ;   Otherwise: ST(3), ST(4), ST(5), ST(6) and ST(7) must be free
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

ZTan proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local  lpSrc1:XWORD, lpDest:XWORD
    
    Size_Z
    LoadSrc1_Z

    ; The exponential and addition functions will need cartesian coordinates

      test  uID,Z_POLAR             ;polar coordinates?
      .if   !ZERO?
            invoke ZPtoC,SRC1_FPU or DEST_FPU     ;->cartesian
      .endif

                        ;a    b
      fadd  st,st       ;2a   b
      fsincos           ;cos(2a)   sin(2a)    b
      fxch  st(2)       ;b    sin(2a)    cos(2a)

;=======
; e^(2b)
;=======
      fadd  st,st       ;2b    sin(2a)    cos(2a)
      fldl2e
      fmul              ;log2(e)*2b    sin(2a)    cos(2a)
      fld   st          ;log2(e)*2b    log2(e)*2b    sin(2a)    cos(2a)
      frndint           ;int[log2(e)*2b]    log2(e)*2b    sin(2a)    cos(2a)
      fxch              ;log2(e)*2b    int[log2(e)*2b]    sin(2a)    cos(2a)
      fsub  st,st(1)    ;mod   int[log2(e)*2b]    sin(2a)    cos(2a)
      f2xm1             ;2^mod-1   int[log2(e)*2b]    sin(2a)    cos(2a)
      fld1              ;1    2^mod-1   int[log2(e)*2b]    sin(2a)    cos(2a)
      fadd              ;2^mod   int[log2(e)*2b]    sin(2a)    cos(2a)
      fscale            ;e^2b   int[log2(e)*2b]    sin(2a)    cos(2a)
      fstp  st(1)       ;e^2b    sin(2a)    cos(2a)

;==================
; sinh(2b) cosh(2b)
;==================
      fld1              ;1     e^2b    sin(2a)    cos(2a)
      fdiv  st,st(1)    ;e^-2b  e^2b    sin(2a)    cos(2a)
      fld   st(1)       ;e^2b   e^-2b  e^2b    sin(2a)    cos(2a)
      fadd  st,st(1)    ;e^2b+e^-2b  e^-2b  e^2b    sin(2a)    cos(2a)
      fxch  st(2)       ;e^2b  e^-2b  e^2b+e^-2b    sin(2a)    cos(2a)
      fsubr             ;e^2b-e^-2b  e^2b+e^-2b    sin(2a)    cos(2a)
      fld1              ;1    e^b-e^-2b  e^b+e^-2b    sin(2a)    cos(2a)
      fchs              ;-1   e^b-e^-2b  e^b+e^-2b    sin(2a)    cos(2a)
      fxch              ;e^2b-e^-2b   -1  e^2b+e^-2b    sin(2a)    cos(2a)
      fscale            ;sinh(2b)   -1  e^b+e^-2b    sin(2a)    cos(2a)
      fxch  st(2)       ;e^2b+e^-2b   -1   sinh(2b)   sin(2a)    cos(2a)
      fscale            ;cosh(2b)   -1   sinh(2b)   sin(2a)    cos(2a)
      fstp  st(1)       ;cosh(2b)   sinh(2b)   sin(2a)    cos(2a)

;=========================================================
; sin(2a)/[cos(2a)+cosh(2b)] , sinh(2b)/[cos(2a)+cosh(2b)]
;=========================================================
      faddp st(3),st    ;sinh(2b)   sin(2a)    [cos(2a)+cosh(2b)]
      fdiv  st,st(2)    ;sinh(2b)/[cos(2a)+cosh(2b)]   sin(2a)    [cos(2a)+cosh(2b)]
      fxch  st(2)       ;[cos(2a)+cosh(2b)]    sin(2a)   sinh(2b)/[cos(2a)+cosh(2b)]
      fdiv              ;sin(2a)/[cos(2a)+cosh(2b)]   sinh(2b)/[cos(2a)+cosh(2b)]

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
    
ZTan endp

; #########################################################################

end
