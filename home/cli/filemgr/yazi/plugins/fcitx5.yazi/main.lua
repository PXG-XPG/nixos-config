--- @since 25.4.8

-- Keep the fcitx5 input method in sync with what yazi is doing.
--
-- Why this exists:
--
-- fcitx5 runs on Wayland through the text-input-v3 protocol, which kitty
-- implements. While the Chinese input method is active, kitty hands every key
-- press to fcitx5 instead of forwarding it to the terminal, so the
-- navigation keys (h, j, k, l, ...) never reach yazi and the cursor does not
-- move. The bytes do not merely get mis-interpreted by yazi, they never
-- arrive at all, so yazi cannot do anything about it on its own.
--
-- The wrapper that starts yazi (home/cli/filemgr/yazi.nix) therefore forces
-- the English keyboard layout for as long as yazi is running, which makes
-- the navigation keys work at all times.
--
-- This plugin is the counterpart of that. It switches the input method to
-- Chinese while the user is typing in one of yazi's input boxes (creating a
-- file, renaming it, searching, ...) and switches back to English as soon
-- as the input box is closed, so that the navigation keys keep working.
--
-- The input method is switched by name ("keyboard-us" / "pinyin") instead of
-- using the on/off switch of "fcitx5-remote -c" / "-o", because only the
-- name allows remembering which input method was active.
--
-- The names depend on the fcitx5 configuration; check them with:
--   fcitx5-remote -n
--
-- Note: the callbacks of `ps.sub()` run in the sync context, where the
-- `Command` API is not available (it is async only), so `io.popen()` is used
-- to run `fcitx5-remote` synchronously.

local IM_ENGLISH = "keyboard-us"
local IM_CHINESE = "pinyin"

-- The input method that is currently active, or nil when it is unknown (for
-- example because fcitx5 is not running).
local current = nil

-- Run `fcitx5-remote` and return its trimmed output, or nil on failure.
local function fcitx5_remote(...)
	local cmd = { "fcitx5-remote" }
	for _, arg in ipairs({ ... }) do
		cmd[#cmd + 1] = "'" .. tostring(arg):gsub("'", "'\\''") .. "'"
	end

	local pipe = io.popen(table.concat(cmd, " ") .. " 2>/dev/null")
	if pipe == nil then
		return nil
	end

	local out = pipe:read("*a") or ""
	pipe:close()

	return (out:gsub("%s+$", ""))
end

-- The name of the input method that is currently active.
local function current_im()
	return fcitx5_remote("-n")
end

-- Switch the input method by name.
local function switch_im(im)
	fcitx5_remote("-s", im)
	current = im
end

-- Whether the Chinese input method is active. The state is cached, so that
-- the common case (no state change) does not spawn a process at all.
local function is_chinese()
	if current == nil then
		current = current_im()
	end
	return current == IM_CHINESE
end

-- Switch to the Chinese input method, but only when it is not already
-- active.
local function to_chinese()
	if not is_chinese() then
		switch_im(IM_CHINESE)
	end
end

-- Switch back to the English keyboard layout.
local function to_english()
	if is_chinese() then
		switch_im(IM_ENGLISH)
	end
end

return {
	-- Toggle the input method by hand, for the cases where Chinese is
	-- needed outside of an input box.
	--
	-- The current state is read at the moment the key is pressed instead of
	-- being remembered, so that the toggle stays correct even when the input
	-- method was switched by other means (e.g. the fcitx5 hotkey).
	entry = function()
		current = current_im()

		if is_chinese() then
			to_english()
		else
			to_chinese()
		end
	end,

	setup = function()
		-- "key-app-press" is fired for every key press, before the key is
		-- handled by the current layer. When the user types in an input box,
		-- the input method is switched to Chinese, so that Chinese text can
		-- be entered.
		ps.sub("key-app-press", function(body)
			if cx.layer == "input" then
				to_chinese()
			end
			return body
		end)

		-- "key-input-close" is fired when an input box is closed, either by
		-- submitting it or by cancelling it. The input method goes back to
		-- English, so that the navigation keys work again right away.
		ps.sub("key-input-close", function(body)
			to_english()
			return body
		end)
	end,
}
