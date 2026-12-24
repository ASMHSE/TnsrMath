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
    
    infotensor macro MainVar,MainReg,mtensor,mdrank,mdtype,mlengths,mlevels,mindexes,strname    
        mov   MainReg, mtensor    
        mov   ecx, dword ptr [MainReg]
        mov   mdrank, ecx
        mov   ecx, dword ptr [MainReg+4]
        mov   mdtype, ecx
    
        .if mdrank > 0
	        lea   xbx, mlengths
	        mov   xdx, MainReg 
	        add   xdx, 8+8+4+4
	        ForLpD k, 0, mdrank, ecx
	            mov   eax, [xdx]
	            ;DbgDec eax
	            mov   dword ptr [xbx+xcx*4], eax
	            add   xdx, 16
	        Next k
	    
	        lea   xbx, mlevels
	        mov   xdx, MainReg 
	        add   xdx, 8+8+4
	        ForLpD k, 0, mdrank, ecx
	            mov   eax, [xdx]
	        ;    DbgDec eax
	            mov   dword ptr [xbx+xcx*4], eax
	            add   xdx, 16
	        Next k
	    
	        ;DbgDec mdrank
	        lea   xbx, mindexes
	        mov   xdx, MainReg 
	        add   xdx, 8+4
	        ForLpD k, 0, mdrank, ecx
	            mov   eax, [xdx]
	            ;DbgWriteF ,,"&mindexes  ¦UX", eax
	            mov   dword ptr [xbx+xcx*4], eax
	            add   xdx, 16
	        Next k
	    
	        xor   edx, edx
	        mov   eax, mdrank
	        mov   ecx, 16
	        mul   ecx
	        add   eax, 8+4
	        add   MainReg, xax
	    ;    DbgStr byte ptr [MainReg+POINTER]
	        ifnb <strname>
	            mov xax, MainReg
	            add xax, @WordSize
	            mov strname, xax
	        endif
	        mov   MainReg, POINTER ptr [MainReg]
	    .else
	        echo el rango es 0
	        mov   xax, 12    
            add   MainReg, xax
	        ifnb <strname>
	            mov   xax, MainReg
	            add   xax, 8;REAL8
	            mov   strname, xax
	        endif
	            mov   xax, MainReg
	            add   xax, 8;REAL8
	            ;DbgStrA xax
	            ;DbgHex MainReg
	    .endif
        mov   MainVar, MainReg
    endm
    
    ; All ranks have same number of levels (like Levi-Civita)
    infotensorLC macro MainVar,MainReg,mtensor,mdrank,mlengths    
        mov   MainReg, mtensor    
        mov   ecx, dword ptr [MainReg]
        mov   mdrank, ecx
    
        lea   xbx, mlengths
        mov   xdx, MainReg 
        add   xdx, 8+8+4+4
        ForLpD k, 0, mdrank, ecx
            mov   eax, [xdx]
            ;DbgDec eax
            mov   dword ptr [xbx+xcx*4], eax
            add   xdx, 16
        Next k

        xor   edx, edx
        mov   eax, mdrank
        mov   ecx, 16
        mul   ecx
        add   eax, 8+4
        add   MainReg, xax
     ;   DbgStr byte ptr [MainReg+POINTER]
        mov   MainReg, POINTER ptr [MainReg]
        mov   MainVar, MainReg
    endm

    mtx_data macro DataReg:req
        xor   edx, edx
        mov   eax, [&DataReg]
        mov   ecx, 16
        mul   ecx
        add   eax, 8+4
        add   &DataReg, xax
        mov   &DataReg, POINTER ptr [&DataReg]
    endm

    mtx_dataLevels macro DataReg:req, storeLevels
        mov   xax, &DataReg
        add   xax, 8+8+4
        mov   edx, [xax]
        mov   &storeLevels, edx
        
        mtx_data &DataReg
    endm

    mtx_dataSize macro DataReg:req, SizeReg:req
        mov   xax, &DataReg
        add   xax, 8
        mov   ecx, [xax]
        mtx_data &DataReg
    endm
