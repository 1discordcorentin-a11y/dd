-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/58-boutique.lua














local N = KAVEN.Net
local C = KAVEN.Charte

KAVEN.Boutique = KAVEN.Boutique or {}
local B = KAVEN.Boutique

B.Touche = KEY_F7
B.Memoire = 90






function B.Ouvrir(modules, source)
	local BJ = KAVEN.BoutiqueJeu
	if BJ and BJ.Actif and BJ.Actif() then return BJ.Ouvrir(modules or {}, source or "menu") end
	B.OuvrirNavigateur(modules, source)
end


function B.OuvrirNavigateur(modules, source)
	N.Envoyer("kvn.boutique.demande", { modules = table.concat(modules or {}, ","), source = source or "menu" })
end

N.Recevoir("kvn.boutique.lien", function(d)
	if isstring(d.url) and string.StartWith(d.url, "https://") then gui.OpenURL(d.url) end
end)



B.Derniere = nil

function B.Retenir(modules, source)
	B.Derniere = { modules = modules or {}, source = source or "prop", debut = CurTime() }
end





local function styleVip()
	local g = KvnNotif and KvnNotif.Config and KvnNotif.Config.Genres
	if g and not g.vip then
		g.vip = { couleur = Color(255, 209, 102), icone = "star", son = "ambient/levels/labs/coinslot1.wav", hauteur = 110, duree = 7, volume = 0.8 }
	end
end
styleVip()
hook.Add("InitPostEntity", "kaven_boutique_style", styleVip)


function B.Notifier(texte, modules)
	styleVip()
	if KvnNotif and KvnNotif.Ajouter then
		local V = KAVEN.VIP
		KvnNotif.Ajouter({ genre = "vip", label = "Boutique", sous = V and V.SousVie and V.SousVie(modules) or "clique ou F7", texte = texte, duree = 8 })
	else
		notification.AddLegacy(texte .. " Appuie sur F7 ou tape !vip.", NOTIFY_HINT, 7)
		surface.PlaySound("ambient/levels/labs/coinslot1.wav")
	end
end






B.EcartDoree = 45 * 60
B.Dorees = B.Dorees or {}
function B.ProposerLocal(texte, modules, source)
	local vu = B.Dorees[source]
	local doree = not vu or RealTime() - vu >= B.EcartDoree
	if doree then
		B.Dorees[source] = RealTime()
		B.Notifier(texte, modules)
	elseif not B.SobreT or RealTime() - B.SobreT > 4 then
		B.SobreT = RealTime()
		notification.AddLegacy(texte, NOTIFY_HINT, 3)
	end
	local deja = B.Derniere and B.Derniere.source == source and CurTime() - B.Derniere.debut < 5
	B.Retenir(modules, source)
	if doree and not deja then N.Envoyer("kvn.boutique.vue", { source = source }) end
end

