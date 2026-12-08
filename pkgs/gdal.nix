{
  lib,
  stdenv,
  fetchFromGitHub,

  useMinimalFeatures ? true,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,

  useArmadillo ? (!useMinimalFeatures),
  useArrow ? (!useMinimalFeatures),
  useCBlosc ? (!useMinimalFeatures), # needed for zarr support
  useCurl ? (!useMinimalFeatures),
  useCryptopp ? (!useMinimalFeatures),
  useHDF ? (!useMinimalFeatures),
  useLibXml2 ? (!useMinimalFeatures),
  useExpat ? true, # XLSX support
  useSqlite ? true,
  useFreexl ? (!useMinimalFeatures), # XLS support
  useNetCDF ? (!useMinimalFeatures),
  usePostgres ? (!useMinimalFeatures),
  useQhull ? (!useMinimalFeatures),
  buildTools ? (!useMinimalFeatures),
  buildMinimalTools ? false,
  useGrib ? (!useMinimalFeatures),
  usePcRaster ? (!useMinimalFeatures),

  armadillo,
  arrow-cpp,
  bison,
  c-blosc,
  curl,
  cmake,
  ninja,
  cryptopp,
  expat,
  freexl,
  geos,
  hdf4,
  hdf5-cpp,
  json_c,
  lerc,
  libdeflate,
  libgeotiff,
  libiconv,
  libpq,
  libpng,
  libtiff,
  libxml2,
  lz4,
  netcdf,
  openssl,
  pcre2,
  pkg-config,
  proj,
  qhull,
  sqlite,
  xz,
  zlib,
  zstd,
}:

let
  exts = stdenv.hostPlatform.extensions or { };
  ext =
    if static then
      (if stdenv.targetPlatform.isWindows then ".a" else exts.staticLibrary or ".a")
    else
      (exts.sharedLibrary or ".so");
