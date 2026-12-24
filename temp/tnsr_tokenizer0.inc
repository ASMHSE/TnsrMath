TnsrTokenize macro Pos:req,Expression:=< >
    ;%echo tokenize Expression
	tk_pos		= 1
	tk_flag    	= 0
	tk_SqrBrkt 	= 0
	tk_error	= 0
	tk_exp		TEXTEQU <>
	tk_op		TEXTEQU <>
	tk_err_str  TEXTEQU <>

    tk_cplx INSTR 1,<Expression>,<i>
    IF tk_cplx GT 0
    	tk_txt TEXTEQU <>
        tkp_1    = 0
        tkge_pos = 1
    	FORC char,<&Expression>
    	    IF tkp_1 eq 0
				tk_switch INSTR 1,<[]()*/^,#=>,<&char>
				IF tk_switch GT 0
				    tkp_1 = 1
				ENDIF
				tk_switch INSTR 1,<i0123456789+-.eE>,<&char>
				IF tk_switch EQ 0
				    tkp_1 = 1
				ELSE
				    IF tk_switch  GT 1
    					tk_txt CATSTR tk_txt,<&char>
					ENDIF
				ENDIF
			ENDIF
    		tkge_pos = tkge_pos + 1
    	ENDM
    	
  	    IF tkp_1 eq 0
			tk_flag = TK_COMPLEX
			tk_exp TEXTEQU <>
    		EXITM tk_txt
  	    ENDIF
  	ENDIF    

	tk_pos	= 1
	tk_txt  TEXTEQU <>

	FORC char,<&Expression>
		IF tk_pos GE Pos 
			tk_switch INSTR 1,<[]()+-*/^,#=@·>,<&char>
			IF tk_switch EQ 0
				tk_flag = tk_flag OR TK_TXT
				tk_txt CATSTR tk_txt,<&char>
			ELSEIF tk_switch GE 5
				IF tk_SqrBrkt EQ 0
					tk_flag = tk_flag OR TK_OPRT
					tk_op SUBSTR <+-*/^,#=@·>,tk_switch-4,1
					EXITM
				ELSE
					tk_txt CATSTR tk_txt,<&char>
				ENDIF
			ELSE
				IFIDN <&char>,<!(>
					IF tk_SqrBrkt EQ 0
					    ;echo -- 5
						tk_exp TEXTEQU tk_get_expression(1,<%@SubStr(<&Expression>,%tk_pos)>)
						IF tkge_error EQ 1
							tk_error = 1
							tk_err_str  TEXTEQU <missing brace: '(' or ')'>
						ENDIF
						;echo -- 6
						IF (tk_flag AND TK_COMPLEX) EQ 0
   						    tk_flag = tk_flag OR TK_EXPR
    					    tk_pos = tk_pos + tkge_pos
    					ELSE
    					    tk_pos = tk_pos + tkge_pos
    					;    echo acá está    
    					ENDIF
						EXITM
					ELSE
						tk_txt CATSTR tk_txt,<&char>
					ENDIF
				ELSEIFIDN <&char>,<!)>
					IF tk_SqrBrkt EQ 0
						tk_error = 1
						tk_err_str  TEXTEQU <unexpected brace ')'>
						EXITM
					ELSE
						tk_txt CATSTR tk_txt,<&char>
					ENDIF
				ELSEIFIDN <&char>,<[>
					tk_SqrBrkt = tk_SqrBrkt + 1
					tk_txt CATSTR tk_txt,<&char>
					tk_flag = tk_flag OR TK_TXT
				ELSEIFIDN <&char>,<]>
					tk_SqrBrkt = tk_SqrBrkt - 1
					tk_txt CATSTR tk_txt,<&char>
				ENDIF
			ENDIF
		ENDIF
		tk_pos = tk_pos + 1
	ENDM

	IF tk_error EQ 1
		EXITM <>
	ELSEIF tk_SqrBrkt NE 0
		tk_err_str  TEXTEQU <missing square-bracket: [ or ]>
		tk_error = 1
		EXITM <>
	ENDIF

	IF ((tk_flag AND TK_TXT) NE 0) AND ((tk_flag AND TK_OPRT) NE 0)
	%	IFNB <tk_txt>
			tk_flag = TK_TXT
			EXITM tk_txt
		ELSE
			tk_flag = TK_OPRT
			tk_pos = tk_pos + 1
			EXITM tk_op
		ENDIF	
	ELSEIF ((tk_flag AND TK_EXPR) NE 0) AND ((tk_flag AND TK_TXT) NE 0)
	;%echo ---4 tk_txt
	%	IFNB <tk_txt>
			IF @Version LT 800
				IFIDN @TrimStr(%tk_txt),<XMM>
					tk_flag = TK_TXT
					tk_txt TEXTEQU tk_txt,<(>,tk_exp,<)>
					tk_exp TEXTEQU <>
					EXITM tk_txt
				ENDIF
			ENDIF
			EXITM tk_exp
		ELSE
			tk_flag = TK_EXPR
			EXITM tk_exp
		ENDIF		
	ELSEIF (tk_flag AND TK_OPRT) NE 0
		tk_flag = TK_OPRT
		tk_pos = tk_pos + 1
		EXITM tk_op
	ELSEIF (tk_flag AND TK_COMPLEX) NE 0
		tk_flag = TK_COMPLEX
		;tk_pos = tk_pos + 1
		EXITM tk_txt
	ELSEIF (tk_flag AND TK_EXPR) NE 0
		EXITM tk_exp
	ELSE	
		EXITM tk_txt
	ENDIF
endm

