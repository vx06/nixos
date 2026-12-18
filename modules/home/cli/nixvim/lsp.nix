{
  config,
  osConfig,
  pkgs,
  ...
}:
let
  flake = ''(builtins.getFlake "${config.programs.nh.flake}")'';
  host = "${flake}.nixosConfigurations.${osConfig.networking.hostName}";
in
{
  programs.nixvim = {
    plugins.lspconfig.enable = true; # default server configs for `lsp.servers`

    # Neovim's built-in LSP keymaps (no config needed):
    #   K    hover docs           grn  rename          gra  code action
    #   grr  references           gri  implementation  grt  type definition
    #   gO   document symbols     [d / ]d  previous/next diagnostic
    #   <C-w>d  line diagnostics float (same as <leader>cd below)
    #   <C-s> (insert mode) signature help
    lsp = {
      inlayHints.enable = true;
      keymaps = [
        {
          key = "gd";
          lspBufAction = "definition";
          options.desc = "Go to definition";
        }
        {
          key = "gD";
          lspBufAction = "declaration";
          options.desc = "Go to declaration";
        }
        {
          key = "<leader>cd";
          action.__raw = "vim.diagnostic.open_float";
          options.desc = "Line diagnostics";
        }
      ];

      servers = {
        bashls = {
          enable = true;
          # bash-language-server runs shellcheck for diagnostics (conform does formatting)
          packages.suffix = [ pkgs.shellcheck ];
        };
        nixd = {
          enable = true;
          config.settings.nixd = {
            nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
            options = {
              nixos.expr = "${host}.options";
              home-manager.expr = "${host}.options.home-manager.users.type.getSubOptions [ ]";
            };
          };
        };
        basedpyright.enable = true;
        ruff.enable = true;
        marksman.enable = true;
        tinymist.enable = true;
        dockerls.enable = true;
        docker_compose_language_service.enable = true;
      };
    };

    # Show diagnostics as text at the end of the line
    diagnostic.settings.virtual_text = true;

    # Linters for languages whose LSP does not cover linting
    plugins.lint = {
      enable = true;
      autoInstall = {
        enable = true;
        # shortcut: hadolint fails to build in nixvim's pinned nixpkgs; drop once it builds there
        overrides.hadolint = pkgs.hadolint;
      };
      lintersByFt = {
        nix = [
          "statix"
          "deadnix"
        ];
        dockerfile = [ "hadolint" ];
        markdown = [ "markdownlint-cli2" ];
        env = [ "dotenv_linter" ];
      };
      autoCmd.event = [
        # FileType, not BufReadPost: on startup BufReadPost fires before the filetype is known
        "FileType"
        "BufWritePost"
      ];
    };

    # Formatting, on save and with <leader>cf
    plugins.conform-nvim = {
      enable = true;
      autoInstall.enable = true;
      settings = {
        formatters_by_ft = {
          nix = [ "nixfmt" ];
          sh = [ "shfmt" ];
          bash = [ "shfmt" ];
          python = [
            "ruff_organize_imports"
            "ruff_format"
          ];
          markdown = [ "markdownlint-cli2" ];
          typst = [ "typstyle" ];
        };
        default_format_opts.lsp_format = "fallback"; # other filetypes: format with the LSP if it can
        format_on_save.timeout_ms = 500;
      };
    };

    keymaps = [
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>cf";
        action.__raw = "function() require('conform').format() end";
        options.desc = "Format buffer / selection";
      }
    ];
  };
}