N.Recevoir("kvn.boutique.proposer", function(d)
	local modules = {}
	for id in string.gmatch(d.modules or "", "[^,]+") do modules[#modules + 1] = id end
	B.Retenir(modules, d.source)
end)





function B.OuvrirDerniere(source)
	local m = B.Derniere
	if m and CurTime() - m.debut < B.Memoire then
		B.Derniere = nil


		local K = KAVEN.Credits
		local BJ = KAVEN.BoutiqueJeu
		if not (BJ and BJ.Actif and BJ.Actif()) and K and K.PourF7 and K.Ouvrir and K.PourF7(m.modules) then
			K.Ouvrir({ genre = "vie", quoi = table.concat(m.modules, ","), modules = m.modules, source = m.source })
			return true
		end
		B.Ouvrir(m.modules, m.source)
		return true
	end
	B.Ouvrir({}, source or "commande:vip")
	return false
end

N.Recevoir("kvn.boutique.ouvrir", function(d) B.OuvrirDerniere(d.source) end)



local appuye = false
hook.Add("Think", "kaven_boutique", function()
	local bas = input.IsKeyDown(B.Touche)
	if bas and not appuye and not gui.IsGameUIVisible() then
		local focus = vgui.GetKeyboardFocus()
		local texte = IsValid(focus) and focus:GetClassName() == "TextEntry"
		if not texte then

			local BJ = KAVEN.BoutiqueJeu
			if BJ and BJ.Ouvert and BJ.Ouvert() then BJ.Fermer() else B.OuvrirDerniere("touche:f7") end
			surface.PlaySound("buttons/button14.wav")
		end
	end
	appuye = bas
end)










B.Zones = B.Zones or {}

local function zoneDe(carte)
	local b = vgui.Create("DButton")
	b:SetText("")
	b:SetDrawOnTop(true)
	b:SetCursor("hand")
	b.Paint = function(self, w, h)
		if self:IsHovered() then
			surface.SetDrawColor(255, 209, 102, 220)
			surface.DrawOutlinedRect(0, 0, w, h, 2)
		end
	end
	b.DoClick = function()
		surface.PlaySound("garrysmod/ui_click.wav")
		carte.fin = RealTime()
		B.OuvrirDerniere("clic:notif")
	end
	return b
end

hook.Add("Think", "kaven_boutique_zones", function()
	local pile = KvnNotif and KvnNotif.Pile
	local cfg = KvnNotif and KvnNotif.Config
	local vues = {}
	if pile and cfg and #pile > 0 then
		local curseur = vgui.CursorVisible()
		local droite = ScrW() - (cfg.Marge or 24) * (ScrH() / 1080)
		for _, carte in ipairs(pile) do
			if carte.genre == "vip" and not carte.part and carte.mesure and carte.y then
				vues[carte] = true
				local z = B.Zones[carte]
				if not IsValid(z) then z = zoneDe(carte) B.Zones[carte] = z end
				z:SetPos(droite - carte.mesure.l, carte.y)
				z:SetSize(carte.mesure.l, carte.mesure.h)
				z:SetVisible(curseur)
			end
		end
	end
	for carte, z in pairs(B.Zones) do
		if not vues[carte] then
			if IsValid(z) then z:Remove() end
			B.Zones[carte] = nil
		end
	end
end)











B.ProchaineProps = 0

hook.Add("LimitHit", "kaven_boutique_props", function(quoi)
	if quoi ~= "props" then return end
	local V, ply = KAVEN.VIP, LocalPlayer()
	if not (V and V.A and V.PropsBuilder and IsValid(ply)) or V.A(ply, "pack_builder") then return end

	local ok, lim = pcall(function() return ply:GetLimit("props") end)
	lim = ok and tonumber(lim) or V.PropsSansVIP
	if lim < 0 or lim >= V.PropsBuilder then return end
	if V.Socle(ply) then lim = math.max(lim, V.PropsVIP) end

	if RealTime() >= B.ProchaineProps then
		B.ProchaineProps = RealTime() + 8
		B.ProposerLocal(string.format("Limite de %d props atteinte : passe à %d avec le Pack Builder, à toi pour toujours.",
			lim, V.PropsBuilder), { "pack_builder" }, "prop:props")
	end
	return true
end)








timer.Create("kaven_boutique_etiquettes", 10, 0, function()
	if KAVEN.Imprimantes and KAVEN.Imprimantes.Etiqueter then KAVEN.Imprimantes.Etiqueter() end
	if KAVEN.VIP and KAVEN.VIP.PoserMeth then KAVEN.VIP.PoserMeth() end
end)

hook.Add("Think", "kaven_boutique_petrole", function()
	local items = zrush_ShopItems
	if not istable(items) then return end
	for _, item in pairs(items) do
		local b = istable(item) and item.RankLocked
		if IsValid(b) and not b.KvnVip then
			b.KvnVip = true
			b:SetCursor("hand")
			b.DoClick = function()
				B.ProposerLocal("Cette amélioration se débloque " .. (KAVEN.VIP.OuLePrendre("farm") or "avec le VIP") .. ".", { "farm" }, "prop:amelioration_farm")
			end

			local carte = KAVEN.VIP.CarteDuModule and KAVEN.VIP.CarteDuModule.farm
			if IsValid(item.RankLockedTitle) then item.RankLockedTitle:SetText((carte and KAVEN.VIP.Cartes[carte].nom or "VIP") .. " · clique") end
		end
	end
end)




N.Recevoir("kvn.boutique.annonce", function(d)


	if d.vie then
		chat.AddText(C.Etincelle, "★ ", C.Craie, d.nom or "?", C.Etincelle, " vient de prendre : ", C.Craie, (d.articles or "") .. ". ",
			C.Turquoise, "Dites-lui // gg dans le chat !")
		if not KvnNotif then notification.AddLegacy((d.nom or "?") .. " vient de prendre : " .. (d.articles or "") .. ". Dites-lui // gg", NOTIFY_GENERIC, 8) end
		return
	end
	local articles = (d.articles or "") ~= "" and (" : " .. d.articles) or ""

	local palier = d.palier or "VIP"
	local quoi = d.premier and (" vient de prendre " .. (string.StartWith(palier, "Carte") and "la " or "le ") .. palier)
		or (" passe en " .. palier)
	chat.AddText(C.Etincelle, "★ ", C.Craie, d.nom or "?", C.Etincelle, quoi,
		C.Craie, articles .. ". ", C.Turquoise, "Dites-lui // gg dans le chat !")


	if not KvnNotif then
		notification.AddLegacy((d.nom or "?") .. quoi .. " ! Dites-lui // gg", NOTIFY_GENERIC, 8)
	end
	surface.PlaySound("garrysmod/save_load4.wav")
end)

