-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_etat.lua






local C = KvnDupe.Config
local F = KvnDupe.Format
local D = KvnDupe

D.Presse = D.Presse or nil
D.PresseNom = D.PresseNom or nil
D.Selection = D.Selection or {}
D.Version = D.Version or 0
D.Joueur = D.Joueur or { limite = -1, poses = 0, plafond = C.ObjetsMax, autorise = true, tout = false }
D.Message = D.Message or { texte = "", erreur = false, t = 0 }
D.Progres = D.Progres or nil
D.EnAttente = nil



local variables = {}


function D.Variable(nom)
	local v = variables[nom]
	if not v then
		v = GetConVar(C.Outil .. "_" .. nom)
		variables[nom] = v
	end
	return v
end

function D.Lire(nom)
	local v = D.Variable(nom)
	return v and v:GetFloat() or 0
end

function D.Regler(nom, valeur)
	RunConsoleCommand(C.Outil .. "_" .. nom, tostring(valeur))
end

function D.ModeZone()
	return D.Lire("mode") == 1
end

local modeOutil


function D.OutilActif()
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or arme:GetClass() ~= "gmod_tool" then return false end
	modeOutil = modeOutil or GetConVar("gmod_toolmode")
	return modeOutil ~= nil and modeOutil:GetString() == C.Outil
end


function D.PlacesRestantes()
	local j = D.Joueur
	if j.limite < 0 then return nil end
	local ply = LocalPlayer()
	local poses = IsValid(ply) and ply.GetCount and ply:GetCount("props") or j.poses
	return math.max(0, j.limite - poses), poses
end



local function poserPresse(c, nomFichier, selection)
	D.Presse = c
	D.PresseNom = nomFichier
	D.Selection = selection or {}
	D.Version = D.Version + 1
	hook.Run("KvnDupe_PresseChange")
end

function D.Dire(texte, erreur)
	local m = D.Message
	m.texte, m.erreur, m.t = texte, erreur and true or false, RealTime()
	if notification and notification.AddLegacy then
		notification.AddLegacy(texte, erreur and NOTIFY_ERROR or NOTIFY_GENERIC, erreur and 6 or 4)
	end
end

