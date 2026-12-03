{
  description = "NixOS + Home Manager конфиг для dobo";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    driftwm = {
      url = "github:malbiruk/driftwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    monolith = {
      url = "github:apolloKapa/monolith";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quadra = {
      url = "github:QuadraHQ/quadra";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zapret-rust = {
      url = "github:Sergeydigl3/zapret-discord-youtube-rust";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # 1. Добавили @inputs в конец списка аргументов
  outputs = { self, nixpkgs, home-manager, zapret-rust, monolith, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      # 2. Передаем все inputs во внутренние модули системы
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/nixos

        inputs.driftwm.nixosModules.default

        monolith.nixosModules.default
        {
          programs.monolith.enable = true;
        }

        zapret-rust.nixosModules.zapret-rust
        {
          environment.systemPackages = [
            zapret-rust.packages.x86_64-linux.default
          ];
        }

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Модуль driftwm (config.toml + пакет) из его флейка
          home-manager.sharedModules = [ inputs.driftwm.homeModules.default ];
          # Позволяет Home Manager перезаписывать старые конфиги с суффиксом .backup
          home-manager.backupFileExtension = "backup";
          home-manager.users.dobo = import ./modules/home;
          # inputs доступны внутри home-модулей (DRIFTWM, темы и т.п.)
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
