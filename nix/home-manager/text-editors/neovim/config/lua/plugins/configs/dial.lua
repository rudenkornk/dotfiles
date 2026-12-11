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

      unpack(create_constants({ "top", "bottom" }, true, true)),
      unpack(create_constants({ "horizontal", "vertical" }, false, true)),
      unpack(create_constants({ "north", "east", "south", "west" }, true, true)),
      unpack(create_constants({ "inner", "outer" }, true, true)),
      unpack(create_constants({ "upper", "lower" }, true, true)),
      unpack(create_constants({ "forward", "backward" }, false, true)),
      unpack(create_constants({ "front", "back" }, false, true)),

      unpack(create_constants({ "enabled", "disabled" }, false, true)),
      unpack(create_constants({ "enable", "disable" }, false, true)),
      unpack(create_constants({ "allow", "deny" }, false, true)),
      unpack(create_constants({ "include", "exclude" }, false, true)),
      unpack(create_constants({ "encode", "decode" }, false, true)),
      unpack(create_constants({ "encrypt", "decrypt" }, false, true)),
      unpack(create_constants({ "import", "export" }, false, true)),
      unpack(create_constants({ "async", "sync" }, false, true)),
      unpack(create_constants({ "immutable", "mutable" }, false, true)),
      unpack(create_constants({ "read", "write" }, true, true)),
      -- Keep HTTP methods ahead of get/set so uppercase `GET` stays in the HTTP cycle.
      augend.constant.new({ elements = { "GET", "POST", "PUT", "PATCH", "DELETE" }, word = true }),
      unpack(create_constants({ "get", "set" }, true, true)),
      unpack(create_constants({ "push", "pop" }, true, true)),
      unpack(create_constants({ "input", "output" }, false, true)),
      unpack(create_constants({ "source", "destination" }, false, true)),

      unpack(create_constants({ "start", "stop" }, false, true)),
      unpack(create_constants({ "open", "close" }, true, true)),
      unpack(create_constants({ "show", "hide" }, true, true)),
      unpack(create_constants({ "expand", "collapse" }, false, true)),
      unpack(create_constants({ "increase", "decrease" }, false, true)),
      unpack(create_constants({ "increment", "decrement" }, false, true)),
      unpack(create_constants({ "accept", "reject" }, false, true)),
      unpack(create_constants({ "disconnect", "connect" }, false, true)),
      unpack(create_constants({ "success", "failure" }, false, true)),
      unpack(create_constants({ "ascending", "descending" }, false, true)),
      unpack(create_constants({ "next", "previous" }, false, true)),
      unpack(create_constants({ "inactive", "active" }, true, true)),

      unpack(create_constants({ "small", "medium", "large" }, true, true)),
      unpack(create_constants({ "low", "mid", "high" }, true, true)),
      unpack(create_constants({ "minimum", "maximum" }, false, true)),
      unpack(create_constants({ "min", "max" }, true, true)),
      unpack(create_constants({ "empty", "full" }, true, true)),
      unpack(create_constants({ "positive", "negative" }, false, true)),
      unpack(create_constants({ "even", "odd" }, true, true)),

      unpack(create_constants({ "https", "http" }, true, true)),

      augend.constant.new({ elements = { "&&", "||" } }),
      augend.constant.new({ elements = { "==", "!=" }, word = false }),
      augend.constant.new({ elements = { "<=", ">=" }, word = false }),
      augend.constant.new({ elements = { "+=", "-=" }, word = false }),
      augend.constant.new({ elements = { "*=", "/=" }, word = false }),
      augend.constant.new({ elements = { "++", "--" }, word = false }),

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
