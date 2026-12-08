{
  stdenv,
  snappy,
  static ? stdenv.hostPlatform.isStatic,
  mkPackageName,
}:

(snappy.override { inherit static; }).overrideAttrs (old: {
  pname = mkPackageName old.pname static stdenv;
  dontDisableStatic = static;
})
