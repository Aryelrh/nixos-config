#===============================================================================
# HOME MANAGER — Aryel's User Configuration
#===============================================================================

{ pkgs, inputs, ... }:

let
  nvimConfigPath = builtins.path {
    path = ../../modules/home/nvim;
    name = "nvim-config";
  };
in
{
  #=============================================================================
  # GENERAL
  #=============================================================================

  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  home.username = "aryel";
  home.homeDirectory = "/home/aryel";

  #=============================================================================
  # NEOVIM
  #=============================================================================

  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
  };

  #=============================================================================
  # DIRENV
  #=============================================================================

  programs.direnv.enable = true;
  programs.direnv.enableBashIntegration = true;
  programs.direnv.nix-direnv.enable = true;

  #=============================================================================
  # ZED EDITOR
  #=============================================================================

  programs.zed-editor = {
    enable = true;
    enableMcpIntegration = true;
    userSettings = {
      auto_save = "on_focus_change";
      theme = "One Dark";
    };
    extensions = [
      "github-copilot"
      "claude-acp"
      "gemini"
      "qwen-code"
      "java"
      "dockerfile"
      "sql"
      "nix"
      "prisma"
      "docker-compose"
      "opencode"
      "ini"
      "pylsp"
      "xml"
      "min-theme"
      "codebook"
      "colored-zed-icons-theme"
    ];
    extraPackages = with pkgs; [
      nixd
    ];
  };

  #=============================================================================
  # KEYRING
  #=============================================================================

  services.gnome-keyring = {
    enable = true;
    components = [ "secrets" ];
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Aryelrh";
        email = "aryel.rivera.hernandez@est.una.ac.cr";
      };
      credential = {
        helper = "${pkgs.git-credential-manager}/bin/git-credential-manager";
        credentialStore = "secretservice";
      };
    };
  };

  #=============================================================================
  # USER PACKAGES
  #=============================================================================

  home.packages = [
    #------------------
    # Utilities
    #------------------
    pkgs.pavucontrol
    pkgs.lavat
    pkgs.mpv
    pkgs.cmus
    pkgs.vlc
    pkgs.system-config-printer
    pkgs.dosbox
    pkgs.git-credential-manager

    #------------------
    # Apps
    #------------------
    pkgs.vscode
    pkgs.spotify
    pkgs.maven
    pkgs.obsidian
    pkgs.bottom
    pkgs.onlyoffice-desktopeditors
    pkgs.dbeaver-bin
    pkgs.opencode
    pkgs.nodejs_22
  ];

  #=============================================================================
  # CURSOR
  #=============================================================================

  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
  };

  #=============================================================================
  # GTK THEME
  #=============================================================================

  gtk = {
    enable = true;

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  # Apps libadwaita/GTK4 en modo oscuro sin tocar el gtk.theme:
  # color-scheme solo afecta a apps libadwaita/GTK4, no a tus temas GTK3.
  dconf.settings = {
    "org/gnome/desktop/interface".color-scheme = "prefer-dark";
  };

  #=============================================================================
  # SESSION VARIABLES
  #=============================================================================

  home.sessionVariables = {
    MAVEN_HOME = "${pkgs.maven}";
    GTK_THEME = "Adwaita-dark";
    MESA_NO_ERROR = "1";
  };

  home.sessionPath = [ "$HOME/.npm-global/bin" ];

  #=============================================================================
  # SYMLINKS
  #=============================================================================

  home.file.".config/nvim".source = nvimConfigPath;

  # Directorio por defecto de capturas
  home.file."Pictures/Screenshots/.keep".text = "";

  #=============================================================================
  # ALIASES
  #=============================================================================

  programs.bash = {
    enable = true;

    shellAliases = {
      hm = "cd ~/nixos-config && sudo nixos-rebuild switch --impure --flake .#nixos";
      gc = "sudo nix-collect-garbage -d";
      spotui = "cd ~/LazySpotify/lazyspotify && nix develop --command make";
   };
  };
}
