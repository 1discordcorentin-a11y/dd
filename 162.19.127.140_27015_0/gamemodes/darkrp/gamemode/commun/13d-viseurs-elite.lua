-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/13d-viseurs-elite.lua




















KAVEN.Viseurs = KAVEN.Viseurs or {}
local K = KAVEN.Viseurs



K.Liste = {
	csgo_optic_barska    = { article = "viseur_barska",    nom = "Barska" },
	csgo_optic_cmore     = { article = "viseur_cmore",     nom = "C-More" },
	csgo_optic_kobra     = { article = "viseur_kobra",     nom = "Kobra" },
	csgo_optic_okp       = { article = "viseur_okp7",      nom = "OKP-7" },
	csgo_optic_eotech    = { article = "viseur_eotech",    nom = "EOTech" },
	csgo_optic_2x_kobra  = { article = "viseur_kobra_x2",  nom = "Kobra x2" },
	csgo_optic_2x_okp    = { article = "viseur_okp7_x2",   nom = "OKP-7 x2" },
	csgo_optic_2x_eotech = { article = "viseur_eotech_x2", nom = "EOTech x2" },
}


function K.AViseur(ply, v)
	local V = KAVEN.VIP
	if not (V and V.A and IsValid(ply)) then return false end
	return V.A(ply, v.article) or V.A(ply, "accessoires")
end


function K.Prix(v)
	local C = KAVEN.Credits
	return C and C.PrixObjet and tonumber(C.PrixObjet(v.article)) or nil
end



local function brancher()
	local A = KAVEN.Armes
	if not (A and isfunction(A.Etat)) or A.Etat == K.Etat then return false end
	local vrai = A.Etat
	K.EtatAvant = vrai

	K.Etat = function(ply, att, arme)
		local info = A.Infos and A.Infos[att]
		if not info then return vrai(ply, att, arme) end
		if info.interdit then return "interdit" end
		if info.cosmetique or (KAVEN.SkinsService and KAVEN.SkinsService.Unite(att)) then return vrai(ply, att, arme) end
		local v = K.Liste[att]
		if v and not K.AViseur(ply, v) then return "kristaux", v end
		return "libre"
	end
	A.Etat = K.Etat
	return true
end

hook.Add("PostGamemodeLoaded", "kaven_viseurs_elite", function() brancher() end)
hook.Add("OnReloaded", "kaven_viseurs_elite", function() timer.Simple(0, function() brancher() end) end)
brancher()








