{
  lib,
  stdenv,
  rapidjson,
  cmake,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

rapidjson.overrideAttrs (old: {
  pname = mkPackageName old.pname static stdenv;
  outputs = [ "out" ];
  nativeBuildInputs = [ cmake ];
  buildInputs = [ ];
  doCheck = false;
  cmakeFlags = [
    (lib.cmakeBool "RAPIDJSON_BUILD_DOC" false)
    (lib.cmakeBool "RAPIDJSON_BUILD_EXAMPLES" false)
    (lib.cmakeBool "RAPIDJSON_BUILD_TESTS" false)
  ];
  meta = old.meta // {
    platforms = old.meta.platforms ++ lib.platforms.windows;
  };
})
