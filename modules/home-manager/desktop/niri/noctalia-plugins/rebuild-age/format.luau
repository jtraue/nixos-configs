-- Hours for the first day, whole days after. Clamped because a skewed clock
-- can put the profile's mtime in the future.
return function(seconds: number): string
	local hours = math.floor(math.max(0, seconds) / 3600)
	if hours < 24 then
		return hours .. "h"
	end
	return math.floor(hours / 24) .. "d"
end