net.Receive("kvn_dupe_presse", function()
	local n = net.ReadUInt(16)
	if n < 1 or n > C.EnvoiMax then return end
	local data = net.ReadData(n)
	local nb = net.ReadUInt(11)
	local selection = {}
	for i = 1, nb do
		local idx = net.ReadUInt(13)
		if idx > 0 then selection[#selection + 1] = idx end
	end
	local texte = util.Decompress(data, C.TexteMax)
	if not texte then return end
	local c = F.Decoder(texte)
	if not c then return end
	poserPresse(c, nil, selection)

	if D.ModeZone() then D.Regler("mode", 0) end
end)

net.Receive("kvn_dupe_vide", function()
	poserPresse(nil, nil, nil)
end)

net.Receive("kvn_dupe_charge", function()
	local ok = net.ReadBool()
	local attente = D.EnAttente
	D.EnAttente = nil
	if not ok then
		D.Dire(net.ReadString(), true)
		return
	end
	if not attente then return end
	poserPresse(attente.c, attente.nom, nil)
	D.Dire("« " .. (attente.c.nom ~= "" and attente.c.nom or attente.nom) .. " » est prête : clic gauche pour la coller.")
end)

net.Receive("kvn_dupe_dire", function()
	local texte = net.ReadString()
	D.Dire(texte, net.ReadBool())
end)

net.Receive("kvn_dupe_etat", function()
	local j = D.Joueur
	j.limite = net.ReadInt(16)
	j.poses = net.ReadUInt(16)
	j.plafond = net.ReadUInt(11)
	j.autorise = net.ReadBool()
	j.tout = net.ReadBool()
end)

local ID_PROGRES = "kvn_dupe_collage"

net.Receive("kvn_dupe_progres", function()
	local i, total, fini = net.ReadUInt(11), net.ReadUInt(11), net.ReadBool()
	if fini or total == 0 then
		D.Progres = nil
		if notification and notification.Kill then notification.Kill(ID_PROGRES) end
		return
	end
	D.Progres = D.Progres or {}
	D.Progres.i, D.Progres.total = i, total
	if notification and notification.AddProgress then
		notification.AddProgress(ID_PROGRES, "Collage en cours", i / total)
	end
end)


function D.Action(n)
	net.Start("kvn_dupe_action")
	net.WriteUInt(n, 3)
	net.SendToServer()
end



D.Fichiers = D.Fichiers or {}
local Fi = D.Fichiers
local DOSSIER = C.Dossier .. "/"
Fi.Liste = Fi.Liste or nil
Fi.Max = 300

local function chemin(fichier) return DOSSIER .. fichier end


local function nomSur(fichier)
	return isstring(fichier) and #fichier <= C.NomMax + 4 and string.find(fichier, "^[%l%d _%-]+%.txt$") ~= nil
end


local function lireEntete(fichier)
	local f = file.Open(chemin(fichier), "rb", "DATA")
	if not f then return nil end
	local taille = f:Size()
	local texte
	if taille <= 900 then
		texte = f:Read(taille)
	else
		local debut = f:Read(800) or ""
		f:Seek(taille - 64)
		texte = debut .. "\n" .. (f:Read(64) or "")
	end
	f:Close()
	if not texte then return nil end
	local e = F.LireEntete(texte)
	if e then e.taille = taille end
	return e
end



function Fi.Change()
	local fichiers = file.Find(DOSSIER .. "*.txt", "DATA") or {}
	local signature = table.concat(fichiers, "|")
	if signature == Fi.Signature and Fi.Liste then return false end
	Fi.Signature = signature
	Fi.Liste = nil
	return true
end


function Fi.Lister()
	if Fi.Liste then return Fi.Liste end
	local liste = {}
	local fichiers = file.Find(DOSSIER .. "*.txt", "DATA") or {}
	Fi.Signature = table.concat(fichiers, "|")
	for _, fichier in ipairs(fichiers) do
		if #liste >= Fi.Max then break end
		if nomSur(fichier) then
			local e = lireEntete(fichier)
			if e then
				e.fichier = fichier
				e.modifie = file.Time(chemin(fichier), "DATA") or 0
				if e.nom == "" then e.nom = string.sub(fichier, 1, -5) end
				liste[#liste + 1] = e
			end
		end
	end
	table.sort(liste, function(a, b)
		if a.modifie ~= b.modifie then return a.modifie > b.modifie end
		return a.fichier < b.fichier
	end)
	Fi.Liste = liste
	return liste
end

function Fi.Oublier()
	Fi.Liste = nil
	hook.Run("KvnDupe_FichiersChanges")
end


function Fi.Existe(nom)
	local base = F.NomFichier(nom)
	return base ~= "" and file.Exists(chemin(base .. ".txt"), "DATA")
end


function Fi.Enregistrer(nom)
	local c = D.Presse
	if not c then return false, "Rien à enregistrer : copie d'abord une construction." end
	local affiche = F.Texte(nom, C.NomMax)
	local base = F.NomFichier(affiche)
	if base == "" then return false, "Donne un nom à ta construction (lettres et chiffres)." end

	local copie = table.Copy(c)
	copie.nom = affiche
	local texte = F.Encoder(copie)
	if #texte == 0 or #texte > C.TexteMax then return false, "Cette construction est trop lourde pour un fichier." end

	file.CreateDir(C.Dossier)
	local fichier = base .. ".txt"
	file.Write(chemin(fichier), texte)

	local relu = file.Read(chemin(fichier), "DATA")
	if relu ~= texte then return false, "Le fichier n'a pas pu être écrit sur ton PC." end

	c.nom = affiche
	D.PresseNom = fichier
	Fi.Oublier()
	return true, fichier
end


function Fi.Ouvrir(fichier)
	if not nomSur(fichier) then return false, "Fichier inconnu." end
	if D.EnAttente and RealTime() - D.EnAttente.t < 5 then return false, "Une construction est déjà en cours d'envoi." end
	if D.Progres then return false, "Attends la fin du collage en cours." end
	if (Fi.ProchainEnvoi or 0) > RealTime() then return false, "Doucement : une construction toutes les deux secondes." end

	local texte = file.Read(chemin(fichier), "DATA")
	if not texte then return false, "Ce fichier n'existe plus." end
	local c, raison = F.Decoder(texte)
	if not c then return false, raison end
	local plafond = D.Joueur.plafond or C.ObjetsMax
	if #c.objets > plafond then
		return false, string.format("Cette construction fait %d objets : ta limite est de %d.", #c.objets, plafond)
	end

	local data = util.Compress(F.Encoder(c))
	if not data or #data > C.EnvoiMax then return false, "Cette construction est trop lourde pour être envoyée." end

	Fi.ProchainEnvoi = RealTime() + C.DelaiEnvoi + 0.2
	D.EnAttente = { c = c, nom = fichier, t = RealTime() }
	net.Start("kvn_dupe_charger")
	net.WriteUInt(#data, 16)
	net.WriteData(data, #data)
	net.SendToServer()
	return true
end

function Fi.Supprimer(fichier)
	if not nomSur(fichier) then return false end
	file.Delete(chemin(fichier))
	if D.PresseNom == fichier then D.PresseNom = nil end
	Fi.Oublier()
	return true
end


function Fi.Renommer(fichier, nom)
	if not nomSur(fichier) then return false, "Fichier inconnu." end
	local affiche = F.Texte(nom, C.NomMax)
	local base = F.NomFichier(affiche)
	if base == "" then return false, "Donne un nom (lettres et chiffres)." end
	local nouveau = base .. ".txt"
	if nouveau ~= fichier and file.Exists(chemin(nouveau), "DATA") then return false, "Une construction porte déjà ce nom." end

	local texte = file.Read(chemin(fichier), "DATA")
	if not texte then return false, "Ce fichier n'existe plus." end
	local c, raison = F.Decoder(texte)
	if not c then return false, raison end
	c.nom = affiche
	local neuf = F.Encoder(c)
	file.Write(chemin(nouveau), neuf)
	if file.Read(chemin(nouveau), "DATA") ~= neuf then return false, "Le fichier n'a pas pu être écrit sur ton PC." end
	if nouveau ~= fichier then file.Delete(chemin(fichier)) end
	if D.PresseNom == fichier then
		D.PresseNom = nouveau
		if D.Presse then D.Presse.nom = affiche end
	end
	Fi.Oublier()
	return true, nouveau
end

