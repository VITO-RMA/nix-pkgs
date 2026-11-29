{
  lib,
  stdenv,
  cryptopp,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

(cryptopp.override {
  enableStatic = static;
}).overrideAttrs
  (old: {
    pname = mkPackageName old.pname static stdenv;
    doCheck = false;
    postPatch =
      (old.postPatch or "")
      + lib.optionalString stdenv.hostPlatform.isMinGW ''
        # GCC's Win32 thread model needs Vista or newer for condition variables.
        substituteInPlace GNUmakefile \
          --replace-fail '-D_WIN32_WINNT=0x0501' '-D_WIN32_WINNT=0x0600'
      '';
  })
