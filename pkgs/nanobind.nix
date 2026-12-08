{
  lib,
  stdenv,
  buildPackages,
  cmake,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

let
  upstream = buildPackages.python3Packages.nanobind;
in
stdenv.mkDerivation {
  pname = mkPackageName upstream.pname static stdenv;
  inherit (upstream) version src;

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "NB_TEST" false)
    (lib.cmakeFeature "NB_INSTALL_DATADIR" "share/nanobind")
  ];

  meta = {
    inherit (upstream.meta)
      changelog
      description
      homepage
      license
      longDescription
      maintainers
      ;
    platforms = lib.platforms.all;
  };
}
