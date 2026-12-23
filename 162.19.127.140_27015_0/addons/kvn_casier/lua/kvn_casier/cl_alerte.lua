-- oink.industries
-- lua source: addons/kvn_casier/lua/kvn_casier/cl_alerte.lua




KvnCasier = KvnCasier or {}
local KC = KvnCasier
KC.Alerte = KC.Alerte or {}
local A = KC.Alerte

hook.Remove("HUDPaint", "kvn_casier_alerte")

local COULEURS = {
	[1] = Color(255, 209, 102), [2] = Color(255, 159, 67), [3] = Color(240, 106, 90),
	sarcelle = Color(127, 232, 220), craie = Color(244, 247, 243), doux = Color(244, 247, 243, 175),
	verre = Color(16, 44, 52, 240), filet = Color(244, 247, 243, 60), ombre = Color(0, 0, 0, 120), encre = Color(15, 42, 51),
}


local polices = false
local function creerPolices(k)
	if polices == k then return end
	polices = k
	surface.CreateFont("kvn_casier_titre", { font = "Kaven Titre", size = math.Round(26 * 1.145 * k), weight = 400, extended = true, antialias = true })
	surface.CreateFont("kvn_casier_raison", { font = "Kaven Texte Fort", size = math.Round(20 * 1.251 * k), weight = 400, extended = true, antialias = true })
	surface.CreateFont("kvn_casier_texte", { font = "Kaven Texte Moyen", size = math.Round(16 * 1.251 * k), weight = 400, extended = true, antialias = true })
	surface.CreateFont("kvn_casier_etiq", { font = "Kaven Texte Gras", size = math.Round(14 * 1.251 * k), weight = 400, extended = true, antialias = true })
end

local function duree(m)
	m = tonumber(m) or 0
	if m <= 0 then return "définitif" end
	local j = m / 1440
	if j >= 30 and j % 30 == 0 then return (j / 30) .. " mois" end
	if j >= 1 and j % 1 == 0 then return j .. (j > 1 and " jours" or " jour") end
	return math.Round(m / 60) .. " h"
end

local function pts(n) return n .. (n > 1 and " points" or " point") end



local DUREE = 12

