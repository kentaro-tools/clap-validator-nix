{
  description = "Nix flake for clap-validator";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      platforms = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      packages = lib.genAttrs platforms (
        system:
        let
          clap-validator = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { inherit platforms; };
        in
        {
          inherit clap-validator;
          default = clap-validator;
        }
      );
    };
}
