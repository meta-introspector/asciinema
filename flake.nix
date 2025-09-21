{
  description = "Terminal session recorder";

  inputs = {
    nixpkgs.url = "github:meta-introspector/nixpkgs?ref=feature/CRQ-016-nixify";
    rust-overlay.url = "github:meta-introspector/rust-overlay?ref=feature/CRQ-016-nixify";
    flake-parts.url = "github:meta-introspector/flake-parts?ref=feature/CRQ-016-nixify";
  };

  outputs =
    inputs@{
      flake-parts,
      rust-overlay,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      perSystem =
        {
          self',
          pkgs,
          system,
          ...
        }:
        let
          packageToml = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).package;
        in
        {
          formatter = pkgs.nixfmt-tree;

          _module.args = {
            pkgs = import inputs.nixpkgs {
              inherit system;
              overlays = [ (import rust-overlay) ];
            };
          };

          devShells = pkgs.callPackages ./shell.nix { inherit pkgs packageToml self'; };

          packages.default = pkgs.callPackage ./default.nix {
            inherit packageToml;
            rust = pkgs.rust-bin.stable.latest.minimal;
          };
        };
    };
}
