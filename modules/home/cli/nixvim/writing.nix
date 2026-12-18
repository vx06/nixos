{ ... }:
{
  programs.nixvim = {
    plugins = {
      # Renders headings, lists, tables, code blocks and checkboxes in the buffer;
      # the line under the cursor shows the raw markdown
      render-markdown.enable = true;

      # Live typst preview in the browser, following the cursor
      typst-preview.enable = true;
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>mr";
        action = "<cmd>RenderMarkdown toggle<cr>";
        options.desc = "Toggle markdown rendering";
      }
      {
        mode = "n";
        key = "<leader>mt";
        action = "<cmd>TypstPreviewToggle<cr>";
        options.desc = "Toggle typst preview";
      }
    ];
  };
}
