	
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

;mtx_tls_warning_line = -1
;@mtxTLS_warning macro
;    IF mtx_tls_warning_line NE @Line
;        %echo @FileCur: WARNING: code not thread save: line @CatStr(%@Line)
;    ENDIF
;    mtx_tls_warning_line = @Line
;endm

mtxTLS_curr_line = -1
mtxTLS_curr_file textequ <>

; mod1 0 = variable, 1 = structure
; mod2 0 = standard, 1 = SmplMath
; mod3 0 = plain, 1 = ObjAsm

DIM_MASTER macro isStruct, isSmpMth, isOA, nombre, tipo, dimensions:VARARG
   local value1
   value1 textequ <1>
   count = 0
    FOR dimension, <&dimensions>
        value1 CATSTR value1 , <*>, %dimension
    ENDM
    if isOA eq 0
        if isStruct eq 0
            nombre&_mtx &tipo value1 dup (?)
        else
            nombre&_mtx &tipo value1 dup (<?>)
        endif
    else
        nombre&_mtx_type textequ <&tipo>
        if isStruct eq 0
            DefineVariable nombre&_mtx, &tipo, value1 dup (?)
        else
            DefineVariable nombre&_mtx, &tipo, value1 dup (<?>)
        endif
    endif

    &nombre MACRO dimensionsn:VARARG
        LOCAL count, dwidth, dist, hayc, hayv, dewidth2, nombrestore

        count = 0
        dwidth = 1
        dist = 0
        hayc = 0
        hayv = 0

        if 0    
        if &isSmpMth eq 1
            IF mtxTLS_curr_line NE @Line
                mtxTLS_curr_line = @Line
                mtxTLS_usados = 0
            ENDIF
        endif
        endif

        FOR arg,<&dimensionsn>
            oa = OPATTR arg
            if oa and 0100b
                hayc = 1
            else
                hayv = 1
            endif
        ENDM

        if hayv
            mov   eax, 0
        endif

        FOR arg,<&dimensionsn>
            count = count + 1
            oa = OPATTR arg
            if oa and 0100b
                if isOA eq 0
                    dwidth2 = dwidth * TYPE nombre&_mtx
                else
                    dwidth2 = dwidth * TYPE nombre&_mtx_type
                endif
                dist = dist + (arg * dwidth2)
            else
                push  xax
                mov   eax, arg
                mov   ecx, dwidth
                mul   ecx        
                pop   xcx
                add   eax, ecx
            endif
            dwidth = dwidth * @ArgI(%count, <dimensions>)
         ENDM

        if hayv 
            if isStruct eq 1 
                if isOA eq 0
                    mov   ecx, TYPE nombre&_mtx
                else
                    mov   ecx, TYPE nombre&_mtx_type
                endif
                mul   ecx
            endif
            if isSmpMth eq 1 
              % add   xax, offset @CatStr(&nombre,<_mtx>)
                mtxTLS_usados = mtxTLS_usados + 1
           ;;     % echo @CatStr(%mtxTLS_usados)
              % if mtxTLS_usados gt mtxTLS_reservados
                    .err   incrementar reserva mtxTLS() en @FileCur
                endif
                if hayc
                  % add   xax, dist
                endif
              % mov   XWORD ptr SS:[xbp - mtxTLS_usados*@WordSize ], xax
            endif
        endif

        if hayv and hayc
            if isStruct eq 0    
                if isSmpMth eq 0
                    if isOA eq 0
                        EXITM @CatStr(&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx+ %dist ,<]>)
                    else
                        EXITM @CatStr(<[xsi].>,&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx_type+ %dist ,<]>)
                    endif    
                else
                  % echo @CatStr(<add   XWORD ptr [xbp - >,%mtxTLS_usados*@WordSize,< ],>, %dist)
                  % @CatStr(<add   XWORD ptr SS:[xbp - >,%mtxTLS_usados*@WordSize,< ],>, %dist)
                  % echo EXITM <@CatStr(tipo,< ptr [xbp->,%mtxTLS_usados*@WordSize,<]>)>

                    EXITM <@CatStr(tipo,< ptr [xbp->,%mtxTLS_usados*@WordSize,<]>)>
                endif
            else
                if isSmpMth eq 0
                    EXITM @CatStr(&nombre,<_mtx>,<[>,xax + %dist ,<]>)
                else
                    add dword ptr SS:[xbp - mtxTLS_usados*@WordSize ], %dist
                    EXITM <@CatStr(<[xbp->,mtxTLS_usados*@WordSize,<].>,&tipo)>
                endif
            endif

        elseif hayv
            if isStruct eq 0    
                if isSmpMth eq 0
                    if isOA eq 0
                        EXITM @CatStr(&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx ,<]>)
                    else
                        EXITM @CatStr(<[xsi].>,&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx_type ,<]>)
                    endif
                else
                    EXITM <@CatStr(&nombre,<_mtx>,<[xbp->,mtxTLS_usados*@WordSize,<]>)>
                endif
            else
                if isSmpMth eq 0
                    if isOA eq 0
                        EXITM @CatStr(&nombre,<_mtx>,<[>,xax,<]>)
                    else
                        EXITM @CatStr(<[xsi].>,&nombre,<_mtx>,<[>,xax,<]>)
                    endif
                else
                    EXITM <@CatStr(<[xbp->,mtxTLS_usados*@WordSize,<].>,&tipo)>
                endif
            endif
        elseif hayc
            if isOA eq 0
                EXITM @CatStr(&nombre,<_mtx>,<[>, %dist ,<]>)
            else
                EXITM @CatStr(<[xsi].>,&nombre,<_mtx>,<[>, %dist ,<]>)
            endif
        endif
    ENDM

    ;-------------------------------------------------------------------------------
    &nombre&P MACRO PuntReg:=<xsi>, dimensionsn:VARARG
        LOCAL count, dwidth, dist, hayc, hayv, dewidth2, nombrestore

        count = 0
        dwidth = 1
        dist = 0
        hayc = 0
        hayv = 0

        if 0    
        if &isSmpMth eq 1
            IF mtxTLS_curr_line NE @Line
                mtxTLS_curr_line = @Line
                mtxTLS_usados = 0
            ENDIF
        endif
        endif

        FOR arg,<&dimensionsn>
            oa = OPATTR arg
            if oa and 0100b
                hayc = 1
            else
                hayv = 1
            endif
        ENDM

        if hayv
            mov   eax, 0
        endif

        FOR arg,<&dimensionsn>
            count = count + 1
            oa = OPATTR arg
            if oa and 0100b
                if isOA eq 0
                    dwidth2 = dwidth * TYPE nombre&_mtx
                else
                    dwidth2 = dwidth * TYPE nombre&_mtx_type
                endif
                dist = dist + (arg * dwidth2)
            else
                push  xax
                mov   eax, arg
                mov   ecx, dwidth
                mul   ecx        
                pop   xcx
                add   eax, ecx
            endif
            dwidth = dwidth * @ArgI(%count, <dimensions>)
         ENDM

        if hayv 
            if isStruct eq 1 
                if isOA eq 0
                    mov   ecx, TYPE nombre&_mtx
                else
                    mov   ecx, TYPE nombre&_mtx_type
                endif
                mul   ecx
            endif
            if isSmpMth eq 1 
              % add   xax, offset @CatStr(&nombre,<_mtx>)
                mtxTLS_usados = mtxTLS_usados + 1
           ;;     % echo @CatStr(%mtxTLS_usados)
              % if mtxTLS_usados gt mtxTLS_reservados
                    .err   incrementar reserva mtxTLS() en @FileCur
                endif
                if hayc
                  % add xax, dist
                endif
              % mov dword ptr SS:[xbp - mtxTLS_usados*@WordSize ], xax
            endif
        endif

        if hayv and hayc
            if isStruct eq 0    
                if isSmpMth eq 0
                    if isOA eq 0
                        EXITM @CatStr(&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx+ %dist ,<]>)
                    else
                        EXITM @CatStr(<[>,&PuntReg,<].>,&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx_type+ %dist ,<]>)
                    endif    
                else
                   % echo @CatStr(<add   XWORD ptr [xbp - >,%mtxTLS_usados*@WordSize,< ],>, %dist)
                   % @CatStr(<add   XWORD ptr SS:[xbp - >,%mtxTLS_usados*@WordSize,< ],>, %dist)
                   % echo EXITM <@CatStr(tipo,< ptr [xbp->,%mtxTLS_usados*@WordSize,<]>)>
                    EXITM <@CatStr(tipo,< ptr [xbp->,%mtxTLS_usados*@WordSize,<]>)>
                endif
            else
                if isSmpMth eq 0
                    EXITM @CatStr(&nombre,<_mtx>,<[>,xax + %dist ,<]>)
                else
                    add   XWORD ptr SS:[xbp - mtxTLS_usados*@WordSize ], %dist
                    EXITM <@CatStr(<[xbp->,mtxTLS_usados*@WordSize,<].>,&tipo)>
                endif
            endif

        elseif hayv
            if isStruct eq 0    
                if isSmpMth eq 0
                    if isOA eq 0
                        EXITM @CatStr(&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx ,<]>)
                    else
                        EXITM @CatStr(<[>,&PuntReg,<].>,&nombre,<_mtx>,<[>,xax * TYPE nombre&_mtx_type ,<]>)
                    endif
                else
                    EXITM <@CatStr(&nombre,<_mtx>,<[xbp->,mtxTLS_usados*@WordSize,<]>)>
                endif
            else
                if isSmpMth eq 0
                    if isOA eq 0
                        EXITM @CatStr(&nombre,<_mtx>,<[>,xax,<]>)
                    else
                        EXITM @CatStr(<[>,&PuntReg,<].>,&nombre,<_mtx>,<[>,xax,<]>)
                    endif
                else
                    EXITM <@CatStr(<[xbp->,mtxTLS_usados*@WordSize,<].>,&tipo)>
                endif
            endif
        elseif hayc
            if isOA eq 0
                EXITM @CatStr(&nombre,<_mtx>,<[>, %dist ,<]>)
            else
                EXITM @CatStr(<[>,&PuntReg,<].>,&nombre,<_mtx>,<[>, %dist ,<]>)
            endif
        endif
    ENDM
endm

DIM macro nombre, tipo, dimensions:VARARG
  % DIM_MASTER 0, 0, 0, nombre, tipo, <dimensions>
ENDM
DIMS macro nombre, tipo, dimensions:VARARG
  % DIM_MASTER 1, 0, 0, nombre, tipo, <dimensions>
ENDM
DIMOA macro nombre, tipo, dimensions:VARARG
  % DIM_MASTER 0, 0, 1, nombre, tipo, <dimensions>
ENDM
DIMSOA macro nombre, tipo, dimensions:VARARG
  % DIM_MASTER 0, 0, 1, nombre, tipo, <dimensions>
ENDM

mtxTLS macro punteros
    ifb <punteros>
      % mtxTLS_reservados = 4*@WordSize
    else
      % mtxTLS_reservados = &punteros*@WordSize
    endif
    mtxTLS_usados = 0
    %EXITM <mtxTLS_puntero[mtxTLS_reservados]:byte>
endm