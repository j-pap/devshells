{
  description = "GoLang";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    {
      self,
      nixpkgs ? <nixpkgs>,
      ...
    }:
    let
      ## https://search.nixos.org/packages?channel=26.11&query=go_1_
      goVer = 27; # 26, 27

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
          default = pkgs.mkShell {
            ## Environment variables
            env = { };

            ## Packages for the environment
            packages = builtins.attrValues {
              inherit (pkgs)
                delve # Debugger
                go # Language binary
                gopls # LSP - requires latest Go
                go-tools # Linter | `staticcheck`
                gotools # Additional modules
                ;
            };

            ## Environment activation commands
            shellHook = ''
              go version
            '';
          };
        }
      );

      # packages = forEachSystem (
      #   { pkgs }: {
      #     default = pkgs.buildGoModule {
      #       pname = "";
      #       version = "";
      #       src = { };
      #       vendorHash = pkgs.lib.fakeHash;
      #
      #       nativeBuildInputs = [ ];
      #
      #       buildInputs = [ ];
      #     };
      #   }
      # );

      overlays.default =
        final: prev:
        let
          go = final."go_1_${toString goVer}";
          buildGoModule = prev.buildGoModule.override { inherit go; };
        in
        {
          inherit go;
          inherit buildGoModule;
        };
    };
}
