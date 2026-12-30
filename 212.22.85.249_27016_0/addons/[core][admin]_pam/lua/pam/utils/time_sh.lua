-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/utils/time_sh.lua
---@param duration integer
---@return string
function PAM.utils.fmtDuration(duration)
	assert(duration > 0, "@duration must be positive number")

	local secondsLeft = math.floor(duration % 60)
	local minutesLeft = math.floor(duration / 60) % 60
	local hoursLeft = math.floor(duration / 60 / 60) % 24
	local daysLeft = math.floor(duration / 60 / 60 / 24)

	if daysLeft > 0 then
		return string.format("%d д. %d ч. %d м. %d с.", daysLeft, hoursLeft, minutesLeft, secondsLeft)
	elseif hoursLeft > 0 then
		return string.format("%d ч. %d м. %d с.", hoursLeft, minutesLeft, secondsLeft)
	elseif minutesLeft > 0 then
		return string.format("%d мин. %d сек.", minutesLeft, secondsLeft)
	else
		return string.format("%d сек.", secondsLeft)
	end
end

---@param endTime integer
---@return string
function PAM.utils.fmtTimeLeft(endTime)
	return PAM.utils.fmtDuration(endTime - os.time() --[[@as integer]])
end

