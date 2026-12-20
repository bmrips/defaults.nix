{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, pkgs, ... }:

    let
      cfg = config.ecosystems.java;
    in
    {
      options.ecosystems.java = {
        enable = lib.mkEnableOption "tools for Java development" // {
          default = dlib.hasFileWithExtension "java";
          defaultText = ''
            True if the flake contains a file with the `.java` extension, false
            otherwise.
          '';
        };
        withJavaFX = lib.mkEnableOption "JavaFX";
      };

      config = lib.mkIf cfg.enable {
        make-shells.default.packages = [ (pkgs.openjdk.override { enableJavaFX = cfg.withJavaFX; }) ];
        treefmt.programs.google-java-format.enable = dlib.mkDefault true;
      };
    }
  );
}
