{ dlib, lib, ... }:

{
  flake.wrappers = lib.mapAttrs' (path: _type: {
    name = lib.removeSuffix ".nix" path;
    value = { pkgs, wlib, ... }: {
      _module.args = {
        inherit dlib;
        # NOTE: Use `_module.args` since nix-wrapper-modules can not yet
        # distinguish final/prev pkgs instances. See:
        # https://github.com/nix-community/nix-wrapper-modules/issues/629
        final = lib.mkDefault pkgs;
        prev = lib.mkDefault pkgs;
      };
      imports = [
        wlib.modules.default
        (./modules + "/${path}")
      ];
    };
  }) (builtins.readDir ./modules);
}
