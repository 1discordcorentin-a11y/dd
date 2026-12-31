-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/realistic_woodcutter/client/cl_realistic_woodcutter_hooks.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4

local tbl_ent = {
	["realistic_woodcutter_splitter_machine"] = {
		"rwc_swep_small_log",
		"rwc_swep_log_demi_split"
	},
	["realistic_woodcutter_debarker_machine"] = {"rwc_swep_log"},
	["realistic_woodcutter_sawmill_machine"] = {"rwc_swep_log"},	
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4

hook.Add("HUDPaint", "RealisticWoodCutter:ClickSwep", function()
	if LocalPlayer():GetActiveWeapon():IsWeapon() then 
		if ( LocalPlayer():HasWeapon(Realistic_Woodcutter.swep[1]) or LocalPlayer():HasWeapon(Realistic_Woodcutter.swep[2]) or LocalPlayer():HasWeapon(Realistic_Woodcutter.swep[3]) or LocalPlayer():HasWeapon(Realistic_Woodcutter.swep[4]) or LocalPlayer():HasWeapon(Realistic_Woodcutter.swep[5]) ) then
			surface.SetDrawColor(255,255,255)
			if IsValid(LocalPlayer():GetEyeTrace().Entity) && isentity(LocalPlayer():GetEyeTrace().Entity) && istable(tbl_ent[LocalPlayer():GetEyeTrace().Entity:GetClass()]) then 
				if table.HasValue(tbl_ent[LocalPlayer():GetEyeTrace().Entity:GetClass()], LocalPlayer():GetActiveWeapon():GetClass()) and LocalPlayer():GetEyeTrace().Entity:GetPos():Distance(LocalPlayer():GetPos()) < 325 then 
					surface.SetMaterial(Material("rwc_image/keyboard_e.png"))
				elseif LocalPlayer():GetEyeTrace().Entity:GetNWVector("rwc_vector") == Vector(0,0,0) then 
					surface.SetMaterial(Material("rwc_image/mouse.png"))
				end
			elseif LocalPlayer():GetEyeTrace().Entity:GetNWVector("rwc_vector") == Vector(0,0,0) then  
				surface.SetMaterial(Material("rwc_image/mouse.png"))
			end 
			if LocalPlayer():GetEyeTrace().Entity:GetNWVector("rwc_vector") != Vector(0,0,0) then 
				surface.SetMaterial(Material("rwc_image/keyboard_e.png"))
			end 
			surface.DrawTexturedRect(ScrW()/2-25, ScrH()*0.9,50,50)
		end
	end 
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

hook.Add("ShouldCollide", "RWC:ShouldCollide:Optimsation", function(ent1, ent2)
	if not IsValid(ent1) or not IsValid(ent2) then return end
	if Realistic_Woodcutter.Entities[ent2:GetClass()] then return end
	
	if Realistic_Woodcutter.Optimisation[ent1:GetClass()] && not ent2:IsPlayer() then return false end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

