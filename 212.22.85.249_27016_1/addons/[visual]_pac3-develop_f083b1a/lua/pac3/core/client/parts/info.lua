-- oink.industries
-- lua source: addons/[visual]_pac3-develop_f083b1a/lua/pac3/core/client/parts/info.lua
local BUILDER, PART = pac.PartTemplate("base")

PART.ClassName = "info"

PART.Group = ''
PART.Icon = 'icon16/help.png'

BUILDER:StartStorableVars()
	BUILDER:GetSet("SpawnEntity", "")
	BUILDER:GetSet("UserData", "")
BUILDER:EndStorableVars()