ll_TnsrTokenize macro SlvPath:req,SubExpr:req,Expression:=<>
	
	%echo TnsrTokenize Expression
	tmt_pos = 1
	tmt_nesting = 1
	tmt_brc_pos INSTR 1,<&Expression>,<!)!(>
	IF tmt_brc_pos	; bugfix for masm - it fails on expr. with deep brace nestings
		tmt_expr TEXTEQU @RepAllStr(1,<&Expression>,<!)!(>,<!)*!(>)
	ELSE
		tmt_expr TEXTEQU <&Expression>
	ENDIF
	tmt_flag = 0
	tmt_error = 0
	tmt_err_txt TEXTEQU <>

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
	tmt_iTop	 = 2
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
				tmt_on_oprt SlvPath,SubExpr
			ELSEIF (tk_flag AND TK_EXPR) NE 0
				tmt_on_expr SlvPath,SubExpr
			ELSEIF ((tk_flag AND TK_TXT) NE 0) OR ((tk_flag AND TK_COMPLEX) NE 0)
				IF fslv_is_reg_const(<%tk_txt>)		;; 10122012: % removed
					tmt_iLast=ll_insert(SlvPath,%tmt_iNext,0)
					IF fsir_flg LE 3
						IF fsir_flg EQ 1
							ll_set_data SlvPath,%tmt_iLast,2,%(TMT_FLT OR (tmt_flag AND TMT_NEG))
						ELSEIF fsir_flg EQ 2
							ll_set_data SlvPath,%tmt_iLast,2,%(TMT_INT OR (tmt_flag AND TMT_NEG))
						ELSE
						    ;echo pasa 1	
							ll_set_data SlvPath,%tmt_iLast,2,%TMT_CPLX
						ENDIF
						ll_set_data SlvPath,%tmt_iLast,1,%fsir_txt
					ELSE
						ll_set_data SlvPath,%tmt_iLast,2,%(TMT_TXT OR (tmt_flag AND TMT_NEG))
						ll_set_data SlvPath,%tmt_iLast,1,%fsir_txt
					ENDIF
					tmt_pos = tk_pos
				;	%echo ..7  @CatStr(%tmt_pos)
				ELSE
    	            IF (tk_flag AND TK_COMPLEX) NE 0
    	                tmt_expr textequ <tmt_txt>
    	                IF @ScanForComplex(%tmt_pos,%tmt_expr) EQ 3
						    tmt_iLast=ll_insert(SlvPath,%tmt_iNext,0)
						    ll_set_data SlvPath,%tmt_iLast,2,%TMT_CPLX
						    ll_set_data SlvPath,%tmt_iLast,1,%tk_txt
						    ;%echo tmt_iLast=ll_insert(SlvPath,%tmt_iNext,0)
						    ;%echo ll_set_data SlvPath,%tmt_iLast,2,%TMT_CPLX
						    ;%echo ll_set_data SlvPath,%tmt_iLast,1,%tk_txt
						    sff_numstr textequ <%tk_txt>
						    
						    tmt_pos = tk_pos
							tmt_pos = sff_pos
					;%echo ..8  @CatStr(%tmt_pos)

						    ;EXITM
						ELSE
						    .err  bad complex
						ENDIF
                    ELSE 
						IF @ScanForFlt(%tmt_pos,%tmt_expr) GE 1
							tmt_iLast=ll_insert(SlvPath,%tmt_iNext,0)
							IF ll_is_defined(SlvPath,%tmt_iNext,2)					;; 070711
								IF ll_get_data(SlvPath,%tmt_iNext,2) AND TMT_OPRT	;; x-const -> x+(-const)
									IFIDNI ll_get_data(SlvPath,%tmt_iNext,1),<->	;;
										IFDIF Tokenize(%sff_pos,%tmt_expr),<^>		;; 080711: x-const^y -> keep
											@SFF_NegValue							;; 10122012: correct sign change
											ll_set_data SlvPath,%tmt_iNext,1,<+>	;;
										ENDIF										;;
									ENDIF											;;
								ENDIF                                               ;;
							ENDIF													;;
							IF sff_type EQ 1
								ll_set_data SlvPath,%tmt_iLast,2,%TMT_FLT
							ELSE
								ll_set_data SlvPath,%tmt_iLast,2,%TMT_INT
							ENDIF
							ll_set_data SlvPath,%tmt_iLast,1,%sff_numstr
							tmt_pos = sff_pos
						ELSE
							tmt_iLast=ll_insert(SlvPath,%tmt_iNext,0)
							IFIDNI @TrimStr(%tk_txt),<pi>
								ll_set_data SlvPath,%tmt_iLast,2,%(TMT_PI OR TMT_FLT OR (tmt_flag AND TMT_NEG))
								ll_set_data SlvPath,%tmt_iLast,1,<pi>
							ELSE
								ll_set_data SlvPath,%tmt_iLast,2,%(TMT_TXT OR (tmt_flag AND TMT_NEG))
								ll_set_data SlvPath,%tmt_iLast,1,%tk_txt
							ENDIF
							tmt_pos = tk_pos
						ENDIF
					ENDIF
				ENDIF
				tmt_flag = 0
			ELSE
;			    %echo tmt_nesting
				IF tmt_nesting EQ 1
					EXITM
				ELSE
					; restore state (return from nesting)
					tmt_nesting = tmt_nesting - 1
					tmt_expr TEXTEQU @CatStr(<tmt_as_>,%tmt_nesting,<_expr>)
				%	FOR param,<@CatStr(<tmt_as_>,%tmt_nesting,<_vars1>)>
						param
					ENDM
				%	FOR param,<@CatStr(<tmt_as_>,%tmt_nesting,<_vars2>)>
						param
					ENDM
					tmt_flag = TMT_END_OF_EXPR
				ENDIF
			ENDIF
		ENDIF
		;ll_DebugOut SlvPath,2,8,1,width=15,<<ralign=1,tmt=1>>
		IF tmt_error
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
