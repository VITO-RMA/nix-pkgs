{
  lib,
  stdenv,
  arrow-cpp,
  boost,
  buildPackages,
  cmake,
  lz4,
  ninja,
  pkg-config,
  rapidjson,
  snappy,
  thrift,
  zlib,
  zstd,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

(arrow-cpp.override {
  # Arrow only needs the zoneinfo data, not target tzdata tools.
  inherit (buildPackages) tzdata;
}).overrideAttrs
  (old: {
    pname = mkPackageName old.pname static stdenv;
    dontDisableStatic = true;
    nativeBuildInputs = [
      cmake
      ninja
      pkg-config
    ];
    buildInputs = [
      boost
      rapidjson
    ];
    propagatedBuildInputs = [
      lz4
      snappy
      thrift
      zlib
      zstd
    ];
    env = { };
    cmakeFlags = [
      (lib.cmakeBool "ARROW_BUILD_SHARED" false)
      (lib.cmakeBool "ARROW_BUILD_STATIC" true)
      # Link Arrow into GDAL from archives even when GDAL's other dependencies are shared.
      (lib.cmakeBool "ARROW_DEPENDENCY_USE_SHARED" (!static))
      (lib.cmakeFeature "ARROW_DEPENDENCY_SOURCE" "SYSTEM")
      (lib.cmakeBool "ARROW_FILESYSTEM" true)
      (lib.cmakeBool "ARROW_IPC" true)
      (lib.cmakeBool "ARROW_PARQUET" true)
      (lib.cmakeBool "ARROW_S3" false)
      (lib.cmakeBool "ARROW_GCS" false)
      (lib.cmakeBool "ARROW_AZURE" false)
      (lib.cmakeBool "ARROW_HDFS" false)
      (lib.cmakeBool "ARROW_FLIGHT" false)
      (lib.cmakeBool "ARROW_MIMALLOC" false)
      (lib.cmakeBool "ARROW_WITH_BACKTRACE" false)
      (lib.cmakeBool "ARROW_WITH_LZ4" true)
      (lib.cmakeBool "ARROW_WITH_SNAPPY" true)
      (lib.cmakeBool "ARROW_WITH_ZSTD" true)
      (lib.cmakeFeature "ARROW_SIMD_LEVEL" "NONE")
      (lib.cmakeFeature "ARROW_RUNTIME_SIMD_LEVEL" "NONE")
    ];
    doInstallCheck = false;
    meta = old.meta // {
      platforms = old.meta.platforms ++ lib.platforms.windows;
      pkgConfigModules = [
        "arrow"
        "parquet"
      ];
    };
  })
