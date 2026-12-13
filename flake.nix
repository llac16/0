{
  description = "One-Command Portable NixOS Flake with LazyVim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 1. Fetch the official LazyVim starter template automatically
    lazyvim = {
      url = "github:LazyVim/starter";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, home-manager, lazyvim, ... }:
    let
      sudoUser = builtins.getEnv "SUDO_USER";
      envUser = builtins.getEnv "USER";
      username =
        if sudoUser != "" && sudoUser != "root" then sudoUser
        else if envUser != "" && envUser != "root" then envUser
        else "nb";
    in {
      nixosConfigurations.default = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          /etc/nixos/configuration.nix

          home-manager.nixosModules.home-manager

          ({ pkgs, ... }: {
            nix.settings.experimental-features = [ "nix-command" "flakes" ];
            programs.hyprland.enable = true;

            users.users.${username} = {
              isNormalUser = true;
              extraGroups = [ "wheel" "networkmanager" ];
              shell = pkgs.fish;
            };
            programs.fish.enable = true;

            environment.systemPackages = with pkgs; [
              git
              kitty
              fastfetch
              quickshell
              rofi
              fish
              neovim
              # Required dependencies for LazyVim (Telescope, Treesitter, Mason/LSPs)
              ripgrep
              fd
              gcc
              gnumake
              unzip
              curl
              nodejs
            ];
          })

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";

            home-manager.users.${username} = { pkgs, ... }: {
              home.stateVersion = "26.11";

              xdg.configFile."hypr/hyprland.lua".source = "${self}/dotfiles/hypr/hyprland.lua";
              xdg.configFile."kitty" = { source = "${self}/dotfiles/kitty"; recursive = true; };
              xdg.configFile."fastfetch/config.jsonc".source = "${self}/dotfiles/fastfetch/config.jsonc";
              xdg.configFile."quickshell" = { source = "${self}/dotfiles/quickshell"; recursive = true; };

              # 2. Place LazyVim into ~/.config/nvim
              xdg.configFile."nvim" = {
                source = lazyvim;
                recursive = true;
              };
            };
          }
        ];
      };
    };
}

