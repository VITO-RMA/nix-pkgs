{
  lib,
  stdenv,
  thrift,
  boost,
  cmake,
  ninja,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

thrift.overrideAttrs (old: {
  pname = mkPackageName old.pname static stdenv;
  dontDisableStatic = static;
  # Parquet only uses the C++ library to encode file metadata.
  nativeBuildInputs = [
    cmake
    ninja
  ];
  buildInputs = [ boost ];
  propagatedBuildInputs = [ ];
  preConfigure = "";
  cmakeFlags = [
    (lib.cmakeBool "BUILD_COMPILER" false)
    (lib.cmakeBool "BUILD_JAVASCRIPT" false)
    (lib.cmakeBool "BUILD_NODEJS" false)
    (lib.cmakeBool "BUILD_PYTHON" false)
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!static))
    (lib.cmakeBool "BUILD_TESTING" false)
    (lib.cmakeBool "BUILD_TUTORIALS" false)
    (lib.cmakeBool "WITH_LIBEVENT" false)
    (lib.cmakeBool "WITH_OPENSSL" false)
    (lib.cmakeBool "WITH_ZLIB" false)
  ];
  doCheck = false;
  meta = removeAttrs old.meta [ "mainProgram" ] // {
    platforms = old.meta.platforms ++ lib.platforms.windows;
  };
})
