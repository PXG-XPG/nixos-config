local utils = require("utils")

return function(wezterm, config)
	config.disable_default_key_bindings = true

	local act = wezterm.action

	-- Key bindings
	config.keys = {
		-- Copy and paste
		{ key = "w", mods = "ALT", action = utils.copy_and_clear(act.CompleteSelection("Clipboard")) },
		{ key = "y", mods = "CTRL", action = act.PasteFrom("Clipboard") },

		-- Tab
		{ key = "t", mods = "CTRL", action = act.SpawnTab("DefaultDomain") },
		{ key = "w", mods = "CTRL", action = act.CloseCurrentTab({ confirm = false }) },
		{ key = "]", mods = "CTRL", action = act.ActivateTabRelative(1) },
		{ key = "[", mods = "CTRL", action = act.ActivateTabRelative(-1) },

		-- Pane
		{ key = "|", mods = "SHIFT | ALT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
		{ key = "-", mods = "ALT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
		{ key = "H", mods = "ALT", action = act.ActivatePaneDirection("Left") },
		{ key = "L", mods = "ALT", action = act.ActivatePaneDirection("Right") },
		{ key = "K", mods = "ALT", action = act.ActivatePaneDirection("Up") },
		{ key = "J", mods = "ALT", action = act.ActivatePaneDirection("Down") },
		{ key = "LeftArrow", mods = "ALT", action = act.AdjustPaneSize({ "Left", 1 }) },
		{ key = "DownArrow", mods = "ALT", action = act.AdjustPaneSize({ "Down", 1 }) },
		{ key = "UpArrow", mods = "ALT", action = act.AdjustPaneSize({ "Up", 1 }) },
		{ key = "RightArrow", mods = "ALT", action = act.AdjustPaneSize({ "Right", 1 }) },

		-- Scroll
		{ key = "p", mods = "ALT", action = act.ScrollByLine(-1) },
		{ key = "n", mods = "ALT", action = act.ScrollByLine(1) },
		{ key = "PageUp", action = act.ScrollByPage(-1) },
		{ key = "PageDown", action = act.ScrollByPage(1) },

		-- Copy mode
		{ key = "Space", mods = "CTRL", action = act.ActivateCopyMode },

		-- Quick select mode
		{ key = "Space", mods = "ALT | CTRL", action = act.QuickSelect },

		-- Toggle full screen
		{ key = "F11", action = act.ToggleFullScreen },
	}

	-- Mouse bindings
	--
	-- A user defined mouse_bindings list replaces the built-in one, but the
	-- built-in entries are still used for the events that are not listed
	-- here.  That is why the "left button up" event has to be overridden
	-- explicitly: the default action for it copies the selection (or opens
	-- the link under the cursor) as soon as the drag ends.
	config.mouse_bindings = {
		-- Ending a drag selection must not copy anything, the selection stays
		-- active (and highlighted) until it is copied or replaced.
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "NONE",
			action = act.Nop,
		},

		-- Copy the current selection to the clipboard and the primary
		-- selection with the right mouse button.  The selection is dropped
		-- right afterwards, so that the highlighted background disappears
		-- once the text has been copied.
		{
			event = { Down = { streak = 1, button = "Right" } },
			mods = "NONE",
			action = utils.copy_and_clear(act.CompleteSelection("ClipboardAndPrimarySelection")),
		},

		-- Open HyperLink
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "CTRL",
			action = act.OpenLinkAtMouseCursor,
		},
	}

	-- ALT + number to activate that tab
	for i = 1, 9 do
		table.insert(config.keys, {
			key = tostring(i),
			mods = "ALT",
			action = act.ActivateTab(i - 1),
		})
	end
end
