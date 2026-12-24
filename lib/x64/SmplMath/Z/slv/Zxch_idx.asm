; #########################################################################
;
;                             ZSub
;
;##########################################################################

  ; -----------------------------------------------------------------------
  ; This procedure was writes by Héctor S. Enrique, April 2023 
  ; -----------------------------------------------------------------------

    include ..\ZLIB.inc

    .code

;###########################################################################

ZXch_idx proc public USES _ecx 
    local var1:Z_NUM, var2:Z_NUM 
    local _rcx:xword

    mov _rcx, xcx
    mov zPass2Reg, 0
    load_z var1, xcx
    load_z var2, zPass2Reg
    mov xcx, _rcx
    store_z var2, xcx
    mov zPass2Reg, 0
    store_z var1, zPass2Reg

    ret
ZXch_idx endp

; #########################################################################

end