local function texte(t, police, x, y, c, ax)
	draw.SimpleText(t, police, x + 1, y + 1, COULEURS.ombre, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(t, police, x, y, c, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function dessiner()
	local c = A.Carte
	if not c then hook.Remove("HUDPaint", "kvn_casier_alerte") return end
	local t = RealTime() - c.debut
	if t > DUREE then A.Carte = nil hook.Remove("HUDPaint", "kvn_casier_alerte") return end
	local k = math.min(ScrW() / 1920, ScrH() / 1080)
	creerPolices(k)

	local a = math.min(1, t / .25, (DUREE - t) / .25)
	a = 1 - (1 - a) ^ 3
	local w = math.Round(600 * k)
	local pad = math.Round(22 * k)
	local lignes = c.lignes
	local h = pad * 2 + math.Round(36 * k) + math.Round(32 * k) + #lignes * math.Round(25 * k)
	local x = math.Round((ScrW() - w) / 2)
	local y = math.Round(40 * k - (1 - a) * 20 * k)
	surface.SetAlphaMultiplier(a)
	draw.RoundedBox(math.Round(20 * k), x - 1, y - 1, w + 2, h + 2, COULEURS.filet)
	draw.RoundedBox(math.Round(20 * k), x, y, w, h, COULEURS.verre)
	draw.RoundedBoxEx(math.Round(20 * k), x, y, math.Round(6 * k), h, c.couleur, true, false, true, false)
	local tx, ty = x + pad + math.Round(4 * k), y + pad
	texte(c.titre, "kvn_casier_titre", tx, ty, COULEURS.craie)

	if c.etiquette then
		surface.SetFont("kvn_casier_etiq")
		local ew, eh = surface.GetTextSize(c.etiquette)
		local px, py = math.Round(10 * k), math.Round(4 * k)
		local ex = x + w - pad - ew - px * 2
		draw.RoundedBox(math.Round(8 * k), ex, ty + math.Round(4 * k), ew + px * 2, eh + py * 2, c.couleur)
		draw.SimpleText(c.etiquette, "kvn_casier_etiq", ex + px, ty + math.Round(4 * k) + py, COULEURS.encre)
	end
	ty = ty + math.Round(36 * k)
	texte(c.raison, "kvn_casier_raison", tx, ty, c.couleur)
	ty = ty + math.Round(32 * k)
	for _, l in ipairs(lignes) do
		texte(l[1], "kvn_casier_texte", tx, ty, l[2] or COULEURS.doux)
		ty = ty + math.Round(25 * k)
	end
	surface.SetAlphaMultiplier(1)
end

local function montrer(carte)
	carte.debut = RealTime()
	A.Carte = carte
	hook.Add("HUDPaint", "kvn_casier_alerte", dessiner)
	surface.PlaySound("buttons/button10.wav")
end

net.Receive("kvn_casier_alerte", function()
	local n = net.ReadUInt(16)
	local m = util.JSONToTable(util.Decompress(net.ReadData(n)) or "")
	if not istable(m) then return end
	if m.genre == "warn" then
		local g = tonumber(m.gravite) or 2
		local pr = istable(m.prochain) and m.prochain or {}
		local lignes = {
			{ string.format("+%s  ·  tu as %d point%s actif%s", pts(tonumber(m.points) or 0), tonumber(m.total) or 0,
				(tonumber(m.total) or 0) > 1 and "s" or "", (tonumber(m.total) or 0) > 1 and "s" or ""), COULEURS.craie },
		}
		if (tonumber(m.recidive) or 0) > 0 then lignes[#lignes + 1] = { "Récidive : cette faute était déjà dans ton casier.", COULEURS[3] } end
		if istable(m.extras) and #m.extras > 0 then lignes[#lignes + 1] = { "En plus : " .. table.concat(m.extras, ", ") .. " (+1 chacune)." } end
		lignes[#lignes + 1] = { string.format("À %d points : ban de %s. Il t'en manque %d.", tonumber(pr.points) or 0, duree(pr.minutes),
			tonumber(pr.manque) or 0), COULEURS[1] }
		lignes[#lignes + 1] = { string.format("Par %s. Actif jusqu'au %s. Tape !casier pour voir le détail.", tostring(m.staff or "?"),
			os.date("%d/%m/%Y", tonumber(m.expire) or os.time())) }
		montrer({ titre = "Tu as reçu un warn", etiquette = (KC.Gravites[g] and KC.Gravites[g].nom or "") .. " · " .. pts(tonumber(m.points) or 0),
			raison = tostring(m.nom or "?"), couleur = COULEURS[g] or COULEURS[2], lignes = lignes })
		chat.AddText(COULEURS[g] or COULEURS[2], "[Casier] ", COULEURS.craie, "Warn " .. tostring(m.graviteNom or "") .. " : " .. tostring(m.nom or "?")
			.. " (+" .. pts(tonumber(m.points) or 0) .. "). Tu as " .. pts(tonumber(m.total) or 0) .. " actifs. !casier pour le détail.")
	elseif m.genre == "annulation" then
		local quoi = m.quoi == "ban" and "Ton ban" or "Ton warn"
		montrer({ titre = "Sanction annulée", raison = quoi .. " « " .. tostring(m.nom or "?") .. " » du " .. os.date("%d/%m", tonumber(m.date) or os.time()),
			couleur = COULEURS.sarcelle, lignes = { { "Motif : " .. tostring(m.motif or "") }, { "Il reste au casier, barré, et ne compte plus." } } })
		chat.AddText(COULEURS.sarcelle, "[Casier] ", COULEURS.craie, quoi .. " « " .. tostring(m.nom or "?") .. " » a été annulé : " .. tostring(m.motif or ""))
	end
end)



local TONS = { [0] = COULEURS.sarcelle, [1] = COULEURS[3], [2] = COULEURS[1] }
net.Receive("kvn_casier_staff", function()
	local t = net.ReadString()
	local ton = net.ReadUInt(2)
	chat.AddText(TONS[ton] or COULEURS.sarcelle, "[Casier] ", COULEURS.craie, t)
end)

