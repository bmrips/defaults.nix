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
      options.ecosystems.toml.enable = lib.mkEnableOption "tools for TOML development" // {
        default = dlib.hasFileWithExtension "toml";
        defaultText = ''
          True if the flake contains a file with the `.toml` extension, false
          otherwise.
        '';
      };

      config = lib.mkIf config.ecosystems.toml.enable {
        pre-commit.settings.hooks.check-toml.enable = dlib.mkDefault true;
        treefmt.programs.taplo.enable = dlib.mkDefault true;
      };
    }
  );
}
