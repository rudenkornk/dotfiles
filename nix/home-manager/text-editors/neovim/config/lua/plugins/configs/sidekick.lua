local M = {}

M.opts = {
  nes = {
    enabled = true,
  },
}

M.keys = {
  {
    "<leader>aa",
    function()
      require("sidekick.cli").toggle({ name = "opencode" })
    end,
    desc = "Sidekick Toggle CLI",
    icon = { icon = "", color = "green" },
  },
}

return M
