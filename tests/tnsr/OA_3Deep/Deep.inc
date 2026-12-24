    deep_formulation macro ninputs, lhiddens, nhiddens, nhiddens2, noutputs
        local count 
        
        nlhiddens = &lhiddens
        TENSORM inputs , Real8, MTX_VECTOR, 1,^&ninputs
        TENSORM target , Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM outputs, Real8, MTX_VECTOR, 1,^&noutputs
        count = 0
        repeat nlhiddens
            TENSORM @CatStr(<hiddens>,%count), Real8, MTX_VECTOR, 1,^&nhiddens
            count = count + 1
       	    ;%echo @CatStr(%count)
         endm    

        TENSORM Theta_w, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens
        TENSORM Theta_b, Real8, MTX_VECTOR, 1,^&nhiddens

        count = 1
        repeat nlhiddens-1
            TENSORM @CatStr(<Psi_w>,%count), Real8, MTX_TENSOR, 2,_&nhiddens,^&nhiddens2
            TENSORM @CatStr(<Psi_b>,%count), Real8, MTX_VECTOR, 1,^&nhiddens
            count = count + 1
        endm

        TENSORM Phi_w  , Real8, MTX_TENSOR, 2,^&nhiddens,_&noutputs
        TENSORM Phi_b  , Real8, MTX_VECTOR, 1,^&noutputs
        
        count = 0
        repeat nlhiddens
            TENSORM @CatStr(<hcalc>,%count), Real8, MTX_VECTOR, 1,^&nhiddens
            count = count + 1
        endm
        ;TENSORM @CatStr(<hcalc>,%count), Real8, MTX_VECTOR, 1,^&noutputs
        
        TENSORM learn  , Real8, MTX_SCALAR, 0, 0.4

        TENSORM deltaL , Real8, MTX_VECTOR, 1,^&noutputs
     
        count = 0
        repeat nlhiddens
            TENSORM @CatStr(<deltaH>,%count) , Real8, MTX_VECTOR, 1,^&nhiddens2
            count = count + 1
        endm

        TENSORM deltaHO, Real8, MTX_TENSOR, 2,^&nhiddens,_&noutputs
        TENSORM deltaHH, Real8, MTX_TENSOR, 2,_&nhiddens,^&nhiddens2
        TENSORM deltaIH, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens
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

