-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_0hud.lua





KvnMairie = KvnMairie or {}
local H = {}
KvnMairie.HUD = H



H.Encre = Color(15, 42, 51)
H.EncreProfond = Color(10, 31, 38)
H.Contour = Color(6, 24, 30)
H.Craie = Color(244, 247, 243)
H.Sarcelle = Color(34, 201, 190)
H.Lagon = Color(127, 232, 220)
H.Or = Color(255, 209, 102)
H.Alerte = Color(240, 106, 90)
H.Violet = Color(183, 140, 242)
H.Vert = Color(155, 225, 93)
H.Orange = Color(255, 159, 67)



local reserve, tour = {}, 0
for i = 1, 32 do reserve[i] = Color(0, 0, 0) end
function H.A(c, a)
	tour = tour % #reserve + 1
	local t = reserve[tour]
	t.r, t.g, t.b, t.a = c.r, c.g, c.b, a
	return t
end



local s = 1
function H.S(v) return v * s end
function H.R(v) return math.Round(v * s) end



local POLICES = {
	{ "KvnMairie.Titre14", "Kaven Titre", 14, 1.145 },
	{ "KvnMairie.Titre17", "Kaven Titre", 17, 1.145 },
	{ "KvnMairie.Titre19", "Kaven Titre", 19, 1.145 },
	{ "KvnMairie.Titre24", "Kaven Titre", 24, 1.145 },
	{ "KvnMairie.Titre36", "Kaven Titre", 36, 1.145 },
	{ "KvnMairie.Titre48", "Kaven Titre", 48, 1.145 },
	{ "KvnMairie.Label", "Kaven Texte Gras", 12, 1.251 },
	{ "KvnMairie.Label13", "Kaven Texte Gras", 13, 1.251 },
	{ "KvnMairie.Fort13", "Kaven Texte Fort", 13, 1.251 },
	{ "KvnMairie.Fort14", "Kaven Texte Fort", 14, 1.251 },
	{ "KvnMairie.Fort15", "Kaven Texte Fort", 15, 1.251 },
	{ "KvnMairie.Fort17", "Kaven Texte Fort", 17, 1.251 },
	{ "KvnMairie.Moyen13", "Kaven Texte Moyen", 13, 1.251 },
	{ "KvnMairie.Moyen14", "Kaven Texte Moyen", 14, 1.251 },
	{ "KvnMairie.Moyen15", "Kaven Texte Moyen", 15, 1.251 },
}
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
end
polices()
hook.Add("OnScreenSizeChanged", "KvnMairie_Polices", function() polices() end)



function H.Largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end


function H.Texte(texte, police, x, y, couleur, align)
	surface.SetFont(police)
	local l = surface.GetTextSize(texte)
	if align == 1 then x = x - l / 2 elseif align == 2 then x = x - l end
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(texte)
	return l
end



