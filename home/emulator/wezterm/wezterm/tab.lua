local utils = require("utils")

return function(wezterm, config)
	local scheme = wezterm.color.get_builtin_schemes()["tokyonight_night"]
	local back_color = scheme.background
	local fore_color = scheme.foreground

	local TAB_MAX_WIDTH = 999

	-- The number of columns of the whole tab bar, which is not the same as the
	-- pane's cols:
	-- the tab bar is actually as wide as window.dimensions.pixel_width divided
	-- by the cell width (the title_width in termwindow/mod.rs). It already
	-- includes the left and right window_padding, the reserved scrollbar and
	-- the border, so it is a few columns wider than cols. Converting pixels to
	-- pixels avoids having to guess the padding.
	--
	-- Self check: the computed number of columns has to be positive and not
	-- smaller than the pane's columns (the window is at least as wide as the
	-- pane). If that does not hold, wezterm's dimension semantics changed;
	-- GLOBAL.cols is then cleared, which makes format-tab-title fall back to
	-- "no padding" (wezterm's default, sizing tabs by their content) instead
	-- of padding to a wrong width.
	local function update_cols(window)
		local pane = window:active_pane():get_dimensions()
		local cols = pane.cols
		if pane.cols > 0 and pane.pixel_width > 0 then
			local win = window:get_dimensions()
			local cell = pane.pixel_width / pane.cols
			cols = math.floor(win.pixel_width / cell + 0.5)
		end
		if cols <= 0 or cols < pane.cols then
			wezterm.log_error(
				string.format(
					"tab.lua: unexpected tab bar column count (cols=%s, pane.cols=%s), tab titles will be sized by their content",
					tostring(cols),
					tostring(pane.cols)
				)
			)
			wezterm.GLOBAL.cols = nil
			return
		end
		wezterm.GLOBAL.cols = cols
	end

	config.use_fancy_tab_bar = false
	config.hide_tab_bar_if_only_one_tab = true
	config.tab_bar_at_bottom = false
	config.show_new_tab_button_in_tab_bar = false
	config.tab_max_width = TAB_MAX_WIDTH

	-- merge instead of replace, so that the selection colours set in base.lua
	-- are not lost
	config.colors = config.colors or {}
	config.colors.tab_bar = {
		background = utils.hex_to_rgba("#000000", utils.OPACITY),
		active_tab = {
			bg_color = utils.hex_to_rgba(back_color, utils.OPACITY),
			fg_color = utils.hex_to_rgba(scheme.ansi[5], 1.0),
			intensity = "Bold",
			italic = true,
		},
		inactive_tab = {
			bg_color = utils.hex_to_rgba(back_color, utils.OPACITY),
			fg_color = utils.hex_to_rgba(fore_color, utils.OPACITY),
		},
		inactive_tab_hover = {
			bg_color = utils.hex_to_rgba(back_color, utils.OPACITY),
			fg_color = utils.hex_to_rgba(fore_color, utils.OPACITY),
		},
	}

	wezterm.on("window-config-reloaded", update_cols)
	wezterm.on("window-resized", function(window, _)
		update_cols(window)
	end)

	-- Self check: the equalization depends on wezterm.GLOBAL.cols (the number of
	-- columns of the whole tab bar), which update_cols maintains on
	-- window-config-reloaded / window-resized.
	-- If it cannot be obtained (for example because wezterm changed the events
	-- or the dimension semantics), fall back to "no padding", which is
	-- wezterm's default behaviour of sizing tabs by their content, instead of
	-- padding to a made up width; log it once so that it can be diagnosed.
	local warned_no_cols = false

	-- wezterm calls format-tab-title twice for every tab:
	--   1) measuring pass: all tabs are measured, with
	--      max_width = config.tab_max_width (set to TAB_MAX_WIDTH = 999 here)
	--   2) layout pass: all tabs are laid out, with max_width = the maximum
	--      width per tab (tab_max_width, i.e. 999 when there is enough space)
	--
	-- Before 2026-11-20 the layout pass received the natural length of the
	-- title, so the two passes could be told apart by comparing max_width
	-- with that length. Since then both passes get 999 and there is no way to
	-- distinguish them that way. They are told apart by their order instead:
	-- the tab index wraps back to the first tab when the next pass starts.
	--
	-- The measuring pass has to return the *short* title. wezterm derives the
	-- maximum tab width from the measured lengths, and when the measured
	-- titles are long it clamps every tab to
	-- available_cells / number_of_tabs, where
	--     available_cells = title_width - (number_of_tabs - 1) - len(new_tab)
	-- and len(new_tab) is the length of the new tab button (" + " by default),
	-- which is subtracted even when the button is hidden. The tabs then leave
	-- (number_of_tabs - 1) + len(new_tab) cells at the right end of the bar
	-- uncovered, and since those cells are filled with the tab bar background
	-- colour they show up as a differently coloured block.
	-- Returning the short title keeps tab_width_max at tab_max_width, so the
	-- layout pass can pad the tabs so that they fill the whole bar.
	local last_tab_index = nil
	local measuring = true
	local measured_len = {}

	wezterm.on("format-tab-title", function(tab, tabs, panes, cfg, hover, max_width)
		-- work out which pass this call belongs to
		local index = tab.tab_index
		if last_tab_index ~= nil and index <= last_tab_index then
			-- a new pass over the tabs started
			measuring = not measuring
		end
		last_tab_index = index

		local full_title = (index + 1) .. ": " .. tab.active_pane.title
		local len = wezterm.column_width(full_title)
		local n = #tabs

		-- Measuring pass: return the short title, so that wezterm does not
		-- clamp the tab widths and the tabs can fill the whole bar.
		if measuring then
			measured_len[index] = len
			return full_title
		end

		-- the width of the whole tab bar is unknown -> do not pad (fall back to
		-- wezterm's default behaviour)
		local total = wezterm.GLOBAL.cols
		if not total then
			if not warned_no_cols then
				warned_no_cols = true
				wezterm.log_error(
					"tab.lua: could not determine the tab bar width (wezterm.GLOBAL.cols), tab titles will be sized by their content"
				)
			end
			return full_title
		end

		-- target width: the columns of the whole tab bar divided evenly among
		-- the n tabs, the remainder going to the first ones
		local target = math.floor(total / n)
		if index < (total % n) then
			target = target + 1
		end

		-- the maximum width per tab that wezterm allows (smaller than target
		-- when there is not enough space).
		-- max_width is only a real limit when it is neither tab_max_width (999,
		-- meaning "no limit") nor the measured length of this very title
		-- (which is what the layout pass received before 2026-11-20).
		if max_width < TAB_MAX_WIDTH and max_width ~= measured_len[index] and max_width < target then
			target = max_width
		end

		if len >= target then
			return wezterm.truncate_right(full_title, target)
		end
		local pad = target - len
		local left = math.floor(pad / 2)
		return string.rep(" ", left) .. full_title .. string.rep(" ", pad - left)
	end)
end
