-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/arena_badges/shared/config.lua
Aeris.ArenaBadges.Config = {}

Aeris.ArenaBadges.NW_KEY = "Aeris.ArenaBadges:List"

Aeris.ArenaBadges.Config.Badges = {
	["water"] = {name = "Badge Cascade"},
	["fire"] = {name = "Badge Volcan"},
	["plant"] = {name = "Badge Prisme"},
	["steel"] = {name = "Badge Acier"},
	["dark"] = {name = "Badge Ténèbres"},
	["dragon"] = {name = "Badge Dragon"},
	["fairy"] = {name = "Badge Fée"},
	["electric"] = {name = "Badge Foudre"}
}

Aeris.ArenaBadges.Config.Whitelist = {
	["76561198878179506:1"] = {"water"},
	["76561190000000001:1"] = {"water"},
	["76561190000000002:2"] = {"fire", "plant"}
}

