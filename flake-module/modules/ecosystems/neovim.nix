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
      };
      config.wrapperOverrides = lib.mkIf config.ecosystems.neovim.enable {
        selene = {
          settings.lints.mixed_table = "allow";
          standardLibrary = {
            base = "lua51";
            lua_versions = [ "luajit" ];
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