deep_procs macro
    tnsr_deep_train_R8 proc
        call tnsr_deep_forward_R8
        call tnsr_deep_backward_R8
        ret
    tnsr_deep_train_R8 endp
    
    tnsr_deep_forward_R8 proc uses xsi xdi xbx
        
        tSlv8 hcalc0 =  Theta_w @ inputs ; weigths    h   hi  i
        ;invoke_tR8 show, inputs
        ;invoke_tR8 show, Theta_w
        ;invoke_tR8 show, hcalc0

        tSlv8 hcalc0 += Theta_b          ; bias       h   h
        ;invoke_tR8 show, hcalc0
        tSlv8 hcalc0 #= logistic         ;            h   h 
        ;invoke_tR8 show, hcalc0


        count = 1
        repeat nlhiddens-1
	        tSlv8 @CatStr(<hcalc>,%count) =  @CatStr(<Psi_w>,%count) @ @CatStr(<hcalc>,%count-1) ; weigths    hh   h  h
	        ;invoke_tR8 show, @CatStr(<Psi_w>,%count)
	        ;invoke_tR8 show, @CatStr(<hcalc>,%count-1)
	        ;invoke_tR8 show, @CatStr(<hcalc>,%count)
	        tSlv8 @CatStr(<hcalc>,%count) += @CatStr(<Psi_b>,%count)                             ; bias       h    h
	        tSlv8 @CatStr(<hcalc>,%count) #= logistic                                            ;            h    h 
            count = count + 1
        endm

        tSlv8 outputs = @CatStr(<hcalc>,%nlhiddens-1) @ Phi_w   ; weigths    o   h   ho

        ;invoke_tR8 show, @CatStr(<hcalc>,%nlhiddens-1)
        ;invoke_tR8 show, Phi_w
        ;invoke_tR8 show, outputs

        tSlv8 outputs += Phi_b                                  ; bias       o   o
        ;invoke_tR8 show, outputs
        
        ret
    tnsr_deep_forward_R8 endp
    
    tnsr_deep_backward_R8 proc uses xsi xdi xbx

        DbgText "* - * tnsr_deep_backward * - *"
        ; Outputs_layer's neuron deltas 
        tSlv8 deltaL = outputs - target             ;   o   o
        ;invoke_tR8 show, deltaL
        tSlv8 deltaL *= learn                       ;   o   o
        ;invoke_tR8 show, outputs
        
        ; Hiddenn_layer's neuron deltas 
        tSlv8 @CatStr(<deltaH>,%nlhiddens-1) = Phi_w @ deltaL                       ;   h   ho  o
        ;invoke_tR8 show, Phi_w
        ;invoke_tR8 show, deltaL
        ;invoke_tR8 show, @CatStr(<deltaH>,%nlhiddens-1)

        tSlv8 @CatStr(<hcalc>,%nlhiddens-1)  #= logistic_deriv                      ;   h   h
        tSlv8 @CatStr(<deltaH>,%nlhiddens-1) *= @CatStr(<hcalc>,%nlhiddens-1)       ;   h   h

        count = nlhiddens-2
        repeat nlhiddens-1
	        tSlv8 @CatStr(<deltaH>,%count) = @CatStr(<Psi_w>,%count+1) @ @CatStr(<deltaH>,%count+1) ;   h   hh  h
	        ;invoke_tR8 show, @CatStr(<Psi_w>,%count+1) 
	        ;invoke_tR8 show, @CatStr(<deltaH>,%count+1) ;   h   hh  h
	        ;invoke_tR8 show, @CatStr(<deltaH>,%count) 
	        
	        tSlv8 @CatStr(<hcalc>,%count)  #= logistic_deriv                                        ;   h   h
	        tSlv8 @CatStr(<deltaH>,%count) *= @CatStr(<hcalc>,%count)                               ;   h   h
            count = count - 1
        endm
        
        ; update output_layer's weights
        tSlv8 Phi_b -= deltaL                                                   ;   o   o
        ;invoke_tR8 show, Phi_b

        tSlv8 deltaHO = @CatStr(<deltaH>,%nlhiddens-1) @ outputs                ;   ho  h   o
        ;invoke_tR8 show, outputs
        ;invoke_tR8 show, @CatStr(<deltaH>,%nlhiddens-1)
        ;invoke_tR8 show, deltaHO

        ;invoke_tR8 show, Phi_w
        tSlv8 Phi_w -= deltaHO                                                  ;   ho  ho
        ;invoke_tR8 show, Phi_w
        
        DbgText "** updates **"
        ; update no first hidden_layer's weights
        count = nlhiddens-1
        repeat nlhiddens-1
            tSlv8 @CatStr(<Psi_b>,%count) -= @CatStr(<deltaH>,%count)             ;   h   h
            ;invoke_tR8 show, @CatStr(<Psi_b>,%count)
            
            tSlv8 deltaHH = @CatStr(<deltaH>,%count) @ @CatStr(<hcalc>,%count-1)  ;   hh  h   h
            ;invoke_tR8 show, @CatStr(<deltaH>,%count)
            ;invoke_tR8 show, @CatStr(<hcalc>,%count-1)
            ;invoke_tR8 show, deltaHH
            
            tSlv8 @CatStr(<Psi_w>,%count) -= deltaHH                              ;   h  h    
            count = count - 1
        endm
        
        ; update first hidden_layer's weights
        tSlv8 Theta_b -= deltaH0                        ;   h   h
        tSlv8 deltaIH = deltaH0 @ inputs                ;   hi  h   i
        tSlv8 Theta_w -= deltaIH                        ;   hi  hi    
        
        ; error estimation
        ;tSlv8 loss = deltaL * deltaL 

        ret
    tnsr_deep_backward_R8 endp
endm
