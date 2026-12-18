{ ... }:
{
  programs.nixvim = {
    # yazi replaces netrw, so `nvim .` opens yazi
    globals.loaded_netrwPlugin = 1;

    plugins = {
      # Inside yazi: <F1> help, <C-v>/<C-x> open in vertical/horizontal split,
      # <C-t> open in tab, <C-s> grep in directory, <Tab> cycle open buffers
      yazi = {
        enable = true;
        settings.open_for_directories = true;
      };

      # Fuzzy finder (television). In the picker: <CR> open, <C-q> send to quickfix list
      tv = {
        enable = true;
        settings = {
          global_keybindings.channels = "<leader>tv"; # pick any tv channel
          channels = {
            files.keybinding = "<leader>ff"; # find files
            text.keybinding = "<leader>fg"; # live grep
          };
        };
      };

      flash.enable = true;
    };

    keymaps = [
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>-";
        action = "<cmd>Yazi<cr>";
        options.desc = "Yazi at current file";
      }
      {
        mode = "n";
        key = "<leader>cw";
        action = "<cmd>Yazi cwd<cr>";
        options.desc = "Yazi in working directory";
      }
      {
        mode = "n";
        key = "<C-Up>";
        action = "<cmd>Yazi toggle<cr>";
        options.desc = "Resume last yazi session";
      }

      # flash.nvim: type `s` + a few chars of the target, then the label shown there
      {
        mode = [
          "n"
          "x"
          "o"
        ];
        key = "s";
        action.__raw = "function() require('flash').jump() end";
        options.desc = "Flash jump";
      }
      # Not in visual mode: there `S` is nvim-surround
      {
        mode = [
          "n"
          "o"
        ];
        key = "S";
        action.__raw = "function() require('flash').treesitter() end";
        options.desc = "Flash select treesitter node";
      }
      # Operator mode, e.g. `yr` + jump: yank text elsewhere without moving the cursor
      {
        mode = "o";
        key = "r";
        action.__raw = "function() require('flash').remote() end";
        options.desc = "Flash remote";
      }
      {
        mode = [
          "o"
          "x"
        ];
        key = "R";
        action.__raw = "function() require('flash').treesitter_search() end";
        options.desc = "Flash treesitter search";
      }
      # While searching with / or ?: toggle flash labels on the matches
      {
        mode = "c";
        key = "<C-s>";
        action.__raw = "function() require('flash').toggle() end";
        options.desc = "Toggle flash in search";
      }
    ];
  };
}
