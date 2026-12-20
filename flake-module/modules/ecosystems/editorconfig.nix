{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, ... }: {
      options.ecosystems.editorconfig.enable =
        lib.mkEnableOption "tools for EditorConfig development"
        // {
          default = dlib.hasFile ".editorconfig";
          defaultText = ''
            True if the flake contains a `.editorconfig` file in the flake root
            directory, false otherwise.
          '';
        };

      config = lib.mkIf config.ecosystems.editorconfig.enable {
        pre-commit.settings.hooks.editorconfig-checker.enable = dlib.mkDefault true;
      };
    }
  );
}
