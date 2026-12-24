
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

    ; Returns a string representation of _this number, in either standard or
    ; scientific notation. If the magnitude of the number is in the range [
    ; 10<sup>-3</sup>, 10<sup>8</sup> ] standard notation will be used.
    ; Otherwise, scientific notation will be used.
    ; 
    ; @return a string representation of _this number
rr_toString proc pbuff : qword
    local mag : qword
    local _this : rr
    pop_rr _this
    push_rr _this
    invoke magnitude, _this.hi
    mov mag, rax
    .if mag >= -3 && mag <= 20
        invoke rr_toStandardNotation, pbuff
    .else
        invoke rr_toSciNotation, pbuff
    .endif
    ret
rr_toString endp

SmplMath ENDS
end
