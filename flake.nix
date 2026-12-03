{
  description = "dots";

  inputs = {
    nixpkgs = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "nixos-26.05";
    };

    unstable = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "nixos-unstable";
    };

    home-manager = {
      type = "github";
      owner = "nix-community";
      repo = "home-manager";
      ref = "release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts = {
      type = "github";
      owner = "hercules-ci";
      repo = "flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    easy-hosts = {
      type = "github";
      owner = "tgirlcloud";
      repo = "easy-hosts";
    };

    darwin = {
      type = "github";
      owner = "lnl7";
      repo = "nix-darwin";
      ref = "nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nh = {
      type = "github";
      owner = "nix-community";
      repo = "nh";
      # tracks master; needs a newer rustc than the stable channel ships
      inputs.nixpkgs.follows = "unstable";
    };

    caelestia-shell = {
      type = "github";
      owner = "caelestia-dots";
      repo = "shell";
      inputs.nixpkgs.follows = "unstable";
    };

    nur = {
      type = "github";
      owner = "nix-community";
      repo = "NUR";
      inputs.nixpkgs.follows = "unstable";
    };

    stylix = {
      type = "github";
      owner = "nix-community";
      repo = "stylix";
      ref = "release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      type = "github";
      owner = "numtide";
      repo = "treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lunavim = {
      type = "github";
      owner = "tommy-donavon";
      repo = "lunavim";
      inputs.nixpkgs.follows = "unstable";
    };

    systems = {
      type = "github";
      owner = "nix-systems";
      repo = "default";
    };

    noctalia = {
      type = "github";
      owner = "noctalia-dev";
      repo = "noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wallpapers = {
      type = "github";
      owner = "tommy-donavon";
      repo = "wallpapers";
      flake = false;
    };

    claude-agents = {
      type = "github";
      owner = "VoltAgent";
      repo = "awesome-claude-code-subagents";
      flake = false;
    };

    # vendor-neutral skills shared by every AI tool
    superpowers = {
      type = "github";
      owner = "obra";
      repo = "superpowers";
      flake = false;
    };

    # local search over the second-brain vault; keeps its own nixpkgs because
    # its bun dependency hash is pinned against it
    qmd = {
      type = "github";
      owner = "tobi";
      repo = "qmd";
    };

    workmux = {
      type = "github";
      owner = "raine";
      repo = "workmux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } { imports = [ ./modules/flake ]; };
}
