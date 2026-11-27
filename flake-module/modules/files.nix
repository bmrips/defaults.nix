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
      make-shells.default.shellHook = lib.mkIf (config.files.file != { }) (
        lib.getExe config.files.writer.drv
      );

      pre-commit.settings.hooks.write-files = dlib.mkDefault {
        enable = config.files.file != { };
        description = "Write the declared files";
        pass_filenames = false;
        always_run = true;
        package = config.files.writer.drv;
        entry = lib.getExe config.pre-commit.settings.hooks.write-files.package;
      };
    }
  );
}
