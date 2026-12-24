; #########################################################################
;
;                             ZCtoP
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was written by Raymond Filiatreault, February 2005
  ;
  ;         Src (Cartesian <a,b>) -> (Polar <r,t>) -> Dest
  ;               r=sqrt(a*a+b*b) , t=atan(b/a)
  ;
  ; This ZCtoP function converts the cartesian coordonates of the complex
  ; numbers Src to polar coordinates and returns the result as a complex
  ; number at the specified destination (the FPU itself or a memory
  ; location), unless an invalid operation is detected or the definition of
  ; the parameters (with uID) is invalid.
  ;
  ; The source can be a complex number already on the FPU or from memory. If
  ; on the FPU, the REAL coefficient must be in the ST(0) register and the
  ; IMAGINARY coefficient in the ST(1) register. Memory variables must have
  ; the two coefficients at adjacent memory addresses, the REAL coefficient
  ; being at the lower address. All memory sources and destinations must
  ; have the same declared size as specified in the uID parameter.
  ;
  ; The sources is not checked for validity. This is the programmer's
  ; responsibility. The programmer is also responsible to insure that all
  ; the FPU data registers necessary for performing the function are FREE.
  ;   If Src1 is on the FPU:  ST(6) and ST(7) must be free
  ;   Otherwise: ST(4), ST(5), ST(6) and ST(7) must be free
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
align ALIGN_CODE
;#######################################################################

ZCtoP proc public USES _ecx uID:DWORD
        
;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    local lpSrc1:XWORD, lpDest:XWORD

    Size_Z
    LoadSrc1_Z

;==============================
; r=sqrt(a*a+b*b) , t=atan(b/a)
;==============================
                              ;a    b
      fld   st                ;a    a    b
      fmul  st,st             ;a*a    a    b
      fxch  st(2)             ;b    a     a*a
      fld   st                ;b    b    a     a*a
      fmul  st,st             ;b*b    b    a     a*a
      fxch  st(2)             ;a    b     b*b    a*a
      fpatan                  ;atan(b/a)  b*b    a*a
      fxch  st(2)             ;a*a  b*b   atan(b/a)
      fadd                    ;(a*a+b*b)   atan(b/a)
      fsqrt                   ;sqrt(a*a+b*b)   atan(b/a)
                              ;     r             t
      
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
    
ZCtoP endp

; #########################################################################

end
