-- oink.industries
-- lua source: addons/lbdh_config/lua/autorun/lbdh_annonces.lua
-- ============================================================
-- Rappel régulier dans le chat : le Discord, la collection Workshop, et les
-- commandes !caisse et !camo.
--
-- Demandé le 02/10 : les afficher toutes les dix minutes. Le 03/10 : un seul
-- message, !caisse et !camo en plus, toutes les quinze minutes.
--
-- Les deux adresses sont celles des PNJ du serveur (lbdh_workshop_npc), pas des
-- copies : si elles changent un jour, elles changent à un seul endroit.
-- ============================================================

-- Pas de FCVAR_ARCHIVE : le serveur enregistre une variable archivée même à sa
-- valeur par défaut, et l'ancienne lbdh_annonces_delai (600 s) aurait gardé le
-- rappel à dix minutes quoi qu'on écrive ici. La valeur de référence est donc
-- celle de ce fichier.
local MINUTES = CreateConVar("lbdh_annonces_minutes", "15", FCVAR_REPLICATED,
	"Minutes entre deux rappels Discord, collection, !caisse et !camo dans le chat (0 pour les couper)")

local DISCORD = "https://discord.com/invite/cdVQXRgfG2"
local COLLECTION = "https://steamcommunity.com/sharedfiles/filedetails/?id=3744631576"

if SERVER then
	AddCSLuaFile()
	util.AddNetworkString("LBDH_Annonce")

	local function annoncer()
		if MINUTES:GetFloat() <= 0 then return end

		-- Personne en ligne : rien à dire, et ça évite de remplir le journal.
		if #player.GetAll() == 0 then return end

		net.Start("LBDH_Annonce")
		net.Broadcast()
	end

	-- Le premier rappel n'arrive qu'après le délai : personne n'a envie de le
	-- lire dans la seconde qui suit son arrivée sur la carte.
	local function programmer(minutes)
		if minutes <= 0 then
			timer.Remove("LBDH_Annonces")
			return
		end

		timer.Create("LBDH_Annonces", math.max(minutes, 1) * 60, 0, annoncer)
	end

	programmer(MINUTES:GetFloat())

	cvars.AddChangeCallback("lbdh_annonces_minutes", function(_, _, nouveau)
		programmer(tonumber(nouveau) or 0)
	end, "LBDH_Annonces_Minutes")

	concommand.Add("lbdh_annonce_test", function(ply)
		if IsValid(ply) and not ply:IsSuperAdmin() then return end

		annoncer()
	end)

	return
end

-- ------------------------------------------------------------
-- Client
-- ------------------------------------------------------------

local OR = Color(214, 170, 92)
local BLANC = Color(235, 235, 235)
local BLEU = Color(120, 160, 230)

net.Receive("LBDH_Annonce", function()
	-- chat.AddText est remplacé APRÈS le chargement par echat : en garder une
	-- copie au chargement revient à écrire dans le vide (vu sur AWarn3 le 22/09).
	-- On le relit donc à chaque envoi.
	local ajouter = chat.AddText
	if not isfunction(ajouter) then return end

	-- Un seul message (03/10 : deux messages à la suite, c'était trop) ; echat
	-- garde les retours à la ligne dans le même bloc.
	ajouter(OR, "[LBDH] ", BLANC, "Rejoignez le Discord : ", BLEU, DISCORD,
		BLANC, "\nAbonnez-vous à la collection : ", BLEU, COLLECTION,
		OR, "\n!caisse", BLANC, " : ouvrez des caisses de skins d'armes et de chars avec vos points",
		OR, "\n!camo", BLANC, " : dans votre char, appliquez vos camouflages")
end)

