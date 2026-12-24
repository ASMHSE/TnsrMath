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

    twoh_formulation macro ninputs, nhiddens1, nhiddens2, noutputs, learning
        local count 
        
        TENSORM inputs  , Real8, MTX_VECTOR, 1,^&ninputs
        TENSORM target  , Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM outputs , Real8, MTX_VECTOR, 1,^&noutputs
        TENSORM hiddens1, Real8, MTX_VECTOR, 1,^&nhiddens1
        TENSORM hiddens2, Real8, MTX_VECTOR, 1,^&nhiddens2

        TENSORM Theta_w , Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens1
        TENSORM Theta_b , Real8, MTX_VECTOR, 1,^&nhiddens1

        TENSORM Psi_w   , Real8, MTX_TENSOR, 2,_&nhiddens2,^&nhiddens1
        TENSORM Psi_b   , Real8, MTX_VECTOR, 1,^&nhiddens2

        TENSORM Phi_w   , Real8, MTX_TENSOR, 2,^&nhiddens2,_&noutputs
        TENSORM Phi_b   , Real8, MTX_VECTOR, 1,^&noutputs
        
        TENSORM hcalc0, Real8, MTX_VECTOR, 1,^&nhiddens1
        TENSORM hcalc1, Real8, MTX_VECTOR, 1,^&nhiddens2
        
        TENSORM learn  , Real8, MTX_SCALAR, 0, learning
        
        TENSORM deltaL , Real8, MTX_VECTOR, 1,^&noutputs
     
        TENSORM deltaH0, Real8, MTX_VECTOR, 1,^&nhiddens1
        TENSORM deltaH1, Real8, MTX_VECTOR, 1,^&nhiddens2

        TENSORM deltaHO, Real8, MTX_TENSOR, 2,^&nhiddens2,_&noutputs
        TENSORM deltaHH, Real8, MTX_TENSOR, 2,_&nhiddens2,^&nhiddens1
        TENSORM deltaIH, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens1
    endm
    twoh_init macro
        local count
        
        inputs_Init 
        outputs_Init
        hiddens1_Init
        hiddens2_Init
        
        Theta_w_Init
        Theta_b_Init

        Psi_w_Init
        Psi_b_Init

        Phi_w_Init
        Phi_b_Init
       
        hcalc0_Init
        hcalc1_Init

        target_Init
        
        deltaL_Init

        deltaH0_Init
        deltaH1_Init

        deltaHH_Init
        deltaHO_Init
        deltaIH_Init

        invoke_tR8 tnsr_InitRandom, Theta_w
        invoke_tR8 tnsr_InitRandom, Theta_b
        invoke_tR8 tnsr_InitRandom, Psi_w
        invoke_tR8 tnsr_InitRandom, Psi_b
        invoke_tR8 tnsr_InitRandom, Phi_w
        invoke_tR8 tnsr_InitRandom, Phi_b

    endm
    twoh_done macro
        local count
        
        inputs_Done 
        outputs_Done
        hiddens1_Done
        hiddens2_Done
        
        Theta_w_Done
        Theta_b_Done
        Psi_w_Done
        Psi_b_Done
        Phi_w_Done
        Phi_b_Done
        
        hcalc0_Done
        hcalc1_Done

        target_Done
            
        deltaL_Done
            
        deltaH0_Done
        deltaH1_Done

        deltaHH_Done
        deltaHO_Done
        deltaIH_Done
    endm

twoh_procs macro
    tnsr_twoh_train_R8 proc
        call tnsr_twoh_forward_R8
        call tnsr_twoh_backward_R8
        ret
    tnsr_twoh_train_R8 endp
    
    tnsr_twoh_forward_R8 proc uses xsi xdi xbx
        
        tSlv8 hcalc0 =  inputs @ Theta_w     ; weigths    h1   h1i  i
        tSlv8 hcalc0 += Theta_b             ; bias       h1   h1
        tSlv8 hcalc0 #= logistic            ;            h1

	 tSlv8 hcalc1 =  hcalc0 @ Psi_w        ; weigths    h2   h1h2  h1
	 tSlv8 hcalc1 += Psi_b                ; bias       h2   h2
	 tSlv8 hcalc1 #= logistic             ;            h2

        tSlv8 outputs = hcalc1 @ Phi_w       ; weigths    o     h2   h2o
        tSlv8 outputs += Phi_b               ; bias       o     o
        
        ret
    tnsr_twoh_forward_R8 endp
    
    tnsr_twoh_backward_R8 proc uses xsi xdi xbx

        ; Outputs_layer's neuron deltas
        tSlv8 deltaL = outputs - target         ;   o   o
        tSlv8 deltaL *= learn                   ;   o   o
        
        ; Hidden_layer2's neuron deltas 
        tSlv8 deltaH1 = deltaL @ Phi_w            ;   h2  h2o  o
        tSlv8 hcalc1  #= logistic_deriv         ;   h2
        tSlv8 deltaH1 *= hcalc1                 ;   h2  h2

        ; Hidden_layer1's neuron deltas 
        tSlv8 deltaH0 = deltaH1 @ Psi_w                ;   h1   h1h2  h2
        tSlv8 hcalc0  #= logistic_deriv                 ;   h1
        tSlv8 deltaH0 *= hcalc0                         ;   h1   h1
        
        ; update output_layer's weights
        tSlv8 Phi_b -= deltaL                           ;   o   o
        tSlv8 deltaHO = outputs @ deltaH1                ;   h2o  h2   o  
        tSlv8 Phi_w -= deltaHO                          ;   h2o  h2o
        
        ; update no first hidden_layer's weights
        tSlv8 Psi_b   -= deltaH1                        ;   h2   h2
        tSlv8 deltaHH = hcalc0 @ deltaH1                 ;   h1h2  h2   h1
        tSlv8 Psi_w   -= deltaHH                        ;   h1h2  h1h2    
        
        ; update first hidden_layer's weights
        tSlv8 Theta_b -= deltaH0                        ;   h1   h1
        tSlv8 deltaIH = inputs @ deltaH0                 ;   h1i  h1   i
        tSlv8 Theta_w -= deltaIH                        ;   hi  hi    
        
        ; error estimation
        ;tSlv8 loss = deltaL * deltaL 

        ret
    tnsr_twoh_backward_R8 endp
endm
