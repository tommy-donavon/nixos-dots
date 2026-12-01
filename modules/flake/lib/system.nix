_:
let
  inherit (builtins) throw;
  systemTernary =
    pkgs: l: d:
    if pkgs.stdenv.hostPlatform.isLinux then
      l
    else if pkgs.stdenv.hostPlatform.isDarwin then
      d
    else
      throw "unsupported system: ${pkgs.stdenv.hostPlatform.system}";
in
{
  inherit systemTernary;
}
