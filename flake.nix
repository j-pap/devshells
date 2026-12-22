{
  description = "NixOS devShell Templates";

  outputs = { self, ... }: {
    ## `nix flake init -t github:j-pap/devshells#template_name`
    ##    or
    ## `nix flake new /path/to/project -t github:j-pap/devshells#template_name`
    templates = {
      default = self.templates.minimal;

      go = {
        path = ./go;
        description = "GoLang development environment";
      };

      minimal = {
        path = ./minimal;
        description = "Minimal shell environment";
      };

      nodejs = {
        path = ./nodejs;
        description = "NodeJS development environment";
      };

      python = {
        path = ./python;
        description = "Python development environment";
      };
    };
  };
}
