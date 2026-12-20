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
      options.ecosystems.c.enable = lib.mkEnableOption "tools for C development" // {
        default = dlib.hasFileWithExtension [
          "c"
          "c++"
          "cpp"
          "h"
        ];
        defaultText = ''
          True if the flake contains a file with the `.c`, `.c++`, `.cpp`, or `.h`
          extension, false otherwise.
        '';
      };

      config = lib.mkIf config.ecosystems.c.enable {
        git.attributes = [
          "*.c diff=cpp"
          "*.c++ diff=cpp"
          "*.cpp diff=cpp"
          "*.h diff=cpp"
        ];
        make-shells.default.packages = with pkgs; [
          man-pages
          man-pages-posix
        ];
      };
    }
  );
}
