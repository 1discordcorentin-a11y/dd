-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/client/cl_pages.lua
--[[ LD Homecoming · pages (parcours séquentiel, accents, rouge) ]]
LD_Homecoming = LD_Homecoming or {}
LD_Homecoming.Pages = LD_Homecoming.Pages or {}

local FX = LD_Homecoming.FX
local SFX = LD_Homecoming.SFX
local LDUI = assert(rawget(_G, "LDUI"), "ld_homecoming requires ld_ui")

local PAGE_META = {
	splash = { step = "Boot", overline = "SITE // SYSTEM", title = "Allumage" },
	boot = { step = "Signal", overline = "SITE // ARCHIVES", title = "Reconnexion" },
	identity = { step = "Identité", overline = "DOSSIER", title = "Identité" },
	level = { step = "Niveau", overline = "PROGRESSION", title = "Ancienneté Site" },
	science = { step = "Science", overline = "ARCHIVE SEALED", title = "Spécialisations" },
	guard = { step = "Garde", overline = "SÉCURITÉ", title = "Évolution garde" },
	whitelist = { step = "Prestige", overline = "QUALIFICATION ORALE", title = "Accès prestige" },
	donor = { step = "Mécénat", overline = "PROTOCOLE MÉCÉNAT", title = "Soutien historique" },
	chess = { step = "Échecs", overline = "CLASSE-D", title = "Échecs" },
	title = { step = "Titre", overline = "CLEARANCE // TITRE", title = "Titre Site" },
	budget = { step = "Jetons", overline = "ALLOCATION", title = "Jetons reconstruits" },
	empty = { step = "Vide", overline = "ARCHIVES", title = "Aucune archive" },
	home = { step = "Fin", overline = "SITE // ACCUEIL", title = "Bienvenue à la maison" },
}

LD_Homecoming.Pages.Meta = PAGE_META

local function C()
	return LDUI.C
end

local FAKE_EVENTS = {
	"Connexion Site — premier badge délivré",
	"Briefing LCZ — protocole d'accès validé",
	"Rotation de poste — logistique / sécurité",
	"Incident mineur classé — rapport archivé",
	"Participation exercice containment",
	"Mise à jour clearance — dossier scellé",
	"Absence prolongée — statut dormant",
	"Réactivation profil — homecoming 2026",
}

local function Run(seq)
	if LD_Homecoming._pageSeq then
		LD_Homecoming._pageSeq:kill()
	end
	LD_Homecoming._pageSeq = seq
	if LD_Homecoming.SetAnimReady then
		LD_Homecoming.SetAnimReady(false)
	end
	seq:run(function()
		if LD_Homecoming.SetAnimReady then
			LD_Homecoming.SetAnimReady(true)
		end
	end)
end

