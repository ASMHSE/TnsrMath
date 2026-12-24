; #########################################################################
;
;                             ZCos
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ; 
  ;                     cos(Src) -> Dest
  ;  with cartesian coordinates   = cos(a)*cosh(b) , -sin(a)*sinh(b)
  ;
  ; This ZCos function computes the cosine of the complex number Src and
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

ZCos proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local  lpSrc1:XWORD, lpDest:XWORD
    
    Size_Z
    LoadSrc1_Z

; The computation needs cartesian coordinates

      test  uID,Z_POLAR             ;polar coordinates?
      .if   !ZERO?
            invoke ZPtoC,SRC1_FPU or DEST_FPU     ;->cartesian
      .endif

;======
; e^(b)
;======
                        ;a    b
      fxch              ;b    a
      fldl2e            ;log2(e)    b     a
      fmul              ;log2(e)*b    a
      fld   st          ;log2(e)*b    log2(e)*b    a
      frndint           ;int[log2(e)*b]    log2(e)*b    a
      fxch              ;log2(e)*b    int[log2(e)*b]    a
      fsub  st,st(1)    ;mod   int[log2(e)*b]    a
      f2xm1             ;2^mod-1   int[log2(e)*b]    a
      fld1              ;1    2^mod-1   int[log2(e)*b]    a
      fadd              ;2^mod   int[log2(e)*b]    a
      fscale            ;->e^(b)
      fstp  st(1)       ;e^(b)    a
;======
; e^(-b)
;======
      fld1              ;1     e^(b)    a
      fdiv  st,st(1)    ;e^(-b)  e^(b)    a
;========
; cosh(b) = [e^(b)+e^(-b)]/2
;========
      fld   st(1)       ;e^(b)   e^(-b)  e^(b)    a
      fadd  st,st(1)    ;(e^(b)+e^(-b))  e^(-b)  e^(b)    a
      fld1              ;1    (e^(b)+e^(-b))  e^(-b)  e^(b)    a
      fchs              ;-1   (e^(b)+e^(-b))  e^(-b)  e^(b)    a
      fxch              ;(e^(b)+e^(-b)) -1  e^(-b)  e^(b)    a
      fscale            ;cosh(b)  -1  e^(-b)  e^(b)    a
;=========
; -sinh(b) = -[e^(b)-e^(-b)]/2
;=========
      fxch  st(3)       ;e^(b)  -1  e^(-b)   cosh(b)   a
      fsubrp st(2),st   ;-1  (e^(b)-e^(-b))   cosh(b)   a
      fxch              ;(e^(b)-e^(-b))   -1   cosh(b)   a
      fscale            ;sinh(b)    -1   cosh(b)   a
      fstp  st(1)       ;sinh(b)   cosh(b)   a
      fchs              ;-sinh(b)   cosh(b)   a
;===============================
; cos(a)*cosh(b) , -sin(a)*sinh(b)
;===============================
      fxch  st(2)       ;a    cosh(b)   -sinh(b)
      fsincos           ;cos(a)   sin(a)    cosh(b)   -sinh(b)
      fmulp st(2),st    ;sin(a)    cos(a)*cosh(b)   -sinh(b)
      fmulp st(2),st    ;cos(a)*cosh(b)   -sin(a)*sinh(b)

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
    
ZCos endp

; #########################################################################

end
