-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_dessin.lua




local E = KvnEtoile
local D = {}
E.D = D

D.Encre = Color(7, 17, 27)
D.Fond1 = Color(20, 56, 67)
D.Fond2 = Color(15, 42, 51)
D.Lagon = Color(34, 201, 190)
D.Or = Color(255, 209, 102)
D.Blanc = Color(244, 247, 243)
D.Gris = Color(143, 163, 170)
D.Rouge = Color(240, 72, 72)
D.RougeSombre = Color(120, 18, 24)
D.Bleu = Color(78, 140, 240)
D.Vert = Color(46, 204, 113)

local polices = {}
local echelle = 1



function D.Police(famille, px)
	local cle = famille .. px
	if polices[cle] then return polices[cle] end
	local noms = { titre = "Kaven Titre", texte = "Kaven Texte", fort = "Kaven Texte Fort", gras = "Kaven Texte Gras" }
	local facteur = famille == "titre" and 1.145 or 1.251
	local nom = "KvnEtoile_" .. cle
	surface.CreateFont(nom, { font = noms[famille] or noms.texte, size = math.max(8, math.floor(px * echelle * facteur)),
		weight = 400, antialias = true, extended = true })
	polices[cle] = nom
	return nom
end



local fixes = {}
function D.PoliceFixe(famille, px)
	local cle = famille .. px
	if fixes[cle] then return fixes[cle] end
	local noms = { titre = "Kaven Titre", texte = "Kaven Texte", fort = "Kaven Texte Fort", gras = "Kaven Texte Gras" }
	local facteur = famille == "titre" and 1.145 or 1.251
	local nom = "KvnEtoileFixe_" .. cle
	surface.CreateFont(nom, { font = noms[famille] or noms.texte, size = math.max(8, math.floor(px * facteur)),
		weight = 400, antialias = true, extended = true })
	fixes[cle] = nom
	return nom
end

local function recalculer()
	echelle = ScrH() / 1080
	polices = {}
end
recalculer()
hook.Add("OnScreenSizeChanged", "KvnEtoile_Polices", recalculer)

function D.S(px) return math.floor(px * echelle + 0.5) end


function D.Texte(texte, police, x, y, couleur, ax, ay, ombre)
	ombre = ombre == nil and math.max(1, D.S(3)) or ombre
	if ombre > 0 then
		draw.SimpleText(texte, police, x + ombre, y + ombre, Color(D.Encre.r, D.Encre.g, D.Encre.b, couleur.a or 255), ax, ay)
	end
	return draw.SimpleText(texte, police, x, y, couleur, ax, ay)
end


local degrade = Material("vgui/gradient-d")
function D.Panneau(x, y, w, h, accent, alpha)
	alpha = alpha or 255
	local r = D.S(14)
	local o = D.S(5)
	local t = math.max(2, D.S(3))
	draw.RoundedBox(r, x + o, y + o, w, h, Color(D.Encre.r, D.Encre.g, D.Encre.b, alpha))
	draw.RoundedBox(r, x - t, y - t, w + 2 * t, h + 2 * t, Color(D.Encre.r, D.Encre.g, D.Encre.b, alpha))
	draw.RoundedBox(r, x, y, w, h, Color(D.Fond1.r, D.Fond1.g, D.Fond1.b, alpha))
	surface.SetMaterial(degrade)
	surface.SetDrawColor(D.Fond2.r, D.Fond2.g, D.Fond2.b, alpha)
	surface.DrawTexturedRect(x + r / 2, y + h * 0.35, w - r, h * 0.65 - r / 2)
	if accent then
		draw.RoundedBoxEx(r, x, y, w, D.S(6), Color(accent.r, accent.g, accent.b, alpha), true, true, false, false)
	end
end


function D.Anneau(cx, cy, rayon, epaisseur, f, couleur)
	local n = 48
	local function arc(a0, a1, coul)
		for i = 0, n - 1 do
			local u0 = a0 + (a1 - a0) * (i / n)
			local u1 = a0 + (a1 - a0) * ((i + 1) / n)
			if u1 <= a0 + (a1 - a0) then
				local c0, s0 = math.cos(u0), math.sin(u0)
				local c1, s1 = math.cos(u1), math.sin(u1)
				surface.SetDrawColor(coul)
				draw.NoTexture()
				surface.DrawPoly({
					{ x = cx + c0 * rayon, y = cy + s0 * rayon },
					{ x = cx + c1 * rayon, y = cy + s1 * rayon },
					{ x = cx + c1 * (rayon - epaisseur), y = cy + s1 * (rayon - epaisseur) },
					{ x = cx + c0 * (rayon - epaisseur), y = cy + s0 * (rayon - epaisseur) },
				})
			end
		end
	end
	local depart = -math.pi / 2
	arc(depart, depart + math.pi * 2, Color(D.Encre.r, D.Encre.g, D.Encre.b, 200))
	if f > 0 then arc(depart, depart + math.pi * 2 * math.Clamp(f, 0, 1), couleur or D.Or) end
end


function D.Touche(lettre, x, y, taille)
	local s = taille or D.S(34)
	draw.RoundedBox(D.S(7), x + D.S(3), y + D.S(3), s, s, D.Encre)
	draw.RoundedBox(D.S(7), x, y, s, s, D.Blanc)
	draw.SimpleText(lettre, D.Police("titre", 20), x + s / 2, y + s / 2, D.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return s
end


function D.Pulse(a, b, vitesse)
	local f = (math.sin(CurTime() * (vitesse or 6)) + 1) / 2
	return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a or 255, b.a or 255))
end


function D.CouleurMasque(n)
	local m = E.Config.Masques[n or 0]
	return m and m.couleur or D.Gris
end

