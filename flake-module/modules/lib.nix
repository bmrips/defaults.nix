{ lib, self, ... }:

let
  root = self.outPath;

  files = lib.filesystem.listFilesRecursive root;

  dlib = {

    hasDirectory = path: lib.filesystem.pathIsDirectory "${root}/${path}";

    hasFile = path: lib.filesystem.pathIsRegularFile "${root}/${path}";

    hasFileWith = pred: lib.any pred files;

    hasExtension =
      exts:
      if builtins.isString exts then
        file: lib.hasSuffix ".${exts}" file
      else
        file: lib.any (e: lib.hasSuffix ".${e}" file) exts;

    hasFileWithExtension = exts: dlib.hasFileWith (dlib.hasExtension exts);

    # Override with a priority higher than `lib.mkDefault` to sit in between
    # foreign defaults and user's definitions.
    defaultOverridePriority = 500;

    mkDefault = dlib.mkOverride dlib.defaultOverridePriority;

    # Like `lib.mkOverride` but pushes the priority override into the leaves of
    # the configuration tree. This allows merging configuration per path instead
    # of per tree.
    #
    # Note that the priority override is discarded on list nodes to retain their
    # merge behaviour.
    mkOverride =
      prio:
      let
        go =
          v:
          if builtins.isList v then
            v
          else if builtins.isAttrs v && !lib.isDerivation v then
            if v._type or null == "override" then
              v
            else if v._type or null == "if" then
              v // { content = go v.content; }
            else if v._type or null == "merge" then
              v // { contents = map go v.contents; }
            else
              lib.mapAttrs (_: go) v
          else
            lib.mkOverride prio v;
      in
      go;

  };
in
{
  _module.args.dlib = dlib;
}
