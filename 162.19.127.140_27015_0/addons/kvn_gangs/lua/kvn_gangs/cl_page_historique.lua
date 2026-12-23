-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_page_historique.lua






local G = KvnGangs
local D = G.Dessin
local TB = G.Tablette

local P = { id = "historique", nom = "Historique", icone = "historique", ordre = 50 }

local OR = Color(255, 209, 102)
local ORANGE = Color(255, 159, 67)
local GRIS = Color(170, 180, 186)

local ISSUES_GUERRE = {
	paix = "Paix", staff = "Arrêtée",
}

function P.titre() return "Historique" end
function P.sousTitre() return "Les guerres et les casses de la famille." end

P.defile = 0
function P.Entree() P.defile = 0 end
function P.Molette(p, delta) P.defile = math.max(0, (P.defile or 0) - delta * D.S(60)) end

local function tuile(x, y, w, h, valeur, libelle, c, t)
	local S = D.S
	D.Verre(x, y, w, h, 14, 12, 32)
	D.Masque(x, y, w, h, 14)
	D.Lueur(x + w * 0.15, y, w, h * 1.5, c, 26)
	D.FinMasque()
	local css = D.Ajuster(valeur, "titre", 30, w - S(36), 20)
	D.Texte(valeur, "titre", css, x + S(18), y + S(48), c, 0)
	D.Texte(D.Tronquer(libelle, "moyen", 14, w - S(36)), "moyen", 14, x + S(18), y + S(72), t.texte, 0, D.T2)
end

local function vide(x, y, w, texte, t)
	D.Verre(x, y, w, D.S(54), 12, 6, 20)
	D.Texte(texte, "moyen", 14, x + w / 2, y + D.S(32), t.texte, 1, D.T3)
	return D.S(54)
end

function P.Dessiner(p, x, y, w, h, etat, Z)
	local hst = etat.historique
	if not hst then return end
	local t = D.T
	local S = D.S
	render.SetScissorRect(x - S(4), y - S(2), x + w + S(4), y + h, true)
	local cy = y - (P.defile or 0)

	local b = hst.bilan or {}
	local gap = S(12)
	local tw = (w - 2 * gap) / 3
	local th = S(92)
	tuile(x, cy, tw, th, (b.guerresGagnees or 0) .. " / " .. (b.guerresJouees or 0), "guerres gagnées", t.accent, t)
	tuile(x + tw + gap, cy, tw, th, tostring(b.cassesGagnes or 0), "casses réussis", OR, t)
	tuile(x + 2 * (tw + gap), cy, tw, th, G.Argent(b.butinTotal or 0), "rapportés par les casses", D.VERT, t)
	cy = cy + th + S(22)

	local cw = (w - S(16)) / 2
	local yg, yc = cy, cy
	D.Texte("Guerres", "fort", 17, x, yg + S(18), t.texte, 0)
	D.Texte("Casses", "fort", 17, x + cw + S(16), yc + S(18), t.texte, 0)
	yg, yc = yg + S(30), yc + S(30)
	local lh = S(62)
	local guerres = hst.guerres or {}
	if #guerres == 0 then yg = yg + vide(x, yg, cw, "Aucune guerre pour l'instant.", t) end
	for _, l in ipairs(guerres) do
		D.Verre(x, yg, cw, lh - S(8), 12, 8, 22)
		local th2 = D.ThemeOrga(l.contreId)
		D.Embleme(G.Sigle(l.contreId), x + S(12), yg + S(8), S(32), th2)
		D.Texte(D.Tronquer("Contre " .. (l.contre or "?"), "fort", 15, cw - S(170)), "fort", 15, x + S(54), yg + S(24), t.texte, 0)
		D.Texte(G.Date(l.debut), "moyen", 12, x + S(54), yg + S(42), t.texte, 0, D.T3)
		local mot, c
		if ISSUES_GUERRE[l.issue] then
			mot, c = ISSUES_GUERRE[l.issue], GRIS
		elseif (l.nous or 0) > (l.eux or 0) then
			mot, c = "Victoire", D.VERT
		elseif (l.nous or 0) < (l.eux or 0) then
			mot, c = "Défaite", ORANGE
		else
			mot, c = "Égalité", GRIS
		end
		D.Texte((l.nous or 0) .. " à " .. (l.eux or 0), "titre", 18, x + cw - S(14), yg + S(24), t.texte, 2)
		D.Texte(mot, "fort", 12, x + cw - S(14), yg + S(42), c, 2)
		yg = yg + lh
	end
	local casses = hst.casses or {}
	local xc = x + cw + S(16)
	if #casses == 0 then yc = yc + vide(xc, yc, cw, "Aucun casse pour l'instant.", t) end
	for _, l in ipairs(casses) do
		D.Verre(xc, yc, cw, lh - S(8), 12, 8, 22)
		local sc = G.Config.Scenarios[l.scenario] or {}
		D.Texte(D.Tronquer((sc.nom or "Casse") .. " · " .. (l.lieu or ""), "fort", 15, cw - S(150)), "fort", 15, xc + S(14), yc + S(24), t.texte, 0)
		D.Texte(G.Date(l.debut), "moyen", 12, xc + S(14), yc + S(42), t.texte, 0, D.T3)
		if l.issue == "gagne" and l.nous then

			D.Texte(G.Argent(l.part or 0) .. ((l.presents or 0) > 1 and (" × " .. l.presents) or ""), "titre", 16, xc + cw - S(14), yc + S(24), OR, 2)
			D.Texte("Gagné", "fort", 12, xc + cw - S(14), yc + S(42), D.VERT, 2)
		elseif l.issue == "gagne" then
			D.Texte(D.Tronquer(l.gagnant or "?", "fort", 14, S(130)), "fort", 14, xc + cw - S(14), yc + S(24), t.texte, 2)
			D.Texte("Perdu", "fort", 12, xc + cw - S(14), yc + S(42), ORANGE, 2)
		else
			D.Texte("Annulé", "fort", 13, xc + cw - S(14), yc + S(32), GRIS, 2)
		end
		yc = yc + lh
	end
	render.SetScissorRect(0, 0, 0, 0, false)
	local total = math.max(yg, yc) + (P.defile or 0) - y
	P.defile = math.Clamp(P.defile or 0, 0, math.max(0, total - h))
end

TB.AjouterPage(P)

