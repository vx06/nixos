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

      # File tree sidebar, toggled with <leader>e. Inside the tree:
      #   <CR> open          <C-v>/<C-x> open in vertical/horizontal split   <C-t> open in tab
      #   a create (end with / for a directory)   d delete   r rename
      #   x cut  c copy  p paste   H toggle dotfiles   I toggle git-ignored
      #   -  go up a directory     R refresh          g? show all keys    q close
      nvim-tree = {
        enable = true;
        settings = {
          hijack_directories.enable = false; # yazi opens directories
          update_focused_file.enable = true; # highlight the current file in the tree
        };
      };

      # Fuzzy finder; keymaps below. In the picker:
      #   <C-n>/<C-p> next/previous   <CR> open   <C-x>/<C-v> open in split/vsplit
      #   <C-t> open in tab   <C-q> send all to quickfix   <C-u>/<C-d> scroll preview
      #   <C-/> (insert) or ? (normal) show all keys   <Esc> normal mode, <Esc> again closes
      telescope = {
        enable = true;
        extensions = {
          fzf-native.enable = true; # faster sorting, fzf syntax: 'exact ^prefix suffix$ !not
          ui-select.enable = true; # use telescope for vim.ui.select, e.g. code actions
        };
        keymaps = {
          "<leader>ff" = {
            action = "find_files";
            options.desc = "Find files";
          };
          "<leader>fg" = {
            action = "live_grep";
            options.desc = "Grep in files";
          };
          "<leader>fb" = {
            action = "buffers";
            options.desc = "Find open buffers";
          };
          "<leader>fh" = {
            action = "help_tags";
            options.desc = "Search help";
          };
          "<leader>fr" = {
            action = "oldfiles";
            options.desc = "Recent files";
          };
          "<leader>fk" = {
            action = "keymaps";
            options.desc = "Search keymaps";
          };
          "<leader>fd" = {
            action = "diagnostics";
            options.desc = "Search diagnostics";
          };
        };
      };

      flash.enable = true;
    };

    dependencies = {
      ripgrep.enable = true; # live_grep
      fd.enable = true; # find_files: fast, respects .gitignore
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>NvimTreeToggle<cr>";
        options.desc = "Toggle file tree";
      }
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
