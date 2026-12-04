local M = {}

local wezterm = require("wezterm")

M.OPACITY = 0.7

function M.hex_to_rgba(hex, alpha)
    local hex = hex:gsub("#", "")
    local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
    return string.format("rgba(%d, %d, %d, %f)", r, g, b, alpha)
end

-- Copy the current selection and drop it right afterwards, so that the
-- highlighted background disappears as soon as the text has been copied.
--
-- Every copy action in this config goes through this helper, which makes
-- "copy" a single, consistent behaviour instead of repeating the
-- copy-then-clear sequence at every copy binding.
function M.copy_and_clear(copy_action)
    local act = wezterm.action
    return act.Multiple({
        copy_action,
        act.ClearSelection,
    })
end

return M
