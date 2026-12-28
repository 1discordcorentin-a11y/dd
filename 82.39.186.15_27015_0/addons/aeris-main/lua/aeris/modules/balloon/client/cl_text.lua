-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/client/cl_text.lua
local IS_LINUX = system.IsLinux()
local ACCENT_RISE = 0.183
local ACCENTS = {
	["É"] = "´",
	["È"] = "`"
}

local function removeAccents(text)
	return (text:gsub("É", "E"):gsub("È", "E"))
end

function Aeris.Balloon.DrawText(text, font, x, y, color, alignX)
	if not IS_LINUX then
		draw.SimpleText(text, font, x, y, color, alignX, TEXT_ALIGN_CENTER)
		return
	end

	local width, height = draw.SimpleText(removeAccents(text), font, x, y, color, alignX, TEXT_ALIGN_CENTER)
	local left = alignX == TEXT_ALIGN_CENTER and x - width / 2 or x
	for capital, accent in pairs(ACCENTS) do
		for position in text:gmatch("()" .. capital) do
			local offset = surface.GetTextSize(removeAccents(text:sub(1, position - 1)))
			draw.SimpleText(
				accent, font, left + offset, y - height * ACCENT_RISE, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
			)
		end
	end
end

