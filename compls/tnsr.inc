
;/************************************************************
; * This file is an extention of the SmplMath macros-system. *
; *                                                          *
; *            Copyright by HSE, 2019-2027                   *
; *                                                          *
; *          https://github.com/ASMHSE/SmplMath/             *
; *                                                          *
; *    Further Copyright and Legal statements are located    *
; *    in the documentation (Documentation.pdf).             *
; *                                                          *
; ************************************************************/


    PushDebugging macro val1
        ifndef DebuggingStore
            DebuggingStore = 0
        else
            DebuggingStore = DebuggingStore +1
        endif
        @CatStr(<DbgActivation>,%DebuggingStore,< = DEBUGGING>)
        DEBUGGING = &val1    
    endm

    PopDebugging macro val1
        ifndef DebuggingStore
            .err DebuggingStore problem
        else
            @CatStr(< DEBUGGING = > <DbgActivation>,%DebuggingStore)
            DebuggingStore = DebuggingStore -1
        endif
    endm

    MTX_SCALAR     equ   0
    MTX_VECTOR     equ   1
    MTX_COVECTOR   equ   2
    MTX_TENSOR     equ   3
    MTX_BASIS      equ   4
    MTX_METRIC     equ   5
    MTX_KRONECKER  equ   6
    MTX_LINEARMAP  equ   7
    MTX_LEVICIVITA equ   8
        
;* @ArgI - Macro function returns an argument specified by number
;* from a VARARG list.
;*
;* Params:  index - one-based number of the argument to be returned
;*          arglist - argument list
@ArgI MACRO index:REQ, arglist:VARARG
    LOCAL count,retstr
    count = 0
    FOR arg,<arglist>
        count = count + 1
        IF count EQ index
            retstr TEXTEQU <arg>
        ENDIF
    ENDM
    EXITM retstr
ENDM

DIMTM macro nombre, tipo, dimensions:VARARG
    
    nombre&_mtx_size textequ <1>
    FOR dimension, <&dimensions>
        nombre&_mtx_size CATSTR nombre&_mtx_size , <*>, %dimension
    ENDM

    ifidni <tipo>,<REAL8>
        nombre&_mtx POINTER NULL
    else
        .err just REAL8 type allowed now
    endif
    if 1
        nombre&_txt db "&nombre",0
    else
        StringW nombre&_txt,"&nombre",0
    endif    
    % echo  nombre&_txt = @CatStr(%nombre&_mtx_size SHL 3)
    
    &nombre&_Init MACRO
        MemAlloc nombre&_mtx_size SHL 3, MEM_INIT_ZERO
        ;DbgApiError
        mov   nombre&_mtx, xax
        ;invoke tensor_zero, addr @CatStr(<&nombre>,<_tensor>)

        if nombre&tipeofobject eq MTX_LEVICIVITA
            %invoke epsilon_R8, addr @CatStr(<&nombre>,<_tensor>)
        elseif nombre&tipeofobject eq MTX_KRONECKER
            %invoke tnsr_identity_R8, addr @CatStr(<&nombre>,<_tensor>)
        endif 
    ENDM

    &nombre&_Done MACRO
        MemFree nombre&_mtx
        ;DbgApiError
    ENDM
    ;   Register for HLL cell charge
    &nombre&_Aim MACRO AuxReg:=<xsi>
        mov  &AuxReg, nombre&_mtx
        &nombre&_AuxReg textequ <AuxReg>
    ENDM

    ;   HLL cell charge
    &nombre MACRO dimensionsn:VARARG
        LOCAL count, dist, hayc, hayv, dewidth2, nombrestore

        ;;count = 0
        ;;FOR arg,<&dimensionsn>
        ;;    ;% echo arg --  @CatStr(<&nombre&dim>,%count)
        ;;    if arg ge @CatStr(<nombre&dim>,%count)
        ;;        .err dimension %count out of range
        ;;    endif     
        ;;    count = count + 1
        ;;ENDM

        count = 0
        dwidth = 1
        dist = 0
        hayc = 0
        hayv = 0

        FOR arg,<&dimensionsn>
            oa = OPATTR arg
            if oa and 0100b
                hayc = 1        ; constant
            else
                hayv = 1        ; variable
            endif
        ENDM

        if hayv
            mov   xax, 0
        endif
        
        FOR arg, <&dimensionsn>
            ;% echo <arg>
            oa = OPATTR arg
            if oa and 0100b
                dist = dist + (arg * @CatStr(<nombre&diwm>,%count) shl 3)
            else
                push  xax
                mov   eax, arg
                mov   ecx, @CatStr(<nombre&diwm>,%count) shl 3
                mul   ecx        
                pop   xcx
                add   xax, xcx
            endif
            count = count + 1
        ENDM    

        if hayv and hayc
            ;EXITM @CatStr(<&tipo ptr [>,&nombre&_AuxReg + xax * TYPE nombre&_mtx+ %dist ,<]>)
            EXITM @CatStr(<&tipo ptr [>,&nombre&_AuxReg + xax + %dist ,<]>)
        elseif hayv
            ;EXITM @CatStr(<&tipo ptr [>,&nombre&_AuxReg + xax * TYPE nombre&_mtx ,<]>)
            EXITM @CatStr(<&tipo ptr [>,&nombre&_AuxReg + xax ,<]>)
        elseif hayc
            EXITM @CatStr(<&tipo ptr [>,&nombre&_AuxReg + %dist ,<]>)
        endif
    ENDM
