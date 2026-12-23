-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/cl_carte.lua


















local K = {}
KvnPerso.Carte = K



K.LIGNES = {
	{ 196, 87, 598, 112 },
	{ 196, 132, 598, 152 },
	{ 196, 172, 598, 191 },
	{ 196, 211, 598, 230 },
	{ 196, 250, 598, 269 },
}
K.SIGNATURE = { 21, 288, 213, 358 }
K.FANTOME = { 424, 272, 482, 346 }
K.L, K.H = 620, 391



local TAILLE = 1024
local S = TAILLE / K.L
local HAUT = math.Round(K.H * S)
local V1 = HAUT / TAILLE



local POLICES = {
	nom = { "Kaven Carte Nom", 20, 1.35, 1.088 },
	prenoms = { "Kaven Carte Texte", 16, 1.35, 1.088 },
	texte = { "Kaven Carte Texte", 15, 1.35, 1.088 },
	chiffres = { "Kaven Carte Chiffres", 15, 1.482, 1.088 },
	signature = { "Kaven Carte Signature", 34, 1.525, 0.906 },
}
local REPLI = "Kaven Texte Fort"


local CHAMPS = {
	{ "nom", "nom", 196, 106.5, 0.6, 176, 5 },
	{ "prenoms", "prenoms", 196, 147.5, 0, 120, 4 },
	{ "sexe", "texte", 196, 186.5, 0, 40, 4 },
	{ "nat", "texte", 333.33, 186.5, 0, 52, 4 },
	{ "naissance", "chiffres", 470.66, 186.5, 0, 92, 4 },
	{ "lieu", "texte", 196, 225.5, 0, 110, 4 },
	{ "numero", "chiffres", 196, 264.5, 0, 104, 4 },
	{ "expir", "chiffres", 402, 264.5, 0, 92, 4 },
}
local BOITES = {}
for _, z in ipairs({ { "nom", 112 }, { "prenoms", 152 }, { "sexe", 191 }, { "nat", 191 }, { "naissance", 191 },
	{ "lieu", 230 }, { "numero", 269 }, { "expir", 269 } }) do BOITES[z[1]] = z[2] end

local PHOTO = { 22, 76, 172, 268 }
local ENCRE = Color(19, 33, 61)
local ENCRE_SIG = Color(27, 42, 85)
local POINTILLE = Color(31, 59, 110, 77)

local function nomPolice(cle) return "KvnPerso.Carte." .. cle end
local metriques = {}
local function polices()
	for cle, p in pairs(POLICES) do
		local em = p[2] * S
		local cellule = math.Round(em * p[3])
		local existe = file.Exists("resource/fonts/kaven_carte_" .. (cle == "prenoms" and "texte" or cle) .. ".ttf", "GAME")
		surface.CreateFont(nomPolice(cle), { font = existe and p[1] or REPLI, size = cellule, weight = 400, antialias = true, extended = true })
		metriques[cle] = { asc = (cellule / p[3]) * p[4] }
	end
end
polices()



local IMG = {}
local function images()
	if IMG.charge then return end
	IMG.charge = true
	for _, face in ipairs({ "recto", "verso" }) do
		local chemin = "kaven/perso/carte_" .. face .. ".png"
		if file.Exists("materials/" .. chemin, "GAME") then
			local m = Material(chemin, "smooth")
			if m and not m:IsError() then IMG[face] = m end
		end
	end
end

function K.Disponible() images() return IMG.recto ~= nil and IMG.verso ~= nil end



local RT = {}
K.RT = RT
local function cible(nom)
	local r = RT[nom]
	if r then return r end
	local rt = GetRenderTargetEx("kvn_perso_carte_" .. nom, TAILLE, TAILLE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
	local mat = CreateMaterial("kvn_perso_carte_" .. nom .. "_m", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1,
	})
	r = { rt = rt, mat = mat, pret = false, u1 = 1, v1 = V1 }
	RT[nom] = r
	return r
end




local function expiration(delivree)
	local j, m, a = string.match(delivree or "", "^(%d+)%D+(%d+)%D+(%d+)$")
	local t = (j and os.time({ year = tonumber(a) + 10, month = tonumber(m), day = tonumber(j), hour = 12 }))
		or (os.time() + 10 * 365 * 86400)
	return os.date("%d %m %Y", t - 86400)
end


local ACCENTS = { ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["ç"] = "c", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
	["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ÿ"] = "y",
	["À"] = "A", ["Â"] = "A", ["Ç"] = "C", ["É"] = "E", ["È"] = "E", ["Ê"] = "E", ["Î"] = "I", ["Ô"] = "O", ["Û"] = "U" }
local function sansAccents(s) return (string.gsub(s or "", "[%z\1-\127\194-\244][\128-\191]*", function(c) return ACCENTS[c] or c end)) end

