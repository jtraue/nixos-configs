local formatAge = require("./format.luau")

-- The profile symlink is replaced whenever a generation is activated (switch,
-- boot, rollback). /run/current-system would reset on every reboot.
local statCmd = "stat -c %Y /nix/var/nix/profiles/system"

noctalia.setUpdateInterval(60 * 1000)
barWidget.setGlyph("history")

function update()
	noctalia.runAsync(statCmd, function(result)
		local switchedAt = tonumber(noctalia.string.trim(result.stdout))
		if result.exitCode ~= 0 or switchedAt == nil then
			barWidget.setText("?")
			return
		end
		local age = os.time() - switchedAt
		barWidget.setText(formatAge(age))
		-- "on_surface" falls back to the widget's configured color.
		barWidget.setColor(age >= 7 * 86400 and "error" or "on_surface")
		barWidget.setTooltip("Last switch: " .. os.date("%Y-%m-%d %H:%M", switchedAt))
	end)
end
