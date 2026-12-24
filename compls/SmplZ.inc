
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


IFDEF __SMPLZ__
    ;.err <SmplRR: double inclusion of SmplRR.inc>
    z_glb_error = 1
ELSE
    __SMPLZ__ TEXTEQU <010001>
    z_glb_error = 0
ENDIF

IFNDEF OWORD_BYTE
    OWORD_BYTE typedef OWORD
ENDIF

unique_z_cntr = 0
maximum_z_cntr = 0
counter_z_cntr = 0

z_reset macro
    ifndef counter_z_cntr
        counter_z_cntr = 0
    else
        counter_z_cntr = counter_z_cntr + 1
    endif
endm

get_unique_zlbl macro name:req
    ifndef counter_z_cntr
       counter_z_cntr = 0
    endif
    unique_z_cntr = unique_z_cntr + 1
    EXITM @CatStr(<&name>,%unique_z_cntr,<@>,counter_z_cntr)
endm

get_last_zlbl macro name:req
    EXITM @CatStr(<&name>,%unique_z_cntr,<@>,counter_z_cntr)
endm

set_previous_zlbl macro
    unique_z_cntr = unique_z_cntr - 1
endm

@zTLS_warning macro
    %echo @FileCur: WARNING: code not thread save: line @CatStr(%@Line)
endm

fregTLS_cuz_line = -1
z_tls_cuz_used = 0
z_tls_name TEXTEQU <>
z_tls_cb = 0
z_tls_last TEXTEQU <>
z_tls_last_size = 0
z_tls_byte = 0
z_tls_alloc_line = 0

@z_TLS? macro
    IFB z_tls_name
        EXITM <0>
%    ELSEIFDEF z_tls_name
        EXITM <1>
    ENDIF
    EXITM <0>
endm


