    shallow_formulation macro ninputs, nhiddens, noutputs

        TENSORM inputs , Real8, MTX_VECTOR, 1,^&ninputs
        TENSORM target , Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM outputs, Real8, MTX_VECTOR, 1,^&noutputs
        TENSORM hiddens, Real8, MTX_VECTOR, 1,^&nhiddens
        
        TENSORM Theta_w, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens
        TENSORM Theta_b, Real8, MTX_VECTOR, 1,^&nhiddens
        TENSORM Phi_w  , Real8, MTX_TENSOR, 2,^&nhiddens,_&noutputs
        TENSORM Phi_b  , Real8, MTX_VECTOR, 1,^&noutputs
        
        TENSORM fcalc  , Real8, MTX_VECTOR, 1,^&noutputs
        TENSORM hcalc  , Real8, MTX_VECTOR, 1,^&noutputs
        
        TENSORM learn  , Real8, MTX_SCALAR, 0, 0.4
        TENSORM deltaL , Real8, MTX_VECTOR, 1,^&noutputs

        TENSORM deltaH , Real8, MTX_VECTOR, 1,^&nhiddens
        TENSORM derivH , Real8, MTX_VECTOR, 1,_&noutputs

        TENSORM deltaHO, Real8, MTX_TENSOR, 2,^&nhiddens,_&noutputs
        TENSORM deltaIH, Real8, MTX_TENSOR, 2,_&ninputs,^&nhiddens
    endm
    shallow_init macro

        inputs_Init 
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
        
        fcalc_Init
        hcalc_Init

        target_Init
        
        deltaL_Init

        deltaH_Init
        derivH_Init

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
        
        fcalc_Done
        hcalc_Done

        target_Done
            
        deltaL_Done
            
        deltaH_Done
        derivH_Done
            
        deltaHO_Done
        deltaIH_Done
    endm
