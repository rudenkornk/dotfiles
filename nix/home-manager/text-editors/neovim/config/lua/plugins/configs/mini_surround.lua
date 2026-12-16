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

return M
