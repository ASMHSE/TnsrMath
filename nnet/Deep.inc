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

		invoke_tR8 macro func1, args:VARARG
		    local sale, test1k
		    args2 textequ <>
		    ifidni <&func1>, <show>
		        ;if NetShort eq 0
		            exitm
		        ;endif
		    endif
		    for arg, <args>
		        args2 CATSTR args2,<,addr >,<arg>,<_tensor>
		    endm
		    invoke &func1&_R8 args2
		    :sale
		endm
    
    deep_formulation macro ninputs, lhiddens, nhiddens1, nhiddens2, noutputs, learning
        local count 
        
        nlhiddens = &lhiddens
        TENSORM inputs , Real8, MTX_VECTOR, 1,^&ninputs
        TENSORM target , Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM outputs, Real8, MTX_VECTOR, 1,^&noutputs
        count = 0
        repeat nlhiddens
            TENSORM @CatStr(<hiddens>,%count), Real8, MTX_VECTOR, 1,^&nhiddens1
            count = count + 1
       	    ;%echo @CatStr(%count)
         endm    

        TENSORM Theta_w, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens1
        TENSORM Theta_b, Real8, MTX_VECTOR, 1,^&nhiddens1

        count = 1
        repeat nlhiddens-1
            TENSORM @CatStr(<Psi_w>,%count), Real8, MTX_TENSOR, 2,_&nhiddens2,^&nhiddens1
            TENSORM @CatStr(<Psi_b>,%count), Real8, MTX_VECTOR, 1,^&nhiddens1
            count = count + 1
        endm

        TENSORM Phi_w  , Real8, MTX_TENSOR, 2,^&nhiddens1,_&noutputs
        TENSORM Phi_b  , Real8, MTX_VECTOR, 1,^&noutputs
        
        count = 0
        repeat nlhiddens
            TENSORM @CatStr(<hcalc>,%count), Real8, MTX_VECTOR, 1,^&nhiddens1
            count = count + 1
        endm
        
        TENSORM learn  , Real8, MTX_SCALAR, 0, learning

        TENSORM deltaL , Real8, MTX_VECTOR, 1,^&noutputs
     
        count = 0
        repeat nlhiddens
            TENSORM @CatStr(<deltaH>,%count) , Real8, MTX_VECTOR, 1,^&nhiddens1
            count = count + 1
        endm

        TENSORM deltaHO, Real8, MTX_TENSOR, 2,^&nhiddens1,_&noutputs
        TENSORM deltaHH, Real8, MTX_TENSOR, 2,_&nhiddens2,^&nhiddens1
        TENSORM deltaIH, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens1
    endm

    deep_init macro
        local count
        
        inputs_Init 
        outputs_Init
        count = 0
        repeat nlhiddens
            @CatStr(<hiddens>,%count,<_Init>)
            count = count+1
        endm    
        
        Theta_w_Init
        Theta_b_Init
        count = 1
        repeat nlhiddens-1
            @CatStr(<Psi_w>,%count,<_Init>)
            @CatStr(<Psi_b>,%count,<_Init>)
            count = count + 1
        endm
        Phi_w_Init
        Phi_b_Init
       
        count = 0
        repeat nlhiddens
            @CatStr(<hcalc>,%count,<_Init>)
            count = count + 1
        endm

        target_Init
        
        deltaL_Init

        count = 0
        repeat nlhiddens
            @CatStr(<deltaH>,%count,<_Init>)
            count = count + 1
        endm

        deltaHH_Init
        deltaHO_Init
        deltaIH_Init

        if NetInitiation eq 0
	        invoke_tR8 tnsr_InitRandom, Theta_w
	        invoke_tR8 tnsr_InitRandom, Theta_b
	        count = 1
	        repeat nlhiddens-1
	            invoke_tR8 tnsr_InitRandom, @CatStr(<Psi_w>,%count)
	            invoke_tR8 tnsr_InitRandom, @CatStr(<Psi_b>,%count)
	            count = count + 1
	        endm
	        invoke_tR8 tnsr_InitRandom, Phi_w
	        invoke_tR8 tnsr_InitRandom, Phi_b
        elseif NetInitiation eq 1
            invoke tnsr_InitXavier_R8, addr Theta_w_tensor,ninputs&_levels,nhiddens1&_levels
	        invoke tnsr_InitXavier_R8, addr Theta_b_tensor,ninputs&_levels,nhiddens1&_levels
	        count = 1
	        repeat nlhiddens-1
	            %invoke tnsr_InitXavier_R8, addr @CatStr(<Psi_w>,%count,<_tensor>),nhiddens1&_levels,nhiddens2&_levels
	            %invoke tnsr_InitXavier_R8, addr @CatStr(<Psi_b>,%count,<_tensor>),nhiddens1&_levels,nhiddens1&_levels
	            count = count + 1
	        endm
	        invoke tnsr_InitXavier_R8, addr Phi_w_tensor,nhiddens1&_levels,noutputs&_levels
	        invoke tnsr_InitXavier_R8, addr Phi_b_tensor,nhiddens1&_levels,noutputs&_levels
        else
	        invoke tnsr_InitKaiming_R8, addr Theta_w_tensor,ninputs&_levels
	        invoke tnsr_InitKaiming_R8, addr Theta_b_tensor,ninputs&_levels
        ;invoke_tR8 show, Theta_w
        ;invoke_tR8 show, Theta_b
	        count = 1
	        repeat nlhiddens-1
	            %invoke tnsr_InitKaiming_R8, addr @CatStr(<Psi_w>,%count,<_tensor>),nhiddens1&_levels
	            %invoke tnsr_InitKaiming_R8, addr @CatStr(<Psi_b>,%count,<_tensor>),nhiddens1&_levels
	            count = count + 1
	        endm
	        invoke tnsr_InitKaiming_R8, addr Phi_w_tensor,nhiddens1&_levels
	        invoke tnsr_InitKaiming_R8, addr Phi_b_tensor,nhiddens1&_levels
        endif

    endm
    deep_done macro
        local count
        
        inputs_Done 
        outputs_Done
        count = 0
        repeat nlhiddens
            @CatStr(<hiddens>,%count,<_Done>)
            count = count+1
        endm    
        
        Theta_w_Done
        Theta_b_Done
        count = 1
        repeat nlhiddens-1
            @CatStr(<Psi_w>,%count,<_Done>)
            @CatStr(<Psi_b>,%count,<_Done>)
            count = count + 1
        endm
        Phi_w_Done
        Phi_b_Done
        
        count = 0
        repeat nlhiddens
            @CatStr(<hcalc>,%count,<_Done>)
            count = count + 1
        endm
        target_Done
            
        deltaL_Done
            
        count = 0
        repeat nlhiddens
            @CatStr(<deltaH>,%count,<_Done>)
            count = count + 1
        endm
        deltaHH_Done
            
        deltaHO_Done
        deltaIH_Done
    endm

