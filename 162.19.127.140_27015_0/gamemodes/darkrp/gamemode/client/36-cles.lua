-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/36-cles.lua




















local C = KAVEN.Charte
local D = KAVEN.Dessin

KAVEN.Cles = KAVEN.Cles or {}
local K = KAVEN.Cles

local LOGO = "kaven/logo.png"

local SENTINELLE = "kaven:logo-cles"



local TAILLE = 256




local function peindre()
	local logo = D.Image(LOGO)
	if not logo then return false end

	if not K.Cible then


		local rt = GetRenderTargetEx("kaven_cles_logo", TAILLE, TAILLE,
			RT_SIZE_OFFSCREEN, MATERIAL_RT_DEPTH_SEPARATE,
			bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
		if not rt then return false end
		K.Cible = rt
		K.Materiau = CreateMaterial("kaven_cles_logo", "UnlitGeneric", {
			["$basetexture"] = rt:GetName(),
		})
	end



	local L, H = K.Cible:Width(), K.Cible:Height()
	local cote = math.min(L, H) * 0.88





	render.PushRenderTarget(K.Cible, 0, 0, L, H)
		render.Clear(C.Encre.r, C.Encre.g, C.Encre.b, 255, true, true)
		cam.Start2D()
			surface.SetMaterial(logo)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect((L - cote) / 2, (H - cote) / 2, cote, cote)
		cam.End2D()
	render.PopRenderTarget()

	K.Pret = true
	return true
end










hook.Remove("PreRender", "kaven_cles")
local prochaine = 0
hook.Add("PostRenderVGUI", "kaven_cles", function()
	if RealTime() < prochaine then return end
	if K.Pret then
		local ply = LocalPlayer()
		local arme = IsValid(ply) and ply:GetActiveWeapon()
		if not (IsValid(arme) and arme:GetClass() == "dsr_keys") then return end
	end
	prochaine = RealTime() + 10
	peindre()
end)




local function envelopper()
	if not (BES and isfunction(BES.GetImage) and BES.CONFIG and BES.CONFIG.Keys) then return false end

	if BES.GetImage ~= K.Enveloppe then
		K.Origine = BES.GetImage
		K.Enveloppe = function(url, ...)
			if url ~= SENTINELLE then return K.Origine(url, ...) end


			if K.Pret then return K.Materiau, SENTINELLE end
			return Material("")
		end
		BES.GetImage = K.Enveloppe
	end

	BES.CONFIG.Keys.ServerLogo = SENTINELLE
	return true
end






envelopper()
hook.Add("InitPostEntity", "kaven_cles", function() envelopper() end)




















K.PorteR = 500

function K.Reload(self, ...)
	local proprio = self:GetOwner()
	if IsValid(proprio) and proprio:IsPlayer() then
		local tr = proprio:GetEyeTrace()
		local ent = tr.Entity
		if IsValid(ent) and (ent:IsVehicle() or (ent.isDoor and ent:isDoor()))
			and proprio:EyePos():DistToSqr(tr.HitPos) <= K.PorteR * K.PorteR then
			return
		end
	end
	if K.ReloadOrigine then return K.ReloadOrigine(self, ...) end
end




local function poserReload(t)
	if not (t and isfunction(t.Reload)) or t.Reload == K.Reload then return end
	K.ReloadOrigine = K.ReloadOrigine or t.Reload
	t.Reload = K.Reload
end

local function poserCles()
	poserReload(weapons.GetStored("dsr_keys"))
	for _, w in ipairs(ents.FindByClass("dsr_keys")) do poserReload(w) end
end

poserCles()
hook.Add("InitPostEntity", "kaven_cles_r", function() poserCles() end)



hook.Add("PlayerBindPress", "kaven_cles_r", function(ply, bind, presse)
	if not presse or not isstring(bind) or not string.find(bind, "+reload", 1, true) then return end
	local arme = IsValid(ply) and ply:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "dsr_keys" and arme.Reload ~= K.Reload then poserReload(arme) end
end)

