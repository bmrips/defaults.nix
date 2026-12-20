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
      options.ecosystems.lua.enable = lib.mkEnableOption "tools for Lua development" // {
        default = dlib.hasFileWithExtension "lua";
        defaultText = ''
          True if the flake contains a file with the `.lua` extension, false
          otherwise.
        '';
      };

      config = lib.mkIf config.ecosystems.lua.enable {
        pre-commit.settings.hooks.selene.enable = dlib.mkDefault true;
        treefmt.programs.stylua.enable = dlib.mkDefault true;
      };
    }
  );
}