endm

TENSORM macro nombre, tipo, objeto, rank, dimensionsn:VARARG
    local indices, stairs, dims, dwidth

    nombre&_tensor dword rank
    nombre&_objeto dword &objeto
    
    nombre&tipeofobject textequ <&objeto>
    
    @CatStr(&nombre,<_idx>) textequ <>
    dimensions textequ <> 
    count   = 0
    IF rank eq 0
        dword   sizeof Real8
        %echo dimensionsn
        ifnb <dimensionsn>
            real8   dimensionsn
        else
            real8   0.0
        endif           
        nombre&_txt db "&nombre",0
        @CatStr(&nombre,<_idx>) textequ <s>
    ELSE
	    FOR arg,<&dimensionsn>
	        %echo arg ------------------------------- 
	        if count eq rank
	            .err arguments in excess
	        endif
	 
	        stair_s textequ @SubStr(arg, 1, 1)
	        @CatStr(indice_s,%count) textequ @SubStr(arg, 2)
	        indice_s textequ @SubStr(arg, 2)
	
	        ifidn stair_s, <^>
	            @CatStr(stair_v, %count) textequ <1>
	        elseifidn stair_s, <_>
	            @CatStr(stair_v, %count) textequ <0>
	        else
	            %echo missing index stair in &nombre
	        endif
	        ;%echo indice_s
	        @CatStr(<nombre&dim>,%count) textequ %@CatStr(%@CatStr(indice_s),<_levels>)
	        ;% echo @CatStr(<dim>,%count) 
	        ;%echo @SubStr(arg, 2)
	        index1 textequ %@SubStr(arg, 2)
	        ;%echo index1 @SizeStr(%index1)
	        IF @SizeStr(%index1) lt 2
	            ;echo add zero
	            index1 CATSTR <0>,index1
	            ;%echo index1
	        ENDIF   
	
	        if count eq 0
	            dimensions TEXTEQU %@CatStr(<nombre&dim>,%count)
	;            @CatStr(&nombre,<_idx>) TEXTEQU index1
	        else
	            dimensions CATSTR dimensions, <,>, %@CatStr(<nombre&dim>,%count)
	        endif
	        @CatStr(&nombre,<_idx>) textequ @CatStr(%@CatStr(&nombre,<_idx>), index1)
	
	        count = count + 1
	    ENDM
    
    ;% echo ss @CatStr(&nombre,<_idx>)
	    count = rank - 1
	    dwidthm = 1
	    repeat rank 
	        %@CatStr(<nombre&diwm>,%count) = dwidthm
	        dwidthm = dwidthm * @CatStr(<nombre&dim>,%count)
	        count = count - 1
	    endm
	
	    nombre&_mtx_size textequ <1>
	    count = 0
	    repeat rank 
	        nombre&_mtx_size CATSTR nombre&_mtx_size , <*>, <nombre&dim>,%count
	        count = count + 1
	    ENDM
	
	    dword @CatStr(%nombre&_mtx_size SHL 3)                                  ; pos = 8
	    ;nombre&_mtx_d dword dwidth
	    count = 0
	    repeat rank 
	        @CatStr(<nombre&_mtx_i>,%count) dword @CatStr(indice_s,%count)          
	        @CatStr(<nombre&_mtx_s>,%count) dword @CatStr(stair_v, %count)
	        @CatStr(<nombre&_mtx_d>,%count) dword @CatStr(<nombre&dim>,%count)
	        @CatStr(<nombre&_mtx_w>,%count) dword @CatStr(<nombre&diwm>,%count)      ; pos = 24   (for quaternion)
	        count = count + 1
	    endm    
	   ;% echo <dimensions>
        % DIMTM nombre, tipo, <dimensions>
    ENDIF

ENDM

QuaternionR8 macro nombre
    TENSORM nombre, REAL8, 1, MTX_VECTOR, ltz_mu
ENDM

tnsr_getindex macro MainReg,mtnsr, mpos, midx
    lea   MainReg, mtnsr&_tensor
    mov   xax, mpos
    shl   xax, 4    
    mov   xcx, dword ptr [MainReg+xax+12]
endm 
tnsr_setindex macro MainReg,mtnsr, mpos, midx
    lea   MainReg, mtnsr&_tensor
    mov   xax, mpos
    shl   xax, 4
    mov   ecx,  midx    
    mov   dword ptr [MainReg+xax+12], ecx
endm 
tnsr_getlevels macro MainReg,mtnsr, mpos, midx
    lea   MainReg, mtnsr&_tensor
    mov   xax, mpos
    shl   xax, 4    
    mov   xcx, dword ptr [MainReg+xax+20]
endm 

tnsr_setlevels macro MainReg,mtnsr, mpos, midx
    lea   MainReg, mtnsr&_tensor
    mov   xax, mpos
    shl   xax, 4
    mov   ecx,  midx    
    mov   dword ptr [MainReg+xax+20], ecx
endm 