@zTLS_line_alloc macro _type:req

    IFB z_tls_name
        z_glb_error_msg TEXTEQU <[#CG17] thread local storage not initialized>
        z_glb_error = 1
        EXITM z_retval@error(_type)
%    ELSEIFNDEF z_tls_name
        z_glb_error_msg TEXTEQU <[#CG18] thread local storage not initialized>
        z_glb_error = 1
        EXITM z_retval@error(_type)
    ENDIF

    fsta_size = sizeof _type
    IFE fsta_size 
        z_glb_error_msg TEXTEQU <[#CG19] invalid type qualifier / type not supported by current back end: _type>
        z_glb_error = 1
           % .err z_glb_error_msg
        EXITM z_retval@error(_type)
    ENDIF
    IF fsta_size EQ 12
        fsta_align = 4
    ELSE
        fsta_align = fsta_size
    ENDIF
    IF fsta_align GT 16
        fsta_align = 16
    ENDIF

    IF ((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align))+fsta_size GT z_tls_cb
     
    %    .err <[#CG20] TLS: buffer to small - increase size at line @CatStr(%z_tls_alloc_line) : zTLS[,@CatStr(%((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align))+fsta_size)]>
        z_glb_error = 1
        z_tls_cuz_used = ((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align)) + fsta_size
        EXITM z_retval@error(_type)
    ENDIF
    fsta_var TEXTEQU <&_type ptr >,z_tls_name,<[>,%((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align)),<]>
    z_tls_cuz_used = ((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align)) + fsta_size
    EXITM fsta_var
endm

@zTLS_line_retrieve macro _type:req

    IFB z_tls_name
        z_glb_error_msg TEXTEQU <[#CG17] thread local storage not initialized>
        z_glb_error = 1
        EXITM z_retval@error(_type)
%    ELSEIFNDEF z_tls_name
        z_glb_error_msg TEXTEQU <[#CG18] thread local storage not initialized>
        z_glb_error = 1
        EXITM z_retval@error(_type)
    ENDIF
    
    fsta_size = sizeof _type
    IFE fsta_size 
        z_glb_error_msg TEXTEQU <[#CG19] invalid type qualifier / type not supported by current back end: _type>
        z_glb_error = 1
           % .err z_glb_error_msg
        EXITM z_retval@error(_type)
    ENDIF
    IF fsta_size EQ 12
        fsta_align = 4
    ELSE
        fsta_align = fsta_size
    ENDIF
    IF fsta_align GT 16
        fsta_align = 16
    ENDIF

    fsta_var TEXTEQU <&_type ptr >,z_tls_name,<[>,%((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align))- fsta_size,<]>
    z_tls_cuz_used = ((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align)) - fsta_size
    EXITM fsta_var
endm

@zTLS_line_access macro _type:req
    IFB z_tls_name
        z_glb_error_msg TEXTEQU <[#CG17] thread local storage not initialized>
        z_glb_error = 1
        EXITM z_retval@error(_type)
%    ELSEIFNDEF z_tls_name
        z_glb_error_msg TEXTEQU <[#CG18] thread local storage not initialized>
        z_glb_error = 1
        EXITM z_retval@error(_type)
    ENDIF
    
    fsta_size = sizeof _type
    IFE fsta_size 
        z_glb_error_msg TEXTEQU <[#CG19] invalid type qualifier / type not supported by current back end: _type>
        z_glb_error = 1
           % .err z_glb_error_msg
        EXITM z_retval@error(_type)
    ENDIF
    IF fsta_size EQ 12
        fsta_align = 4
    ELSE
        fsta_align = fsta_size
    ENDIF
    IF fsta_align GT @WordSize
        fsta_align = @WordSize
    ENDIF

    fsta_var TEXTEQU <&_type ptr >,z_tls_name,<[>,%((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align))- fsta_size,<]>
 ;   z_tls_cuz_access = ((z_tls_cuz_used+(fsta_align-1))AND(-fsta_align)) - fsta_size
    EXITM fsta_var
endm


z_retval@error macro _type
    local lbl
    .data?
        lbl _type ?
    .code
    EXITM <lbl>
endm
;------------------------------------------------------------------------------


unique_z_cntr = 0
get_unique_zlbl macro name:req
    unique_z_cntr = unique_z_cntr + 1
    EXITM @CatStr(<&name>,%unique_z_cntr)
endm


get_last_zlbl macro name:req
    EXITM @CatStr(<&name>,%unique_z_cntr)
endm

set_previous_zlbl macro; name:req
    unique_z_cntr = unique_z_cntr - 1
    EXITM
endm

z_correction macro val1:req
    z_tls_cuz_used = z_tls_cuz_used &val1 *16
    EXITM
endm



zTLS macro name:=<z_tls>,cb:=<16>
    local cb16
    cb16 = (cb+2)*16
%    IFDEF z_tls_name
        .err <TLS duplication>
    ELSE
        z_tls_cuz_used = 0 ; 04/10/2020 HSE 
        z_tls_alloc_line = @Line
        z_tls_cb = 0; FSBE_FNC(%FSBE_ENTITY,%FSEN_TLS_SIZE)
        IF z_tls_cb NE 0 AND z_tls_cb GT cb16
            z_tls_cb = (z_tls_cb+15) AND (-16)
        ELSE
            z_tls_cb = (cb16+15) AND (-16)
        ENDIF
        z_tls_name TEXTEQU @TrimStr(<&name>)
        EXITM @CatStr(<&name&[z_tls_cb]:BYTE>)
    ENDIF
endm


zSTACK macro mode:req, reg
    local @j1, @j2
    IFNDEF z_tls_name
        .err 
    ENDIF
    IFIDNI <mode>,<on>
        ifnb <reg>
            lea &reg, z_tls_name
            mov [&reg], zPointerReg         ; store r15
            mov zPointerReg, z_tls_cb      
            mov [&reg-16], zPointerReg      ; store size
            sub &reg, 32
            mov [&reg+24], &reg     ; store first position
            mov zPointerReg, &reg
        else
            lea zAuxiliarReg, z_tls_name
            mov [zAuxiliarReg], zPointerReg         ; store r15
            mov zPointerReg, z_tls_cb      
            mov [zAuxiliarReg+16], zPointerReg      ; store size
            add zAuxiliarReg, 32
            mov [zAuxiliarReg-24], zAuxiliarReg      ; store first position
            mov zPointerReg, zAuxiliarReg
        endif
    ELSEIFIDNI <mode>,<off>   
        ifnb <reg>
            lea &reg, z_tls_name
            mov zPointerReg, [&reg] 
        else
            lea zAuxiliarReg, z_tls_name
            mov zPointerReg, [zAuxiliarReg]
        endif
    ELSEIFIDNI <mode>,<check>
            lea zAuxiliarReg, z_tls_name
            add zAuxiliarReg, 32
            cmp zAuxiliarReg, zPointerReg
            jb @j1
                mov xax, 0
            jmp @j2
        @j1:
                mov xax, 1
                mov zPointerReg,zAuxiliarReg
        @j2:
   
    ELSEIFIDNI <mode>,<reset>
        lea zPointerReg, z_tls_name
        add zPointerReg, 32
    ELSEIFIDNI <mode>,<global>
        z_tls_name TEXTEQU reg    
    ELSE
        .err ---  No zSTACK mode defined  ---
    ENDIF
endm
;------------------------------------------------------------------------------
z_push_d macro address:REQ
    add zPointerReg, 16
    mov address, zPointerReg
endm

z_pop_d macro address:REQ
    mov address, zPointerReg
    sub zPointerReg, 16
endm

z_peek_d macro address:REQ
    mov address, zPointerReg
endm

z_index_d macro idx:REQ
    shl &idx,4
    neg &idx
    add &idx, zPointerReg
endm

;------------------------------------------------------

push_z macro var:REQ, reg
    ifnb <reg>
        movdqu  &reg, &var
        z_push_ &reg
    else
        movdqu xmm5, &var
        z_push_ xmm5
    endif
endm

pop_z macro var:REQ, reg
    ifnb <reg>
        z_pop_ &reg
        movdqu &var, &reg
    else
        z_pop_ xmm5
        movdqu &var, xmm5
    endif
endm

peek_z macro var:REQ, reg
    ifnb <reg>
        z_peek_ &reg
        movdqu &var, &reg
    else
        z_peek_ xmm5
        movdqu &var, xmm5
    endif
endm
;------------------------------------------------------------------------------
z_push_ macro reg:REQ
    add zPointerReg, 16
    movdqu oword ptr [zPointerReg] , reg
endm

z_pop_ macro reg:REQ
    movdqu reg, oword ptr [zPointerReg]
    sub zPointerReg, 16
endm

z_peek_ macro reg:REQ
    movdqu reg,oword ptr [zPointerReg]
endm

push_z macro var:REQ, reg
    ifnb <reg>
        movdqu  &reg, &var
        z_push_ &reg
    else
        movdqu xmm5, &var
        z_push_ xmm5
    endif
endm

pop_z macro var:REQ, reg
    ifnb <reg>
        z_pop_ &reg
        movdqu &var, &reg
    else
        z_pop_ xmm5
        movdqu &var, xmm5
    endif
endm

peek_z macro var:REQ, reg
    ifnb <reg>
        z_peek_ &reg
        movdqu &var, &reg
    else
        z_peek_ xmm5
        movdqu &var, xmm5
    endif
endm

z2z macro var1:REQ, var2:REQ, reg
    ifnb <reg>
        movdqu &reg, &var2
        movdqu &var1, &reg
    else
        movdqu xmm5, &var2
        movdqu &var1, xmm5
    endif    
endm

z_store_ macro reg:REQ, idx:REQ
    shl &idx,4
    neg &idx
    add &idx, zPointerReg
    movdqu oword ptr [&idx] , reg
endm

z_load_ macro reg:REQ, idx:REQ
    shl &idx,4
    neg &idx
    add &idx, zPointerReg
    movdqu reg, oword ptr [&idx]
endm


store_z macro var:REQ, idx:REQ, reg
    ifnb <reg>
        movdqu  &reg, &var
        z_store_ &reg, &idx
    else
        movdqu xmm5, &var
        z_store_ xmm5, &idx
    endif
endm

load_z macro var:REQ, idx:REQ, reg
    ifnb <reg>
        z_load_ &reg, &idx
        movdqu &var, &reg
    else
        z_load_ xmm5, &idx
        movdqu &var, xmm5
    endif
endm

push_idx_z macro idxv:REQ, reg8, reg16
    ifnb <reg8>
        ifnb <reg16>
            mov &reg8, &idxv
            z_load_ &reg16, &reg8
            z_push_ &reg16
        else
            mov &reg8, &idxv
            z_load_ xmm5, &reg8
            z_push_ xmm5
        endif
    else
        ifnb <reg16>
            mov zAuxiliarReg, &idxv
            z_load_ &reg16, zAuxiliarReg
            z_push_ &reg16
        else
            mov zAuxiliarReg, &idxv
            z_load_ xmm5, zAuxiliarReg
            z_push_ xmm5
        endif
    endif
endm

load_idx_z macro idxv:REQ, reg8, reg16
    ifnb <reg8>
        ifnb <reg16>
            movdqu &reg16, oword ptr [zPointerReg]
            mov &reg8, &idxv
            z_store_ &reg16, &reg8
        else
            movdqu xmm5, oword ptr [zPointerReg]
            mov &reg8, &idxv
            z_store_ xmm5, &reg8
        endif
    else
        ifnb <reg16>
            movdqu &reg16, oword ptr [zPointerReg]
            mov zAuxiliarReg, &idxv
            z_store_ &reg16, zAuxiliarReg
        else
            movdqu xmm5, oword ptr [zPointerReg]
            mov zAuxiliarReg, &idxv
            z_store_ xmm5, zAuxiliarReg
        endif
    endif
endm

load_idxp_z macro idxv:REQ, reg8, reg16
    load_idx_z idxv, reg8, reg16
    sub zPointerReg, 16
endm

