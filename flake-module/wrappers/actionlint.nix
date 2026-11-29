{
  dlib,
  final,
  lib,
  prev,
  ...
}:

{
  config = {
    flags."-shellcheck" = dlib.mkDefault (lib.getExe final.defaults.shellcheck);
    package = prev.actionlint;
  };
}