if SERVER then
	local function nomAtt(att)
		local t = ARC9.GetAttTable(att)
		local nom = ARC9.GetPhraseForAtt and ARC9:GetPhraseForAtt(att, "PrintName")
		return nom or (t and t.PrintName) or att
	end

	function K.ElaguerArbre(arme, arbre)
		local proprio = arme:GetOwner()
		local deja = arme:CountAttsInTree(arme.Attachments or {})
		local reste, retires = {}, {}
		local function parcourir(n)
			if not istable(n) then return end
			if isstring(n.Installed) then
				local t = ARC9.GetAttTable(n.Installed)
				local cle = t and t.InvAtt or n.Installed
				local tc = ARC9.GetAttTable(cle)
				if not (tc and tc.Free) then
					if reste[cle] == nil then
						reste[cle] = (deja[cle] or 0) + (tonumber(ARC9:PlayerGetAtts(proprio, cle, arme)) or 0)
					end
					if not tc or reste[cle] <= 0 then
						retires[#retires + 1] = nomAtt(n.Installed)
						n.Installed, n.SubAttachments, n.ToggleNum = nil, nil, nil
						return
					end
					reste[cle] = reste[cle] - 1
				end
			end
			for _, s in ipairs(istable(n.SubAttachments) and n.SubAttachments or {}) do parcourir(s) end
		end
		for _, n in pairs(arbre) do parcourir(n) end
		return retires
	end


	function K.DireElagues(ply, noms)
		local liste = {}
		for i = 1, math.min(#noms, 4) do liste[i] = noms[i] end
		local texte = "[KAVEN] Posé sans ce qui n'est pas à toi : " .. table.concat(liste, ", ")
			.. (#noms > 4 and (" et " .. (#noms - 4) .. " autre(s).") or ".")
		ply.KvnViseursElagues = ply.KvnViseursElagues or {}
		if ply.KvnViseursElagues[texte] then return end
		ply.KvnViseursElagues[texte] = true
		ply:ChatPrint(texte)
	end

	local function envelopperValidation()
		local base = weapons.GetStored("arc9_base")
		if not (base and isfunction(base.ValidateInventoryForNewTree)) or base.KvnViseursValide then return end
		local vrai = base.ValidateInventoryForNewTree
		base.KvnViseursValide = vrai
		local enveloppe = function(self, arbre, ...)
			local proprio = self:GetOwner()
			if istable(arbre) and IsValid(proprio) and proprio:IsPlayer() then

				local ok, retires = pcall(K.ElaguerArbre, self, arbre)
				if ok and istable(retires) and #retires > 0 then K.DireElagues(proprio, retires) end
			end
			return vrai(self, arbre, ...)
		end
		base.ValidateInventoryForNewTree = enveloppe
		for _, e in ipairs(ents.GetAll()) do
			if e.ARC9 and e.ValidateInventoryForNewTree == vrai then e.ValidateInventoryForNewTree = enveloppe end
		end
	end
	hook.Add("InitPostEntity", "kaven_viseurs_prereglages", function() envelopperValidation() end)
	hook.Add("OnReloaded", "kaven_viseurs_prereglages", function() timer.Simple(1, function() envelopperValidation() end) end)
	return
end



local function kristaux(n)
	local C = KAVEN.Credits
	return C and C.Texte and C.Texte(n) or (tostring(n) .. " Kristaux")
end






local function rangExact(x, poids)
	if (x + poids) - poids == x then return x end
	return math.floor(x * 2 ^ 30 + 0.5) / 2 ^ 30
end

local function poserRangs(poids)
	local ramener = {}
	for att in pairs(K.Liste) do
		local t = ARC9.Attachments[att]
		if istable(t) and t.KavenSortOrder == nil then
			local x = tonumber(t.SortOrder) or 0
			t.KavenSortOrder = rangExact(x, poids)
			if t.KavenSortOrder ~= x then ramener[x] = t.KavenSortOrder end
		end
	end
	if next(ramener) == nil then return end
	for att, t in pairs(ARC9.Attachments) do
		if istable(t) and not K.Liste[att] and isnumber(t.SortOrder) and ramener[t.SortOrder] then
			t.SortOrder = ramener[t.SortOrder]
		end
	end
end

function K.Etiqueter()
	local moi = LocalPlayer()
	if not (IsValid(moi) and ARC9 and ARC9.Attachments) then return end
	local poids = tonumber(ARC9.UnownedWeight) or -9999
	poserRangs(poids)
	for att, v in pairs(K.Liste) do
		local t = ARC9.Attachments[att]
		if istable(t) then
			local sans = (tonumber(ARC9.PlayerGetAtts and ARC9:PlayerGetAtts(moi, att)) or 0) <= 0
			t.SortOrder = sans and (t.KavenSortOrder + poids) or t.KavenSortOrder
			if t.KavenPros == nil then t.KavenPros = t.CustomPros or false end
			local pros = istable(t.KavenPros) and table.Copy(t.KavenPros) or {}
			if K.AViseur(moi, v) then
				pros["Viseur d'élite"] = "à toi, sur toutes tes armes"
			else
				local prix = K.Prix(v)
				if prix then pros["Prix"] = kristaux(prix) end
				pros["Pour toujours"] = "sur toutes tes armes"
				pros["Verrouillé"] = "clique pour l'avoir"
			end
			t.CustomPros = pros
		end
	end
end
timer.Create("kaven_viseurs_etiquettes", 1, 0, function() K.Etiqueter() end)




local function montrerVerrouilles()
	local c = GetConVar("arc9_hud_showunowned")
	if c and not c:GetBool() then RunConsoleCommand("arc9_hud_showunowned", "1") end
end
hook.Add("InitPostEntity", "kaven_viseurs_visibles", function() timer.Simple(2, montrerVerrouilles) end)
timer.Create("kaven_viseurs_visibles", 30, 0, montrerVerrouilles)



function K.Proposer(att, v)
	if RealTime() < (K.ProchainLien or 0) then return end
	K.ProchainLien = RealTime() + 1
	local C, B = KAVEN.Credits, KAVEN.Boutique
	local BJ = KAVEN.BoutiqueJeu
	if not (BJ and BJ.Actif and BJ.Actif()) and C and C.PourF7 and C.Ouvrir and C.PourF7({ v.article }) then
		C.Ouvrir({ genre = "vie", quoi = v.article, modules = { v.article }, source = "viseur_elite" })
	elseif B and isfunction(B.Ouvrir) then
		B.Ouvrir({ v.article }, "viseur_elite")
	else
		gui.OpenURL("https://kavenrp.fr/boutique")
	end
end





local function envelopperAttach()
	local base = weapons.GetStored("arc9_base")
	if not base or not isfunction(base.Attach) or base.KvnViseursAttach then return end
	local suivant = base.Attach
	base.KvnViseursAttach = suivant
	local enveloppe = function(self, addr, att, silent, ...)
		if isstring(att) and K.Liste[att] and self:GetOwner() == LocalPlayer() then
			local etat, v = KAVEN.Armes.Etat(LocalPlayer(), att)
			if etat == "kristaux" then
				K.Proposer(att, v)
				return false
			end
		end
		return suivant(self, addr, att, silent, ...)
	end
	base.Attach = enveloppe

	for _, w in ipairs(ents.GetAll()) do
		if w.ARC9 and (w.Attach == suivant or (base.KavenAttach ~= nil and w.Attach == base.KavenAttach)) then w.Attach = enveloppe end
	end
end







local function ouvrirPrereglages() hook.Remove("InitPostEntity", "kaven_prereglages_vip") end
hook.Add("PostGamemodeLoaded", "kaven_viseurs_prereglages", function() ouvrirPrereglages() end)



local function elaguerViseurs(moi, noeuds, retires)
	for _, n in pairs(istable(noeuds) and noeuds or {}) do
		if istable(n) then
			local v = isstring(n.Installed) and K.Liste[n.Installed]
			if v and not K.AViseur(moi, v) then
				retires[#retires + 1] = v.nom
				n.Installed, n.SubAttachments = nil, nil
			else
				elaguerViseurs(moi, n.SubAttachments, retires)
			end
		end
	end
end

function K.DireRetires(noms)
	local un = #noms == 1
	local texte = (un and "Posé sans le viseur " or "Posé sans les viseurs ") .. table.concat(noms, ", ")
		.. (un and " : viseur d'élite, à débloquer sur la boutique." or " : viseurs d'élite, à débloquer sur la boutique.")
	if texte == K.DernierRetrait and RealTime() < (K.DernierRetraitFin or 0) then return end
	K.DernierRetrait, K.DernierRetraitFin = texte, RealTime() + 3
	chat.AddText(Color(127, 232, 220), "[KAVEN] ", Color(244, 247, 243), texte)
end

local function envelopperPrereglages()
	local base = weapons.GetStored("arc9_base")
	if not base or not isfunction(base.LoadPresetFromTable) or base.KvnViseursPreset then return end
	local suivant = base.LoadPresetFromTable
	base.KvnViseursPreset = suivant
	local enveloppe = function(self, tbl, ...)
		local moi = LocalPlayer()
		if istable(tbl) and IsValid(moi) and self:GetOwner() == moi then
			local retires = {}
			elaguerViseurs(moi, tbl, retires)
			if #retires > 0 then K.DireRetires(retires) end
		end
		return suivant(self, tbl, ...)
	end
	base.LoadPresetFromTable = enveloppe
	for _, w in ipairs(ents.GetAll()) do
		if w.ARC9 and isfunction(w.LoadPresetFromTable) and w.LoadPresetFromTable ~= enveloppe then w.LoadPresetFromTable = enveloppe end
	end
end

local function envelopper()
	envelopperAttach()
	envelopperPrereglages()
end

hook.Add("InitPostEntity", "kaven_viseurs_elite", function() timer.Simple(1, envelopper) end)
hook.Add("OnReloaded", "kaven_viseurs_elite_client", function() timer.Simple(1, envelopper) end)

