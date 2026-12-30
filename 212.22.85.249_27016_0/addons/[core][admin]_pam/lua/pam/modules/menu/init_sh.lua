-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/init_sh.lua
CLib.Require("vgui/lego")
CLib.Require("surface/fonts")

if CLIENT then
	PAM.menu = PAM.menu or {}

	---@type PamFrame
	PAM.menu.frame = PAM.menu.frame or nil

	---@type { [string]?: (fun(wrap: PAM.AnyWrappedArgument): CLibLego.Element<Panel>, (fun(): any)) }
	PAM.menu.argUiFactory = PAM.menu.argUiFactory or {}
end

CLib.IncludeWildcard({ "args/*.lua" }, { defaultIncluder = CLib.IncludeClient })

