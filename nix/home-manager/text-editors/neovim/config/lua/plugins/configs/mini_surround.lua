local M = {}

M.opts = {
  mappings = {
    -- Some candidates:
    --       yc yd          ym yo yp yq    yu yx
    -- ga gb       gj gk gl gm
    --       dc             dm    dp dq dr du dx dy
    --          cd          cm co cp cq cr cu cx cy
    add = "gm",
    delete = "dm",
    find = "gj",
    find_left = "gk",
    highlight = "ga",
    replace = "cm",
  },
}

local which_key = {
  spec = {
    {
      real = true,
      { "gm", mode = "nx", icon = { icon = "", color = "green" } },
      { icon = { icon = "", color = "red" }, { "dm" }, { "dml" }, { "dmn" } },
      { icon = "", { "cm" }, { "cml" }, { "cmn" } },
      { icon = "", { "ga" }, { "gal" }, { "gan" } },
      { mode = "nxo", icon = "", { "gj" }, { "gjl" }, { "gjn" } },
      { mode = "nxo", icon = "", { "gk" }, { "gkl" }, { "gkn" } },
    },
  },
}

M.specs = { { "folke/which-key.nvim", opts = which_key } }

return M
