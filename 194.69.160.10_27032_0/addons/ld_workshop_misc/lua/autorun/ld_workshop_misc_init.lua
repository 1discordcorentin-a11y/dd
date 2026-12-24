-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/autorun/ld_workshop_misc_init.lua
-- LD Workshop Misc · conteneur pour petits scripts retires du Workshop
-- Contenu integre :
--   675824914 · HL2 Melee Pack (Dr. Towers)
--   555355557 · Pet SWep (Alaska) — resources via weapon_pet/shared.lua
--   1274995014 · EGM Animation SWEPs (Mattzimann) — lua only

LD_WorkshopMisc = LD_WorkshopMisc or {}
LD_WorkshopMisc.Version = "1.0"

if SERVER then
	-- HL2 Melee Pack content (models + custom materials)
	local meleeModels = {
		"models/weapons/hl2meleepack/v_axe.mdl",
		"models/weapons/hl2meleepack/w_axe.mdl",
		"models/weapons/hl2meleepack/v_bottle.mdl",
		"models/weapons/hl2meleepack/w_bottle.mdl",
		"models/weapons/hl2meleepack/v_brokenbottle.mdl",
		"models/weapons/hl2meleepack/w_brokenbottle.mdl",
		"models/weapons/hl2meleepack/v_hook.mdl",
		"models/weapons/hl2meleepack/w_hook.mdl",
		"models/weapons/hl2meleepack/v_pan.mdl",
		"models/weapons/hl2meleepack/w_pan.mdl",
		"models/weapons/hl2meleepack/v_pickaxe.mdl",
		"models/weapons/hl2meleepack/w_pickaxe.mdl",
		"models/weapons/hl2meleepack/v_pipe.mdl",
		"models/weapons/hl2meleepack/v_pot.mdl",
		"models/weapons/hl2meleepack/w_pot.mdl",
		"models/weapons/hl2meleepack/v_shovel.mdl",
		"models/weapons/hl2meleepack/w_shovel.mdl",
	}

	for _, path in ipairs(meleeModels) do
		resource.AddFile(path)
	end

	resource.AddFile("materials/models/weapons/hl2meleepack/axe/axe.vmt")
	resource.AddFile("materials/models/weapons/hl2meleepack/axe/axe.vtf")
	resource.AddFile("materials/models/weapons/hl2meleepack/axe/axe_ref.vtf")
	resource.AddFile("materials/models/weapons/hl2meleepack/pickaxe/pickaxe01.vmt")
	resource.AddFile("materials/models/weapons/hl2meleepack/pickaxe/pickaxe01.vtf")

	MsgN("[LD_WorkshopMisc] Loaded (HL2 Melee Pack, Pet SWep, Animation SWEPs).")
end

