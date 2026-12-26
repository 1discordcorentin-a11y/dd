-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/sh_courrier.lua
--[[ PARTAGÉ — Types de lettres, permissions & helpers communs ]]--

local C = COURRIER.Config

------------------------------------------------------------------------
-- TYPES DE COURRIER
-- label  : nom affiché (titre de la lecture, listes, étiquette d'une lettre)
-- tampon : texte du tampon sur la feuille
------------------------------------------------------------------------

COURRIER.Types = {
	perso = {
		label   = "Lettre personnelle",
		tampon  = "PERSONNEL",
		couleur = Color(70, 96, 120),   -- bleu encre
	},
	convocation = {
		label   = "Convocation",
		tampon  = "CONVOCATION",
		couleur = Color(150, 60, 45),   -- rouge tampon
	},
	ordre = {
		label   = "Ordre de mission",
		tampon  = "CONFIDENTIEL",
		couleur = Color(120, 40, 40),   -- rouge foncé (secret)
	},
	commandement = {
		label   = "Courrier du commandement",
		tampon  = "ÉTAT-MAJOR",
		couleur = Color(96, 78, 40),    -- doré militaire
	},
	journal = {
		label   = "Page de journal",
		tampon  = "JOURNAL",
		couleur = Color(88, 68, 44),    -- brun cuir
	},
}

function COURRIER.InfosType(typ)
	return COURRIER.Types[typ] or COURRIER.Types.perso
end

------------------------------------------------------------------------
-- CONTEXTES DE LECTURE (d'où la lettre est ouverte)
------------------------------------------------------------------------

COURRIER.CTX_ATTENTE   = 0 -- lettre en attente à la boîte aux lettres
COURRIER.CTX_PHYSIQUE  = 1 -- lettre physique posée au sol (peut être rangée au carnet)
COURRIER.CTX_CARNET    = 2 -- carnet personnel (classer / retirer)

------------------------------------------------------------------------
-- STYLES D'ÉCRITURE
------------------------------------------------------------------------

function COURRIER.InfosStyle(id)
	for _, s in ipairs(C.Styles) do
		if s.id == id then return s end
	end
	return C.Styles[1]
end

-- Nom de la police associée à un style. Côté client, cl_ui crée ces polices à l'échelle de l'interface et
-- note leur nom du moment dans COURRIER.NomsPolices (le nom porte la taille : GMod ne recrée pas une police).
function COURRIER.PoliceStyle(id)
	local s = COURRIER.InfosStyle(id)
	local noms = COURRIER.NomsPolices
	return (noms and noms[s.id]) or ("Courrier_Style_" .. s.id)
end

------------------------------------------------------------------------
-- PERMISSIONS (match par motif dans le nom du job)
------------------------------------------------------------------------

local function jobContient(ply, motifs)
	local job = string.lower(team.GetName(ply:Team()) or "")
	for _, motif in ipairs(motifs) do
		if string.find(job, string.lower(motif), 1, true) then return true end
	end
	return false
end

------------------------------------------------------------------------
-- FACTIONS
-- La faction se lit sur la CATÉGORIE du job DarkRP (voir C.Factions).
-- Renvoie "US", "ALL" ou nil (job neutre : staff, spawn, citizens...).
------------------------------------------------------------------------

-- Faction correspondant à une catégorie de job.
function COURRIER.FactionCategorie(categorie)
	if not categorie then return nil end
	for faction, categories in pairs(C.Factions) do
		if categories[categorie] then return faction end
	end
	return nil
end

-- Faction d'un joueur connecté.
function COURRIER.FactionJoueur(ply)
	if not IsValid(ply) then return nil end

	local perso = hook.Run("CourrierFactionJoueur", ply)
	if isstring(perso) then return perso end

	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return COURRIER.FactionCategorie(job and job.category)
end

-- Faction déduite d'un NOM de job (pour les joueurs hors ligne, dont on ne
-- connaît que le grade enregistré à l'annuaire).
function COURRIER.FactionNomJob(nomJob)
	if not nomJob or nomJob == "" or not RPExtraTeams then return nil end
	for _, job in pairs(RPExtraTeams) do
		if job.name == nomJob then return COURRIER.FactionCategorie(job.category) end
	end
	return nil
end

-- Deux factions correspondent-elles ? (nil = neutre : jamais de correspondance)
function COURRIER.MemeFaction(a, b)
	return a ~= nil and b ~= nil and a == b
end

-- Camp d'un joueur pour le MODÈLE de la boîte aux lettres (jamais nil).
function COURRIER.CoteJoueur(ply)
	return COURRIER.FactionJoueur(ply) or "US"
end

-- Le courrier officiel dépend UNIQUEMENT du grade (job) : aucun passe-droit
-- staff/admin/superadmin. Un membre du staff doit tenir un job de sous-officier,
-- d'officier ou de police militaire comme tout le monde pour en envoyer.

------------------------------------------------------------------------
-- TIER DE GRADE — source de vérité : le champ `rankTier` de jobs.lua
--
-- La détection par motif dans le NOM du job ne marchait plus depuis la refonte
-- des grades : les listes attendaient « Sergeant », « Rottenführer »,
-- « Lieutenant », « Sturmführer »… alors que les jobs s'appellent maintenant
-- « ✪ Junior NCO », « ✪ Commissioned Officer », « ✠ Unteroffizier ohne
-- Portepee », « ✠ Offizier ». Plus AUCUN sous-officier ni officier des deux
-- camps ne pouvait envoyer de convocation, d'ordre de mission ni de courrier du
-- commandement — seule la police militaire passait encore, sa règle portant sur
-- le régiment (« Feldgendarmerie » / « Military Police ») et non sur le grade.
------------------------------------------------------------------------
local TIER_ALIASES = {
	["enlisted"] = "enlisted", ["enlisted man"] = "enlisted", ["rank"] = "enlisted",
	["homme du rang"] = "enlisted", ["hommes du rang"] = "enlisted", ["troupe"] = "enlisted",

	["nco"] = "nco", ["sous-officier"] = "nco", ["sous-officiers"] = "nco",
	["sous officier"] = "nco", ["sous officiers"] = "nco",

	["officer"] = "officer", ["officier"] = "officer", ["officiers"] = "officer",
}

-- "enlisted" / "nco" / "officer", ou nil si le job ne déclare pas de tier
-- (spécialités, service de santé, civils, staff).
function COURRIER.TierJoueur(ply)
	if not (IsValid(ply) and RPExtraTeams) then return nil end
	local job = RPExtraTeams[ply:Team()]
	if not (istable(job) and job.rankTier ~= nil) then return nil end
	return TIER_ALIASES[string.Trim(string.lower(tostring(job.rankTier)))]
end

-- Convocations + ordres de mission : police militaire (tous grades),
-- sous-officiers et officiers des deux camps.
function COURRIER.PeutConvoquer(ply)
	if not IsValid(ply) then return false end
	if jobContient(ply, C.JobsPolice) then return true end
	if C.TiersConvocation[COURRIER.TierJoueur(ply) or ""] then return true end
	if jobContient(ply, C.JobsSousOfficiers) then return true end
	if jobContient(ply, C.JobsCommandement) then return true end
	if hook.Run("CourrierEstOfficier", ply) == true then return true end
	return false
end

-- Courrier du commandement (en-tête État-Major) : officiers uniquement.
-- Un sous-officier ne signe pas au nom de l'État-Major.
function COURRIER.PeutCommandement(ply)
	if not IsValid(ply) then return false end
	if C.TiersCommandement[COURRIER.TierJoueur(ply) or ""] then return true end
	if jobContient(ply, C.JobsCommandement) then return true end
	if hook.Run("CourrierEstCommandement", ply) == true then return true end
	return false
end

-- A-t-on accès au panneau de courrier officiel, quel qu'en soit le type ?
function COURRIER.PeutEnvoyerOfficiel(ply)
	return COURRIER.PeutConvoquer(ply) or COURRIER.PeutCommandement(ply)
end

-- Vérifie qu'un joueur a le droit d'envoyer un type de courrier officiel donné.
function COURRIER.PeutEnvoyerType(ply, typ)
	if typ == "commandement" then return COURRIER.PeutCommandement(ply) end
	if typ == "convocation" or typ == "ordre" then return COURRIER.PeutConvoquer(ply) end
	return false
end

------------------------------------------------------------------------
-- FORMATAGE
------------------------------------------------------------------------

-- Renvoie les infos d'expéditeur (nom + grade + steamid).
function COURRIER.InfosExpediteur(ply)
	if not IsValid(ply) then
		return { nom = "Commandement", grade = "État-Major", steamid = "0" }
	end
	return {
		nom     = ply:Nick(),
		grade   = team.GetName(ply:Team()),
		steamid = ply:SteamID64(),
	}
end

-- Formate une date (timestamp) en texte lisible, avec année RP optionnelle.
function COURRIER.FormaterDate(timestamp)
	timestamp = tonumber(timestamp) or os.time()
	local d = os.date("*t", timestamp)
	local annee = C.AnneeRP or d.year
	return string.format("%02d/%02d/%d à %02dh%02d", d.day, d.month, annee, d.hour, d.min)
end

-- Remplace les balises {nom} {grade} {date} {expediteur} {grade_exp} dans un texte.
function COURRIER.RemplirModele(texte, dest, exp)
	if not texte then return "" end
	dest = dest or {}
	exp = exp or {}
	texte = string.gsub(texte, "{nom}", dest.nom or "Soldat")
	texte = string.gsub(texte, "{grade}", dest.grade or "")
	texte = string.gsub(texte, "{expediteur}", exp.nom or "Commandement")
	texte = string.gsub(texte, "{grade_exp}", exp.grade or "État-Major")
	texte = string.gsub(texte, "{date}", COURRIER.FormaterDate(os.time()))
	return texte
end

-- Affichage d'un montant d'argent (DarkRP si dispo).
function COURRIER.FormaterArgent(montant)
	if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(montant) end
	return montant .. " €"
end

------------------------------------------------------------------------
-- MESSAGES AU JOUEUR (serveur)
-- Notification de LimuleLib v3 si elle tourne et que le joueur a fini de
-- charger, sinon le chat (comme avant, avec le préfixe « [Courrier] »).
--   genre : "INFO" (défaut), "SUCCESS", "WARN" ou "ERROR" (clés de Limule.NOTIFY)
--   duree : secondes (nil = celle du genre)
--   o     : { court = texte de la notification quand le texte entier est trop
--             long pour elle, prefixe = préfixe du chat (nil = « [Courrier] »,
--             "" = aucun) }
--
-- La notification de la lib tient sur une ligne de 368 px (à 1920x1080) et
-- coupe le reste par « … ». Un texte de plus de LONGUEUR_NOTIF caractères est
-- donc aussi écrit en entier dans le chat, comme avant, et la notification en
-- montre la version courte quand l'appel en donne une.
------------------------------------------------------------------------

if SERVER then
	local LONGUEUR_NOTIF = 52

	local function Longueur(texte)
		return (utf8 and utf8.len and utf8.len(texte)) or #texte
	end

	function COURRIER.Dire(ply, texte, genre, duree, o)
		if not IsValid(ply) then return end
		texte = tostring(texte or "")
		local prefixe = (o and o.prefixe) or "[Courrier] "

		local L = Limule
		if L and L.Booted and not L.BootError and L.Notify and L.NOTIFY
			and not (L.Net and L.Net.IsReady and not L.Net.IsReady(ply)) then
			local long = Longueur(texte) > LONGUEUR_NOTIF
			L.Notify(ply, (long and o and o.court) or texte, L.NOTIFY[genre] or L.NOTIFY.INFO, duree)
			if long then ply:ChatPrint(prefixe .. texte) end
		else
			ply:ChatPrint(prefixe .. texte)
		end
	end
end

------------------------------------------------------------------------
-- FILTRAGE DESTINATAIRES
------------------------------------------------------------------------

function COURRIER.JobCourrierBloque(nomJob)
	nomJob = string.Trim(string.lower(tostring(nomJob or "")))
	return nomJob == "spawn" or nomJob == "staff"
end

function COURRIER.DestinataireCourrierBloque(sid, nomJob)
	if COURRIER.JobCourrierBloque(nomJob) then return true end
	local ply = sid and player.GetBySteamID64(sid)
	if IsValid(ply) and COURRIER.JobCourrierBloque(team.GetName(ply:Team())) then return true end
	return false
end

