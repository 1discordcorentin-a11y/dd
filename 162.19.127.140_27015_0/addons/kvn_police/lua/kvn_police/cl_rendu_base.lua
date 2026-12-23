-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_rendu_base.lua









KvnPolice = KvnPolice or {}
local R = KvnPolice.Rendu or {}
KvnPolice.Rendu = R
local VERSION = "v1"

R.C = {
	bleu = Color(61, 139, 255), bleuClair = Color(140, 200, 255), nuit = Color(18, 38, 74), encre = Color(15, 42, 51),
	craie = Color(244, 247, 243), menthe = Color(127, 232, 220), fond = Color(10, 31, 38), or_ = Color(255, 209, 102),
	rouge = Color(240, 106, 90),
}





local polices = {}
local FONTES = { titre = { "Kaven Titre", 1.145 }, fort = { "Kaven Texte Fort", 1.251 }, moyen = { "Kaven Texte Moyen", 1.251 },
	gras = { "Kaven Texte Gras", 1.251 } }
function R.Police(famille, px)
	local cle = famille .. px
	if polices[cle] then return polices[cle] end
	local nom = "KvnPoliceObj." .. cle
	local f = FONTES[famille] or FONTES.moyen
	surface.CreateFont(nom, { font = f[1], size = math.max(8, math.Round(px * f[2])), weight = 400, antialias = true, extended = true })
	polices[cle] = nom
	return nom
end


function R.TexteEspace(txt, police, x, y, col, espace, alignDroite)
	surface.SetFont(police)
	local chars = {}
	for c in string.gmatch(txt, "[%z\1-\127\194-\244][\128-\191]*") do chars[#chars + 1] = c end
	local total = 0
	for i, c in ipairs(chars) do total = total + surface.GetTextSize(c) + (i < #chars and espace or 0) end
	if alignDroite then x = x - total end
	surface.SetTextColor(col.r, col.g, col.b, col.a or 255)
	for _, c in ipairs(chars) do
		surface.SetTextPos(x, y)
		surface.DrawText(c)
		x = x + surface.GetTextSize(c) + espace
	end
	return total
end

function R.LargeurEspace(txt, police, espace)
	surface.SetFont(police)
	local total, n = 0, 0
	for c in string.gmatch(txt, "[%z\1-\127\194-\244][\128-\191]*") do
		total = total + surface.GetTextSize(c)
		n = n + 1
	end
	return total + math.max(0, n - 1) * espace
end


function R.Disque(cx, cy, r, seg)
	seg = seg or 48
	local p = {}
	for i = 0, seg - 1 do
		local a = i / seg * math.pi * 2
		p[#p + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
	surface.DrawPoly(p)
end



local textures = {}
function R.Texture(nom)
	if textures[nom] ~= nil then return textures[nom] or nil end
	textures[nom] = false
	local t = KvnPolice.Textures and KvnPolice.Textures[nom]
	local brut = t and util.Base64Decode(t.b64)
	if not brut then return nil end
	file.CreateDir("kvn_police_obj")
	local chemin = "kvn_police_obj/" .. VERSION .. "_" .. nom .. "." .. t.ext
	if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
	local m = Material("../data/" .. chemin, "smooth mips")
	if not m or m:IsError() then return nil end
	textures[nom] = m:GetTexture("$basetexture")
	return textures[nom]
end


local materiaux = {}
function R.Materiau(nom, tex, cles, shader)
	if materiaux[nom] then return materiaux[nom] end
	cles = table.Copy(cles or {})
	cles["$basetexture"] = cles["$basetexture"] or "color/white"
	local m = CreateMaterial("kvn_police_obj_" .. nom .. "_" .. VERSION, shader or "VertexLitGeneric", cles)
	if tex then
		local t = R.Texture(tex)
		if t then m:SetTexture("$basetexture", t) end
	end
	materiaux[nom] = m
	return m
end


function R.MatLueur()
	return R.Materiau("lueur", "lueur", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
end


function R.MatOmbre()
	return R.Materiau("ombre", "lueur", { ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 }, "UnlitGeneric")
end



local function sommet(t, p, n, u, v, tg)
	t[#t + 1] = { pos = p, normal = n, u = u, v = v, userdata = { tg.x, tg.y, tg.z, 1 }, color = color_white }
end



function R.Quad(t, a, b, c, d, n, uvs, tg)
	tg = tg or (b - a):GetNormalized()
	local function tri(p1, q1, p2, q2, p3, q3)
		local nf = (p2 - p1):Cross(p3 - p1)
		if nf:Dot(n) > 0 then p2, q2, p3, q3 = p3, q3, p2, q2 end
		sommet(t, p1, n, q1[1], q1[2], tg) sommet(t, p2, n, q2[1], q2[2], tg) sommet(t, p3, n, q3[1], q3[2], tg)
	end
	tri(a, uvs[1], b, uvs[2], c, uvs[3])
	tri(a, uvs[1], c, uvs[3], d, uvs[4])
end

function R.Maillage(t)
	if #t == 0 then return nil end
	local m = Mesh()
	m:BuildFromTriangles(t)
	return m
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }


function R.Eclairer(pos, gain, plancher, lampes)
	gain, plancher = gain or 1, plancher or 0.03
	render.SuppressEngineLighting(true)
	for i, d in ipairs(DIRS) do
		local c = render.ComputeLighting(pos, d) * gain
		render.SetModelLighting(i - 1, math.max(c.x, plancher), math.max(c.y, plancher), math.max(c.z, plancher))
	end
	render.SetLocalModelLights(lampes or {})
end

function R.FinEclairage()
	render.SetLocalModelLights({})
	render.SuppressEngineLighting(false)
end


function R.Angle3D2D(n)
	local a = n:Angle()
	a:RotateAroundAxis(a:Up(), 90)
	a:RotateAroundAxis(a:Forward(), 90)
	return a
end


local modeles = {}
function R.ModeleClient(chemin)
	local e = modeles[chemin]
	if IsValid(e) then return e end
	e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	modeles[chemin] = e
	return e
end


function R.ModeleValide(liste)
	for _, m in ipairs(liste or {}) do
		if isstring(m) and m ~= "" and util.IsValidModel(m) then return m end
	end
	return nil
end