local MAJ = { ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ÿ"] = "Ÿ", ["æ"] = "Æ", ["œ"] = "Œ" }
local function majuscules(s)
	return (string.gsub(s or "", "[%z\1-\127\194-\244][\128-\191]*", function(c) return MAJ[c] or string.upper(c) end))
end



local function signature(d)
	local ini = string.upper(string.sub(sansAccents(string.Trim(d.prenoms or "")), 1, 1))
	local famille = string.gsub(sansAccents(d.nom or ""), "[^A-Za-z]", "")
	if famille == "" then famille = "Kaven" end
	local graine = tonumber(d.graine) or 1
	local n = 2 + (graine % 4)
	local corps = string.upper(string.sub(famille, 1, 1)) .. string.lower(string.sub(famille, 2, 1 + n))
	return (ini ~= "" and (ini .. " ") or "") .. corps, graine
end

local function valeurs(d)
	local v = {
		nom = majuscules(d.nom), prenoms = d.prenoms or "", sexe = d.sexe or "",
		nat = d.sansNat and "" or "KAV", naissance = d.naissance or "", lieu = majuscules(d.lieu),
		numero = d.numero or "", expir = d.sansExpir and "" or expiration(d.delivree),
	}
	if d.vierge then for k in pairs(v) do v[k] = "" end end
	return v
end



local photo = {}

local function texteEspace(t, x, y, esp)
	if esp <= 0 then
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(t)
		return
	end
	for ch in string.gmatch(t, "[%z\1-\127\194-\244][\128-\191]*") do
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(ch)
		x = x + surface.GetTextSize(ch) + esp
	end
end

local function pointilles(x, yBas, largeur)
	surface.SetDrawColor(POINTILLE.r, POINTILLE.g, POINTILLE.b, POINTILLE.a)
	local e = math.max(2, math.Round(2 * S))
	local fin = x + largeur * S
	local y = math.Round(yBas - e)
	while x < fin do
		surface.DrawRect(math.Round(x), y, e, e)
		x = x + 2 * e
	end
end

local matSig = Matrix()
local function dessinerCarte(d)
	render.Clear(0, 0, 0, 0)
	local verso = d.face == "verso"

	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	surface.SetMaterial(verso and IMG.verso or IMG.recto)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(0, 0, TAILLE, HAUT)
	render.OverrideBlend(false)
	if verso then return end

	render.OverrideAlphaWriteEnable(true, false)
	local avecPhoto = photo.mat and not d.vierge and not d.sansPhoto
	if avecPhoto then
		surface.SetMaterial(photo.mat)
		surface.SetDrawColor(255, 255, 255, 255)
		local x0, y0 = PHOTO[1] * S + 1, PHOTO[2] * S + 1
		surface.DrawTexturedRectUV(x0, y0, (PHOTO[3] - PHOTO[1]) * S - 2, (PHOTO[4] - PHOTO[2]) * S - 2, photo.u0, photo.v0, photo.u1, photo.v1)
		if d.imprime then

			local f = K.FANTOME
			surface.SetDrawColor(196, 200, 210, 0.3 * 255)
			surface.DrawTexturedRectUV(f[1] * S, f[2] * S, (f[3] - f[1]) * S, (f[4] - f[2]) * S, photo.u0, photo.v0, photo.u1, photo.v1)
		end
	end
	local v = valeurs(d)
	for _, c in ipairs(CHAMPS) do
		local cle, pol, x, base, esp, larg, bas = c[1], c[2], c[3], c[4], c[5], c[6], c[7]
		local t = v[cle]
		if t ~= "" then
			surface.SetFont(nomPolice(pol))
			surface.SetTextColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
			texteEspace(t, x * S, base * S - metriques[pol].asc, esp * S)
		elseif not d.imprime then
			pointilles(x * S, (BOITES[cle] - bas) * S, larg)
		end
	end
	if d.imprime then
		local t, graine = signature(d)
		surface.SetFont(nomPolice("signature"))
		surface.SetTextColor(ENCRE_SIG.r, ENCRE_SIG.g, ENCRE_SIG.b, 255)
		local z = K.SIGNATURE
		local cx, cy = (z[1] + 10) * S, (z[4] - 14) * S - metriques.signature.asc
		matSig:Identity()
		matSig:Translate(Vector(cx, cy + metriques.signature.asc, 0))
		matSig:Rotate(Angle(0, -(3 + graine % 5), 0))
		matSig:Translate(Vector(0, -metriques.signature.asc, 0))
		cam.PushModelMatrix(matSig, true)
		surface.SetTextPos(0, 0)
		surface.DrawText(t)
		cam.PopModelMatrix()
	end
	render.OverrideAlphaWriteEnable(false)
end



local ouvert = false
local vivante = { d = nil, sale = false, vue = 0, demandee = 0 }
local file_ = {}

local function rendre(nom, d)
	local r = cible(nom)
	local debut = SysTime()
	render.PushRenderTarget(r.rt)
	cam.Start2D()
	local ok, err = pcall(dessinerCarte, d)
	render.OverrideBlend(false)
	render.OverrideAlphaWriteEnable(false)
	cam.End2D()
	render.PopRenderTarget()
	if not ok then ErrorNoHalt("[kvn_perso] carte : " .. tostring(err) .. "\n") return false end
	r.pret = true
	r.t = RealTime()
	if KvnPerso.Noter then KvnPerso.Noter("carte « " .. nom .. " »", debut) end
	return true
end

local function travailler()
	if not ouvert or not K.Disponible() then return end
	local t = table.remove(file_, 1)
	if t then rendre(t.nom, t.d) return end
	if vivante.sale and vivante.d then
		vivante.sale = false
		if rendre("vivante", vivante.d) then vivante.vue = vivante.demandee end
	end
end



function K.Ouvrir()
	if ouvert then return end
	ouvert = true
	images()
	for _, r in pairs(RT) do r.pret = false end
	file_ = {}
	vivante.d, vivante.sale, vivante.vue, vivante.demandee = nil, false, 0, 0

	K.Figer("verso", { face = "verso", vierge = true })
	hook.Add("DrawOverlay", "KvnPerso_Carte", travailler)
end

function K.Fermer()
	ouvert = false
	hook.Remove("DrawOverlay", "KvnPerso_Carte")
	file_ = {}
	vivante.d, vivante.sale = nil, false
	photo = {}
	for _, r in pairs(RT) do r.pret = false end
end



function K.Maj(d)
	vivante.d = d
	vivante.sale = true
	vivante.demandee = vivante.demandee + 1
	return vivante.demandee
end


function K.Figer(nom, d)
	cible(nom).pret = false
	file_[#file_ + 1] = { nom = nom, d = d }
end

function K.Fige(nom) local r = RT[nom] return r ~= nil and r.pret end
function K.Pret() local r = RT.vivante return r ~= nil and r.pret end
function K.AJour() return K.Pret() and not vivante.sale and #file_ == 0 and vivante.vue == vivante.demandee end
function K.Animer() end



function K.Photo(mat, u0, v0, u1, v1)
	if not mat then return end
	photo = { mat = mat, u0 = u0, v0 = v0, u1 = u1, v1 = v1 }
	if vivante.d then vivante.sale = true end
end





local quad = { {}, {}, {}, {} }
local function sommet(v, cx, cy, x, y, ca, sa, u, vv)
	v.x, v.y, v.u, v.v = cx + x * ca - y * sa, cy + x * sa + y * ca, u, vv
end
function K.Quad(cx, cy, w, h, rot, u1, v1)
	local a = math.rad(rot or 0)
	local ca, sa = math.cos(a), math.sin(a)
	sommet(quad[1], cx, cy, -w / 2, -h / 2, ca, sa, 0, 0)
	sommet(quad[2], cx, cy, w / 2, -h / 2, ca, sa, u1, 0)
	sommet(quad[3], cx, cy, w / 2, h / 2, ca, sa, u1, v1)
	sommet(quad[4], cx, cy, -w / 2, h / 2, ca, sa, 0, v1)
	return quad
end


local function source(nom)
	local r = RT[nom or "vivante"]
	if r and r.pret then return r.mat, r.u1, r.v1 end
	return nil
end


function K.Dessiner(cx, cy, w, rot, alpha, wx, nom)
	local mat, u1, v1 = source(nom)
	if not mat then return false end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255 * (alpha or 1))
	surface.DrawPoly(K.Quad(cx, cy, wx or w, w * K.H / K.L, rot, u1, v1))
	return true
end


local part = { {}, {}, {}, {} }
function K.DessinerPartie(nom, cx, cy, w, rot, alpha, x0, y0, x1, y1)
	if x1 <= x0 or y1 <= y0 then return true end
	local mat, u1, v1 = source(nom)
	if not mat then return false end
	local k = w / K.L
	local a = math.rad(rot or 0)
	local ca, sa = math.cos(a), math.sin(a)
	local function p(v, x, y)
		local lx, ly = (x - K.L / 2) * k, (y - K.H / 2) * k
		v.x, v.y = cx + lx * ca - ly * sa, cy + lx * sa + ly * ca
		v.u, v.v = x / K.L * u1, y / K.H * v1
	end
	p(part[1], x0, y0)
	p(part[2], x1, y0)
	p(part[3], x1, y1)
	p(part[4], x0, y1)
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255 * (alpha or 1))
	surface.DrawPoly(part)
	return true
end


function K.Point(cx, cy, w, rot, x, y)
	local k = w / K.L
	local lx, ly = (x - K.L / 2) * k, (y - K.H / 2) * k
	local a = math.rad(rot or 0)
	return cx + lx * math.cos(a) - ly * math.sin(a), cy + lx * math.sin(a) + ly * math.cos(a)
end


hook.Remove("DrawOverlay", "KvnPerso_CarteTexture")
hook.Remove("DrawOverlay", "KvnPerso_CarteCopie")

