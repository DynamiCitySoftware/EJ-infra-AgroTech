{
  description = "Entorno de desarrollo ejercicio agroTech";

  # repositorios nix necesarios para la construccion de los outputs/artefactos
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    poetry2nix = {
      url = "github:nix-community/poetry2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    crane = {
      url = "github:ipetkov/crane";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, poetry2nix, crane }:

  let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };

    poetry = poetry2nix.lib.mkPoetry2Nix { inherit pkgs; };

    craneLib = crane.mkLib pkgs;

    mkScript = name: path:
      pkgs.writeShellScriptBin name (builtins.readFile path);

    startCommand = mkScript "start" ./bin/start.sh;

  in {

    devShells.${system}.default = pkgs.mkShell {

      # a nivel sistema se construyen estos paquetes/derivaciones
      # no se instalan en /usr/bin ni /usr/lib como ocurriria en otra distro que siga mas estrictamente el FHS

      packages = with pkgs; [ 
        rustc # ---> /nix/store/<hash>-rustc
        cargo
        python3
        postgresql
        grafana

        startCommand

        (poetry.mkPoetryApplication {
          projectDir = ./backend;
        })

        (craneLib.buildPackage {
          src = ./sensor-cli;
        })

      ];

      shellHook = ''
        echo "--- Entorno Ejercicio AgroTech Activado ---"
        export DB_NAME="agroTech_db"
        echo "Comandos disponibles: start"
      '';
    };

  };
}