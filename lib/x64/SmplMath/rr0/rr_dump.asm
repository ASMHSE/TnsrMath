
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

    rr_szCopy proto :qword,:qword
    sprintf proto :qword,:qword,:vararg
    rr_szCatStr proto :qword,:qword

SmplMath SEGMENT PUBLIC 'CODE'

rr_dump proc pstr : qword
    local _this : rr
    local buffer[32]:byte
    
    pop_rr _this
    
    invoke rr_szCopy, addr vcfloat0, pstr
    invoke sprintf, addr buffer, addr vcfloat1, _this.hi
    invoke rr_szCatStr, pstr, addr buffer
    invoke rr_szCatStr, pstr, addr vcfloat2
    invoke sprintf, addr buffer, addr vcfloat1, _this.lo
    invoke rr_szCatStr, pstr, addr buffer
    invoke rr_szCatStr, pstr, addr vcfloat3
    ret
rr_dump endp

SmplMath ENDS
end
