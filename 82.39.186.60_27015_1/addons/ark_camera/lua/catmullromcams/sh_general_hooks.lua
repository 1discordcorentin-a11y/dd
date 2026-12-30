-- oink.industries
-- lua source: addons/ark_camera/lua/catmullromcams/sh_general_hooks.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if CLIENT then
	CatmullRomCams.CL.TunnelingTracer = {}

	function CatmullRomCams.CL.CalcViewOverride(ply, origin, angles, fov)
		local weap = ply:GetActiveWeapon()

		local toolmode_active = (CatmullRomCams.SToolMethods.ToolObj and (GetConVar( "gmod_toolmode"):GetString() == "catmullrom_camera") and weap and weap:IsValid() and (weap:GetClass() == "gmod_tool"))
		local playing_track   = IsValid(ply) and IsValid(ply:GetNWEntity("UnderControlCatmullRomCamera"))

		if not (toolmode_active or playing_track) then return end

		local overrides = {}
		overrides.origin = origin
		overrides.angles = angles
		overrides.fov    = fov

		if playing_track then
			overrides.fov = ply.CatmullRomCamsTrackZoom or fov
		else
			overrides.fov      =  CatmullRomCams.SToolMethods.ToolObj:GetClientNumber("zoom") or 75
			overrides.angles.r = (CatmullRomCams.SToolMethods.ToolObj:GetClientNumber("enable_roll") == 1) and CatmullRomCams.SToolMethods.ToolObj:GetClientNumber("roll") or angles.r
		end

		CatmullRomCams.CL.TunnelingTracer.start  = origin
		CatmullRomCams.CL.TunnelingTracer.endpos = origin

		return overrides
	end
	hook.Add("CalcView", "CatmullRomCams.CL.CalcViewOverride", CatmullRomCams.CL.CalcViewOverride)

	-- 09/12/2026 (FPS) : le moteur pose cette question ~50 fois par image (une par element du HUD). La reponse ne
	-- depend que de l'etat reseau du joueur, qui ne bouge pas au cours d'une image : lue une fois par image.
	-- Coupe-circuit serveur : ark_hud_masquage_rapide 0 (sh_ark_hud_reglages.lua).
	local hhImage, hhCache, cvMasquage = -1, false, nil
	function CatmullRomCams.CL.HUDHide(element)
		local img = FrameNumber()
		if img ~= hhImage then
			local ply = LocalPlayer()
			hhCache = IsValid(ply) and IsValid(ply:GetNWEntity("UnderControlCatmullRomCamera"))
			cvMasquage = cvMasquage or GetConVar("ark_hud_masquage_rapide")
			hhImage = (cvMasquage == nil or cvMasquage:GetBool()) and img or -1
		end

		if hhCache then
			return false
		end
	end
	hook.Add("HUDShouldDraw", "CatmullRomCams.CL.HUDHide", CatmullRomCams.CL.HUDHide)

	function CatmullRomCams.CL.BlackenScreenDuringTunneling()
		local ply = LocalPlayer()

		if IsValid(ply) and IsValid(ply:GetNWEntity("UnderControlCatmullRomCamera")) then
			local tr = util.TraceLine(CatmullRomCams.CL.TunnelingTracer)

			if (tr.FractionLeftSolid == 1) then
				surface.SetDrawColor(0, 0, 0, 255)
				surface.DrawRect(0, 0, ScrW(), ScrH())
			end

			//return true
		end
	end
	hook.Add("RenderScreenspaceEffects", "CatmullRomCams.CL.BlackenScreenDuringTunneling", CatmullRomCams.CL.BlackenScreenDuringTunneling)
else
	function CatmullRomCams.SH.Toggle(ply, ent, idx, buttoned)
		if ent and ply and ply.IsPlayer and ent.IsValid and ply:IsPlayer() and ent:IsValid() and (ent:GetClass() == "sent_catmullrom_camera") then
			return ent:Toggle(ply)
		end
	end
	numpad.Register("CatmullRomCamera_Toggle", CatmullRomCams.SH.Toggle)

	function CatmullRomCams.SH.GravGunPuntStopper(ply, ent)
		if ent and ent.IsValid and ent:IsValid() and (ent:GetClass() == "sent_catmullrom_camera") then
			return false
		end
	end
	hook.Add("GravGunPunt", "CatmullRomCams.SH.GravGunPuntStopper", CatmullRomCams.SH.GravGunPuntStopper)
end

