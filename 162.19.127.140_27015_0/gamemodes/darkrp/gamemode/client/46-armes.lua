-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/46-armes.lua









local C = KAVEN.Charte
local I = KAVEN.Interface
local N = KAVEN.Net
local A = KAVEN.Armes

KAVEN.ArmesClient = KAVEN.ArmesClient or {}
local AC = KAVEN.ArmesClient

local function argent(n) return I.Montant(n) .. " $" end





local function ouPrendre(skin)
	if skin then return "dans les caisses (F9 ou !caisses)" end
	local V = KAVEN.VIP
	return V and V.OuLePrendre and V.OuLePrendre("accessoires") or "sur kavenrp.fr/boutique"
end

local function etiquette(skin)
	if skin then return "DANS LES CAISSES" end
	local V = KAVEN.VIP
	local id = V and V.CarteDuModule and V.CarteDuModule.accessoires
	return id and ("AVEC LA " .. string.upper(V.Cartes[id].nom)) or "EN PERMANENT"
end

local function nomAcc(att)
	local t = ARC9 and ARC9.Attachments and ARC9.Attachments[att] or {}
	return (ARC9.GetPhraseForAtt and ARC9:GetPhraseForAtt(att, "PrintName")) or t.PrintName or att
end




local function etiqueterUn(moi, att, info)
	do
		local t = ARC9.Attachments[att]
		if istable(t) then
			local etat, prix = A.Etat(moi, att)


			local Cs = KAVEN.Caisses
			local idSkin = info.cosmetique and Cs and Cs.IdDe and Cs.IdDe(att)
			local bonus = idSkin and Cs.BonusSkin and Cs.BonusSkin(idSkin) or 0
			local degats = bonus > 0 and ("+" .. bonus .. " % (" .. (Cs.Palier[Cs.Skins[idSkin].palier] or {}).nom .. ")") or nil
			if etat == "libre" and not A.Possede(moi:GetActiveWeapon(), att) and not (KAVEN.VIP and KAVEN.VIP.A(moi, info.cosmetique and "skins" or "accessoires")) or info.interdit then
				if degats and not info.interdit then
					if t.KavenPros == nil then t.KavenPros = t.CustomPros or false end
					local pros = istable(t.KavenPros) and table.Copy(t.KavenPros) or {}
					pros["Dégâts"] = degats
					t.CustomPros = pros
				elseif t.KavenPros ~= nil then t.CustomPros = t.KavenPros or nil end
			else



				if t.KavenPros == nil then t.KavenPros = t.CustomPros or false end
				local pros = istable(t.KavenPros) and table.Copy(t.KavenPros) or {}


				local module = info.cosmetique and "Skins d'armes" or "Tous les accessoires"



				local caisse, libelle, _, mot, niveau
				if info.cosmetique and Cs and Cs.OuSortir then caisse, libelle, _, mot, niveau = Cs.OuSortir(att) end
				if etat == "achat" then pros["Prix"] = argent(prix)
				elseif etat == "vip" and caisse then pros[mot or "Dans la"] = libelle
				elseif etat == "vip" and niveau then pros[mot or "Se débloque"] = libelle


				elseif etat == "vip" and info.cosmetique then pros["Se débloque"] = "dans les caisses (F9)"
				elseif etat == "vip" then pros["Se débloque"] = ouPrendre(info.cosmetique)
				elseif KAVEN.VIP and KAVEN.VIP.A(moi, info.cosmetique and "skins" or "accessoires") then pros["Inclus"] = module
				else pros["Débloqué"] = "sur cette arme" end
				if degats then pros["Dégâts"] = degats end
				t.CustomPros = pros
			end
		end
	end
end

function AC.Etiqueter()
	local moi = LocalPlayer()
	if not (IsValid(moi) and A.Infos and ARC9 and ARC9.Attachments) then return end
	AC.EtiquettesSales = false
	for att, info in pairs(A.Infos) do etiqueterUn(moi, att, info) end
