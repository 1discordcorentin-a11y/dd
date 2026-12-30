-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/core/sh_query_touch.lua
---@alias PPP.TouchType "tool"|"alter"|"modify"|"interact"

---@type { [PPP.TouchType]: integer }
PPP.queryTouchToInt = {
	["tool"] = 0,
	["alter"] = 1,
	["modify"] = 2,
	["interact"] = 3,
}

---@type { [integer]: PPP.TouchType }
PPP.intToQueryTouch = table.Flip(PPP.queryTouchToInt)

PPP.queryTouchBits = 3

