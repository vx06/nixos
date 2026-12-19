{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
    ./editor.nix
    ./navigation.nix
    ./git.nix
    ./lsp.nix
    ./writing.nix
    ./ui.nix
  ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    luaLoader.enable = true; # cache compiled lua modules: faster startup
    withRuby = false; # no plugin here needs the ruby provider

    colorschemes.catppuccin = {
      enable = true;
      settings = {
        flavour = config.catppuccin.flavor;
        integrations.noice = true; # not in catppuccin's default integrations
      };
    };

    globals = {
      mapleader = " "; # <leader> = Space
      maplocalleader = "\\"; # <localleader> = Backslash
    };

    clipboard = {
      register = "unnamedplus"; # yank/paste use the system clipboard
      providers.wl-copy.enable = true;
    };

    opts = {
      number = true;
      relativenumber = true;
      cursorline = true;
      signcolumn = "yes";
      scrolloff = 8;
      mouse = "a";
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      ignorecase = true;
      smartcase = true;
      undofile = true;
      splitright = true;
      splitbelow = true;
      foldlevelstart = 99; # treesitter folds start open
    };

    keymaps = [
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<cr>";
        options.desc = "Clear search highlight";
      }
    ]
    # Ctrl + h/j/k/l: jump to the split left/down/up/right
    ++
      lib.mapAttrsToList
        (k: dir: {
          mode = "n";
          key = "<C-${k}>";
          action = "<C-w>${k}";
          options.desc = "Go to ${dir} window";
        })
        {
          h = "left";
          j = "lower";
          k = "upper";
          l = "right";
        };
  };
}
