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

ttmt_on_oprt macro SlvPath,SubExpr
    IF ((tmt_flag AND (TMT_PLUS OR TMT_MINUS)) NE 0) AND @InStr(1,<+->,%tk_op) NE 0
        tmt_error = 1
        tmt_err_txt TEXTEQU <double sign not allowed: <++>,<-->,<+->,<-+>>
        EXITM
%    ELSEIF ((tmt_flag AND (TMT_BEGIN_EXPR OR TMT_COMMA OR TMT_OPRT)) NE 0) AND @InStr(1,<+->,%tk_op) NE 0
        tmt_pos  = tk_pos
        tmt_flag = (TMT_NEG*@InStr(1,%tk_op,<->))
        EXITM
    ELSEIF (tmt_flag AND (TMT_NEG OR TMT_OPRT))
        tmt_error = 1
        tmt_err_txt TEXTEQU <invalid combination of operators: error near pos.: >,%tk_pos
        EXITM
    ELSE
        IF @InStr(1,<+->,%tk_op) NE 0
            ; optimazion for: A+B*C
            tmt_pps = 0
;            IF tmt_sum EQ 0 AND tmt_prdct EQ 0 AND tmt_exp EQ 0
;                IFIDN tk_op,<+>
;                    tmt_pps = 1
;                ENDIF
;            ENDIF
            
            ;alloc new top-node and prepare previous for usage 
            ;IF tmt_nesting EQ 1                                ; comment: 15102012
            ;    tmt_iNext = tmt_iTop                            ;
            ;    tmt_iTop = ll_insert(SlvPath,%tmt_iTop,0)        ;
            ;ELSE                                                ;
                tmt_iNext = ll_insert(SlvPath,%tmt_iTop)
            ;ENDIF
            ll_set_data SlvPath,%tmt_iNext,2,%TMT_OPRT
            ll_set_data SlvPath,%tmt_iNext,1,%tk_op
            
            tmt_exp = 0
            tmt_prdct = 0
            tmt_sum = tmt_sum+1
            tmt_iLastSum = tmt_iNext
            tmt_iLastPrdct = tmt_iNext
            tmt_iBeginPrdct = tmt_iNext
            tmt_iSub = tmt_iBeginPrdct
        ELSEIF @InStr(1,<*@·>,%tk_op) NE 0
                IF tmt_prdct EQ 0 AND tmt_sum NE 0 AND tmt_exp EQ 0 ;
                    tmt_iTmp=ll_insert(SlvPath,%tmt_iLast,0)
                    IF tmt_pps EQ 0
                        ll_set_data SlvPath,%tmt_iTmp,2,%TMT_POP
                        ll_set_data SlvPath,%tmt_iTmp,1,<pop>
                    ENDIF
                    tmt_iLast=ll_move(SlvPath,%tmt_iLast,%tmt_iLastSum)
                    IF tmt_pps
                        ll_set_data SlvPath,%tmt_iTmp,2,ll_get_data(SlvPath,%ll_get_previous(SlvPath,%tmt_iLast),2)
                        ll_set_data SlvPath,%tmt_iTmp,1,ll_get_data(SlvPath,%ll_get_previous(SlvPath,%tmt_iLast),1)
                        foo=ll_delete(SlvPath,ll_get_previous(SlvPath,%tmt_iLast))
                    ENDIF
                    tmt_iLastSum = tmt_iTmp
                    IF tmt_pps EQ 0
                        tmt_iTmp=ll_insert(SlvPath,%tmt_iLast,0)
                        ll_set_data SlvPath,%tmt_iTmp,2,%TMT_PUSH
                        ll_set_data SlvPath,%tmt_iTmp,1,<push>
                    ENDIF

                tmt_exps = 0
                IF tmt_exp
                    IF tmt_prdct OR tmt_exp GT 1
                        tmt_iLast = tmt_iLastPrdct
                    ENDIF
                    tmt_exp = 0
                    tmt_exps = 1
                ENDIF

                tmt_iNext = ll_insert(SlvPath,%tmt_iLast,0)
                ll_set_data SlvPath,%tmt_iNext,2,%TMT_OPRT
                ll_set_data SlvPath,%tmt_iNext,1,%tk_op

                IF tmt_prdct EQ 0
                    tmt_iBeginPrdct = tmt_iLast
                    IF tmt_exps
                        tmt_iLastPrdct = tmt_iNext
                    ELSE
                        tmt_iLastPrdct = tmt_iLast
                    ENDIF
                ELSE
                    tmt_iLastPrdct = tmt_iNext
                ENDIF
                tmt_iSub = tmt_iLastPrdct
                
                tmt_prdct = 1
            ENDIF
        ENDIF

        tmt_pos  = tk_pos
        tmt_flag = TMT_OPRT
        IFIDN tk_op,<+>
            tmt_flag = TMT_OPRT OR TMT_PLUS
        ELSEIFIDN tk_op,<->
            tmt_flag = TMT_OPRT OR TMT_MINUS
        ENDIF
    ENDIF
