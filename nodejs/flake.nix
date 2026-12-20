{
  description = "NodeJS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    {
      self,
      nixpkgs ? <nixpkgs>,
      ...
    }:
    let
      ## https://search.nixos.org/packages?channel=26.11&query=nodejs_
      nodeVer = 24; # 22, 24, 26, 27

      forEachSystem =
        f:
        nixpkgs.lib.genAttrs (nixpkgs.lib.systems.flakeExposed) (
          system:
          f {
            pkgs = import nixpkgs {
              inherit system;
              config = { };
              overlays = [ self.overlays.default ];
            };
          }
        );
    in
    {
      devShells = forEachSystem (
        { pkgs }: {
          default = pkgs.mkShellNoCC {
            ## Environment variables
            env = { };

            ## Packages for the environment
            packages = builtins.attrValues {
              inherit (pkgs)
                nodejs # Language binary
                ;
            };

            ## Environment activation commands
            shellHook = ''
              node --version
            '';
          };
        }
      );

      overlays.default =
        final: prev:
        let
          nodejs = final."nodejs_${toString nodeVer}";
          buildNpmPackage = prev.buildNpmPackage.override { inherit nodejs; };
        in
        {
          inherit nodejs;
          inherit buildNpmPackage;
        };
    };
}
