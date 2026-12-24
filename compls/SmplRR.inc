
    ;/************************************************************
    ; * This file is an extension of the SmplMath macros-system. *
    ; *                                                          *
    ; *            Copyright by HSE, 2019-2027                   *
    ; *                                                          *
    ; *          https://github.com/ASMHSE/SmplMath/             *
    ; *                                                          *
    ; *    Further Copyright and Legal statements are located    *
    ; *    in the documentation (Documentation.pdf).             *
    ; *                                                          *
    ; ************************************************************/
            

IFDEF __SMPLRR__
    ;.err <SmplRR: double inclusion of SmplRR.inc>
    rr_glb_error = 1
ELSE
    __SMPLRR__ TEXTEQU <010001>
    rr_glb_error = 0
ENDIF

IFNDEF OWORD_BYTE
    OWORD_BYTE typedef OWORD
ENDIF

unique_rr_cntr = 0
maximum_rr_cntr = 0
counter_rr_cntr = 0

rr_reset macro
    ifndef counter_rr_cntr
       counter_rr_cntr = 0
    else
       counter_rr_cntr = counter_rr_cntr + 1
    endif
endm

get_unique_rrlbl macro name:req
   ifndef counter_rr_cntr
       counter_rr_cntr = 0
   endif
    unique_rr_cntr = unique_rr_cntr + 1
    EXITM @CatStr(<&name>,%unique_rr_cntr,<@>,counter_rr_cntr)
endm

get_last_rrlbl macro name:req
    EXITM @CatStr(<&name>,%unique_rr_cntr,<@>,counter_rr_cntr)
endm

set_previous_rrlbl macro
    unique_rr_cntr = unique_rr_cntr - 1
endm

@rrTLS_warning macro
    %echo @FileCur: WARNING: code not thread save: line @CatStr(%@Line)
endm

fregTLS_curr_line = -1
rr_tls_curr_used = 0
rr_tls_name TEXTEQU <>
rr_tls_cb = 0
rr_tls_last TEXTEQU <>
rr_tls_last_size = 0
rr_tls_byte = 0
rr_tls_alloc_line = 0

@rr_TLS? macro
    IFB rr_tls_name
        EXITM <0>
%    ELSEIFDEF rr_tls_name
        EXITM <1>
    ENDIF
    EXITM <0>
endm

if 1

