-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- <C-a> -- increment.
-- <C-b> -- scroll back page. Scroll doc or move cursor left in insert mode.
-- <C-c> -- ???
-- <C-d> -- scroll down half page.
-- <C-e> -- scroll up lines.
-- <C-f> -- scroll down page. Scroll doc or move cursor right in insert mode.
-- <C-g> -- lazygit.
-- <C-h> -- pane navigation.
-- <C-i> -- go forward.
-- <C-j> -- pane navigation.
-- <C-k> -- pane navigation.
-- <C-l> -- pane navigation.
-- <C-m> -- open terminal.
-- <C-n> -- next.
-- <C-o> -- go back.
-- <C-p> -- prev.
-- <C-q> -- change input lang.
-- <C-r> -- redo.
-- <C-s> -- tmux reserved.
-- <C-t> -- ???
-- <C-u> -- scroll up half page.
-- <C-v> -- visual mode.
-- <C-w> -- manage windows.
-- <C-x> -- decrement.
-- <C-y> -- scroll down lines.
-- <C-z> -- ???

-- <C-_> -- terminal on the right.
-- <C-/> -- terminal on the right (<C-/> and <C-_> usually interchangeable in terminals).

-- <S-a> -- insert at the end of line.
-- <S-b> -- word back.
-- <S-c> -- replace rest of line.
-- <S-d> -- delete rest of line.
-- <S-e> -- word end.
-- <S-f> -- find prev symbol.
-- <S-g> -- end of file.
-- <S-h> -- prev buffer.
-- <S-i> -- insert at the beginning of line.
-- <S-j> -- delete newline.
-- <S-k> -- symbol info.
-- <S-l> -- next buffer.
-- <S-m> --
-- <S-n> --
-- <S-o> -- open line above.
-- <S-p> -- paste before cursor.
-- <S-q> -- delete buffer (custom).
-- <S-r> -- replace sequence.
-- <S-s> -- Leap from another window.
-- <S-t> -- find prev symbol.
-- <S-u> --
-- <S-v> -- visual select line.
-- <S-w> -- word forward.
-- <S-x> --
-- <S-y> -- yy.
-- <S-z> --

-- <A-a> --
-- <A-b> -- prev virtual text (insert), prev word (terminal).
-- <A-c> -- dap continue.
-- <A-d> -- dap down.
-- <A-e> -- dap pause (normal, dap terminal), open in editor (terminal).
-- <A-f> -- accept virtual text (insert), next word (terminal).
-- <A-g> -- dap restart.
-- <A-h> -- WM reserved (previously dedent code).
-- <A-i> -- dap step into.
-- <A-j> -- WM reserved (previously move code down (visual)).
-- <A-k> -- WM reserved (previously move code up (visual)).
-- <A-l> -- WM reserved (previously indent code).
-- <A-m> -- dap step over.
-- <A-n> -- next reference.
-- <A-o> -- dap step out.
-- <A-p> -- previous reference.
-- <A-q> -- dap step back.
-- <A-r> -- dap breakpoint.
-- <A-s> --
-- <A-t> --
-- <A-u> -- dap up.
-- <A-v> -- dap run to cursor.
-- <A-w> --
-- <A-x> --
-- <A-y> --
-- <A-z> -- tmux reserved.

-- <A-A> -- WM reserved.
-- <A-B> --
-- <A-C> -- dap reverse continue.
-- <A-D> -- WM reserved.
-- <A-E> --
-- <A-F> -- terminal (floating).
-- <A-G> --
-- <A-H> -- WM reserved.
-- <A-I> --
-- <A-J> -- WM reserved.
-- <A-K> -- WM reserved.
-- <A-L> -- WM reserved.
-- <A-M> -- terminal on the right.
-- <A-N> -- terminal on the bottom.
-- <A-O> --
-- <A-P> --
-- <A-Q> --
-- <A-R> -- dap breakpoint with condition.
-- <A-S> -- WM reserved.
-- <A-T> --
-- <A-U> --
-- <A-V> --
-- <A-W> -- WM reserved.
-- <A-X> --
-- <A-Y> --
-- <A-Z> --

