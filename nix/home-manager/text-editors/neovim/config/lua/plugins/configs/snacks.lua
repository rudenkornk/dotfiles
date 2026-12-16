local M = {}

local function filter_colorscheme(entry, light)
  -- Filter out original vim themes.
  if entry.file:find(vim.env.VIMRUNTIME .. "/colors", 1, true) then
    return false
  end
  -- Random selectors can reuse a palette cached for the opposite background.
  if entry.text:find("^randombones") then
    return false
  end
  if entry.text:find("^github_light") then
    return light
  end
  local light_suffixes = { "light", "day", "latte", "rose-pine-dawn", "kanagawa-lotus", "vimbones" }
  for _, ending in ipairs(light_suffixes) do
    if entry.text:sub(-#ending) == ending then
      return light
    end
  end
  return not light
end

M.opts = {
  picker = {
    hidden = true,
    config = function(opts)
      for _, win in pairs(opts.win) do
        if win.keys then
          require("config.russian_keymaps").add(win.keys)
        end
      end
    end,
    db = {
      -- Absolute path to `libsqlite3.so`, injected by nix. Enables sqlite-backed frecency and history.
      sqlite3_path = require("config.nix_sqlite"),
    },
    sources = {
      explorer = {
        ignored = true,
      },
      files = {
        -- For some reason, upper-level "hidden" opt is not picked up here.
        hidden = true,
        on_show = function(picker)
          for _, group in ipairs(vim.split(vim.o.langmap, ",", { plain = true })) do
            local from, to = group:match("^(.-);(.*)$")
            local sources = vim.fn.split(from, "\\zs")
            local targets = vim.fn.split(to, "\\zs")

            -- Remapping routes `ыа` through our Latin `sf` escape handlers.
            for i, source in ipairs(sources) do
              vim.keymap.set("i", source, targets[i], { buffer = picker.input.win.buf, remap = true })
            end
          end
        end,
      },
      colorschemes = {
        title = "Colorschemes (dark)",
        -- See https://github.com/LazyVim/LazyVim/discussions/6032#discussioncomment-13031344
        finder = function(opts)
          local items = require("snacks.picker.source.vim").colorschemes()
          return vim.tbl_filter(function(item)
            return filter_colorscheme(item, opts.light == true)
          end, items)
        end,
      },
    },
    actions = {
      list_scroll_down_4 = function(picker)
        picker.list:scroll(4, false)
      end,
      list_scroll_up_4 = function(picker)
        picker.list:scroll(-4, false)
      end,
    },
    formatters = {
      file = {
        truncate = 150,
      },
    },
    win = {
      input = {
        keys = {
          ["<C-j>"] = false, -- Disable, conflicts with tmux navigation.
          ["<C-k>"] = false, -- Disable, conflicts with tmux navigation.
          ["<C-y>"] = { "list_scroll_up_4", mode = { "i", "n" } },
          ["<C-e>"] = { "list_scroll_down_4", mode = { "i", "n" } },
        },
      },
      list = {
        keys = {
          ["<C-j>"] = false, -- Disable, conflicts with tmux navigation.
          ["<C-k>"] = false, -- Disable, conflicts with tmux navigation.
          ["<C-y>"] = { "list_scroll_up_4", mode = { "i", "n" } },
          ["<C-e>"] = { "list_scroll_down_4", mode = { "i", "n" } },
        },
      },
    },
  },
}

local terminal_icons = { float = "", right = "", bottom = "" }

local function add_terminal_key(keys_table, key, position, width)
  table.insert(keys_table, {
    key,
    function()
      Snacks.terminal(nil, {
        win = { position = position, width = width },
        -- `Snacks` identifies terminal by combination of cmd, cwd and env.
        -- The first terminal opened with a given combination (id), will stick to all
        -- other keys, even if they dictate other win position.
        -- https://github.com/folke/snacks.nvim/blob/main/docs/terminal.md#snacksterminalget
        -- Thus, we need to provide unique env for each terminal.
        env = { __dummy_nvim_var_for_term_id = position },
      })
    end,
    -- Do not add "v" mode: it might conflict with other keymaps.
    mode = { "i", "n", "t" },
    desc = "Toggle terminal (" .. position .. ")",
    icon = terminal_icons[position],
  })
end

local root_detectors = require("config.root_detectors")

M.keys = {
  {
    "<leader>uC",
    function()
      Snacks.picker.colorschemes()
    end,
    desc = "Colorschemes (dark)",
    icon = { icon = "", color = "purple" },
  },
  {
    "<leader>uB",
    function()
      Snacks.picker.colorschemes({ light = true, title = "Colorschemes (light)" })
    end,
    desc = "Colorschemes (light)",
    icon = { icon = "", color = "yellow" },
  },
  {
    "<S-q>",
    function()
      Snacks.bufdelete()
    end,
    desc = "Delete current buffer",
    icon = { icon = "", color = "red" },
  },
  {
    "<C-g>",
    function()
      Snacks.lazygit()
    end,
    mode = { "i", "n" },
    desc = "Lazygit",
    icon = { icon = "", color = "orange" },
  },
  {
    "<leader>e",
    function()
      Snacks.explorer({ cwd = (root_detectors.buffer_root(0) or root_detectors.cwd_root(0)) })
    end,
    mode = { "n" },
    desc = "Explorer Snacks (buffer root)",
    icon = { icon = "", color = "blue" },
  },
  {
    "<leader>E",
    function()
      Snacks.explorer({ cwd = root_detectors.cwd_root(0) })
    end,
    mode = { "n" },
    desc = "Explorer Snacks (cwd)",
    icon = { icon = "", color = "blue" },
  },
}

-- Our terminal reports Shift explicitly for Cyrillic keys instead of sending uppercase characters.
add_terminal_key(M.keys, "<A-F>", "float", 0.9)
add_terminal_key(M.keys, "<A-S-а>", "float", 0.9)
add_terminal_key(M.keys, "<C-_>", "right", 0.4)
add_terminal_key(M.keys, "<A-M>", "right", 0.4)
add_terminal_key(M.keys, "<A-S-ь>", "right", 0.4)
add_terminal_key(M.keys, "<A-N>", "bottom", 0.5)
add_terminal_key(M.keys, "<A-S-т>", "bottom", 0.5)

return M
