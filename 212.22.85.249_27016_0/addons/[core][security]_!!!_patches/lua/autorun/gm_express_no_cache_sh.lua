-- oink.industries
-- lua source: addons/[core][security]_!!!_patches/lua/autorun/gm_express_no_cache_sh.lua
-- HACK: this mf doesn't resend/fetch data

local function install()
	if not express then
		return
	end

	express._maxCacheTime = 0
end

hook.Add("ExpressLoaded", "ExpressNoCache", install)

if GAMEMODE then
	install()
end

