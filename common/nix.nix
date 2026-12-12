{ ... }:

{
  # Both hosts need flakes to evaluate this repository.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
