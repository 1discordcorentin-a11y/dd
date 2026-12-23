-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-niveaux.lua






local NV = KAVEN.Niveaux
local N = KAVEN.Net




function NV.Prendre(niveau) return N.Envoyer("kvn.niv.prendre", { niveau = niveau }) end


function NV.ToutPrendre() return N.Envoyer("kvn.niv.tout", {}) end


function NV.ChoisirCadre(cadre) return N.Envoyer("kvn.niv.cadre", { cadre = cadre }) end


function NV.EnAttente()
	local p = LocalPlayer()
	return IsValid(p) and #NV.ARecuperer(p) or 0
end





N.Recevoir("kvn.niv.recu", function(d)
	local niveaux = {}
	for n in string.gmatch(d.niveaux or "", "%d+") do niveaux[#niveaux + 1] = tonumber(n) end
	hook.Run("KvnNiveaux_Recu", niveaux, d.refus ~= "" and d.refus or nil)

	if #niveaux == 0 and d.refus ~= "" and not NV.MenuOuvert and KvnNotif and KvnNotif.Ajouter then
		KvnNotif.Ajouter({ genre = "erreur", texte = d.refus })
	end
end)

local function notifier(spec)
	if KvnNotif and KvnNotif.Ajouter then KvnNotif.Ajouter(spec) return end
	notification.AddLegacy((spec.label and spec.label .. " : " or "") .. (spec.texte or ""), NOTIFY_GENERIC, 8)
end


N.Recevoir("kvn.niv.atteint", function(d)
	local attente = math.floor(d.attente or 0)
	hook.Run("KvnNiveaux_Atteint", d.niveau, attente, d.arrivee)
	if attente <= 0 then return end
	if d.arrivee then
		if d.nouveau then
			notifier({ genre = "xp", label = "Nouveau : les récompenses de niveau",
				texte = attente == 1 and "1 récompense t'attend pour tes niveaux passés." or attente .. " récompenses t'attendent pour tes niveaux passés.",
				sous = "F6 › Niveaux", duree = 12 })
		else
			notifier({ genre = "xp", label = "Récompenses de niveau",
				texte = attente == 1 and "1 récompense à récupérer." or attente .. " récompenses à récupérer.",
				sous = "F6 › Niveaux", duree = 9 })
		end
		return
	end

	local palier
	for _, p in ipairs(NV.Paliers) do
		if p.niveau <= d.niveau then palier = p end
	end
	if not palier then return end
	notifier({ genre = "xp", label = "Niveau " .. palier.niveau, texte = NV.Nom(palier.objets[1]) .. " t'attend.",
		sous = "F6 › Niveaux", duree = 10 })
end)


N.Recevoir("kvn.niv.annonce", function(d)
	local rang = NV.Rang[math.floor(d.niveau or 0)]
	local p = rang and NV.Paliers[rang]
	if not p then return end
	local o = p.objets[1]
	local rarete = NV.Rarete(o)
	local morceaux = {
		{ d.nom or "?" }, { " vient de débloquer " }, { NV.Nom(o), rarete.couleur }, { " au niveau " .. p.niveau .. "." },
	}
	if KvnRec and KvnRec.LigneChat then
		KvnRec.LigneChat("Niveaux", morceaux)
	else
		local args = { Color(127, 232, 220), "[Niveaux] " }
		for _, m in ipairs(morceaux) do args[#args + 1] = m[2] or color_white args[#args + 1] = m[1] end
		chat.AddText(unpack(args))
	end
end)