endm



TnsrTokenize macro Pos:req,Expression:=< >
    ;%echo tokenize Expression
    tk_pos      = 1
    tk_flag     = 0
    tk_SqrBrkt  = 0
    tk_error    = 0
    tk_txt      TEXTEQU <>
    tk_exp      TEXTEQU <>
    tk_op       TEXTEQU <>
    tk_err_str  TEXTEQU <>

    FORC char,<&Expression>
        IF tk_pos GE Pos 
            tk_switch INSTR 1,<+-*@·#>,<&char>
            IF tk_switch EQ 0
                tk_flag = tk_flag OR TK_TXT
                tk_txt CATSTR tk_txt,<&char>
            ELSE
                tk_flag = tk_flag OR TK_OPRT
                tk_op SUBSTR <+-*@·#>,tk_switch,1
                EXITM
            ENDIF
        ENDIF
        tk_pos = tk_pos + 1
    ENDM

;exitm<>
    IF tk_error EQ 1
        EXITM <>
    ENDIF

    IF ((tk_flag AND TK_TXT) NE 0) AND ((tk_flag AND TK_OPRT) NE 0)
    %    IFNB <tk_txt>
            tk_flag = TK_TXT
            EXITM tk_txt
        ELSE
            tk_flag = TK_OPRT
            tk_pos = tk_pos + 1
            EXITM tk_op
        ENDIF    
    ELSEIF (tk_flag AND TK_OPRT) NE 0
        tk_flag = TK_OPRT
        tk_pos = tk_pos + 1
        EXITM tk_op
    ELSE    
        EXITM tk_txt
    ENDIF
endm