@rrTLS_line_alloc macro _type:req

    IFB rr_tls_name
        rr_glb_error_msg TEXTEQU <[#CG17] thread local storage not initialized>
        rr_glb_error = 1
        EXITM rr_retval@error(_type)
%    ELSEIFNDEF rr_tls_name
        rr_glb_error_msg TEXTEQU <[#CG18] thread local storage not initialized>
        rr_glb_error = 1
        EXITM rr_retval@error(_type)
    ENDIF

    fsta_size = sizeof _type
    IFE fsta_size 
        rr_glb_error_msg TEXTEQU <[#CG19] invalid type qualifier / type not supported by current back end: _type>
        rr_glb_error = 1
           % .err rr_glb_error_msg
        EXITM rr_retval@error(_type)
    ENDIF
    IF fsta_size EQ 12
        fsta_align = 4
    ELSE
        fsta_align = fsta_size
    ENDIF
    IF fsta_align GT 16
        fsta_align = 16
    ENDIF

    IF ((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align))+fsta_size GT rr_tls_cb
     
    %    .err <[#CG20] TLS: buffer to small - increase size at line @CatStr(%rr_tls_alloc_line) : fregTLS[,@CatStr(%((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align))+fsta_size)]>
        rr_glb_error = 1
        rr_tls_curr_used = ((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align)) + fsta_size
        EXITM rr_retval@error(_type)
    ENDIF
    fsta_var TEXTEQU <&_type ptr >,rr_tls_name,<[>,%((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align)),<]>
    rr_tls_curr_used = ((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align)) + fsta_size
    EXITM fsta_var
endm

@rrTLS_line_retrieve macro _type:req

    IFB rr_tls_name
        rr_glb_error_msg TEXTEQU <[#CG17] thread local storage not initialized>
        rr_glb_error = 1
        EXITM rr_retval@error(_type)
%    ELSEIFNDEF rr_tls_name
        rr_glb_error_msg TEXTEQU <[#CG18] thread local storage not initialized>
        rr_glb_error = 1
        EXITM rr_retval@error(_type)
    ENDIF
    
    fsta_size = sizeof _type
    IFE fsta_size 
        rr_glb_error_msg TEXTEQU <[#CG19] invalid type qualifier / type not supported by current back end: _type>
        rr_glb_error = 1
           % .err rr_glb_error_msg
        EXITM rr_retval@error(_type)
    ENDIF
    IF fsta_size EQ 12
        fsta_align = 4
    ELSE
        fsta_align = fsta_size
    ENDIF
    IF fsta_align GT 16
        fsta_align = 16
    ENDIF

    fsta_var TEXTEQU <&_type ptr >,rr_tls_name,<[>,%((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align))- fsta_size,<]>
    rr_tls_curr_used = ((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align)) - fsta_size
    EXITM fsta_var
endm

@rrTLS_line_access macro _type:req
    IFB rr_tls_name
        rr_glb_error_msg TEXTEQU <[#CG17] thread local storage not initialized>
        rr_glb_error = 1
        EXITM rr_retval@error(_type)
%    ELSEIFNDEF rr_tls_name
        rr_glb_error_msg TEXTEQU <[#CG18] thread local storage not initialized>
        rr_glb_error = 1
        EXITM rr_retval@error(_type)
    ENDIF
    
    fsta_size = sizeof _type
    IFE fsta_size 
        rr_glb_error_msg TEXTEQU <[#CG19] invalid type qualifier / type not supported by current back end: _type>
        rr_glb_error = 1
           % .err rr_glb_error_msg
        EXITM rr_retval@error(_type)
    ENDIF
    IF fsta_size EQ 12
        fsta_align = 4
    ELSE
        fsta_align = fsta_size
    ENDIF
    IF fsta_align GT @WordSize
        fsta_align = @WordSize
    ENDIF

    fsta_var TEXTEQU <&_type ptr >,rr_tls_name,<[>,%((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align))- fsta_size,<]>
 ;   rr_tls_curr_access = ((rr_tls_curr_used+(fsta_align-1))AND(-fsta_align)) - fsta_size
    EXITM fsta_var
endm

rr_retval@error macro _type
    LOCAL lbl
    .data?
        lbl _type ?
    .code
    EXITM <lbl>
endm
;------------------------------------------------------------------------------
unique_rr_cntr = 0

get_unique_rrlbl macro name:req
    unique_rr_cntr = unique_rr_cntr + 1
    EXITM @CatStr(<&name>,%unique_rr_cntr)
endm

get_last_rrlbl macro name:req
    EXITM @CatStr(<&name>,%unique_rr_cntr)
endm

set_previous_rrlbl macro; name:req
    unique_rr_cntr = unique_rr_cntr - 1
    EXITM
endm

rr_correction macro val1:req
    rr_tls_curr_used = rr_tls_curr_used &val1 *16
    EXITM
endm

rrTLS macro name:=<rr_tls>,cb:=<16>
    local cb16
    cb16 = (cb+2)*16
%    IFDEF rr_tls_name
        .err <TLS duplication>
    ELSE
        rr_tls_curr_used = 0 ; 04/10/2020 HSE 
        rr_tls_alloc_line = @Line
        rr_tls_cb = 0; FSBE_FNC(%FSBE_ENTITY,%FSEN_TLS_SIZE)
        IF rr_tls_cb NE 0 AND rr_tls_cb GT cb16
            rr_tls_cb = (rr_tls_cb+15) AND (-16)
        ELSE
            rr_tls_cb = (cb16+15) AND (-16)
        ENDIF
        rr_tls_name TEXTEQU @TrimStr(<&name>)
        EXITM @CatStr(<&name&[rr_tls_cb]:BYTE>)
    ENDIF
endm

endif

rrSTACK macro mode:req, reg
    local @j1, @j2
    IFNDEF rr_tls_name
        .err 
    ENDIF
    IFIDNI <mode>,<on>
        ifnb <reg>
            lea   &reg, rr_tls_name
            mov   [&reg], zPointerReg         ; store zPointerReg
            mov   zPointerReg, rr_tls_cb      
            mov   [&reg-16], zPointerReg      ; store size
            sub   &reg, 32
            mov   [&reg+24], &reg     ; store first position
            mov   zPointerReg, &reg
        else
            lea   zAuxiliarReg, rr_tls_name
            mov   [zAuxiliarReg], zPointerReg         ; store zPointerReg
            mov   zPointerReg, rr_tls_cb      
            mov   [zAuxiliarReg+16], zPointerReg      ; store size
            add   zAuxiliarReg, 32
            mov   [zAuxiliarReg-24], zAuxiliarReg      ; store first position
            mov   zPointerReg, zAuxiliarReg
        endif
    ELSEIFIDNI <mode>,<off>   
        ifnb <reg>
            lea   &reg, rr_tls_name
            mov   zPointerReg, [&reg] 
        else
            lea   zAuxiliarReg, rr_tls_name
            mov   zPointerReg, [zAuxiliarReg]
        endif
    ELSEIFIDNI <mode>,<check>
        lea   zAuxiliarReg, rr_tls_name
        add   zAuxiliarReg, 32
        cmp   zAuxiliarReg, zPointerReg
        jb    @j1
        mov   xax, 0
        jmp   @j2
      @j1:
        mov   xax, 1
        mov   zPointerReg,zAuxiliarReg
      @j2:
    ELSEIFIDNI <mode>,<reset>
        lea   zPointerReg, rr_tls_name
        add   zPointerReg, 32
    ELSEIFIDNI <mode>,<global>
        rr_tls_name TEXTEQU reg    
    ELSE
        .err ---  No rrSTACK mode defined  ---
    ENDIF
endm
;------------------------------------------------------------------------------

rr_push_ macro reg:REQ, regp
    ifnb <regp>
	    add   &regp, 16
	    movdqu oword ptr [&regp] , reg
    else
	    add   zPointerReg, 16
	    movdqu oword ptr [zPointerReg] , reg
    endif
endm

rr_pop_ macro reg:REQ, regp
    ifnb <regp>
	    movdqu &reg, oword ptr [regp]
	    sub   regp, 16
    else
	    movdqu &reg, oword ptr [zPointerReg]
	    sub   zPointerReg, 16
    endif
endm

rr_peek_ macro reg:REQ
    movdqu reg,oword ptr [zPointerReg]
endm
push_rr macro var:REQ, regxmm
    ifnb <regxmm>
        movdqu  &regxmm, &var
        rr_push_ &regxmm
    else
        movdqu xmm5, &var
        rr_push_ xmm5
    endif
endm

pop_rr macro var:REQ, regxmm
    ifnb <regxmm>
        rr_pop_ &regxmm
        movdqu &var, &regxmm
    else
        rr_pop_ xmm5
        movdqu &var, xmm5
    endif
endm

peek_rr macro var:REQ, regxmm
    ifnb <regxmm>
        rr_peek_ &regxmm
        movdqu &var, &regxmm
    else
        rr_peek_ xmm5
        movdqu &var, xmm5
    endif
endm

rr2rr macro var1:REQ, var2:REQ, regxmm
    ifnb <regxmm>
        movdqu &regxmm, &var2
        movdqu &var1, &regxmm
    else
        movdqu xmm5, &var2
        movdqu &var1, xmm5
    endif    
endm

rr_store_ macro reg:REQ, idx:REQ
    shl   &idx,4
    neg   &idx
    add   &idx, zPointerReg
    movdqu oword ptr [&idx] , reg
endm

rr_load_ macro reg:REQ, idx:REQ
    shl   &idx,4
    neg   &idx
    add   &idx, zPointerReg
    movdqu reg, oword ptr [&idx]
endm

store_rr macro var:REQ, idx:REQ, reg
    ifnb <reg>
        movdqu  &reg, &var
        rr_store_ &reg, &idx
    else
        movdqu xmm5, &var
        rr_store_ xmm5, &idx
    endif
endm

load_rr macro var:REQ, idx:REQ, reg
    ifnb <reg>
        rr_load_ &reg, &idx
        movdqu &var, &reg
    else
        rr_load_ xmm5, &idx
        movdqu &var, xmm5
    endif
endm

push_idx_rr macro idxv:REQ, reg8, reg16
    ifnb <reg8>
        ifnb <reg16>
            mov   &reg8, &idxv
            rr_load_ &reg16, &reg8
            rr_push_ &reg16
        else
            mov &reg8, &idxv
            rr_load_ xmm5, &reg8
            rr_push_ xmm5
        endif
    else
        ifnb <reg16>
            mov zAuxiliarReg, &idxv
            rr_load_ &reg16, zAuxiliarReg
            rr_push_ &reg16
        else
            mov zAuxiliarReg, &idxv
            rr_load_ xmm5, zAuxiliarReg
            rr_push_ xmm5
        endif
    endif
endm
load_idx_rr macro idxv:REQ, reg8, reg16
    ifnb <reg8>
        ifnb <reg16>
            movdqu &reg16, oword ptr [zPointerReg]
            mov   &reg8, &idxv
            rr_store_ &reg16, &reg8
        else
            movdqu xmm5, oword ptr [zPointerReg]
            mov   &reg8, &idxv
            rr_store_ xmm5, &reg8
        endif
    else
        ifnb <reg16>
            movdqu &reg16, oword ptr [zPointerReg]
            mov   zAuxiliarReg, &idxv
            rr_store_ &reg16, zAuxiliarReg
        else
            movdqu xmm5, oword ptr [zPointerReg]
            mov   zAuxiliarReg, &idxv
            rr_store_ xmm5, zAuxiliarReg
        endif
    endif
endm

load_idxp_rr macro idxv:REQ, reg8:REQ, reg16:REQ
    load_idx_rr idxv, reg8, reg16
    sub   zPointerReg, 16
endm

