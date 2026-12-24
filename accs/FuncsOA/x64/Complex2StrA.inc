complex2str proc uses xbx xbuffer: POINTER, pznumber: POINTER
    local lreal8:real8
    
    
    
    
        m2m $$CHR ptr [DstReg], "(", eax
        add DstReg, sizeof($$CHR)
        mov xbx, pznumber
        fld qword ptr [xbx]
        if TARGET_STR_TYPE eq STR_TYPE_ANSI
          invoke St0ToStrA, DstReg, 0, @CatStr(<0>, @SubStr(<%$$WF_ReplType>, 2, 1), <h>), f_NOR
          fUnload
          invoke StrSizeA, DstReg
        else
          invoke St0ToStrW, DstReg, 0, @CatStr(<0>, @SubStr(<%$$WF_ReplType>, 2, 1), <h>), f_NOR
          fUnload
          invoke StrSizeW, DstReg
        endif
        mov ecx, dword ptr [DstReg+4]
        lea DstReg, [DstReg + xax - sizeof($$CHR)]
        mov eax, 80000000h
        and ecx, eax
    ;conout lf, hex$(ecx), lf
    @if ecx eq 0
        m2m $$CHR ptr [DstReg], "+", eax
        add DstReg, sizeof($$CHR)
    @endif

        fld qword ptr [xbx+8]
        if TARGET_STR_TYPE eq STR_TYPE_ANSI
          invoke St0ToStrA, DstReg, 0, @CatStr(<0>, @SubStr(<%$$WF_ReplType>, 2, 1), <h>), f_NOR
          fUnload
          invoke StrSizeA, DstReg
        else
          invoke St0ToStrW, DstReg, 0, @CatStr(<0>, @SubStr(<%$$WF_ReplType>, 2, 1), <h>), f_NOR
          fUnload
          invoke StrSizeW, DstReg
        endif
        lea DstReg, [DstReg + xax - sizeof($$CHR)]
        m2m $$CHR ptr [DstReg], "i", eax
        add DstReg, sizeof($$CHR)
        m2m $$CHR ptr [DstReg], ")", eax
        add DstReg, sizeof($$CHR)
    ret
complex endp