ll_TnsrTokenize1 macro SlvPath:req,SubExpr:req,Expression:=<>
    
    %echo TnsrTokenize Expression
    tmt_pos = 1
    tmt_nesting = 1
    tmt_brc_pos INSTR 1,<&Expression>,<!)!(>
    IF tmt_brc_pos    ; bugfix for masm - it fails on expr. with deep brace nestings
        tmt_expr TEXTEQU @RepAllStr(1,<&Expression>,<!)!(>,<!)*!(>)
    ELSE
        tmt_expr TEXTEQU <&Expression>
    ENDIF
    tmt_flag = 0
    tmt_error = 0
    tmt_err_txt TEXTEQU <>
    tmt_size SIZESTR tmt_expr

    ll_create SlvPath,2
    lst_create SubExpr
    
    tmt_iNode = 1
    tmt_prdct = 0
    tmt_sum = 0
    tmt_exp = 0
    tmt_pps = 0
    tmt_exps = 0
    tmt_iSub = 0
    tmt_iTmp = 0
    tmt_iLast = 1
    tmt_iNext = 1
    tmt_iLastSum = 1
    tmt_iTop     = 2
    tmt_iLastPrdct = 1
    tmt_iBeginPrdct = 3
        
    tmt_flag = TMT_BEGIN_EXPR
    WHILE 1
        ;echo While loop
        tmt_txt TEXTEQU TnsrTokenize(%tmt_pos,%tmt_expr)
        %echo -- tmt_txt
        IF tk_error EQ 1
            EXITM
        ELSE
            IF (tk_flag AND TK_OPRT) NE 0
                ttmt_on_oprt SlvPath,SubExpr
            ELSEIF (tk_flag AND TK_TXT) NE 0
                tmt_iLast = ll_insert(SlvPath,%tmt_iNext,0)
                IFIDNI @TrimStr(%tk_txt),<pi>
                    ll_set_data SlvPath,%tmt_iLast,2,%(TMT_PI OR TMT_FLT OR (tmt_flag AND TMT_NEG))
                    ll_set_data SlvPath,%tmt_iLast,1,<pi>
                ELSE
                    ll_set_data SlvPath,%tmt_iLast,2,%(TMT_TXT OR (tmt_flag AND TMT_NEG))
                    ll_set_data SlvPath,%tmt_iLast,1,%tk_txt
                ENDIF
                tmt_pos = tk_pos
                tmt_flag = 0
            ENDIF
        ENDIF
        ;ll_DebugOut SlvPath,2,8,1,width=15,<<ralign=1,tmt=1>>
        IF tmt_error
            EXITM
        ENDIF
        IF tmt_pos GE tmt_size
            EXITM
        ENDIF
    ENDM

    IF tk_error EQ 1
        tmt_error = 1
        tmt_err_txt TEXTEQU tk_err_str
        EXITM
    ELSEIF (tmt_flag AND TMT_OPRT) NE 0
        tmt_error = 1
        tmt_err_txt TEXTEQU <missing operand: check for double operators (if used, also check predefined expressions)>
        EXITM
    ELSEIF tmt_error EQ 1
        EXITM
    ENDIF
endm

ll_TnsrTokenize macro letters:req,Destination:req,Expression:=<>
    local tope
    %echo TnsrTokenize Destination Expression
    tmt_pos = 1
    tmt_expr TEXTEQU <&Expression>
    tmt_flag = 0
    tmt_error = 0
    tmt_err_txt TEXTEQU <>
    tmt_size SIZESTR tmt_expr
       
    tmt_opn = 0
    tmt_dot = 0
    tmt_arr = 0
    tmt_mul = 0
    tmt_add = 0
    tmt_sub = 0
    tmt_tst = 0    
    tmt_slf = 0
    tmt_nlf = 0
    tmt_slp = 0
    
    WHILE 1
        ;echo While loop
        tmt_txt TEXTEQU @TrimStr(TnsrTokenize(%tmt_pos,%tmt_expr))
        %echo -- tmt_txt
        IF tk_error EQ 1
            EXITM
        ELSE
            IF (tk_flag AND TK_OPRT) NE 0
                %echo 99 @CatStr(<tmt_opn_>,%tmt_opn)
                @CatStr(<tmt_opn_>,%tmt_opn) textequ  tmt_txt
                %echo ccc @CatStr(<tmt_opn_>,%tmt_opn)
                tmt_opn = tmt_opn + 1
                IFIDN tmt_txt, <@>
                    echo arroba
                    tmt_nlf = tmt_nlf + 1
                ELSEIFIDN tmt_txt, <·>
                    tmt_nlf = tmt_nlf + 1
                ELSEIFIDN tmt_txt, <#>
                    tmt_nlf = tmt_nlf + 1
                ELSEIFIDN tmt_txt, <*>
                    tmt_mul = tmt_mul + 1
                    tmt_slf = tmt_slf + 1
                ELSEIFIDN tmt_txt, <->
                    tmt_sub = tmt_sub + 1
                    tmt_slf = tmt_slf + 1
                ELSEIFIDN tmt_txt, <+>
                    tmt_add = tmt_add + 1
                    tmt_slf = tmt_slf + 1
                ENDIF      
            ELSEIF (tk_flag AND TK_TXT) NE 0
                @CatStr(<tmt_tst_>,%tmt_tst) textequ tmt_txt
                tmt_tst = tmt_tst + 1 
            ENDIF
            tmt_pos = tk_pos
            tmt_flag = 0
        ENDIF
        IF tmt_error
            EXITM
        ENDIF
        IF tmt_pos GE tmt_size
            EXITM
        ENDIF
    ENDM
   %echo +- @CatStr(%tmt_tst)  @CatStr(%tmt_opn) 
   % IF((tmt_tst-1) GT tmt_opn) AND (tmt_tst GT 1)
        tmt_error = 1
        tmt_err_txt TEXTEQU <unbalanced operation: check for missing operators.>
        EXITM
    ENDIF    
    
    IF (tmt_opn GE tmt_tst) AND (tmt_tst GE 1)
        tmt_error = 1
        tmt_err_txt TEXTEQU <unbalanced operation: check for missing tensors.>
        EXITM
    ENDIF    

    IF tk_error EQ 1
        tmt_error = 1
        tmt_err_txt TEXTEQU tk_err_str
        EXITM
    ELSEIF (tmt_flag AND TMT_OPRT) NE 0
        tmt_error = 1
        tmt_err_txt TEXTEQU <missing operand: check for double operators (if used, also check predefined expressions)>
        EXITM
    ELSEIF tmt_error EQ 1
        EXITM
    ENDIF
    
    IF tmt_tst EQ 1
        %IFIDN <@CatStr(%@CatStr(<tmt_tst_>,0),_idx)>,<@CatStr(%@CatStr(&Destination,_idx))>
            echo equals
            goto copy
        ELSE
            echo non equals
            %echo  @CatStr(%@CatStr(&Destination,_idx))
            %echo @CatStr(%@CatStr(<tmt_tst_>,0),_idx)

            %largoD = @SizeStr( <%Destination&_idx>)
            %largoO = @SizeStr( <%@CatStr(%@CatStr(<tmt_tst_>,0),_idx)>)
            %echo @CatStr(%largoD)    ppp
        ;    %echo @CatStr(%largoO)  
            %IF largoD eq largoO
                
                tope = largoD shr 1
                top2 = tope
            ;    %echo tope @CatStr(%tope)
                cta1 = 1
                equals1 = 0
                O1 TEXTEQU @CatStr(%@CatStr(<tmt_tst_>,0),_idx)

                repeat tope
                    ;%echo enD1 = @InStr(<@CatStr(<&Destination>,<_idx>)>, %cta, 2)
                ;   %echo cta1 @CatStr(%cta1) Destination&_idx
                    enD1 textequ @SubStr(@CatStr(%@CatStr(&Destination,_idx)), %cta1, 2)
                ;    % echo enD1 ;@SubStr(<Destination&_idx>, %cta, 2)
                    ;%echo ·· @CatStr(<&Destination>,<_idx>) ·· enD1 @CatStr(%enD1)
                    if 1
                    cta2 = 1
                    repeat top2
                       ;%echo cta2 @CatStr(%cta2)
                       ; %echo 555 O1
          ;              enO1 textequ @SubStr(@CatStr(%@CatStr(<tmt_tst_>,0),_idx),%cta2, 2)
                        enO1 textequ <@SubStr(<%@CatStr(%@CatStr(<tmt_tst_>,0),_idx)>,%cta2, 2)>
                    ;    %echo -- enO1  ;%@SubStr(O1,%cta2, 2)
                        ;%echo -- @CatStr(%enO1)
                        
                        %if enO1 ne enD1
                            equals1 = 1
                        endif
                        cta2 = cta2 + 2
                        % echo
                    endm 
                    endif
                    cta1 = cta1 + 2
                endm
                if equals1 eq 1
                        echo no hay igual index
                        %echo        invoke transpose_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                        invoke transpose_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                        EXITM    
                else
                    goto copy
                endif
            ELSE
                echo Check contraction
                goto contraction
                ;tmt_error = 1
                ;tmt_err_txt TEXTEQU <no operation available for tensors with differents ranks>
            ENDIF
            exitm 
        ENDIF
        exitm
    ELSE
        %IF tmt_nlf EQ 1
            %IFIDN <tmt_opn_0>, <@>
               % invoke mul_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                            addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                               
            %ELSEIFIDN <tmt_opn_0>, <#>             ; functions on elements
               % invoke @CatStr(<tnsr_elem>,%@CatStr(<tmt_tst_>,1),<_>,&letters),\
                            addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                            addr @CatStr(&Destination,<_tensor>)
            
            %ELSEIFIDN <tmt_opn_0>, <·>
                %echo Dot TensorSpaceMinkowski @CatStr(TensorSpaceMinkowski)
                ifndef TensorSpaceMinkowski
                    invoke dotquat_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                   addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>), addr @CatStr(&Destination,<_tensor>) 
                else       
                    if TensorSpaceMinkowski eq 0
                        invoke dotquat_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>), addr @CatStr(&Destination,<_tensor>) 
                    elseif TensorSpaceMinkowski eq 1
                        invoke dotquatPP_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>), addr @CatStr(&Destination,<_tensor>) 
                    elseif TensorSpaceMinkowski eq 2
                        invoke dotquatSR_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                    endif
                endif                    
            ENDIF
        %ELSEIF tmt_nlf GT 1
            tmt_error = 1
            tmt_err_txt TEXTEQU <this operator must be unique in equation>
            exitm
        ELSE
            if tmt_mul eq 2
                  % IF @CatStr(%@CatStr(<tmt_tst_>,0),<tipeofobject>) eq MTX_LEVICIVITA
                    invoke vecprod_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,2),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                       EXITM
                ENDIF
            endif
            if tmt_mul eq 3
               echo hay 3 *
                  % IF @CatStr(%@CatStr(<tmt_tst_>,1),<tipeofobject>) eq MTX_LEVICIVITA
                       echo hay Levi-Civita
