{
  description = "GoLang development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    {
      self,
      nixpkgs ? <nixpkgs>,
      ...
    }:
    let
      ## https://search.nixos.org/packages?channel=26.11&query=go_1_
      goVer = 27; # 26, (27)

      forAllSystems = nixpkgs.lib.genAttrs (nixpkgs.lib.systems.flakeExposed) (
        system: nixpkgs.legacyPackages.${system}
      );
    in
    {
      devShells = builtins.mapAttrs (
        system: pkgs':
        let
          pkgs = pkgs'.extend self.overlays.default;
        in
        {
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
      ) forAllSystems;

      # packages = builtins.mapAttrs (
      #   system: pkgs':
      #   let
      #     pkgs = pkgs'.extend self.overlays.default;
      #   in
      #   {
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
      # ) forAllSystems;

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