local cacheLettres = {}
local function lettres(t)
	local l = cacheLettres[t]
	if not l then
		l = {}
		for c in string.gmatch(t, "[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = c end
		cacheLettres[t] = l
	end
	return l
end
function H.LargeurEspacee(texte, police, espace)
	surface.SetFont(police)
	local total = 0
	local l = lettres(texte)
	for i, c in ipairs(l) do
		total = total + surface.GetTextSize(c) + (i < #l and espace or 0)
	end
	return total
end
function H.TexteEspace(texte, police, x, y, couleur, espace, align)
	if align == 1 then x = x - H.LargeurEspacee(texte, police, espace) / 2
	elseif align == 2 then x = x - H.LargeurEspacee(texte, police, espace) end
	surface.SetFont(police)
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	for _, c in ipairs(lettres(texte)) do
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(c)
		x = x + surface.GetTextSize(c) + espace
	end
end


function H.Couper(texte, police, largeur)
	surface.SetFont(police)
	if surface.GetTextSize(texte) <= largeur then return texte end
	local l = lettres(texte)
	for n = #l - 1, 1, -1 do
		local t = table.concat(l, "", 1, n) .. "…"
		if surface.GetTextSize(t) <= largeur then return t end
	end
	return "…"
end




function H.Boite(x, y, l, h, r, fond, lisere, epaisseur)
	if lisere then
		draw.RoundedBox(r, x, y, l, h, lisere)
		epaisseur = epaisseur or 2
		draw.RoundedBox(math.max(0, r - epaisseur), x + epaisseur, y + epaisseur, l - 2 * epaisseur, h - 2 * epaisseur, fond)
	else
		draw.RoundedBox(r, x, y, l, h, fond)
	end
end


function H.Ombre(x, y, l, h, r, force, decalage)
	force = force or 1
	decalage = decalage or H.S(10)
	for i = 1, 4 do
		local e = H.S(4) * i
		draw.RoundedBox(r + e, x - e, y - e + decalage, l + 2 * e, h + 2 * e, H.A(H.Contour, 26 * force / i))
	end
end


local disques = {}
function H.Disque(cx, cy, rayon, couleur)
	local cle = math.Round(cx) .. ":" .. math.Round(cy) .. ":" .. math.Round(rayon * 2)
	local poly = disques[cle]
	if not poly then
		poly = {}
		local n = math.Clamp(math.Round(rayon), 16, 64)
		for i = 0, n - 1 do
			local a = math.rad(i / n * 360)
			poly[#poly + 1] = { x = cx + math.cos(a) * rayon, y = cy + math.sin(a) * rayon }
		end
		disques[cle] = poly
		if table.Count(disques) > 400 then disques = {} end
	end
	draw.NoTexture()
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	surface.DrawPoly(poly)
end


function H.Masque(forme, dessin)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	forme()
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	dessin()
	render.SetStencilEnable(false)
end



local MAT = {}
local charge = false
local function chargerIcones()
	charge = true
	if not KVN_MAIRIE_ICONES then return end
	file.CreateDir("kvn_mairie")
	for nom, b64 in pairs(KVN_MAIRIE_ICONES) do
		local chemin = "kvn_mairie/icone_" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth mips")
	end
end


function H.Icone(nom, x, y, l, h, couleur, rotation)
	if not charge then chargerIcones() end
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	if couleur then surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	else surface.SetDrawColor(255, 255, 255, 255) end
	if rotation then
		surface.DrawTexturedRectRotated(x + l / 2, y + h / 2, l, h, rotation)
	else
		surface.DrawTexturedRect(x, y, l, h)
	end
end





local portraits = {}
function H.Portrait(modele, skin, bodygroups)
	if not modele or modele == "" then return nil end
	local cle = modele .. "#" .. tostring(skin or 0) .. "#" .. tostring(bodygroups or "")
	local p = portraits[cle]
	if p == nil then
		portraits[cle] = false
		if KvnMairie.Portrait then
			KvnMairie.Portrait(modele, skin or 0, bodygroups or "", function(mat)
				portraits[cle] = mat or false
			end, 256, 256)
		end
		return nil
	end
	return p or nil
end





H.Ecart = H.Ecart or 0
function H.Recaler(maintenantServeur)
	if isnumber(maintenantServeur) then H.Ecart = maintenantServeur - os.time() end
end
function H.Maintenant() return os.time() + H.Ecart end
function H.Reste(finServeur) return math.max(0, (tonumber(finServeur) or 0) - H.Maintenant()) end


function H.Minuteur(secondes)
	secondes = math.max(0, math.ceil(secondes))
	return string.format("%d:%02d", math.floor(secondes / 60), secondes % 60)
end



function H.Sortie(t) t = math.Clamp(t, 0, 1) t = 1 - t return 1 - t * t * t end
function H.Rebond(t) t = math.Clamp(t, 0, 1) - 1 return 1 + 2.7 * t * t * t + 1.7 * t * t end

function H.Euros(n)
	if KvnMairie.Euros then return KvnMairie.Euros(n) end
	local t = tostring(math.floor(tonumber(n) or 0)):reverse():gsub("(%d%d%d)", "%1\194\160"):reverse()
	return (t:gsub("^\194\160", "")) .. "\194\160$"
end

