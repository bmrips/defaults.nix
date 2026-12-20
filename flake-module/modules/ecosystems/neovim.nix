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
      options.ecosystems.neovim.enable = lib.mkEnableOption "tools for Lua scripting in Neovim" // {
        default = dlib.hasFile ".nvim.lua";
        defaultText = ''
          True if the flake contains a `.nvim.lua` file in the flake root
          directory, false otherwise.
        '';
      };
      config.wrapperOverrides = lib.mkIf config.ecosystems.neovim.enable {
        selene = {
          settings.lints.mixed_table = "allow";
          standardLibrary = {
            base = "lua51";
            lua_versions = [ "lua51" ];
            globals = {
              "assert".args = [
                { type = "any"; }
                {
                  type = "string";
                  required = false;
                }
              ];
              Snacks.any = true;
              vim.any = true;
            };
          };
        };
      };
    }
  );
}
