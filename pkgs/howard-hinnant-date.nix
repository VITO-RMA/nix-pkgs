{
  lib,
  stdenv,
  howard-hinnant-date,
  tzdata,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

(howard-hinnant-date.override {
  inherit tzdata;
}).overrideAttrs
  (old: {
    pname = mkPackageName old.pname static stdenv;
    doCheck = false;

    postPatch = (old.postPatch or "") + ''
      substituteInPlace CMakeLists.txt \
        --replace-fail \
          'if( WIN32 AND NOT CYGWIN)' \
          'if( WIN32 AND NOT MINGW)'
    '';
    postInstall = ""; # upstream postInstall expects CMake/ dir that no longer exists

    cmakeFlags = [
      "-DBUILD_TZ_LIB=ON"
      "-DUSE_SYSTEM_TZ_DB=ON"
      (lib.cmakeBool "BUILD_SHARED_LIBS" (!static))
    ];
  })
