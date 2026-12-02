@echo off
rem Build jttycode.exe with MinGW-w64 gfortran (e.g. MSYS2 UCRT64: pacman -S mingw-w64-ucrt-x86_64-gcc-fortran)
rem Run from this folder with gfortran/gcc on PATH.
set FC=gfortran -O2 -fno-second-underscore -ffree-line-length-none
gcc -O2 -c mulmod64.c || goto :err
for %%f in (packjt mulmod64_interface packjt77_grammar packjt77 chkcall deg2grid fmtmsg grid2deg jtty_source_codec jtty_mod jtty_tbcc_code_profile tbcc jtty_fec_mod jttycode) do (
  %FC% -c %%f.f90 || goto :err
)
%FC% -static -o jttycode.exe *.o || goto :err
del *.o *.mod
echo Built jttycode.exe
goto :eof
:err
echo Build failed
