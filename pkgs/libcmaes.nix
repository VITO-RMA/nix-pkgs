{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  eigen,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
  withOpenMP ? false,
}:

stdenv.mkDerivation rec {
  pname = mkPackageName "libcmaes" static stdenv;
  version = "0.10.2";

  src = fetchFromGitHub {
    owner = "CMA-ES";
    repo = "libcmaes";
    tag = "v${version}";
    hash = "sha256-uNcAF5HDdzmovfXhQLKpHdDB33GXlFXjFns7RdkZOWI=";
  };

  # Keep the CMake and pkg-config interfaces in sync
  patches = [ ./patches/libcmaes-fix-package-metadata.patch ];

  nativeBuildInputs = [ cmake ];
  propagatedBuildInputs = [ eigen ];

  cmakeFlags = [
    (lib.cmakeBool "LIBCMAES_BUILD_SHARED_LIBS" (!static))
    (lib.cmakeBool "LIBCMAES_USE_OPENMP" withOpenMP)
    (lib.cmakeBool "LIBCMAES_BUILD_EXAMPLES" false)
    (lib.cmakeBool "LIBCMAES_BUILD_PYTHON" false)
    (lib.cmakeBool "LIBCMAES_BUILD_TESTS" false)
    (lib.cmakeBool "CMAKE_DISABLE_FIND_PACKAGE_Doxygen" true)
  ];

  meta = {
    description = "C++ library for black-box stochastic optimization using CMA-ES";
    homepage = "https://github.com/CMA-ES/libcmaes";
    license = with lib.licenses; [
      asl20
      lgpl3Plus
    ];
    platforms = lib.platforms.unix ++ lib.platforms.windows;
  };
}
