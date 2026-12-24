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

include ..\Z\Zlib.inc

SmplMthC SEGMENT READONLY

	align 16

    cn_const_Z_pi       Z_NUM <3.1415926535897932384626433832795, 0.0>
    
	cn_const_Z_pi_div_2	Z_NUM <1.57079632679489661923132, 0.0>
	            

	cn_const_Z_2pi	LABEL Z_NUM
						db 018h,02Dh,044h,054h,0FBh,021h,019h,040h					; = 2*pi
						real8 0.0
						
	cn_const_Z_r2d	LABEL Z_NUM
						db 0F8h,0C1h,063h,01Ah,0DCh,0A5h,04Ch,040h					; 180/pi
						real8 0.0
						
	cn_const_Z_d2r	LABEL Z_NUM
						db 039h,09Dh,052h,0A2h,046h,0DFh,091h,03Fh					; pi/180
						real8 0.0
						
	cn_const_Z_TEN	Z_NUM  <10.0, 0.0>	
	cn_const_Z_HALF	Z_NUM  < 0.5, 0.0>	
	cn_const_Z_ZERO	Z_NUM  < 0.0, 0.0>	
	cn_const_Z_ONE	Z_NUM  < 1.0, 0.0>
	cn_const_Z_DOS	Z_NUM  < 2.0, 0.0>	
					
SmplMthC ENDS
end





