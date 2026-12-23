-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/cl_perso.lua










local OP = KvnPerso.OP
local moi
KvnPerso.Prix = KvnPerso.Config.Prix
KvnPerso.ProchainChangement = 0
KvnPerso.EcartHorloge = 0

local function copie(d)
	if not d then return nil end
	return {
		prenom = d.prenom, nom = d.nom, sexe = d.sexe, modele = d.modele, skin = d.skin, naissance = d.naissance,
		lieu = d.lieu, taille = d.taille, numero = d.numero, cree = d.cree, modifie = d.modifie,
	}
end

function KvnPerso.Get(ply)
	if ply ~= nil and ply ~= LocalPlayer() then return nil end
	return copie(moi)
end

function KvnPerso.EcranActif()
	local E = KvnPerso.Ecran
	return E ~= nil and E.Actif() == true
end

function KvnPerso.Envoyer(op, ecrire)
	net.Start("kvn_perso")
	net.WriteUInt(op, 5)
	if ecrire then ecrire() end
	net.SendToServer()
end

function KvnPerso.DemanderGuichet(ent)
	local i = type(ent) == "number" and ent or (IsValid(ent) and ent:EntIndex() or 0)
	KvnPerso.Envoyer(OP.GUICHET, function() net.WriteUInt(i, 16) end)
end

local function lirePerso()
	if not net.ReadBool() then return nil end
	return {
		prenom = net.ReadString(), nom = net.ReadString(), sexe = net.ReadString(), modele = net.ReadString(),
		skin = net.ReadUInt(8), naissance = net.ReadString(), lieu = net.ReadString(), taille = net.ReadString(),
		numero = net.ReadString(), cree = net.ReadUInt(32), modifie = net.ReadUInt(32),
	}
end
KvnPerso.LirePerso = lirePerso






local function brancherPrechauffe()
	local O = KvnAccueil and KvnAccueil.Opti
	if not (O and istable(O.Etapes)) then return end
	for _, e in ipairs(O.Etapes) do
		if e.id == "tenues" and isfunction(e.liste) and not e.kvnPerso then
			local base = e.liste
			e.kvnPerso = true
			e.liste = function()
				local l = base() or {}


				local avecPack = KvnPerso.Scene and KvnPerso.Scene.Pack and KvnPerso.Scene.Pack()
				if not avecPack and KvnPerso.CreationAttendue and KvnPerso.CreationAttendue() and KvnPerso.Scene then
					local vus = {}
					for _, m in ipairs(l) do vus[m] = true end
					for _, m in ipairs(KvnPerso.Scene.ModelesAPrechauffer()) do
						m = string.lower(m)
						if not vus[m] then vus[m] = true l[#l + 1] = m end
					end
				end
				return l
			end
		end
	end
end
brancherPrechauffe()



function KvnPerso.Prechauffer()
	local D, Sc, E = KvnPerso.Dessin, KvnPerso.Scene, KvnPerso.Ecran
	if not (D and Sc and E) or E.Actif() then return end
	D.Polices()
	D.Images()
	local i = 0
	hook.Add("DrawOverlay", "KvnPerso_Prechauffe", function()
		if E.Actif() then hook.Remove("DrawOverlay", "KvnPerso_Prechauffe") return end
		i = i + 1
		if i == 1 then Sc.PreparerCibles() return end
		if D.PrechaufferPolices(i - 1) then hook.Remove("DrawOverlay", "KvnPerso_Prechauffe") end
	end)
end






local function resynchroniserArmoire()
	timer.Create("kvn_perso_armoire", 0.4, 1, function()
		local B, lp = BODYMAN, LocalPlayer()
		if not (B and isfunction(B.RefreshAppearanceMenu) and IsValid(lp) and IsValid(B.ClientModelPanel) and IsValid(B.cpanlist)) then return end
		B.ClientModelPanel:SetModel(lp:GetModel())
		B:RefreshAppearanceMenu()
	end)
end



net.Receive("kvn_perso", function()
	local op = net.ReadUInt(5)
	local E = KvnPerso.Ecran
	if op == OP.DONNEES then
		local d = lirePerso()
		KvnPerso.Prix = net.ReadUInt(24)
		KvnPerso.ProchainChangement = net.ReadUInt(32)
		KvnPerso.EcartHorloge = net.ReadUInt(32) - os.time()
		local avant = moi
		moi = d
		KvnPerso.DonneesRecues = true
		if avant then resynchroniserArmoire() end



		if not d and not KvnPerso.Ecran.Actif() then
			brancherPrechauffe()
			timer.Create("kvn_perso_prechauffe", 3, 1, function()
				if KvnPerso.CreationAttendue and KvnPerso.CreationAttendue() then
					KvnPerso.Carte.Ouvrir()
					KvnPerso.Prechauffer()
				end
			end)
			timer.Create("kvn_perso_prechauffe_fin", 150, 1, function()
				if not KvnPerso.Ecran.Actif() then KvnPerso.Carte.Fermer() end
			end)
		end
		if d and not (avant and avant.numero == d.numero and avant.prenom == d.prenom and avant.nom == d.nom
			and avant.modele == d.modele and avant.skin == d.skin) then

			local raison = "chargement"
			if avant then raison = (avant.numero == d.numero and avant.prenom == d.prenom and avant.nom == d.nom) and "armoire" or "guichet" end
			hook.Run("KvnPerso_Pret", LocalPlayer(), copie(d), raison)
		end
	elseif op == OP.OUVRIR then
		local o = {
			mode = net.ReadString(),
			naissance = net.ReadString(), lieu = net.ReadString(),
			taille = { M = net.ReadString(), F = net.ReadString() },
			numero = net.ReadString(),
		}
		o.ancien = lirePerso()
		o.prix = net.ReadUInt(24)
		local ok, err = pcall(E.Ouvrir, o)
		if not ok then
			ErrorNoHalt("[kvn_perso] ouverture : " .. tostring(err) .. "\n")
			pcall(E.Fermer)
			KvnPerso.Envoyer(OP.ERREUR, function() net.WriteString(string.sub(tostring(err), 1, 200)) end)
		end
	elseif op == OP.VERIF then
		local num, champ, texte = net.ReadUInt(16), net.ReadString(), net.ReadString()
		if E.Actif() then E.Verif(num, champ, texte) end
	elseif op == OP.CREE then
		local d = lirePerso()
		if E.Actif() then E.Cree(d) end
	elseif op == OP.REFUS then
		local champ, texte = net.ReadString(), net.ReadString()
		if E.Actif() then E.Refus(champ, texte) end
	elseif op == OP.FERMER then
		local texte = net.ReadString()
		if E.Actif() then E.Fermer(texte) end
	end
end)





local pret = false
local function annoncer()
	if pret or not IsValid(LocalPlayer()) then return end
	pret = true
	timer.Remove("kvn_perso_pret")
	KvnPerso.Envoyer(OP.PRET)
end
hook.Add("InitPostEntity", "KvnPerso", function() annoncer() end)
timer.Create("kvn_perso_pret", 1, 0, function()
	if pret then timer.Remove("kvn_perso_pret") return end
	if IsValid(LocalPlayer()) then annoncer() end
end)

