-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/cl_tfa_projtex.lua
local ply = LocalPlayer()
local LocalPlayer = LocalPlayer

hook.Add("PreRender", "TFACleanupProjectedTextures", function()
	if not IsValid(ply) then
		ply = LocalPlayer()
		if not IsValid(ply) then return end
	end

	local wep = ply:GetActiveWeapon()

	if not IsValid(wep) or not wep.IsTFAWeapon then
		if IsValid(ply.TFAFlashlightGun) then
			ply.TFAFlashlightGun:Remove()
		end

		if IsValid(ply.TFALaserDot) then
			ply.TFALaserDot:Remove()
		end
	end
end)

hook.Add("PrePlayerDraw", "TFACleanupProjectedTextures", function(plyv)
	-- SUNSET PERF 21/12/2026 : ni lampe ni laser sur ce joueur (presque toujours) : rien a nettoyer
	local t = plyv:GetTable()
	if not t.TFAFlashlightGun and not t.TFALaserDot then return end

	local wep = plyv:GetActiveWeapon()

	if not IsValid(wep) or not wep.IsTFAWeapon then
		if IsValid(plyv.TFAFlashlightGun) then
			plyv.TFAFlashlightGun:Remove()
		end

		if IsValid(plyv.TFALaserDot) then
			plyv.TFALaserDot:Remove()
		end
	end
end)

-- SUNSET PERF 21/12/2026 : la lampe et le point laser d'un joueur deconnecte ou sorti de la zone visible n'etaient jamais
-- retires (seul son dessin les nettoyait) : la lumiere restait sur place et se calculait a chaque image. Recrees d'eux-memes
-- au prochain dessin de son arme.
local function Eteindre(plyv)
	local t = plyv:GetTable()
	if not t then return end

	if t.TFAFlashlightGun and IsValid(t.TFAFlashlightGun) then
		t.TFAFlashlightGun:Remove()
	end

	if t.TFALaserDot and IsValid(t.TFALaserDot) then
		t.TFALaserDot:Remove()
	end
end

hook.Add("EntityRemoved", "TFACleanupProjectedTextures", function(ent, fullUpdate)
	if fullUpdate or not ent:IsPlayer() then return end
	Eteindre(ent)
end)

-- SUNSET 22/12/2026 : pareil pour un joueur mort, ou qui a pris une autre arme sans etre redessine : sa lumiere restait allumee
-- a l'endroit ou il etait
timer.Create("TFACleanupProjectedTextures", 1, 0, function()
	for _, plyv in player.Iterator() do
		if IsValid(plyv) then
			local t = plyv:GetTable()

			if t.TFAFlashlightGun or t.TFALaserDot then
				local wep = plyv:GetActiveWeapon()

				if plyv:IsDormant() or not plyv:Alive() or not (IsValid(wep) and wep.IsTFAWeapon) then Eteindre(plyv) end
			end
		end
	end
end)

