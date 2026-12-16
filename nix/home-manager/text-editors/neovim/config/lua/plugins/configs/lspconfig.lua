local M = {}

M.opts = {
  inlay_hints = { enabled = false },
  -- TODO: remove this section entirely once modules support in clangd becomes stable.
  servers = {
    clangd = {
      -- See https://www.lazyvim.org/extras/lang/clangd
      cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        "--function-arg-placeholders",
        "--fallback-style=llvm",
        "--experimental-modules-support",
      },
    },
    ty = {
      filetypes = { "python", "python.ipynb" },
      -- ty does not publish diagnostics for the custom `python.ipynb` language ID.
      get_language_id = function()
        return "python"
      end,
    },
  },
}

return M
