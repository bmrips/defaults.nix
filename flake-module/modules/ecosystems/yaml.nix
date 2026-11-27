{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, pkgs, ... }:

    {
      options.ecosystems.yaml.enable = lib.mkEnableOption "tools for YAML development" // {
        default = dlib.hasFileWithExtension [
          "yaml"
          "yml"
        ];
      };

      config = lib.mkIf config.ecosystems.yaml.enable {
        make-shells.default.packages = [ pkgs.yq-go ];
        pre-commit.settings.hooks = dlib.mkDefault {
          check-yaml.enable = true;
          yamllint.enable = true;
        };
        treefmt.programs.yamlfmt.enable = dlib.mkDefault true;
      };
    }
  );
}
