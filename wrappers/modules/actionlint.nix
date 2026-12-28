{
  dlib,
  final,
  lib,
  prev,
  ...
}:

{
  config = {
    flags."-shellcheck" =
      let
        inherit (final.wrappers) shellcheck;
      in
      lib.mkIf shellcheck.configuration.setsDefaults (dlib.mkDefault (lib.getExe shellcheck));

    package = prev.actionlint;
  };
}
