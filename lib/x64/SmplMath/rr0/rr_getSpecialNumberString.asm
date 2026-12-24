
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

    szCopy proto :qword,:qword
    sprintf proto :qword,:qword,:vararg
    szCatStr proto :qword,:qword

SmplMath SEGMENT PUBLIC 'CODE'

    ; Returns the string for _this value if it has a known representation. (E.g.
    ; NaN or 0.0)
    ; 
    ; @return the string for _this special number
    ; @return null if the number is not a special number

rr_getSpecialNumberString proc
    local _this : rr
    
    pop_rr _this

    call_rr _this, isZero
    .if rax == 1
        lea rax, rr_zerozero$
        ret
    .endif
    call_rr _this, isNaN
    .if rax == 1
        lea rax,rr_nan$
        ret
    .endif
    return NULL
rr_getSpecialNumberString endp

SmplMath ENDS
end
