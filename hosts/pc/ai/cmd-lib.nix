{ lib }:
{
  # Join a (possibly nested) list of command parts into a single string with
  # single spaces. No escaping or quoting is applied, so every part must
  # already be safe to pass to a shell verbatim.
  toCmd = parts: lib.concatStringsSep " " (lib.flatten parts);

  # Render a value for a command string: floats in their shortest form
  # (0.95 instead of 0.950000), everything else through toString.
  num = v: if builtins.isFloat v then builtins.toJSON v else toString v;
}
