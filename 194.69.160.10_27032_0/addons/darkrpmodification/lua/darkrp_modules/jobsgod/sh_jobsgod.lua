-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/jobsgod/sh_jobsgod.lua
function playershouldtakedamage( victim )
	if victim:Team() == TEAM_SCP106 then 
		return false -- do not damage the player
	end
end
hook.Add( "PlayerShouldTakeDamage", "jobsgod", playershouldtakedamage)

