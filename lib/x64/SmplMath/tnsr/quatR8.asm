;/************************************************************
; * This file is an extension of the TnsrMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2019-2027                   *
; *                                                          *
; *          https://github.com/ASMHSE/TnsrMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/

include tnsr_lib.inc

.code
dotquatPP_R8 proc uses xsi xdi xbx p1:POINTER, p2:POINTER, p3:POINTER
    mov  xsi, p1
    mov  xsi, [xsi+28]
    mov  xdi, p2
    mov  xdi, [xdi+28]
    mov  xbx, p3
    add  xbx, 12
    fSlv8 Real8 ptr [xbx] = real8 ptr [xsi]*real8 ptr [xdi] \
                            - real8 ptr [xsi+8]*real8 ptr [xdi+8] \
                            - real8 ptr [xsi+16]*real8 ptr [xdi+16] \
                            - real8 ptr [xsi+24]*real8 ptr [xdi+24] 
    ret
dotquatPP_R8 endp
dotquatSR_R8 proc uses xsi xdi xbx p1:POINTER, p2:POINTER, p3:POINTER
    mov  xsi, p1
    mov  xsi, [xsi+28]
    mov  xdi, p2
    mov  xdi, [xdi+28]
    mov  xbx, p3
    add  xbx, 12
    fSlv8 Real8 ptr [xbx] = - real8 ptr [xsi]*real8 ptr [xdi] \
                            + real8 ptr [xsi+8]*real8 ptr [xdi+8] \
                            + real8 ptr [xsi+16]*real8 ptr [xdi+16] \
                            + real8 ptr [xsi+24]*real8 ptr [xdi+24] 
    ret
dotquatSR_R8 endp
dotquat_R8 proc uses xsi xdi xbx p1:POINTER, p2:POINTER, p3:POINTER
    mov  xsi, p1
    mov  xsi, [xsi+28]
    mov  xdi, p2
    mov  xdi, [xdi+28]
    mov  xbx, p3
    add  xbx, 12
    fSlv8 Real8 ptr [xbx] = real8 ptr [xsi]*real8 ptr [xdi] \
                            + real8 ptr [xsi+8]*real8 ptr [xdi+8] \
                            + real8 ptr [xsi+16]*real8 ptr [xdi+16] \
                            + real8 ptr [xsi+24]*real8 ptr [xdi+24] 
    ret
dotquat_R8 endp
end