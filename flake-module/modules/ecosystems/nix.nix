{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, ... }:

    {
      options.ecosystems.nix.enable = lib.mkEnableOption "tools for Nix development" // {
        default = true;
      };

      config = lib.mkIf config.ecosystems.nix.enable {
        pre-commit.settings.hooks = dlib.mkDefault {
          deadnix.enable = true;
          statix.enable = true;
        };
        treefmt.programs = dlib.mkDefault {
          nixf-diagnose.enable = true;
          nixfmt.enable = true;
        };
      };
    }
  );
}