%echo                    invoke scalprod_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,2),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,3),<_tensor>), addr @CatStr(&Destination,<_tensor>)
             %       invoke scalprod_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,1),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,2),<_tensor>),\
                                    addr @CatStr(%@CatStr(<tmt_tst_>,3),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                       EXITM
                ENDIF
            endif
            turn = 0
           % IF @CatStr(&Destination,<tipeofobject>) eq MTX_SCALAR
                tmt_sca = 1
            ELSE
                tmt_sca = 0
            ENDIF

            repeat tmt_slf
                 turn1 = turn +1
               % IF @CatStr(%@CatStr(<tmt_tst_>,%turn1),<tipeofobject>) eq MTX_SCALAR
                    tnsr_input2 textequ <scalar>
                ELSE
                    tnsr_input2 textequ <elem>
                ENDIF
                %IFIDN <@CatStr(<tmt_opn_>,%turn)>, <+>
                    tnsr_op2 textequ <sum>
                %ELSEIFIDN <@CatStr(<tmt_opn_>,%turn)>, <->
                    tnsr_op2 textequ <sub>
                %ELSEIFIDN <@CatStr(<tmt_opn_>,%turn)>, <*>
                    tnsr_op2 textequ <mul>
                ENDIF
                If tmt_sca eq 0
                    IF tmt_slp eq 0
                       % invoke @CatStr(<tnsr_>,%tnsr_input2,%tnsr_op2,<_>,&letters), addr @CatStr(%@CatStr(<tmt_tst_>,%turn),<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,%turn1),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                       tmt_slp = 1                
                    ELSE
                       % invoke @CatStr(<tnsr_slf>,%tnsr_input2,%tnsr_op2,<_>,&letters), addr @CatStr(&Destination,<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,%turn1),<_tensor>)
                    ENDIF
                ELSE
                    IF tmt_slp eq 0
                       % invoke @CatStr(<tnsr_sca>,%tnsr_op2,<_>,&letters), addr @CatStr(%@CatStr(<tmt_tst_>,%turn),<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,%turn1),<_tensor>), addr @CatStr(&Destination,<_tensor>)
                       tmt_slp = 1                
                    ELSE
                       % invoke @CatStr(<tnsr_slfsca>,%tnsr_input2,%tnsr_op2,<_>,&letters), addr @CatStr(&Destination,<_tensor>),\
                                       addr @CatStr(%@CatStr(<tmt_tst_>,%turn1),<_tensor>)
                    ENDIF
                ENDIF     
                turn = turn + 1
            endm    
        
        ENDIF
    echo -------- &&& --------------------
        ;EXITM    
    ENDIF
