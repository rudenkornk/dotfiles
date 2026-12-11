local M = {}

-- Credits: https://www.lazyvim.org/extras/editor/dial
--
M.config = function()
  local dial_config = require("dial.config")
  local augend = require("dial.augend")

  local create_constants = function(elements, word, cyclic)
    local capitalized_first = {}
    for i, v in ipairs(elements) do
      capitalized_first[i] = v:sub(1, 1):upper() .. v:sub(2)
    end
    local capitalized = {}
    for i, v in ipairs(elements) do
      capitalized[i] = v:upper()
    end

    return {
      augend.constant.new({ elements = capitalized_first, word = word, cyclic = cyclic, preserve_case = true }),
      augend.constant.new({ elements = capitalized, word = word, cyclic = cyclic, preserve_case = true }),
      augend.constant.new({ elements = elements, word = word, cyclic = cyclic, preserve_case = true }),
    }
  end

  local numbers = {
    "one",
    "two",
    "three",
    "four",
    "five",
    "six",
    "seven",
    "eight",
    "nine",
    "ten",
    "eleven",
    "twelve",
    "thirteen",
    -- "Fourteen" and others conflict with "four", "six", etc.
  }
  local ordinals = {
    "first",
    "second",
    "third",
    "fourth",
    "fifth",
    "sixth",
    "seventh",
    "eighth",
    "ninth",
    "tenth",
  }
  local counters = {
    "single",
    "double",
    "triple",
    "quadruple",
    "quintuple",
    "sextuple",
    "septuple",
    "octuple",
    "nonuple",
    "decuple",
  }
  local weekdays = {
    "monday",
    "tuesday",
    "wednesday",
    "thursday",
    "friday",
    "saturday",
    "sunday",
  }
  local months = {
    "january",
    "february",
    "march",
    "april",
    "may",
    "june",
    "july",
    "august",
    "september",
    "october",
    "november",
    "december",
  }

  dial_config.augends:register_group({
    default = {
      augend.constant.new({ elements = { "&&", "||" } }),

      augend.date.alias["%d.%m.%Y"],
      augend.date.alias["%d/%m/%Y"],
      augend.date.alias["%Y-%m-%d"],
      augend.date.alias["%Y/%m/%d"],

      augend.semver.alias.semver,
      unpack(create_constants({ "true", "false" }, false, true)),
      unpack(create_constants({ "and", "or" }, true, true)),
      unpack(create_constants({ "on", "off" }, true, true)),
      unpack(create_constants({ "yes", "no" }, true, true)),
      unpack(create_constants({ "left", "right" }, false, true)),
      unpack(create_constants({ "up", "down" }, false, true)),
      unpack(create_constants({ "counterclockwise", "clockwise" }, false, true)),
      unpack(create_constants({ "pro", "con" }, true, true)),
      unpack(create_constants({ "included", "excluded" }, false, true)),
      unpack(create_constants({ "private", "protected", "public" }, false, true)),
      unpack(create_constants(numbers, false, false)),
      unpack(create_constants(counters, false, false)),
      unpack(create_constants(ordinals, false, false)),
      unpack(create_constants(weekdays, false, true)),
      unpack(create_constants(months, false, true)),
      unpack(create_constants({ "debug", "info", "warning", "error", "critical" }, false, true)),

      augend.integer.alias.hex,
      augend.integer.alias.octal,

      augend.misc.alias.markdown_header,

      augend.hexcolor.new({ case = "lower" }),
      augend.hexcolor.new({ case = "upper" }),

      augend.constant.alias.alpha,
      augend.constant.alias.Alpha,
      augend.constant.alias.bool,
      augend.integer.alias.binary,
      augend.integer.alias.decimal_int,
    },
  })

  vim.g.dials_by_ft = {}
end

return M
