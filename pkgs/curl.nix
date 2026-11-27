{
  lib,
  stdenv,
  curl,
  openssl,
  zlib,
  zstd,
  brotli,
  cmake,
  pkg-config,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

(curl.override {
  inherit openssl;
  inherit zlib;
  inherit zstd;
  inherit brotli;
  c-aresSupport = false;
  http2Support = false;
  http3Support = false;
  gssSupport = false;
  pslSupport = false;
  scpSupport = false;
  idnSupport = false;
  ldapSupport = false;
}).overrideAttrs
  (old: {
    pname = mkPackageName old.pname static stdenv;

    nativeBuildInputs = [
      cmake
      pkg-config
    ];

    buildInputs = [
      openssl
      zlib
      zstd
      brotli
    ];

    # Drop autotools configure flags/phases – we use CMake now.
    configureFlags = [ ];
    preConfigure = "";

    cmakeFlags = [
      "-DBUILD_TESTING=OFF"
      "-DBUILD_CURL_EXE=OFF"
      "-DENABLE_CURL_MANUAL=OFF"
      "-DSHARE_LIB_OBJECT=OFF"
      "-DCURL_USE_OPENSSL=ON"
      "-DCURL_BROTLI=ON"
      "-DCURL_ZSTD=ON"
      "-DCURL_USE_LIBPSL=OFF"
      "-DCURL_USE_LIBSSH2=OFF"
      "-DENABLE_ARES=OFF"
      "-DUSE_NGHTTP2=OFF"
      "-DUSE_NGTCP2=OFF"
      "-DCURL_USE_GSSAPI=OFF"
      "-DCURL_DISABLE_LDAP=ON"
      "-DCURL_DISABLE_LDAPS=ON"
      "-DUSE_LIBIDN2=OFF"
      "-DCURL_USE_RTMP=OFF"
      "-DCURL_USE_CMAKECONFIG=ON"
      "-DCURL_USE_PKGCONFIG=ON"
      (lib.cmakeBool "BUILD_SHARED_LIBS" (!static))
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      # Let OpenSSL load host trust paths and honor SSL_CERT_FILE / SSL_CERT_DIR.
      # Compiled-in curl CA paths would bypass this fallback.
      "-DCURL_CA_BUNDLE=none"
      "-DCURL_CA_PATH=none"
      "-DCURL_CA_FALLBACK=ON"
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      # Use the deployment Mac's trust store, so the system's ca certificates are used.
      "-DUSE_APPLE_SECTRUST=ON"
      "-DCURL_CA_NATIVE=ON"
      "-DCURL_CA_BUNDLE=none"
      "-DCURL_CA_PATH=none"
      "-DCURL_CA_FALLBACK=OFF"
    ]
    ++ lib.optionals stdenv.hostPlatform.isWindows [
      "-DENABLE_UNICODE=ON"
      # Let OpenSSL load Windows certificate stores without a bundled CA file.
      "-DCURL_CA_NATIVE=ON"
    ];

    # Ensure CMake pkg-config calls resolve static deps in cross builds.
    preBuild = lib.optionalString static ''
      export PKG_CONFIG_ALL_STATIC=1
    '';

    # The upstream install hook uses Autotools to install CLI completions.
    # This CMake build only needs curl-config and the library outputs.
    postInstall = ''
      moveToOutput bin/curl-config "$dev"
      mkdir -p "$bin" "$devdoc" "$man"
    '';
  })
