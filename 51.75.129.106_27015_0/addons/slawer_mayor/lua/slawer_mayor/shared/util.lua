-- oink.industries
-- lua source: addons/slawer_mayor/lua/slawer_mayor/shared/util.lua
Slawer.Mayor.Colors = {
	Blue = Color(40, 116, 166),
	LightGrey = Color(155, 164, 185),
	Grey = Color(19, 30, 54),
	DarkGrey = Color(11, 20, 40),
	Red = Color(192, 57, 43),
	Green = Color(39, 174, 96),
	Black = Color(25, 25, 25),
}

function Slawer.Mayor:HasAccess(pPlayer)
	return pPlayer:isMayor()
end
