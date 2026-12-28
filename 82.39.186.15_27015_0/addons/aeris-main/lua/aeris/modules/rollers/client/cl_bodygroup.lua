-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/client/cl_bodygroup.lua
local tConfig = Aeris.Rollers.Config

function Aeris.Rollers:GetSkinMaterial(ply)
	local tSkin = Aeris.VeloSeller and Aeris.VeloSeller:GetEquippedSkin(ply, "rollers")

	return tSkin and tSkin.material or ""
end

concommand.Add("aeris_rollers_anim_debug", function()
	local ply = LocalPlayer()
	print("[Rollers] modèle :", ply:GetModel(), "| séquences :", ply:GetSequenceCount())
	for _, sKey in ipairs({"AnimGlide", "AnimIdle", "AnimSprint", "AnimCrouch", "AnimJump", "AnimBrake"}) do
		local sName = tConfig[sKey]
		print("[Rollers]", sName, "-> LookupSequence =", ply:LookupSequence(sName), "(-1 = absente)")
	end

	for _, sPath in ipairs({
		"models/player/wiltos/anim_extension_m_mod17.mdl",
		"models/player/wiltos/anim_extension_f_mod17.mdl",
		"models/player/wiltos/anim_base_male.mdl",
		"models/player/wiltos/anim_base_female.mdl",
		"models/m_anm.mdl",
		"models/f_anm.mdl"
	}) do
		print("[Rollers] fichier", sPath, file.Exists(sPath, "GAME") and "PRESENT" or "ABSENT")
	end

	for _, sKey in ipairs({"SoundLoop", "SoundJump", "SoundBrake"}) do
		local sSound = tConfig[sKey]
		print("[Rollers] son", sSound, file.Exists("sound/" .. sSound, "GAME") and "PRESENT" or "ABSENT")
	end

	print("[Rollers] taille mod17 homme :", file.Size("models/player/wiltos/anim_extension_m_mod17.mdl", "GAME"), "(attendu 32492)")
	print("[Rollers] taille mod17 femme :", file.Size("models/player/wiltos/anim_extension_f_mod17.mdl", "GAME"), "(attendu 32448)")

	for _, sPath in ipairs({
		"models/player/wiltos/anim_extension_m_mod17.mdl",
		"models/player/wiltos/anim_base_male.mdl",
		"models/m_anm.mdl",
		"models/aeris/createur_za/tete_m0.mdl"
	}) do
		local eTest = ClientsideModel(sPath)
		if IsValid(eTest) then
			print("[Rollers] chaîne", sPath, "-> roller_glide =", eTest:LookupSequence(tConfig.AnimGlide), "| séquences :", eTest:GetSequenceCount())
			eTest:Remove()
		else
			print("[Rollers] chaîne", sPath, "-> modèle non chargeable")
		end
	end

	for i = 0, ply:GetSequenceCount() - 1 do
		local sSeq = ply:GetSequenceName(i)
		if sSeq and sSeq:lower():find("roller", 1, true) then
			print("[Rollers] séquence", i, sSeq)
		end
	end
end)

