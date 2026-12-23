-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/16-zone-sure.lua















KAVEN.ZoneSure = KAVEN.ZoneSure or {}
local Z = KAVEN.ZoneSure

Z.Carte = "rp_rockford_glife_new_v1b"













Z.Zones = {
	{ nom = "Mairie", min = Vector(-6770, 3700, 58), max = Vector(-6166, 4258, 200) },
}

function Z.Dedans(pos)
	return RSP and RSP.InsideSafeZone and RSP:InsideSafeZone(pos) or false
end


function Z.Poser()
	if not RSP or not KAVEN.Cartes.EstRockford() then return false end
	RSP.Data = RSP.Data or {}
	for i = #RSP.Data, 1, -1 do
		if RSP.Data[i].kaven then table.remove(RSP.Data, i) end
	end
	for _, z in ipairs(Z.Zones) do
		local centre = (z.min + z.max) / 2
		table.insert(RSP.Data, { kaven = true, nom = z.nom, Center = centre,
			SizeBackwards = z.min - centre, SizeForwards = z.max - centre })
	end




	local T = KAVEN.Terminal
	local d = T and T.Donnees and T.Donnees()
	for _, z in ipairs(d and d.zones_sures or {}) do
		local b = z.boite
		local centre = (b.min + b.max) / 2
		table.insert(RSP.Data, { kaven = true, nom = z.nom, Center = centre,
			SizeBackwards = b.min - centre, SizeForwards = b.max - centre })
	end
	return true
end

Z.Poser()


hook.Add("InitPostEntity", "kaven_zone_sure", function() Z.Poser() end)

if SERVER then





	hook.Add("EntityTakeDamage", "kaven_zone_sure", function(cible, dmg)
		local tireur = dmg:GetAttacker()


		local WF = KvnWildfire

		if WF and WF.Combat and WF.Combat() and WF.MairieZoneSure and cible:IsPlayer() and WF.MairieZoneSure(cible:GetPos())
			and not (IsValid(tireur) and tireur:IsPlayer() and Z.Dedans(tireur:GetPos()) and not WF.MairieZoneSure(tireur:GetPos())) then
			return
		end
		if (IsValid(tireur) and tireur:IsPlayer() and Z.Dedans(tireur:GetPos()))
			or (cible:IsPlayer() and Z.Dedans(cible:GetPos())) then
			dmg:SetDamage(0)
			return true
		end
	end)
	return
end



hook.Remove("HUDPaint", "rsp_draw_safezone")
hook.Add("InitPostEntity", "kaven_zone_sure_hud", function() hook.Remove("HUDPaint", "rsp_draw_safezone") end)

local fondu = 0
local yLisse = nil
local zoneNee = nil
local CARTE_ZONE = { source = "Zone sûre", titre = "Ici, personne ne peut te blesser", icone = "bouclier_ok", fixe = true }

hook.Add("HUDPaint", "kaven_zone_sure", function()


	local T = KAVEN.Terminal
	local afk = T and T.EstAFK and T.EstAFK(LocalPlayer())


	if hook.Run("HUDShouldDraw", "KavenZoneSure") == false then fondu, yLisse, zoneNee = 0, nil, nil return end
	fondu = math.Approach(fondu, (RSP and RSP.DrawHUD and not afk) and 1 or 0, FrameTime() * 4)
	if fondu <= 0 then yLisse, zoneNee = nil, nil return end
	local C, I, D = KAVEN.Charte, KAVEN.Interface, KAVEN.Dessin
	if not (C and I and D) then return end
	CARTE_ZONE.couleur = CARTE_ZONE.couleur or C.Turquoise


	local KA = KAVEN.Annonces
	if KA and KA.CarteVerre and KA.Verre then
		zoneNee = zoneNee or RealTime()
		local mise = CARTE_ZONE.annonce and CARTE_ZONE.annonce.mise
		local l, h = mise and mise.l or I.E(500), mise and mise.h or I.E(75)
		local x, y = math.floor((ScrW() - l) / 2), I.E(20)
		local Z = KAVEN.Zones
		if Z and Z.Sous then
			y = Z.Sous("zone_sure", x, y, l, h, Z.RANG.zone_sure, I.E(8))
			Z.Poser("zone_sure", x, y, l, h, Z.RANG.zone_sure)
		end
		yLisse = yLisse and (yLisse + (y - yLisse) * math.min(1, FrameTime() * 12)) or y
		KA.CarteVerre(CARTE_ZONE, RealTime() - zoneNee, nil, math.floor(yLisse), fondu)
		return
	end
	zoneNee = nil

	local titre, texte = "ZONE SÛRE", "Ici, personne ne peut te blesser."
	surface.SetFont("Kaven.Petit")
	local lt = surface.GetTextSize(texte)
	local l, h = math.max(lt + I.E(48), I.E(260)), I.E(58)
	local x, y = math.floor((ScrW() - l) / 2), I.E(20)




	local Z = KAVEN.Zones
	if Z and Z.Sous then
		y = Z.Sous("zone_sure", x, y, l, h, Z.RANG.zone_sure, I.E(8))
		Z.Poser("zone_sure", x, y, l, h, Z.RANG.zone_sure)
	end
	yLisse = yLisse and (yLisse + (y - yLisse) * math.min(1, FrameTime() * 12)) or y
	y = math.floor(yLisse)
	local a = fondu * 255

	if not D.Boite(x, y, l, h, I.E(14), C.Encre, 220 * fondu) then
		draw.RoundedBox(I.E(14), x, y, l, h, ColorAlpha(C.Encre, 220 * fondu))
	end
	draw.SimpleText(titre, "Kaven.SousTitre", ScrW() / 2, y + I.E(18), ColorAlpha(C.Turquoise, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texte, "Kaven.Petit", ScrW() / 2, y + I.E(41), ColorAlpha(C.Craie, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

