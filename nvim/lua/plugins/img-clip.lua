-- Paste a screenshot into markdown or a note (.nd): SUPER + V (Ctrl+V when the clipboard holds
-- an image, see ~/dotfiles/bin/terminal-paste) saves the image as a PNG in an
-- images/ folder beside the file and inserts a link to it, which snacks.nvim
-- then shows, or notedown in a note. With text on the clipboard, Ctrl+V does
-- what it always does.
return {
  "HakonHarnes/img-clip.nvim",
  ft = { "markdown", "notedown" },
  opts = {
    default = {
      dir_path = "images",
      relative_to_current_file = true,
      file_name = "%Y-%m-%d-%H-%M-%S",
      prompt_for_file_name = false,
      use_absolute_path = false,
      -- Stay in the mode the paste was made from.
      insert_mode_after_paste = false,
    },
    filetypes = {
      markdown = { template = "![]($FILE_PATH)" },
      notedown = { template = "![]($FILE_PATH)" },
    },
  },
  config = function(_, opts)
    require("img-clip").setup(opts)

    local function clipboard_has_image()
      return vim.fn.system({ "wl-paste", "--list-types" }):find("image/") ~= nil
    end

    -- Ctrl+V pastes the image when there is one, and otherwise keeps its usual
    -- meaning (insert the next key literally; start a block selection).
    local function map(buf)
      vim.keymap.set({ "n", "i" }, "<C-v>", function()
        if clipboard_has_image() then
          require("img-clip").paste_image()
        else
          vim.api.nvim_feedkeys(vim.keycode("<C-v>"), "n", false)
        end
      end, { buffer = buf, desc = "Paste image from clipboard" })
    end
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "markdown", "notedown" },
      group = vim.api.nvim_create_augroup("dotfiles.img_clip", { clear = true }),
      callback = function(ev) map(ev.buf) end,
    })
    -- This loads on the first of these files, after its FileType event.
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.tbl_contains({ "markdown", "notedown" }, vim.bo[buf].filetype) then map(buf) end
    end
  end,
}