EXITM
      :copy    
%echo        invoke tnsr_copy_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>), addr @CatStr(&Destination,<_tensor>)
        invoke tnsr_copy_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>), addr @CatStr(&Destination,<_tensor>)
        EXITM
      :contraction  
% echo        invoke contraction_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>), addr @CatStr(&Destination,<_tensor>)
        invoke contraction_&letters, addr @CatStr(%@CatStr(<tmt_tst_>,0),<_tensor>), addr @CatStr(&Destination,<_tensor>)
        EXITM    

endm

ll_TnsrExpand macro letters:req,Destination:req,Expression:req,tnsrop:req
    IFIDN <&tnsrop>, <+>
        nameop textequ <sum>
    ELSEIFIDN <&tnsrop>, <->
        nameop textequ <sub>
    ELSEIFIDN <&tnsrop>, <*>
        nameop textequ <mul>
    ENDIF
    % IF @CatStr(&Destination,<tipeofobject>) eq MTX_SCALAR
        % IF @CatStr(&Expression,<tipeofobject>) eq MTX_SCALAR
            % invoke @CatStr(<tnsr_slfsca>,%nameop,<_>,&letters), addr @CatStr(&Destination,<_tensor>),\
                                   addr @CatStr(&Expression,<_tensor>)
        ELSE
            .err  scalar destination need scalar argument
        ENDIF    
    ELSE
        % IF @CatStr(&Expression,<tipeofobject>) eq MTX_SCALAR
            % invoke @CatStr(<tnsr_slfscalar>,%nameop,<_>,&letters), addr @CatStr(&Destination,<_tensor>),\
                               addr @CatStr(&Expression,<_tensor>)
        ELSE
            % invoke @CatStr(<tnsr_slfelem>,%nameop,<_>,&letters), addr @CatStr(&Destination,<_tensor>),\
                               addr @CatStr(&Expression,<_tensor>)
        ENDIF                       
    ENDIF                            
    
    EXITM
endm

ll_TnsrFunction macro letters:req,Destination:req,Expression:req,tnsrop:req
   % IF @CatStr(&Destination,<tipeofobject>) eq MTX_SCALAR
        % invoke @CatStr(<tnsr_slfscalar>,&Expression,<_>,&letters), addr @CatStr(&Destination,<_tensor>)
    ELSE
        % invoke @CatStr(<tnsr_slfelem>,&Expression,<_>,&letters), addr @CatStr(&Destination,<_tensor>)
    ENDIF    
    EXITM
endm

SetTensorSpace macro nombre, tipo
    ifidn <&tipo>,<PP>
        value = 1
    elseifidn <&tipo>,<SR>
        value = 2
    else
        value = 0
    endif
    %TensorSpace&nombre = value    
endm