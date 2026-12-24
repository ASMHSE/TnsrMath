# TnsrMath  (SmplMath 3.0)

Macros-system for MASM and jWasm, allowing to use mathematic expression as known from high level programming language like c/c++,... for Integer, Single, Double, Double-Double and Complex Numbers, Tensor Algebra and Tensor Neural Networks...

original work by qWord
   - http://sourceforge.net/projects/smplmath/
   - https://github.com/qwordAtGitHub/SmplMath

with updates, Double-Double and Complex Numbers,
and Tensor Algebra and Neural Networks by HSE.

[![](https://img.shields.io/badge/Assembler-UASM%20v2.58-green.svg?style=flat-square&logo=visual-studio-code&logoColor=white&colorB=1CC887)](http://www.terraspace.co.uk/uasm.html) 

## Most tested tools and frameworks:

Assembler: UASM 2.58  [Main Developers](https://github.com/Terraspace/UASM/tree/v2.58) , [Long lines version](https://github.com/ASMHSE/UASM/tree/v2.58)

Framework : ObjAsm C.2  - masters : [Main Developer](https://github.com/ObjAsm/ObjAsm-C.2) , [Fork](https://github.com/ASMHSE/ObjAsm-C.2/tree/master)
                        - working version [6 march 2024](https://github.com/ASMHSE/ObjAsm-C.2/tree/patch-2)   
                          (Just Plain MASM is coded, no OOP)  

##Why this extension don't replace SmplMath 2?

- Not everybody work with Complex Numbers, Double-Double Numbers or Tensors.

- Because is bigger can take a little more time to assemble.

- It's developed to work, and it's not optimized like SmplMath 2 (at list not yet).

- Even if the library it's not significative, still is 10 (ten) times bigger than in SmplMath 2.

- Mostly Tensors are using some macro properties available in JWASM and UASM, not in ML. 

- Most of development is being made with UASM, examples with ObjAsm-C (2 or 3) and Real8 numbers.

 
