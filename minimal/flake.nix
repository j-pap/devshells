{
  description = "Minimal shell environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    {
      self,
      nixpkgs ? <nixpkgs>,
      ...
    }:
    let
      forAllSystems = nixpkgs.lib.genAttrs (nixpkgs.lib.systems.flakeExposed) (
        system: nixpkgs.legacyPackages.${system}
      );
      # lastModifiedDate = self.lastModifiedDate or self.lastModified or "19700101";
      # version = "0-unstable-" + builtins.substring 0 8 lastModifiedDate;
    in
    {
      devShells = builtins.mapAttrs (
        system: pkgs':
        let
          pkgs = pkgs'.extend self.overlays.default;
        in
        {
          default = pkgs.mkShellNoCC {
            ## Environment variables
            env = { };

            ## Packages for the environment
            packages = builtins.attrValues {
              inherit (pkgs)
                cowsay
                hello
                lolcat
                ;
            };

            ## Environment activation commands
            shellHook = ''
              hello | cowsay | lolcat
            '';
          };
        }
      ) forAllSystems;

      overlays.default = final: prev: { };
    };
}
