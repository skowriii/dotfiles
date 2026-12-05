local paused = true

if pwall then
	local awww_is_running = false
	local attempt = 0
	local maxAttempts = 3
	local timer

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
				timer:set_timeout(1000 * (attempt + 1))
			end
		end,
		{
			timeout = 1000,
			type = "oneshot"
		}
	)

	hl.on("window.active",
		function(window)
			if awww_is_running then
				if window ~= nil then
					hl.exec_cmd("awww pause")
					paused = true
				else
					hl.exec_cmd("awww unpause")
					paused = false
				end
			end
		end
	)
else
	if paused then
		hl.exec_cmd("awww unpause")
	end
end
