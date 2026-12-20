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
      cfg = config.ecosystems.json;
    in
    {
      options.ecosystems.json.enable = lib.mkEnableOption "tools for JSON development" // {
        default = dlib.hasFileWithExtension "json";
        defaultText = ''
          True if the flake contains a file with the `.json` extension, false
          otherwise.
        '';
      };

      config = lib.mkIf cfg.enable {
        make-shells.default.packages = [ pkgs.jaq ];
        pre-commit.settings.hooks.check-json.enable = dlib.mkDefault true;
        treefmt.programs.jq = {
          enable = dlib.mkDefault true;
          package = pkgs.jaq;
        };
      };
    }
  );
}
