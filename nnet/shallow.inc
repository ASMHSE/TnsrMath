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

    shallow_formulation macro ninputs, nhiddens, noutputs, learning

        TENSORM inputs , Real8, MTX_VECTOR, 1,^&ninputs
        TENSORM target , Real8, MTX_VECTOR, 1,^&noutputs
        TENSORM outputs, Real8, MTX_VECTOR, 1,^&noutputs
        TENSORM hiddens, Real8, MTX_VECTOR, 1,^&nhiddens
        
        TENSORM Theta_w, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens
        TENSORM Theta_b, Real8, MTX_VECTOR, 1,^&nhiddens
        TENSORM Phi_w  , Real8, MTX_TENSOR, 2,^&nhiddens,_&noutputs
        TENSORM Phi_b  , Real8, MTX_VECTOR, 1,^&noutputs
        
        TENSORM hcalc  , Real8, MTX_VECTOR, 1,^&nhiddens
        
        TENSORM learn  , Real8, MTX_SCALAR, 0, &learning

        TENSORM deltaL , Real8, MTX_VECTOR, 1,^&noutputs
        TENSORM deltaH , Real8, MTX_VECTOR, 1,^&nhiddens

        TENSORM deltaHO, Real8, MTX_TENSOR, 2,^&nhiddens,_&noutputs
        TENSORM deltaIH, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens
    endm
    shallow_init macro

        inputs_Init 
        target_Init
        outputs_Init
        hiddens_Init
        
        Theta_w_Init
        Theta_b_Init
        Phi_w_Init
        Phi_b_Init
        
        invoke_tR8 tnsr_InitRandom, Theta_w
        invoke_tR8 tnsr_InitRandom, Theta_b
        invoke_tR8 tnsr_InitRandom, Phi_w
        invoke_tR8 tnsr_InitRandom, Phi_b
        
        hcalc_Init
        
        deltaL_Init

        deltaH_Init
        deltaHO_Init
        deltaIH_Init

    endm
    shallow_done macro

        inputs_Done 
        outputs_Done
        hiddens_Done
        
        Theta_w_Done
        Theta_b_Done
        Phi_w_Done
        Phi_b_Done
        
        hcalc_Done

        target_Done
            
        deltaL_Done
            
        deltaH_Done
            
        deltaHO_Done
        deltaIH_Done
    endm

shallow_procs macro
    tnsr_shallow_train_R8 proc
        call tnsr_shallow_forward_R8
        call tnsr_shallow_backward_R8
        ret
    tnsr_shallow_train_R8 endp
    
    tnsr_shallow_forward_R8 proc uses xsi xdi xbx
        
        tSlv8 hcalc =  Theta_w @ inputs ; weigths    h   hi  i
        tSlv8 hcalc += Theta_b          ; bias       h   h
        tSlv8 hcalc #= logistic         ;            h   h 

        tSlv8 outputs = hcalc @ Phi_w   ; weigths    o   h   ho
        tSlv8 outputs += Phi_b          ; bias       o   o
        
        ret
    tnsr_shallow_forward_R8 endp
    
    tnsr_shallow_backward_R8 proc uses xsi xdi xbx

        ; Outputs_layer's neuron deltas 
        tSlv8 deltaL = outputs - target             ;   o   o
        tSlv8 deltaL *= learn                       ;   o   o
        
        ; Hiddenn_layer's neuron deltas 
        tSlv8 deltaH = Phi_w @ deltaL               ;   h   ho  o
        tSlv8 hcalc  #= logistic_deriv              ;   h   h
        tSlv8 deltaH *= hcalc                       ;   h   h
        
        ; update output_layer's weights
        tSlv8 Phi_b -= deltaL                       ;   o   o
        tSlv8 deltaHO = outputs @ deltaH            ;   ho  h   o  
        tSlv8 Phi_w -= deltaHO                      ;   ho  ho
        
        ; update hidden_layer's weights
        tSlv8 Theta_b -= deltaH                     ;   h   h
        tSlv8 deltaIH = inputs @ deltaH             ;   hi  h   i
        tSlv8 Theta_w -= deltaIH                    ;   hi  hi    
        
        ; error estimation
        ;tSlv8 loss *= loss

        ret
    tnsr_shallow_backward_R8 endp
endm
