{ ... }:
{
  imports = [
    ./shell/nushell.nix
    ./shell/starship.nix
    ./shell/zoxide.nix
    ./git.nix
    ./kitty.nix
    ./helix.nix
    ./nixvim
    ./fastfetch.nix
    ./direnv.nix
    ./atuin.nix
    ./tools.nix
    ./yazi.nix
    ./claude-code.nix
  ];
}
