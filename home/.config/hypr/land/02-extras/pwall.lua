local paused = true

if pwall then
	local awww_is_running = false
	local attempt = 0
	local maxAttempts = 3
	local timer

	local function toggle_awww(window)
		if window ~= nil then
			hl.exec_cmd("awww pause")
			paused = true
		else
			hl.exec_cmd("awww unpause")
			paused = false
		end
	end

	local function check_daemon_running()
		local process = io.popen("pgrep -f awww-daemon", "r")
		if not process then
			return false
		end

		local pid = process:read("*l")
		process:close()

		return pid ~= nil
	end

	timer = hl.timer(
		function()
			attempt = attempt + 1
			awww_is_running = check_daemon_running()

			if not awww_is_running and attempt < maxAttempts then
				local timeout = 1000 * (attempt + 1)

				hl.notification.create({
					text = "awww-daemon not found. Retrying in " .. timeout / 1000 .. " seconds...",
					timeout = 2500,
					icon = "warning"
				})

				timer:set_timeout(timeout)
			elseif not awww_is_running and attempt >= maxAttempts then
				hl.notification.create({
					text = "awww-daemon not found after three tries.",
					timeout = 5000,
					icon = "error"
				})

				timer:set_enabled(false)
			elseif awww_is_running then
				toggle_awww(hl.get_active_window())

				hl.notification.create({
					text = "pwall started!",
					timeout = 2500,
					icon = "ok"
				})

				timer:set_enabled(false)
			end
		end,
		{
			timeout = 1000,
			type = "repeat"
		}
	)

	hl.on("window.active",
		function(window)
			if awww_is_running then
				toggle_awww(window)
			end
		end
	)

	hl.on("window.destroy",
		function()
			if awww_is_running then
				hl.exec_cmd("awww unpause")
			end
		end
	)
else
	if paused then
		hl.exec_cmd("awww unpause")
	end
end
