{
  lib,
  stdenv,
  expat,
  cmake,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

stdenv.mkDerivation {
  pname = mkPackageName "expat" static stdenv;
  inherit (expat) version src;

  nativeBuildInputs = [
    cmake
  ];

  cmakeFlags = [
    "-DEXPAT_BUILD_EXAMPLES=OFF"
    "-DEXPAT_BUILD_TESTS=OFF"
    "-DEXPAT_BUILD_TOOLS=OFF"
    "-DEXPAT_BUILD_DOCS=OFF"
    "-DEXPAT_BUILD_PKGCONFIG=ON"
    "-DINDICATORS_BUILD_TESTS=OFF"
    "-DINDICATORS_SAMPLES=OFF"
    "-DINDICATORS_DEMO=OFF"
  ]
  ++ [ (lib.cmakeBool "BUILD_SHARED_LIBS" (!static)) ];

  meta = with lib; {
    homepage = "https://github.com/libexpat/libexpat";
    description = "XML parser library written in C";
    platforms = platforms.all;
    pkgConfigModules = [
      "expat"
    ];
    license = licenses.mit;
    maintainers = [ ];
  };
}
