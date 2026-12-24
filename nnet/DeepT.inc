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
    
    deep_formulation macro ninputs, lhiddens, nhiddens1, nhiddens2, nhiddens3, noutputs, learning
        local count 
        
        nlhiddens = &lhiddens

        TENSORM inputs, Real8, MTX_VECTOR, 1,^&ninputs
        TENSORM target, Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM outputs, Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM hiddens0, Real8, MTX_VECTOR, 1,^&nhiddens1
        TENSORM hiddens1, Real8, MTX_VECTOR, 1,^&nhiddens2
        TENSORM hiddens2, Real8, MTX_VECTOR, 1,^&nhiddens3

        TENSORM Theta_w, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens1
        TENSORM Theta_b, Real8, MTX_VECTOR, 1,^&nhiddens1

        TENSORM Psi_w1, Real8, MTX_TENSOR, 2,_&nhiddens2,^&nhiddens1
        TENSORM Psi_b1, Real8, MTX_VECTOR, 1,^&nhiddens2

        TENSORM Psi_w2, Real8, MTX_TENSOR, 2,_&nhiddens3,^&nhiddens2
        TENSORM Psi_b2, Real8, MTX_VECTOR, 1,^&nhiddens3

        TENSORM Phi_w  , Real8, MTX_TENSOR, 2,^&nhiddens3,_&noutputs
        TENSORM Phi_b  , Real8, MTX_VECTOR, 1,^&noutputs
        
        TENSORM hcalc0, Real8, MTX_VECTOR, 1,^&nhiddens1
        TENSORM hcalc1, Real8, MTX_VECTOR, 1,^&nhiddens2
        TENSORM hcalc2, Real8, MTX_VECTOR, 1,^&nhiddens3
        
        TENSORM learn  , Real8, MTX_SCALAR, 0, learning

        TENSORM deltaL , Real8, MTX_VECTOR, 1,^&noutputs
     
        TENSORM deltaH0 , Real8, MTX_VECTOR, 1,^&nhiddens1
        TENSORM deltaH1 , Real8, MTX_VECTOR, 1,^&nhiddens2
        TENSORM deltaH2 , Real8, MTX_VECTOR, 1,^&nhiddens3

        TENSORM deltaIH, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens1
        TENSORM deltaHH1, Real8, MTX_TENSOR, 2,_&nhiddens2,^&nhiddens1
        TENSORM deltaHH2, Real8, MTX_TENSOR, 2,_&nhiddens3,^&nhiddens2
        TENSORM deltaHO, Real8, MTX_TENSOR, 2,^&nhiddens3,_&noutputs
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

        deltaHH1_Init
        deltaHH2_Init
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
        deltaHH1_Done
        deltaHH2_Done
            
        deltaHO_Done
        deltaIH_Done
    endm

deep_procs macro
   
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

        get_tR8 macro MainReg,mtnsr, mpos, midx
            lea   MainReg, mtnsr&_tensor
            mov   xax, mpos
            shl   xax, 4    
            mov   xcx, dword ptr [MainReg+xax+12]
        endm 

        set_tR8 macro MainReg,mtnsr, mpos, midx
            lea   MainReg, mtnsr&_tensor
            mov   xax, mpos
            shl   xax, 4
            mov   ecx,  midx    
            mov   dword ptr [MainReg+xax+12], ecx
        endm 
    tnsr_deep_train_R8 proc
        call tnsr_deep_forward_R8
        call tnsr_deep_backward_R8
        ret
    tnsr_deep_train_R8 endp
    
    tnsr_deep_forward_R8 proc uses xsi xdi xbx
        
        tSlv8 hcalc0 =  Theta_w @ inputs    ; weigths    h1   ih1  i
        tSlv8 hcalc0 += Theta_b             ; bias       h1   h1
        tSlv8 hcalc0 #= logistic            ;            h1 
 
        tSlv8 hcalc1 =  hcalc0 @ Psi_w1     ; weigths  h2   h1  h2h1
        tSlv8 hcalc1 += Psi_b1              ; bias     h2   h2
        tSlv8 hcalc1 #= logistic            ;          h2 

        tSlv8 hcalc2 =  hcalc1 @ Psi_w2     ; weigths  h3    h2   h3h2
        tSlv8 hcalc2 += Psi_b2              ; bias     h3    h3
        tSlv8 hcalc2 #= logistic            ;          h3

        tSlv8 outputs = hcalc2 @ Phi_w      ;           o    h3   h3o
        tSlv8 outputs += Phi_b              ; bias      o    o
        
        ret
    tnsr_deep_forward_R8 endp
    
    tnsr_deep_backward_R8 proc uses xsi xdi xbx

        ; Outputs_layer's neuron deltas 
        tSlv8 deltaL = outputs - target             ;   o   o
        tSlv8 deltaL *= learn                       ;   o   o
        
        tSlv8 deltaH2 = deltaL @ Phi_w              ;   h3   o  h3o
        tSlv8 hcalc2  #= logistic_deriv             ;   h3
        tSlv8 deltaH2 *= hcalc2                     ;   h3   h3

        tSlv8 deltaH1 = deltaH2 @ Psi_w2            ;   h2   h3   h3h2  
        tSlv8 hcalc1  #= logistic_deriv             ;   h2
        tSlv8 deltaH1 *= hcalc1                     ;   h2   hx

        tSlv8 deltaH0 = deltaH1 @ Psi_w1            ;   h1   h2   h2h1  
        tSlv8 hcalc0  #= logistic_deriv             ;   h1
        tSlv8 deltaH0 *= hcalc0                     ;   h1   hx
        
        ; update output_layer's weights
        tSlv8 Phi_b -= deltaL                       ;   o   o
        tSlv8 deltaHO = outputs @ deltaH2           ;   h3o  o   h3
        tSlv8 Phi_w -= deltaHO                      ;   h3o  h3o

        ; update no first hidden_layer's weights
        tSlv8 Psi_b2 -= deltaH2                     ;   hx    hx
        tSlv8 deltaHH2 =  hcalc1 @ deltaH2          ;   h3h2  h2   h3
        tSlv8 Psi_w2 -= deltaHH2                    ;   h3h2  h3h2    

        tSlv8 Psi_b1 -= deltaH1                     ;   hx    hx
        tSlv8 deltaHH1 =  hcalc0 @ deltaH1          ;   h2h1  h1   h2
        tSlv8 Psi_w1 -= deltaHH1                    ;   h2h1  h2h1    
        
        ; update first hidden_layer's weights
        tSlv8 Theta_b -= deltaH0                    ;   h1   h1
        tSlv8 deltaIH = inputs @ deltaH0            ;   h1i  h1   i
        tSlv8 Theta_w -= deltaIH                    ;   hxi  hxi    
        
        ; error estimation
        ;tSlv8 loss = deltaL * deltaL 

        ret
    tnsr_deep_backward_R8 endp
endm