-- <C-A-a> -- WM reserved.
-- <C-A-b> -- WM reserved.
-- <C-A-c> -- WM reserved.
-- <C-A-d> -- WM reserved.
-- <C-A-e> -- WM reserved.
-- <C-A-f> -- WM reserved.
-- <C-A-g> -- WM reserved.
-- <C-A-h> -- WM reserved.
-- <C-A-i> -- WM reserved.
-- <C-A-j> -- WM reserved.
-- <C-A-k> -- WM reserved.
-- <C-A-l> -- WM reserved.
-- <C-A-m> -- WM reserved.
-- <C-A-n> -- WM reserved.
-- <C-A-o> -- WM reserved.
-- <C-A-p> -- WM reserved.
-- <C-A-q> -- WM reserved.
-- <C-A-r> -- WM reserved.
-- <C-A-s> -- WM reserved.
-- <C-A-t> -- WM reserved.
-- <C-A-u> -- WM reserved.
-- <C-A-v> -- WM reserved.
-- <C-A-w> -- WM reserved.
-- <C-A-x> -- WM reserved.
-- <C-A-y> -- WM reserved.
-- <C-A-z> -- WM reserved.

-- Keymap setup.
vim.opt.keymap = "rnk-qwerty-jcuken"
vim.opt.langmap =
  "ЙЦУКЕНГШЩЗХЪ;QWERTYUIOPÜÅ,ФЫВАПРОЛДЖЭ;ASDFGHJKLÖÄ,ЯЧСМИТЬБЮ;ZXCVBNMØÆ,йцукенгшщзхъ;qwertyuiopüå,фывапролджэ;asdfghjklöä,ячсмитьбю;zxcvbnmøæ"

local confirmation_keys = {}
for _, group in ipairs(vim.split(vim.o.langmap, ",", { plain = true })) do
  local from, to = group:match("^(.-);(.*)$")
  local sources = vim.fn.split(from, "\\zs")
  local targets = vim.fn.split(to, "\\zs")

  for i, source in ipairs(sources) do
    local target = targets[i]
    confirmation_keys[source] = target
    vim.keymap.set("c", source, function()
      return vim.fn.getcmdtype() == ":" and target or source
    end, { expr = true })
  end
end

vim.on_key(function(key)
  local target = confirmation_keys[key]
  if target and vim.fn.mode(1) == "r?" then
    -- Native confirmation prompts bypass mappings.
    vim.api.nvim_feedkeys(target, "in", false)
    return ""
  end
end, vim.api.nvim_create_namespace("config.confirmation_keys"))

vim.opt.iminsert = 0
vim.opt.imsearch = -1
vim.keymap.set({ "n" }, "<C-q>", "a<C-^><ESC>", { desc = "Toggle keyboard layout" })
vim.keymap.set({ "i" }, "<C-q>", "<C-^>", { desc = "Toggle keyboard layout" })

vim.keymap.set("i", "<C-a>", "<Home>", { desc = "Jump to beginning of line" })
vim.keymap.set("i", "<C-e>", "<End>", { desc = "Jump to end of line" })
vim.keymap.set("i", "<C-n>", "<Down>", { desc = "Move cursor down" })
vim.keymap.set("i", "<C-p>", "<Up>", { desc = "Move cursor up" })
vim.keymap.set("i", "<C-f>", function()
  if not require("noice.lsp").scroll(4) then
    return "<Right>"
  end
end, { expr = true, desc = "Scroll documentation down or move cursor right" })
vim.keymap.set("i", "<C-b>", function()
  if not require("noice.lsp").scroll(-4) then
    return "<Left>"
  end
end, { expr = true, desc = "Scroll documentation up or move cursor left" })

-- Some quality of life mappings.
vim.keymap.set(
  { "n", "x" },
  "<C-z>",
  function() end,
  { silent = true, desc = "Service keymap to disable neovim suspension" }
)
vim.keymap.set({ "n", "x" }, "<C-e>", "3<C-e>", { silent = true, desc = "Scroll up" })
vim.keymap.set({ "n", "x" }, "<C-y>", "3<C-y>", { silent = true, desc = "Scroll down" })
vim.keymap.set({ "x" }, "<leader>vs", ":sort i<CR>", { desc = "Sort selected lines" })

LazyVim.on_load("which-key.nvim", function()
  require("which-key").add({
    real = true,
    { "<C-q>", mode = "ni", icon = "" },
    {
      mode = "i",
      { "<C-a>", icon = "" },
      { "<C-e>", icon = "" },
      { "<C-n>", icon = "" },
      { "<C-p>", icon = "" },
      { "<C-f>", icon = "" },
      { "<C-b>", icon = "" },
    },
    { "<C-z>", mode = "nx", icon = "" },
    { "<C-e>", mode = "nx", icon = "" },
    { "<C-y>", mode = "nx", icon = "" },
    { "<leader>vs", mode = "x", icon = "" },
  })
end)

-- Mitigate the long clipboard loading issue.
vim.g.clipboard = require("config.clipboard")
