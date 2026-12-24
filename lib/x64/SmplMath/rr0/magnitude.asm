
;/************************************************************
; * This file is an extension of the TnsrMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2020-2027                   *
; *                                                          *
; *          https://github.com/ASMHSE/TnsrMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/

include SmplMathLib.inc
include ..\..\..\..\math.inc
fSlvSelectBackEnd FPU

SmplMath SEGMENT PUBLIC 'CODE'

    ; Determines the decimal magnitude of a number. The magnitude is the
    ; exponent of the greatest power of 10 which is less than or equal to the
    ; number.
    ; 
    ; @param x
    ;            the number to find the magnitude of
    ; @return the decimal magnitude of x

magnitude proc  x : real8
    local xAbs : real8, xLog10 : real8, xApprox : real8
    local xMag : qword, r8temp:real8
    local fSlvTLS()
    
    fSlv8 xAbs = abs(x)
    fSlv8 xLog10 = log(xAbs)
    fSlv  xMag = trunc(xLog10)
    ; Since log computation is inexact, there may be an off-by-one error in
    ; the computed magnitude. Following tests that magnitude is correct,
    ; and adjusts it if not
    fSlv8 xApprox = fpu_const_r8_TEN ^ xMag
    fSlv8 r8temp = xApprox * fpu_const_r8_TEN
    @if r8temp fLE xAbs
        inc xMag
    @endif
    return xMag
magnitude endp

SmplMath ENDS

end
