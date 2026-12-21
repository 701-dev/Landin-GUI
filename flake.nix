{
  description = "The project's pinned development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # The Landin compiler, `refine`: the default package of Landin's flake
    # is the published release, fetched and checked against its sha256.
    # flake.lock pins the revision, and so the release; `nix flake update
    # landin` moves it.  Landin's own nixpkgs is kept rather than made to
    # follow ours, so that the store path is the one Landin's cache holds
    # (D-16).
    landin.url = "github:701-dev/Landin";
  };

  outputs = { self, nixpkgs, landin }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      each = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
      # Landin publishes no compiler for x86_64-darwin; there the shell has
      # the process's tools alone.
      refine = system: nixpkgs.lib.optional (landin.packages ? ${system}) landin.packages.${system}.default;
    in {
      packages = each (system: pkgs:
        nixpkgs.lib.optionalAttrs (landin.packages ? ${system}) { refine = landin.packages.${system}.default; });

      # What the process's tools and the product's gate need, so that a
      # developer, an agent and CI build with the same ones.
      devShells = each (system: pkgs: {
        default = pkgs.mkShell { packages = [ pkgs.python3 pkgs.git ] ++ refine system; };
      });
    };
}
