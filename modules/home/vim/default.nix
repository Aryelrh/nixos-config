#===============================================================================
# VIM — editor + LSP
#===============================================================================

{ pkgs, ... }:

let
  inherit (pkgs) lib;

  # Servidor LSP ejecutable: nombre del binario dentro del paquete.
  bin = pkg: name: "${pkg}/bin/${name}";

  cocSettings = {
    "coc.preferences.formatOnSaveFiletypes" = [
      "lua"
      "python"
      "rust"
      "javascript"
      "javascriptreact"
      "typescript"
      "typescriptreact"
      "css"
      "scss"
      "html"
      "json"
      "jsonc"
      "yaml"
      "prisma"
      "java"
    ];

    "diagnostic.virtualText" = true;

    languageserver = {
      nixd = {
        command = bin pkgs.nixd "nixd";
        filetypes = [ "nix" ];
        rootPatterns = [ "flake.nix" ".git" ];
      };

      lua = {
        command = bin pkgs.lua-language-server "lua-language-server";
        filetypes = [ "lua" ];
        rootPatterns = [ ".luarc.json" ".git" ];
      };

      pyright = {
        command = bin pkgs.pyright "pyright-langserver";
        args = [ "--stdio" ];
        filetypes = [ "python" ];
        rootPatterns = [ "pyproject.toml" "setup.py" "setup.cfg" "requirements.txt" ".git" ];
      };

      ruff = {
        command = bin pkgs.ruff "ruff";
        args = [ "server" ];
        filetypes = [ "python" ];
        rootPatterns = [ "pyproject.toml" "ruff.toml" ".git" ];
      };

      rust = {
        command = bin pkgs.rust-analyzer "rust-analyzer";
        filetypes = [ "rust" ];
        rootPatterns = [ "Cargo.toml" ".git" ];
      };

      typescript = {
        command = bin pkgs.typescript-language-server "typescript-language-server";
        args = [ "--stdio" ];
        filetypes = [
          "javascript"
          "javascriptreact"
          "javascript.jsx"
          "typescript"
          "typescriptreact"
          "typescript.tsx"
          "tsx"
        ];
        rootPatterns = [ "tsconfig.json" "jsconfig.json" "package.json" ".git" ];
      };

      css = {
        command = bin pkgs.vscode-langservers-extracted "vscode-css-language-server";
        args = [ "--stdio" ];
        filetypes = [ "css" "scss" "less" ];
        rootPatterns = [ ".git" ];
      };

      html = {
        command = bin pkgs.vscode-langservers-extracted "vscode-html-language-server";
        args = [ "--stdio" ];
        filetypes = [ "html" ];
        rootPatterns = [ ".git" ];
      };

      json = {
        command = bin pkgs.vscode-langservers-extracted "vscode-json-language-server";
        args = [ "--stdio" ];
        filetypes = [ "json" "jsonc" ];
        rootPatterns = [ ".git" ];
      };

      yaml = {
        command = bin pkgs.yaml-language-server "yaml-language-server";
        args = [ "--stdio" ];
        filetypes = [ "yaml" ];
        rootPatterns = [ ".git" ];
      };

      sql = {
        command = bin pkgs.sqls "sqls";
        filetypes = [ "sql" "mysql" ];
        rootPatterns = [ ".git" ];
      };

      prisma = {
        command = bin pkgs.prisma-language-server "prisma-language-server";
        args = [ "--stdio" ];
        filetypes = [ "prisma" ];
        rootPatterns = [ "schema.prisma" ".git" ];
      };

      java = {
        command = bin pkgs.jdt-language-server "jdtls";
        filetypes = [ "java" ];
        rootPatterns = [ "pom.xml" "build.gradle" "settings.gradle" ".git" ];
      };
    };
  };
in
{
  programs.vim = {
    enable = true;
    plugins = with pkgs.vimPlugins; [
      coc-nvim
      fzf-vim
      vim-gitgutter
      vim-polyglot
    ];
    extraConfig = builtins.readFile ./vimrc;
  };

  home.packages = with pkgs; [
    fzf
    ripgrep
    nodejs_22

    # LSP servers
    nixd
    lua-language-server
    pyright
    ruff
    rust-analyzer
    typescript-language-server
    vscode-langservers-extracted
    yaml-language-server
    sqls
    prisma-language-server
    jdt-language-server
  ];

  home.file.".config/coc/coc-settings.json".text = builtins.toJSON cocSettings;
}