function LD_Homecoming.Pages.Build(body, id, page, snap)
	if not IsValid(body) then return end
	body:Clear()
	FX.EnsureFonts()
	page = page or {}
	snap = snap or {}
	local col = C()
	local seq = FX.BeginSeq(0.35)

	if id == "splash" then
		local hero = FX.Hero(body, "LOCKDOWN", { font = "LDHC.Giant", tall = 96, col = col.red, hold = true })
		local sub = FX.TypeLine(body, "protocole HOMECOMING", {
			font = "LDHC.Head", col = col.text, tall = 36, cps = 16, hold = true,
		})
		local l1 = FX.Loader(body, "Noyau archives", { hold = true, dur = 1.6 })
		local l2 = FX.Loader(body, "Liaison personnel", { hold = true, dur = 1.5 })
		local ready = FX.TypeLine(body, "Système prêt. Initialisation du dossier…", {
			font = "LDHC.Body", col = col.muted, tall = 30, cps = 16, hold = true,
		})
		seq:add(FX.SeqArm(hero)):wait(0.35)
			:add(FX.SeqArm(sub)):wait(0.25)
			:add(FX.SeqArm(l1))
			:add(FX.SeqArm(l2))
			:add(FX.SeqArm(ready))
		Run(seq)
		if SFX then
			timer.Simple(0.1, function() SFX.PlayBoot(0.32) end)
		end
		return
	end

	if id == "boot" then
		local o = FX.TypeLine(body, "ARCHIVES 2016 — 2026", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 16, hold = true,
		})
		local h = FX.Hero(body, "Ancienneté LockDown identifiée", { tall = 78, hold = true })
		local l1 = FX.Loader(body, "Signal personnel", { hold = true, dur = 1.3 })
		local l2 = FX.Loader(body, "Corrélation SteamID", { hold = true, dur = 1.4 })
		local l3 = FX.Loader(body, "Index archives froides", { hold = true, dur = 1.5 })
		local t1 = FX.TypeLine(body, "Personnel de haute valeur localisé.", {
			font = "LDHC.Body", col = col.text, tall = 32, cps = 15, hold = true,
		})
		local t2 = FX.TypeLine(body, "Le Site reconstruit ton dossier, fragment par fragment.", {
			font = "LDHC.Sub", col = col.muted, tall = 28, cps = 15, hold = true,
		})
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(h))
			:add(FX.SeqArm(l1)):add(FX.SeqArm(l2)):add(FX.SeqArm(l3))
			:add(FX.SeqArm(t1)):add(FX.SeqArm(t2))
		Run(seq)
		return
	end

	if id == "identity" then
		local o = FX.TypeLine(body, "ANALYSE DE DOSSIER", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 16, hold = true,
		})
		local h = FX.Hero(body, snap.nick or "?", { tall = 84, hold = true })
		local sid = FX.TypeLine(body, tostring(snap.steamid or ""), {
			font = "LDHC.Mono", col = col.text, tall = 28, cps = 20, hold = true,
		})
		local s64 = FX.TypeLine(body, "SteamID64  ·  " .. tostring(snap.sid64 or ""), {
			font = "LDHC.Cap", col = col.dim, tall = 24, cps = 22, hold = true,
		})
		local evHead = FX.TypeLine(body, "Événements identifiés dans les archives :", {
			font = "LDHC.Sub", col = col.muted, tall = 28, cps = 16, hold = true,
		})
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(h)):add(FX.SeqArm(sid)):add(FX.SeqArm(s64)):add(FX.SeqArm(evHead))
		local seed = tonumber(string.sub(tostring(snap.sid64 or "0"), -4)) or 0
		for i = 1, 5 do
			local ev = FAKE_EVENTS[((seed + i * 3) % #FAKE_EVENTS) + 1]
			local line = FX.TypeLine(body, "›  " .. ev, {
				font = "LDHC.Mono", col = col.text, tall = 26, cps = 22, hold = true,
			})
			seq:add(FX.SeqArm(line))
		end
		local loader = FX.Loader(body, "Empreinte dossier", { hold = true, dur = 1.2 })
		seq:add(FX.SeqArm(loader))
		Run(seq)
		return
	end

	if id == "level" then
		local o = FX.TypeLine(body, "PROGRESSION HISTORIQUE", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 16, hold = true,
		})
		local intro = FX.TypeLine(body, "Ton ancien niveau est recalibré pour la carrière actuelle.", {
			font = "LDHC.Sub", col = col.muted, tall = 28, cps = 15, hold = true,
		})
		local meter = FX.LevelMeter(body, page.level or 0, {
			titleAt = page.title,
			titles = { "Ancien", "Initié", "Vétéran", "Légende" },
			hold = true,
		})
		local chips = FX.ChipRow(body, {
			"+" .. tostring(page.free or 0) .. " points",
			"+" .. tostring(page.jetons or 0) .. " jetons",
			"Temps " .. FX.FormatTime(page.scpc_time),
		}, "gold", { hold = true })
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(intro)):add(FX.SeqArm(meter)):add(FX.SeqArm(chips))
		local top = FX.FormatTop(page.rank, "Personnel Site")
		if top then
			local t = FX.TypeLine(body, top, {
				font = "LDHC.Head", col = col.gold, tall = 34, cps = 16, hold = true,
			})
			seq:add(FX.SeqArm(t))
		end
		local note = FX.TypeLine(body, "Ces gains seront synchronisés à la fin du parcours.", {
			font = "LDHC.Cap", col = col.dim, tall = 24, cps = 16, hold = true,
		})
		seq:add(FX.SeqArm(note))
		Run(seq)
		return
	end

	if id == "science" then
		local o = FX.TypeLine(body, "ARCHIVE SEALED  ·  PROTOCOLE FUTUR", {
			font = "LDHC.Over", col = col.red, tall = 24, cps = 15, hold = true,
		})
		local h = FX.Hero(body, "Spécialisations chercheur", { font = "LDHC.Hero", tall = 64, hold = true })
		local t1 = FX.TypeLine(body, "Tes branches scientifiques sont conservées — aucun point maintenant.", {
			font = "LDHC.Sub", col = col.muted, tall = 28, cps = 15, hold = true,
		})
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(h)):add(FX.SeqArm(t1))
		local labels = (LD_Homecoming.Config and LD_Homecoming.Config.ScLvlLabels) or {}
		local branches = page.branches or {}
		local keys = {}
		for k in pairs(branches) do keys[#keys + 1] = k end
		table.sort(keys)
		local maxLvl = 1
		for _, k in ipairs(keys) do
			maxLvl = math.max(maxLvl, tonumber(branches[k]) or 0)
		end
		for _, k in ipairs(keys) do
			local bar = FX.FillBar(body, labels[k] or k, tonumber(branches[k]) or 0, math.max(maxLvl, 10), { hold = true })
			seq:add(FX.SeqArm(bar))
		end
		local top = FX.FormatTop(page.rank, "Recherche")
		if top then
			seq:add(FX.SeqArm(FX.TypeLine(body, top, {
				font = "LDHC.Sub", col = col.gold, tall = 28, cps = 16, hold = true,
			})))
		end
		Run(seq)
		return
	end

	if id == "guard" then
		local o = FX.TypeLine(body, "SÉCURITÉ  ·  ARCHIVES DE GARDE", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 15, hold = true,
		})
		local intro = FX.TypeLine(body, "Tu as grimpé dans les jobs de garde. L'XP ancienne devient des points libres.", {
			font = "LDHC.Sub", col = col.muted, tall = 30, cps = 14, hold = true,
		})
		local h = FX.Hero(body, tostring(page.xp or 0) .. " XP", { tall = 84, hold = true })
		local l = FX.Loader(body, "Conversion XP → points", { hold = true, dur = 1.4 })
		local chips = FX.ChipRow(body, { "+" .. tostring(page.pts or 0) .. " points libres" }, "ok", { hold = true })
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(intro)):add(FX.SeqArm(h)):add(FX.SeqArm(l)):add(FX.SeqArm(chips))
		local top = FX.FormatTop(page.rank, "Archives Garde")
		if top then
			seq:add(FX.SeqArm(FX.TypeLine(body, top, {
				font = "LDHC.Sub", col = col.gold, tall = 28, cps = 16, hold = true,
			})))
		end
		seq:add(FX.SeqArm(FX.TypeLine(body, "Plafond appliqué pour rester équitable avec le nouveau Site.", {
			font = "LDHC.Cap", col = col.dim, tall = 24, cps = 16, hold = true,
		})))
		Run(seq)
		return
	end

	if id == "whitelist" then
		local o = FX.TypeLine(body, "QUALIFICATION ORALE  ·  PRESTIGE", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 15, hold = true,
		})
		local intro = FX.TypeLine(body, "Tu as passé des oraux pour des métiers sensibles. Le Site s'en souvient.", {
			font = "LDHC.Sub", col = col.muted, tall = 30, cps = 14, hold = true,
		})
		local h = FX.Hero(body, "QUALIFIÉ", { tall = 76, hold = true })
		local l = FX.Loader(body, "Restauration whitelist", { hold = true, dur = 1.2 })
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(intro)):add(FX.SeqArm(h)):add(FX.SeqArm(l))
		for _, job in ipairs(page.jobs or {}) do
			seq:add(FX.SeqArm(FX.TypeLine(body, "›  " .. tostring(job), {
				font = "LDHC.Body", col = col.text, tall = 30, cps = 18, hold = true,
			})))
		end
		seq:add(FX.SeqArm(FX.TypeLine(body, "Si le métier existe encore, l'accès est rétabli. Sinon, l'archive reste.", {
			font = "LDHC.Cap", col = col.dim, tall = 26, cps = 15, hold = true,
		})))
		Run(seq)
		return
	end

	if id == "donor" then
		local o = FX.TypeLine(body, "PROTOCOLE MÉCÉNAT  ·  RANKS RETIRÉS", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 15, hold = true,
		})
		local intro = FX.TypeLine(body, "Les anciens rangs donateurs ont disparu — mais le Site n'a pas oublié.", {
			font = "LDHC.Sub", col = col.muted, tall = 30, cps = 14, hold = true,
		})
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(intro))
		if page.fallback then
			local h = FX.Hero(body, "Soutien reconnu", { font = "LDHC.Hero", tall = 64, hold = true })
			local t = FX.TypeLine(body, "Geste de reconnaissance : +5 points pour un ancien soutien du Site.", {
				font = "LDHC.Body", col = col.text, tall = 30, cps = 14, hold = true,
			})
			seq:add(FX.SeqArm(h)):add(FX.SeqArm(t))
		else
			local h = FX.Hero(body, string.format("%.0f €", page.euros or 0), { tall = 84, hold = true })
			seq:add(FX.SeqArm(h))
			if (page.first or "") ~= "" then
				seq:add(FX.SeqArm(FX.TypeLine(body, tostring(page.first) .. "  →  " .. tostring(page.last or ""), {
					font = "LDHC.Mono", col = col.muted, tall = 26, cps = 18, hold = true,
				})))
			end
			seq:add(FX.SeqArm(FX.TypeLine(body, tostring(page.nb or 0) .. " achats archivés", {
				font = "LDHC.Body", col = col.text, tall = 28, cps = 16, hold = true,
			})))
		end
		local chips = FX.ChipRow(body, {
			"+" .. tostring(page.free or 0) .. " points",
			"+" .. tostring(page.jetons or 0) .. " jetons",
		}, "gold", { hold = true })
		seq:add(FX.SeqArm(chips))
		local top = FX.FormatTop(page.rank, "Soutien Site")
		if top then
			seq:add(FX.SeqArm(FX.TypeLine(body, top, {
				font = "LDHC.Sub", col = col.gold, tall = 28, cps = 16, hold = true,
			})))
		end
		Run(seq)
		return
	end

	if id == "chess" then
		local o = FX.TypeLine(body, "CLASSE-D  ·  MINIJEU ÉCHECS", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 15, hold = true,
		})
		local intro = FX.TypeLine(body, "Même en orange, certains jouaient. Ton Elo reste une preuve.", {
			font = "LDHC.Sub", col = col.muted, tall = 30, cps = 14, hold = true,
		})
		local h = FX.Hero(body, "Elo " .. tostring(page.elo or 0), { tall = 84, hold = true })
		local l = FX.Loader(body, "Index classement Classe-D", { hold = true, dur = 1.2 })
		local chips = FX.ChipRow(body, { "+" .. tostring(page.free or 1) .. " point libre" }, "classd", { hold = true })
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(intro)):add(FX.SeqArm(h)):add(FX.SeqArm(l)):add(FX.SeqArm(chips))
		local top = FX.FormatTop(page.rank, "Échecs Classe-D")
		if top then
			seq:add(FX.SeqArm(FX.TypeLine(body, top, {
				font = "LDHC.Sub", col = col.gold, tall = 28, cps = 16, hold = true,
			})))
		end
		Run(seq)
		return
	end

	if id == "title" then
		local o = FX.TypeLine(body, "CLEARANCE  ·  TITRE CHAT", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 15, hold = true,
		})
		local intro = FX.TypeLine(body, "Un seul mot. Visible. Mérité par ton ancienneté.", {
			font = "LDHC.Sub", col = col.muted, tall = 30, cps = 14, hold = true,
		})
		local h = FX.Hero(body, FX.TitleDisplay(page.title), { tall = 96, hold = true })
		local note = FX.TypeLine(body, "Attribué selon ton niveau historique reconstruit.", {
			font = "LDHC.Cap", col = col.dim, tall = 26, cps = 15, hold = true,
		})
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(intro)):add(FX.SeqArm(h)):add(FX.SeqArm(note))
		Run(seq)
		return
	end

	if id == "budget" then
		local o = FX.TypeLine(body, "ALLOCATION FINALE  ·  JETONS", {
			font = "LDHC.Over", col = col.muted, tall = 24, cps = 15, hold = true,
		})
		local lore1 = FX.TypeLine(body, "Après des détournements d'argent par l'ancien ADS et le comptable,", {
			font = "LDHC.Sub", col = col.muted, tall = 28, cps = 14, hold = true,
		})
		local lore2 = FX.TypeLine(body, "l'O5 a imposé l'usage de jetons au personnel du Site.", {
			font = "LDHC.Sub", col = col.text, tall = 28, cps = 14, hold = true,
		})
		local lore3 = FX.TypeLine(body, "Voici ce que tes archives te restituent.", {
			font = "LDHC.Body", col = col.muted, tall = 28, cps = 15, hold = true,
		})
		local h = FX.Hero(body, tostring(page.jetons or 0) .. " jetons", { tall = 84, hold = true })
		local l = FX.Loader(body, "Consolidation budget", { hold = true, dur = 1.3 })
		local chips = FX.ChipRow(body, {
			"Niveau +" .. tostring(page.jetons_level or 0),
			"Mécénat +" .. tostring(page.jetons_donor or 0),
			tostring(page.free_total or 0) .. " points libres",
		}, "ok", { hold = true })
		seq:add(FX.SeqArm(o)):add(FX.SeqArm(lore1)):add(FX.SeqArm(lore2)):add(FX.SeqArm(lore3))
			:add(FX.SeqArm(h)):add(FX.SeqArm(l)):add(FX.SeqArm(chips))
		Run(seq)
		return
	end

	if id == "empty" then
		local h = FX.Hero(body, "Aucune archive", { tall = 72, hold = true })
		local t1 = FX.TypeLine(body, "Aucun dossier historique détecté pour ce compte.", {
			font = "LDHC.Body", col = col.muted, tall = 30, cps = 15, hold = true,
		})
		local t2 = FX.TypeLine(body, "Bienvenue sur le Site. Tout commence maintenant.", {
			font = "LDHC.Body", col = col.text, tall = 30, cps = 15, hold = true,
		})
		seq:add(FX.SeqArm(h)):add(FX.SeqArm(t1)):add(FX.SeqArm(t2))
		Run(seq)
		return
	end

	if id == "home" then
		local hasData = snap.has_legacy ~= false
		local h = FX.Hero(body, "Bienvenue à la maison", { tall = 84, hold = true })
		local line = hasData
			and "Dix ans d'archives. Tu n'as rien perdu."
			or "Bienvenue sur le Site. Ton histoire commence ici."
		local t1 = FX.TypeLine(body, line, {
			font = "LDHC.Body", col = col.text, tall = 32, cps = 14, hold = true,
		})
		seq:add(FX.SeqArm(h)):add(FX.SeqArm(t1))
		if hasData and snap.ranks and snap.ranks.level and snap.ranks.level.show then
			seq:add(FX.SeqArm(FX.TypeLine(body, string.format("Niveau historique  ·  TOP %d%% du personnel", snap.ranks.level.pct or 0), {
				font = "LDHC.Head", col = col.gold, tall = 34, cps = 15, hold = true,
			})))
		end
		local chips
		if snap.replayOnly then
			chips = FX.ChipRow(body, { "ARCHIVES DÉJÀ INTÉGRÉES" }, "warn", { hold = true })
		else
			chips = FX.ChipRow(body, { "GAINS SYNCHRONISÉS" }, "ok", { hold = true })
		end
		local seal = FX.ArmedSeal(body, { hold = true })
		seq:add(FX.SeqArm(chips)):add(FX.SeqArm(seal))
		Run(seq)
		return
	end

	FX.TypeLine(body, "Page inconnue: " .. tostring(id), { font = "LDHC.Body", col = col.muted })
	if LD_Homecoming.SetAnimReady then
		LD_Homecoming.SetAnimReady(true)
	end
end

