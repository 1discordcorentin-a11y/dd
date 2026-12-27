-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/darkrp_modules/realistic_police/sh_police.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

if Realistic_Police.DefaultJob then 
	TEAM_CAMERAREPAIRER = DarkRP.createJob("Camera Repairer", {
		color =  Color(252, 133, 0),
		model = {"models/player/odessa.mdl"},
		description = [[Repaire the camera of your city.]],
		weapons = {"weapon_rpt_wrench"},
		command = "camerarepairer",
		max = 2,
		salary = 20,
		admin = 0,
		vote = false,
		hasLicense = false
	})
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379546

DarkRP.createCategory{
	name = "Camera Repairer",
	categorises = "entities",
	startExpanded = true,
	color = Color(252, 133, 0),
	canSee = function(ply) return true end,
	sortOrder = 100
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379546
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523

DarkRP.createEntity("Camera", {
	ent = "realistic_police_camera",
	model = "models/wasted/wasted_kobralost_camera.mdl",
	price = 500,
	max = 10,
	cmd = "realistic_police_camera",
	--allowed = TEAM_CAMERAREPAIRER,
	category = "Camera Repairer"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

DarkRP.createEntity("Screen", {
	ent = "realistic_police_screen",
	model = "models/props/cs_office/tv_plasma.mdl",
	price = 500,
	max = 1,
	cmd = "realistic_police_screen",
	category = "Camera Repairer"
})

