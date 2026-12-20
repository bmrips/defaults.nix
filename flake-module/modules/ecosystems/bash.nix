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
      options.ecosystems.bash.enable = lib.mkEnableOption "tools for Bash development" // {
        default = dlib.hasFileWithExtension [
          "bash"
          "sh"
        ];
        defaultText = ''
          True if the flake contains a file with the `.bash` or `.sh` extension,
          false otherwise.
        '';
      };

      config = lib.mkIf config.ecosystems.bash.enable {
        git.attributes = [
          "*.bash diff=bash"
          "*.sh diff=bash"
        ];
        pre-commit.settings.hooks = dlib.mkDefault {
          check-executables-have-shebangs.enable = true;
          check-shebang-scripts-are-executable.enable = true;
          shellcheck.enable = true;
        };
        treefmt.programs.shfmt.enable = dlib.mkDefault true;
      };
    }
  );
}
