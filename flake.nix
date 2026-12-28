{
  description = "Nix flake for clap-validator";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      clap-validator = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
    in
    {
      packages.${system} = {
        inherit clap-validator;
        default = clap-validator;
      };

      checks.${system} = { inherit clap-validator; };
    };
}
