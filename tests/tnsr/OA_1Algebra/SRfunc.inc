.const
        c1   real8 299792458.0
        G    real8 6.67408e-11;
        ke   real8 8.9875517873681764e+9;    // = 1 / (4 pi epsilon0)
        hBar real8 1.05457180013e-34
        kB   real8 1.3806488e-23
        e    real8 6.2415093414e+18
.data
        velrel  real8 0.0  
        gamma   real8 0.0  
        beta    real8 0.0  

.code

    lorentz_gamma_proc proc
        local v : real8, vl : real8

        fstp  vl    ; ligth velocity
        fstp  v     ; relative speed o 2 frames
                    
        fSlv8 = 1/(1-v^2/vl^2)^0.5  
        ret
    lorentz_gamma_proc endp
    fslv_fnc_lorentz_gamma macro
        call lorentz_gamma_proc    
    endm
    default_fnc_dscptr2 <lorentz_gamma>,nArgs=2,nRegs=1,fpu=-1,x64=-1

    lorentz_beta_proc proc 
        local v:real8,vl:real8
        fstp  vl
        fstp  v
                    ; relative speed o 2 frames
        fSlv8 = v/vl  
        ret
    lorentz_beta_proc endp
    fslv_fnc_lorentz_beta macro
        call lorentz_beta_proc
    endm
    default_fnc_dscptr2 <lorentz_beta>,nArgs=2,nRegs=1,fpu=-1,x64=-1