in
stdenv.mkDerivation (finalAttrs: {
  pname = mkPackageName ("gdal" + lib.optionalString useMinimalFeatures "-minimal") static stdenv;
  version = "3.12.4";

  src = fetchFromGitHub {
    owner = "OSGeo";
    repo = "gdal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sD/ZAOvMWK2+AGw6wgziDsheH+hwUwhd7i2f65cjFKg=";
  };

  patches = [
    ./patches/gdal-sqlite-target-alias.patch
  ]
  ++ lib.optionals (stdenv.cc.isZig or false) [ ./patches/gdal-zig-runtime-libs.patch ];

  postPatch = lib.optionalString static ''
    # Make gdal use freexl's installed config (FreeXLConfig.cmake)
    rm cmake/modules/packages/FindFreeXL.cmake
  '';

  nativeBuildInputs = [
    bison
    cmake
    ninja
    pkg-config
  ];

  cmakeGenerator = "Ninja";

  cmakeFlags = [
    "-DGDAL_USE_INTERNAL_LIBS=OFF"
    "-DEMBED_RESOURCE_FILES=ON"
    "-DUSE_ONLY_EMBEDDED_RESOURCE_FILES=ON"
    "-DGEOTIFF_INCLUDE_DIR=${lib.getDev libgeotiff}/include"
    "-DGEOTIFF_LIBRARY_RELEASE=${lib.getLib libgeotiff}/lib/libgeotiff${ext}"
    "-DBUILD_DOCS=OFF"
    "-DBUILD_PYTHON_BINDINGS=OFF"
    "-DBUILD_JAVA_BINDINGS=OFF"
    "-DGDAL_ENABLE_PLUGINS=OFF"
    "-DGDAL_BUILD_OPTIONAL_DRIVERS=OFF"
    "-DOGR_BUILD_OPTIONAL_DRIVERS=OFF"
    "-DGDAL_USE_JPEG=OFF"
    "-DGDAL_USE_GIF=OFF"
    "-DGDAL_USE_PNG=OFF"
    "-DGDAL_USE_ZSTD=ON"
    "-DGDAL_USE_ZLIB=ON"
    "-DGDAL_USE_DEFLATE=ON"
    "-DGDAL_USE_LZMA=ON"
    "-DGDAL_USE_ARCHIVE=OFF"
    "-DGDAL_USE_SPATIALITE=OFF"
    "-DGDAL_ENABLE_DRIVER_AAIGRID=ON"
    "-DGDAL_ENABLE_DRIVER_GTIFF=ON"
    "-DGDAL_ENABLE_DRIVER_VRT=ON"
    "-DOGR_ENABLE_DRIVER_CSV=ON"

    (lib.cmakeBool "GDAL_USE_CURL" useCurl)
    (lib.cmakeBool "CURL_USE_STATIC_LIBS" static)
    (lib.cmakeBool "GDAL_USE_BLOSC" useCBlosc)
    (lib.cmakeBool "GDAL_USE_CRYPTOPP" useCryptopp)
    (lib.cmakeBool "GDAL_USE_LIBXML2" useLibXml2)
    (lib.cmakeBool "GDAL_USE_QHULL" useQhull)
    (lib.cmakeBool "GDAL_USE_EXPAT" useExpat)
    (lib.cmakeBool "GDAL_ENABLE_DRIVER_PCRASTER" usePcRaster)
    (lib.cmakeBool "GDAL_ENABLE_DRIVER_NETCDF" useNetCDF)
    (lib.cmakeBool "GDAL_ENABLE_DRIVER_GRIB" useGrib)
    (lib.cmakeBool "OGR_ENABLE_DRIVER_XLSX" useExpat)
    (lib.cmakeBool "OGR_ENABLE_DRIVER_XLS" useFreexl)
    (lib.cmakeBool "GDAL_ENABLE_DRIVER_MBTILES" (useSqlite && !useMinimalFeatures))
    (lib.cmakeBool "OGR_ENABLE_DRIVER_MVT" (!useMinimalFeatures))
    (lib.cmakeBool "OGR_ENABLE_DRIVER_PMTILES" (!useMinimalFeatures))
    (lib.cmakeBool "GDAL_USE_SQLITE3" useSqlite)
    (lib.cmakeBool "GDAL_USE_PCRE2" useSqlite) # pcre2 is only needed for the sqlite driver
    (lib.cmakeBool "OGR_ENABLE_DRIVER_GPKG" useSqlite)
    (lib.cmakeBool "BUILD_APPS" buildTools)
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!static))
  ]
  ++ lib.optionals useArrow [
    (lib.cmakeBool "GDAL_USE_ARROW" true)
    (lib.cmakeBool "GDAL_USE_PARQUET" true)
    (lib.cmakeBool "ARROW_USE_STATIC_LIBRARIES" true)
    (lib.cmakeBool "OGR_ENABLE_DRIVER_PARQUET" true)
    (lib.cmakeBool "OGR_ENABLE_DRIVER_ARROW" true)
  ]
  ++ lib.optionals stdenv.hostPlatform.isMusl [
    # Disable float16 support on musl since it lacks proper support
    "-DCMAKE_C_FLAGS=-DGDAL_DISABLE_FLOAT16"
    "-DHAVE_STD_FLOAT16_T:BOOL=OFF"
    "-DHAVE__FLOAT16=0"
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    "-DCMAKE_SKIP_BUILD_RPATH=ON" # without, libgdal.so can't find libmariadb.so
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "-DCMAKE_BUILD_WITH_INSTALL_NAME_DIR=ON"
  ];

  buildInputs =
    let
      postgresDeps = lib.optionals usePostgres [ libpq ];
      arrowDeps = lib.optionals useArrow [ arrow-cpp ];
      curlDeps = lib.optionals useCurl [ curl ];
      hdfDeps = lib.optionals useHDF [
        hdf4
        hdf5-cpp
      ];
      netCdfDeps = lib.optionals useNetCDF [ netcdf ];
      armadilloDeps = lib.optionals useArmadillo [ armadillo ];
      libXml2Deps = lib.optionals useLibXml2 [ libxml2 ];
      expatDeps = lib.optionals useExpat [ expat ];
      freexlDeps = lib.optionals useFreexl [ freexl ];
      sqliteDeps = lib.optionals useSqlite [
        sqlite
        pcre2
      ];
      cryptoppDeps = lib.optionals useCryptopp [ cryptopp ];
      qhullDeps = lib.optionals useQhull [ qhull ];
      cbloscDeps = lib.optionals useCBlosc [ c-blosc ];

      mingwDeps = lib.optionals stdenv.hostPlatform.isWindows [ libiconv ];
      darwinDeps = lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];

    in
    [
      libgeotiff
      geos
      json_c
      lerc
      xz
      libdeflate
      libpng
      libtiff
      lz4
      openssl
      proj
      zlib
      zstd
    ]
    ++ freexlDeps
    ++ expatDeps
    ++ postgresDeps
    ++ arrowDeps
    ++ curlDeps
    ++ hdfDeps
    ++ libXml2Deps
    ++ cbloscDeps
    ++ netCdfDeps
    ++ armadilloDeps
    ++ cryptoppDeps
    ++ sqliteDeps
    ++ qhullDeps
    ++ mingwDeps
    ++ darwinDeps;

  propagatedBuildInputs = finalAttrs.buildInputs;

  enableParallelBuilding = true;
  doInstallCheck = false;

  postInstall = lib.optionalString (buildTools && buildMinimalTools) ''
    for f in "$out/bin/"*; do
      case "$(basename "$f")" in
        gdal_translate|gdalwarp) ;;
        *) rm -f "$f" ;;
      esac
    done
  '';

  # GDAL's CMake pkg-config generator (cmake/helpers/GdalGenerateConfig.cmake,
  # gdal_get_lflags()) mis-serializes macOS framework entries that come from
  # curl's CMake target as raw "-framework Foo" strings: since they don't
  # match any of its special cases, it blindly prepends the link-library flag
  # ("-l" on Darwin), producing the malformed "-l-framework Foo". For static
  # builds this ends up in gdal.pc's Libs: field, which breaks linking of
  # anything consuming gdal.pc via pkg-config (e.g. gdal-sys/cargo). Repair it
  # here rather than patching GDAL's CMake.
  postFixup = lib.optionalString (static && stdenv.hostPlatform.isDarwin) ''
    substituteInPlace "$out/lib/pkgconfig/gdal.pc" \
      --replace-quiet "-l-framework " "-framework "
  '';

  meta = with lib; {
    changelog = "https://github.com/OSGeo/gdal/blob/${finalAttrs.src.tag}/NEWS.md";
    description = "Translator library for raster geospatial data formats";
    homepage = "https://www.gdal.org/";
    license = licenses.mit;
    maintainers = [ ];
    platforms = platforms.all;
  };
})
