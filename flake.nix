{
  description = "Flakes.nix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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

              xdg.configFile."hypr/hyprland.lua".source = "${self}/dotfolder/dotfiles/hypr/hyprland.lua";
              xdg.configFile."kitty" = { source = "${self}/dotfolder/dotfiles/kitty"; recursive = true; };
              xdg.configFile."fastfetch/config.jsonc".source = "${self}/dotfolder/dotfiles/fastfetch/config.jsonc";
              xdg.configFile."quickshell" = { source = "${self}/dotfolder/dotfiles/quickshell"; recursive = true; };
              xdg.configFile."rofi/config.rasi".source = "${self}/dotfolder/dotfiles/rofi/config.rasi";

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