deep_procs macro ninputs, lhiddens, nhiddens1, nhiddens2, noutputs

   
    tnsr_deep_train_R8 proc
        call tnsr_deep_forward_R8
        call tnsr_deep_backward_R8
        ret
    tnsr_deep_train_R8 endp
    
    tnsr_deep_forward_R8 proc uses xsi xdi xbx
        
        if NetFunction eq 0
            activation textequ <logistic>
        elseif NetFunction eq NetFuncRelu
            activation textequ <relu>
        elseif NetFunction eq NetFuncTanH
            activation textequ <tanh>
        else
            activation textequ <hardswish>
        endif
        tnsr_setindex xsi,hcalc0, 0, nhiddens1
        tSlv8 hcalc0 =  Theta_w @ inputs    ; weigths    h1   ih1  i
        tSlv8 hcalc0 += Theta_b             ; bias       h1   h1
        ;invoke_tR8 show, hcalc0
        tSlv8 hcalc0 #= % activation        ;            h1 
        ;invoke_tR8 show, hcalc0

        count = 1
        repeat nlhiddens-1
            tnsr_setindex xsi,@CatStr(<hcalc>,%count-1),0,nhiddens1
            tnsr_setindex xsi,@CatStr(<hcalc>,%count),0,nhiddens2
            tSlv8 @CatStr(<hcalc>,%count) =  @CatStr(<hcalc>,%count-1) @ @CatStr(<Psi_w>,%count)  ; weigths  h1  h2h1  h2
            tSlv8 @CatStr(<hcalc>,%count) += @CatStr(<Psi_b>,%count)                              ; bias     h1    h1
            tSlv8 @CatStr(<hcalc>,%count) #= activation                                           ;          h1    h1 
            count = count + 1
        endm
        
        tnsr_setindex xsi,@CatStr(<hcalc>,%nlhiddens-1),0,nhiddens1
        tSlv8 outputs = @CatStr(<hcalc>,%nlhiddens-1) @ Phi_w   ; weigths    o   h1   h1o
        tSlv8 outputs += Phi_b                                  ; bias       o   o
        
        ret
    tnsr_deep_forward_R8 endp
    
    tnsr_deep_backward_R8 proc uses xsi xdi xbx

        if NetFunction eq 0
            activation_deriv textequ <logistic_deriv>
        elseif NetFunction eq NetFuncRelu
            activation_deriv textequ <relu_deriv>
        elseif NetFunction eq NetFuncTanH
            activation_deriv textequ <tanh_deriv>
        else
            activation_deriv textequ <hardswish_deriv>
        endif

        ; Outputs_layer's neuron deltas 
        tSlv8 deltaL = outputs - target             ;   o   o
        tSlv8 deltaL *= learn                       ;   o   o
        
        ; Hiddenn_layer's neuron deltas 
        tnsr_setindex xsi,@CatStr(<deltaH>,%nlhiddens-1),0, nhiddens1
        tSlv8 @CatStr(<deltaH>,%nlhiddens-1) = deltaL @ Phi_w                        ;   h1   h1o  o
        tSlv8 @CatStr(<hcalc>,%nlhiddens-1)  #= activation_deriv                      ;   h1
        tSlv8 @CatStr(<deltaH>,%nlhiddens-1) *= @CatStr(<hcalc>,%nlhiddens-1)       ;   h1   h1
        
        count = nlhiddens-2
        repeat nlhiddens-1
            tnsr_setindex xsi,@CatStr(<deltaH>,%count),0,nhiddens1
            tnsr_setindex xsi,@CatStr(<deltaH>,%count+1),0,nhiddens2
            tSlv8 @CatStr(<deltaH>,%count) = @CatStr(<deltaH>,%count+1) @ @CatStr(<Psi_w>,%count+1);   h1   h2  h2h1
            tSlv8 @CatStr(<hcalc>,%count)  #= activation_deriv                                        ;   h1
	        tSlv8 @CatStr(<deltaH>,%count) *= @CatStr(<hcalc>,%count)                               ;   h1   hx
            count = count - 1
	  endm

        ; update output_layer's weights
        tSlv8 Phi_b -= deltaL                                                    ;   o   o

        tnsr_setindex xsi,@CatStr(<deltaH>,%nlhiddens-1),0,nhiddens1
        tSlv8 deltaHO = outputs @ @CatStr(<deltaH>,%nlhiddens-1)                 ;   h1o  h1   o
        tSlv8 Phi_w -= deltaHO                                                   ;   h1o  h1o
        
        ; update no first hidden_layer's weights
        count = nlhiddens-1
        repeat nlhiddens-1
            tSlv8 @CatStr(<Psi_b>,%count) -= @CatStr(<deltaH>,%count)             ;   hx   hx
            tnsr_setindex xsi,@CatStr(<deltaH>,%count),0,nhiddens2
            tnsr_setindex xsi,@CatStr(<hcalc>,%count-1),0,nhiddens1
            tSlv8 deltaHH =  @CatStr(<hcalc>,%count-1) @ @CatStr(<deltaH>,%count) ;   h2h1  h2   h1
            tSlv8 @CatStr(<Psi_w>,%count) -= deltaHH                              ;   h2h1  h2h1    
            count = count - 1
        endm
        
        ; update first hidden_layer's weights
        tSlv8 Theta_b -= deltaH0                        ;   h1   h1
        tnsr_setindex xsi, deltaH0, 0, nhiddens1
        tSlv8 deltaIH = inputs @ deltaH0                ;   h1i  h1   i
        tSlv8 Theta_w -= deltaIH                        ;   hxi  hxi    
        
        ; error estimation
        ;tSlv8 loss = deltaL * deltaL 

        ret
    tnsr_deep_backward_R8 endp
endm