end







AC.EtiquettesSales = true
local function ouvrirMenu(origine)
	return function(self, ...)
		if AC.EtiquettesSales then AC.Etiqueter() end
		return origine(self, ...)
	end
end
function AC.EnvelopperMenu()
	local base = weapons.GetStored("arc9_base")
	if not (base and isfunction(base.CreateCustomizeHUD)) then return false end
	if base.CreateCustomizeHUD ~= AC.MenuEnveloppe then
		AC.MenuOrigine = AC.MenuOrigine or base.CreateCustomizeHUD
		AC.MenuEnveloppe = ouvrirMenu(AC.MenuOrigine)
		base.CreateCustomizeHUD = AC.MenuEnveloppe
	end

	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.CreateCustomizeHUD == AC.MenuOrigine then e.CreateCustomizeHUD = AC.MenuEnveloppe end
	end
	return true
end



local function bouton(parent, texte, couleur, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = function(self, w, h)
		local r = math.floor(h / 2)
		local survol = self:IsHovered()
		if couleur then
			draw.RoundedBox(r, 0, 0, w, h, C.Encre)
			draw.RoundedBox(r - 3, 3, 3, w - 6, h - 6, survol and C.Alpha(couleur, 230) or couleur)
			draw.SimpleText(texte, "Kaven.Gras", w / 2, h / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(r, 0, 0, w, h, Color(244, 247, 243, survol and 44 or 22))
			draw.SimpleText(texte, "Kaven.Fort", w / 2, h / 2, C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") rappel() end
	return b
end


local function lignes(texte, police, largeur)
	surface.SetFont(police)
	local t, l = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = l == "" and mot or (l .. " " .. mot)
		if surface.GetTextSize(essai) > largeur and l ~= "" then t[#t + 1] = l l = mot else l = essai end
	end
	if l ~= "" then t[#t + 1] = l end
	return t
end






function AC.Proposer(arme, addr, att, prix)
	if IsValid(AC.Fenetre) then AC.Fenetre:Remove() end
	local W, H = I.E(500), I.E(356)
	local f = vgui.Create("EditablePanel")
	AC.Fenetre = f
	f:SetSize(W, H)
	f:Center()
	f:MakePopup()
	f:SetDrawOnTop(true)
	local nom = nomAcc(att)
	local skin = A.Infos[att] and A.Infos[att].cosmetique
	local module = skin and "skins" or "accessoires"
	local m = I.E(26)
	local explication = lignes("Pour cette arme seulement : si tu la perds, il faudra le racheter.", "Kaven.Petit", W - m * 2)
	local cadreY, cadreH = I.E(168), I.E(96)

	local B = KAVEN.Boutique
	if B and B.Retenir then B.Retenir({ module }, "prop:fenetre_arme") end
	N.Envoyer("kvn.boutique.vue", { source = "prop:fenetre_arme" })
	local function versBoutique()
		f:Remove()
		if B and B.Ouvrir then B.Ouvrir({ module }, "prop:fenetre_arme") end
	end

	f.Paint = function(self, w, h)
		draw.RoundedBox(I.E(16), 0, 0, w, h, C.Alpha(C.Encre, 245))
		draw.RoundedBoxEx(I.E(16), 0, 0, w, I.E(6), C.Etincelle, true, true, false, false)
		surface.SetDrawColor(127, 232, 220, 46)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(skin and "SKIN" or "ACCESSOIRE", "Kaven.SousTitre", m, I.E(22), C.Etincelle)
		draw.SimpleText(I.Tronquer(nom, "Kaven.Fort", w - m * 2), "Kaven.Fort", w / 2, I.E(58), C.Craie, TEXT_ALIGN_CENTER)
		draw.SimpleText(argent(prix), "Kaven.GrosChiffres", w / 2, I.E(82), C.Etincelle, TEXT_ALIGN_CENTER)
		for i, l in ipairs(explication) do
			draw.SimpleText(l, "Kaven.Petit", w / 2, I.E(128) + (i - 1) * I.E(18), C.CraieFaible, TEXT_ALIGN_CENTER)
		end
	end


	local vip = vgui.Create("DButton", f)
	vip:SetText("")
	vip:SetPos(m, cadreY)
	vip:SetSize(W - m * 2, cadreH)
	vip.Paint = function(self, w, h)
		local survol = self:IsHovered()
		draw.RoundedBox(I.E(12), 0, 0, w, h, C.Alpha(C.Etincelle, survol and 70 or 40))
		surface.SetDrawColor(C.Etincelle)
		surface.DrawOutlinedRect(0, 0, w, h, 2)
		draw.SimpleText(etiquette(skin), "Kaven.Minuscule", w / 2, I.E(12), C.Etincelle, TEXT_ALIGN_CENTER)
		draw.SimpleText(skin and "Tous les skins, gratuits" or "Tous les accessoires, gratuits", "Kaven.Gras", w / 2, I.E(30), C.Craie, TEXT_ALIGN_CENTER)
		draw.SimpleText("sur toutes tes armes, sans jamais les racheter", "Kaven.Petit", w / 2, I.E(54), C.CraieFaible, TEXT_ALIGN_CENTER)
		draw.SimpleText("Clique ou appuie sur F7 · !vip", "Kaven.Minuscule", w / 2, I.E(74), C.Etincelle, TEXT_ALIGN_CENTER)
	end
	vip.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") versBoutique() end

	local lb, hb = math.floor((W - m * 2 - I.E(12)) / 2), I.E(44)
	local non = bouton(f, "Annuler", nil, function() f:Remove() end)
	non:SetPos(m, H - hb - I.E(20)) non:SetSize(lb, hb)
	local oui = bouton(f, "Débloquer", C.Etincelle, function()
		AC.Attente = { arme = arme, addr = addr, att = att, fin = CurTime() + 5 }
		N.Envoyer("kvn.arme.acheter", { att = att })
		f:Remove()
	end)
	oui:SetPos(m + lb + I.E(12), H - hb - I.E(20)) oui:SetSize(lb, hb)
	f.OnKeyCodePressed = function(self, k)
		if k == KEY_ESCAPE then self:Remove()
		elseif k == KEY_F7 then versBoutique() end
	end
end





function AC.Envelopper()
	local base = weapons.GetStored("arc9_base")
	if not base or base.KavenAttach then return end
	base.KavenAttach = base.Attach
	base.Attach = function(self, addr, att, silent, ...)
		if isstring(att) and att ~= "" and self:GetOwner() == LocalPlayer() then
			local etat, prix = A.Etat(LocalPlayer(), att)
			if etat == "achat" then
				AC.Proposer(self, addr, att, prix)
				return false
			elseif etat == "vip" then
				local info = A.Infos and A.Infos[att]

				local Cs = KAVEN.Caisses
				local caisse, libelle, fini, _, niveau
				if info and info.cosmetique and Cs and Cs.OuSortir then caisse, libelle, fini, _, niveau = Cs.OuSortir(att) end

				if not caisse and niveau then
					notification.AddLegacy("Récompense du niveau " .. niveau .. " : F6, onglet Niveaux.", NOTIFY_HINT, 5)
					return false
				end

				local cles = fini and caisse and istable(Cs.EtatJoueur) and istable(Cs.EtatJoueur.cles) and tonumber(Cs.EtatJoueur.cles[caisse.id]) or 0
				if caisse and fini and cles <= 0 then
					notification.AddLegacy("Exclusivité " .. libelle .. " : ce skin ne se gagne plus.", NOTIFY_HINT, 5)
					return false
				end
				if caisse then
					notification.AddLegacy("Ce skin sort de la caisse " .. caisse.nom .. ".", NOTIFY_HINT, 5)
					Cs.Ouvrir(caisse.id)
					return false
				end




				if info and info.cosmetique and Cs and Cs.Ouvrir then
					notification.AddLegacy("Les skins se gagnent dans les caisses : voici celles qui sont ouvertes.", NOTIFY_HINT, 5)
					Cs.Ouvrir()
					return false
				end

				if info and info.cosmetique then
					notification.AddLegacy("Les skins se gagnent " .. ouPrendre(true) .. ".", NOTIFY_HINT, 5)
					return false
				end
				if KAVEN.Boutique and KAVEN.Boutique.ProposerLocal then
					KAVEN.Boutique.ProposerLocal("Débloque « Tous les accessoires » " .. ouPrendre(false) .. ".", { "accessoires" }, "prop:accessoire")
				else
					notification.AddLegacy("Débloque « Tous les accessoires » " .. ouPrendre(false) .. ".", NOTIFY_ERROR, 5)
				end
				return false
			elseif etat == "interdit" then
				return false
			end
		end
		return base.KavenAttach(self, addr, att, silent, ...)
	end
end



N.Recevoir("kvn.arme.liste", function(d)
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	AC.Etiqueter()

	local w = AC.Attente
	AC.Attente = nil
	if w and d.dernier == w.att and IsValid(w.arme) and CurTime() < w.fin then
		local base = weapons.GetStored("arc9_base")
		if base and base.KavenAttach then base.KavenAttach(w.arme, w.addr, w.att) end
	end
end)

hook.Add("InitPostEntity", "kaven_armes_client", function()
	timer.Simple(1, function()
		AC.Envelopper()
		AC.EnvelopperMenu()
		AC.Etiqueter()
	end)
end)
hook.Add("OnReloaded", "kaven_armes_client", function() AC.Envelopper() AC.EnvelopperMenu() AC.Etiqueter() end)



local derniere, dernierAtts
timer.Create("kaven_armes_etiquettes", 0.5, 0, function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local arme = moi:GetActiveWeapon()

	local atts = (IsValid(arme) and arme:GetNW2String("kvn_atts", "") or "")
		.. "|" .. moi:GetNWString("kvn_vip", "") .. "|" .. moi:GetNWString("kvn_vip_simule", "")
	if arme ~= derniere or atts ~= dernierAtts then
		derniere, dernierAtts = arme, atts

		if IsValid(arme) and arme.ARC9 and arme.GetCustomize and arme:GetCustomize() then AC.Etiqueter()
		else AC.EtiquettesSales = true end
	end
end)











local function brancherStatTrak()
	net.Receive("arc9stattracksave", function(bits)
		local ancienne = net.ReadEntity()
		local arme = LocalPlayer():GetActiveWeapon()
		if IsValid(ancienne) and arme ~= ancienne then return end
		if not (IsValid(arme) and arme.ARC9) then return end
		if file.Exists("ARC9_stattrack.json", "DATA") then
			if not arme.FileKillsTable then
				arme.FileKillsTable = util.JSONToTable(file.Read("ARC9_stattrack.json", "DATA") or "") or {}
				arme.FileKills = arme.FileKillsTable[arme:GetClass()] or 0
				arme:SetNWInt("STFileKills", arme.FileKills)
			end
			if bits >= 16 + 20 then arme.FileKills = net.ReadUInt(20) end
		end
		local actuel = { [arme:GetClass()] = arme:GetNWInt("STFileKills", 0) }
		file.Write("ARC9_stattrack.json", util.TableToJSON(table.Merge(arme.FileKillsTable or {}, actuel)))
		timer.Remove(arme:EntIndex() .. "filesaving")
	end)
end
brancherStatTrak()
hook.Add("InitPostEntity", "kaven_stattrak", function() timer.Simple(0, brancherStatTrak) end)













local function peutPreset(ply)
	local V = KAVEN.VIP
	if not (V and V.A and IsValid(ply)) then return true end
	return V.A(ply, "accessoires") or V.A(ply, "skins")
end

hook.Add("InitPostEntity", "kaven_prereglages_vip", function()
	local base = weapons.GetStored("arc9_base")
	if not (base and isfunction(base.CreatePresetMenu)) or base.KavenPresetGate then return end
	base.KavenPresetGate = true
	local origine = base.CreatePresetMenu
	function base:CreatePresetMenu(reload)
		if peutPreset(LocalPlayer()) then return origine(self, reload) end

		if isfunction(self.ClosePresetMenu) then self:ClosePresetMenu() end
		surface.PlaySound("buttons/button10.wav")


		chat.AddText(Color(127, 232, 220), "[KAVEN] ", Color(244, 247, 243),
			"Les pré-réglages d'arme sont réservés aux membres qui ont « Tous les accessoires » sur la boutique (kavenrp.fr/boutique).")
		if KAVEN.Boutique and isfunction(KAVEN.Boutique.Ouvrir) then
			KAVEN.Boutique.Ouvrir({ "accessoires" }, "prop:prereglages")
		end
	end
end)










local function elaguerPreset(ply, arme, noeuds, retires)
	for _, n in pairs(istable(noeuds) and noeuds or {}) do
		local att = istable(n) and n.Installed
		if isstring(att) then
			local info = A.Infos and A.Infos[att]
			local garde = ARC9.GetAttTable(att) ~= nil
			if garde then
				local etat = A.Etat(ply, att, arme)
				garde = etat ~= "interdit" and (etat == "libre" or (info ~= nil and info.cosmetique == true))
			end
			if garde then
				elaguerPreset(ply, arme, n.SubAttachments, retires)
			else
				local nom = ARC9.GetAttTable(att) and ARC9.GetPhraseForAtt and ARC9:GetPhraseForAtt(att, "PrintName")
				retires[#retires + 1] = nom or att
				n.Installed, n.SubAttachments = nil, nil
			end
		end
	end
end

hook.Add("InitPostEntity", "kaven_prereglages_elagues", function()
	local base = weapons.GetStored("arc9_base")
	if not (base and isfunction(base.LoadPresetFromTable)) or base.KavenPresetElague then return end
	base.KavenPresetElague = true
	local origine = base.LoadPresetFromTable
	function base:LoadPresetFromTable(tbl)
		local retires = {}
		local ply = IsValid(self:GetOwner()) and self:GetOwner() or LocalPlayer()
		if istable(tbl) and ARC9 and A and isfunction(A.Etat) then elaguerPreset(ply, self, tbl, retires) end
		if #retires > 0 then
			chat.AddText(Color(127, 232, 220), "[KAVEN] ", Color(244, 247, 243),
				"Pré-réglage posé sans : " .. table.concat(retires, ", ") .. " (plus permis sur le serveur).")
		end
		return origine(self, tbl)
	end
end)









local function invisible(ply)
	if ply:GetNoDraw() then return true end
	if ply:GetRenderMode() ~= RENDERMODE_NORMAL and ply:GetColor().a == 0 then return true end
	return isfunction(ply.sam_get_nwvar) and ply:sam_get_nwvar("cloaked") == true
end

local function brancherThermique()
	local base = weapons.GetStored("arc9_base")
	if not (base and isfunction(base.GetEntityHot)) then return end
	if base.GetEntityHot ~= AC.ThermiqueEnveloppe then
		AC.ThermiqueOrigine = base.GetEntityHot
		AC.ThermiqueEnveloppe = function(self, ent, ...)
			if IsValid(ent) and ent:IsPlayer() and invisible(ent) then return false end
			return AC.ThermiqueOrigine(self, ent, ...)
		end
		base.GetEntityHot = AC.ThermiqueEnveloppe
	end
	for _, w in ipairs(ents.GetAll()) do
		if w:IsWeapon() and w.GetEntityHot == AC.ThermiqueOrigine then w.GetEntityHot = AC.ThermiqueEnveloppe end
	end
end
brancherThermique()
hook.Add("InitPostEntity", "kaven_arc9_thermique", function() timer.Simple(0, brancherThermique) end)

