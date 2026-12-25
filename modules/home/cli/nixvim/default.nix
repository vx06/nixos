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
    luaLoader.enable = true;
    withRuby = false; # no plugin here needs the ruby provider

    # Fallback until noctalia has rendered colors/noctalia.lua, see extraConfigLua
    colorschemes.catppuccin = {
      enable = true;
      settings = {
        flavour = config.catppuccin.flavor;
        integrations.noice = true;
      };
    };

    extraConfigLua = ''
      local colors_dir = vim.fn.stdpath("config") .. "/colors"

      -- Drop the background of the editor area and gutter so kitty's translucent
      -- background shows through; floats and menus keep theirs for readability
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = function()
          local normal_bg = vim.api.nvim_get_hl(0, { name = "Normal" }).bg
          for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
            local gutter = name:find("^LineNr") or name:find("Sign") or name:find("^CursorLine%u")
              or name == "FoldColumn"
            if hl.bg and not hl.link and (hl.bg == normal_bg or gutter) then
              hl.bg, hl.ctermbg = nil, nil
              vim.api.nvim_set_hl(0, name, hl)
            end
          end
        end,
      })

      local function apply_colors()
        if not pcall(vim.cmd.colorscheme, "noctalia") then
          vim.cmd.colorscheme("catppuccin")
        end
      end
      apply_colors()

      -- noctalia may write the file in several steps: wait for it to settle
      vim.fn.mkdir(colors_dir, "p")
      local settle = vim.uv.new_timer()
      vim.uv.new_fs_event():start(colors_dir, {}, function(err, file)
        if not err and file == "noctalia.lua" then
          settle:start(100, 0, vim.schedule_wrap(apply_colors))
        end
      end)
    '';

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
