-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_scn_commun.lua











local G = KvnGangs
local S = G.Scn
local D = G.Dessin

S.Client = S.Client or {}

local max, min, floor, sqrt = math.max, math.min, math.floor, math.sqrt



function S.Lisse(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end
function S.Sortie(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end

function S.Rebond(t)
	t = math.Clamp(t, 0, 1)
	if t < 0.82 then return S.Sortie(t / 0.82) * 1.03 end
	local u = (t - 0.82) / 0.18
	return 1.03 - 0.03 * math.sin(u * math.pi / 2)
end



local materiaux = {}

function S.Matiere(nom, tex, cles)
	local m = materiaux[nom]
	if m then return m end
	local c = { ["$basetexture"] = tex or "color/white", ["$vertexcolor"] = 1, ["$color"] = "[1 1 1]", ["$color2"] = "[1 1 1]" }
	for k, v in pairs(cles or {}) do c[k] = v end
	m = CreateMaterial("kvn_scn_" .. nom .. "_v1", "UnlitGeneric", c)
	materiaux[nom] = m
	return m
end





local L1 = Vector(0.42, 0.36, 0.83):GetNormalized()
local L2 = Vector(-0.55, -0.6, 0.25):GetNormalized()
local function studio(n)
	return min(1, 0.40 + 0.52 * max(0, n:Dot(L1)) + 0.16 * max(0, n:Dot(L2)) + 0.10 * max(0, n.z))
end

local Constructeur = {}
Constructeur.__index = Constructeur


function S.Maillage(sansOmbre)
	return setmetatable({ t = {}, plat = sansOmbre }, Constructeur)
end

function Constructeur:Sommet(p, n, u, v, c)
	local s = self.plat and 1 or studio(n)
	self.t[#self.t + 1] = { pos = p, normal = n, u = u or 0, v = v or 0,
		color = Color(math.Clamp(c.r * s, 0, 255), math.Clamp(c.g * s, 0, 255), math.Clamp(c.b * s, 0, 255), c.a or 255) }
end



function Constructeur:Tri(a, b, c, n, ua, ub, uc, col)
	if (b - a):Cross(c - a):Dot(n) > 0 then b, c, ub, uc = c, b, uc, ub end
	self:Sommet(a, n, ua[1], ua[2], col)
	self:Sommet(b, n, ub[1], ub[2], col)
	self:Sommet(c, n, uc[1], uc[2], col)
end

local UV0 = { 0, 0 }

function Constructeur:Quad(a, b, c, d, n, col, uv)
	n = n or (b - a):Cross(c - a):GetNormalized()
	local u1, u2, u3, u4 = UV0, UV0, UV0, UV0
	if uv then u1, u2, u3, u4 = uv[1], uv[2], uv[3], uv[4] end
	self:Tri(a, b, c, n, u1, u2, u3, col)
	self:Tri(a, c, d, n, u1, u3, u4, col)
end


function Constructeur:Boite(mn, mx, col, sauf, uvFace)
	local x0, y0, z0, x1, y1, z1 = mn.x, mn.y, mn.z, mx.x, mx.y, mx.z
	local F = {
		["x+"] = { Vector(x1, y0, z0), Vector(x1, y1, z0), Vector(x1, y1, z1), Vector(x1, y0, z1), Vector(1, 0, 0) },
		["x-"] = { Vector(x0, y1, z0), Vector(x0, y0, z0), Vector(x0, y0, z1), Vector(x0, y1, z1), Vector(-1, 0, 0) },
		["y+"] = { Vector(x1, y1, z0), Vector(x0, y1, z0), Vector(x0, y1, z1), Vector(x1, y1, z1), Vector(0, 1, 0) },
		["y-"] = { Vector(x0, y0, z0), Vector(x1, y0, z0), Vector(x1, y0, z1), Vector(x0, y0, z1), Vector(0, -1, 0) },
		["z+"] = { Vector(x0, y0, z1), Vector(x1, y0, z1), Vector(x1, y1, z1), Vector(x0, y1, z1), Vector(0, 0, 1) },
		["z-"] = { Vector(x0, y1, z0), Vector(x1, y1, z0), Vector(x1, y0, z0), Vector(x0, y0, z0), Vector(0, 0, -1) },
	}
	for nom, f in pairs(F) do
		if not (sauf and sauf[nom]) then
			self:Quad(f[1], f[2], f[3], f[4], f[5], col, uvFace and uvFace(nom, f[1], f[2], f[3], f[4]))
		end
	end
end

local function repere(axe)
	local a = axe:GetNormalized()
	local ref = math.abs(a.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0)
	local b1 = a:Cross(ref):GetNormalized()
	return a, b1, a:Cross(b1):GetNormalized()
end


function Constructeur:Cylindre(p, axe, r, seg, col, bouts, r2)
	seg = seg or 12
	r2 = r2 or r
	local a, b1, b2 = repere(axe)
	local L = axe:Length()
	local q = p + a * L
	for i = 0, seg - 1 do
		local t0, t1 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
		local d0 = b1 * math.cos(t0) + b2 * math.sin(t0)
		local d1 = b1 * math.cos(t1) + b2 * math.sin(t1)
		local n = (d0 + d1):GetNormalized()
		self:Quad(p + d0 * r, p + d1 * r, q + d1 * r2, q + d0 * r2, n, col)
		if bouts then
			self:Tri(p, p + d0 * r, p + d1 * r, -a, UV0, UV0, UV0, col)
			self:Tri(q, q + d1 * r2, q + d0 * r2, a, UV0, UV0, UV0, col)
		end
	end
end

function Constructeur:Fin()
	if #self.t == 0 then return nil end
	local m = Mesh()
	m:BuildFromTriangles(self.t)
	self.t = nil
	return m
end



local vCouleur = Vector(1, 1, 1)

function S.Dessiner(maillage, mat, m, r, g, b)
	if not maillage then return end
	vCouleur:SetUnpacked(r, g or r, b or r)
	mat:SetVector("$color", vCouleur)
	render.SetMaterial(mat)
	cam.PushModelMatrix(m)
	maillage:Draw()
	cam.PopModelMatrix()
end



local lumieres = setmetatable({}, { __mode = "k" })
function S.Lumiere(ent, pos, plancher)
	local l = lumieres[ent]
	local t = RealTime()
	if not l then l = { t = -1, n = 0.5 } lumieres[ent] = l end
	if t - l.t > 0.1 then
		local c = render.GetLightColor(pos)
		l.t, l.n = t, (c.x + c.y + c.z) / 3
	end
	return math.Clamp(0.30 + l.n * 1.25, plancher or 0.22, 1.1)
end


local oeil, oeilImage = Vector(), -1
function S.Oeil()
	local f = FrameNumber()
	if f ~= oeilImage then oeilImage = f oeil:Set(EyePos()) end
	return oeil
end



function S.Fige(ent)
	local r = ent.kvnFige
	if r then return r end
	local p, a = ent:GetPos(), ent:GetAngles()
	local f, d, u = a:Forward(), a:Right(), a:Up()
	r = { pos = p, ang = a, m = Matrix(), ox = p.x, oy = p.y, oz = p.z, fx = f.x, fy = f.y, fz = f.z,
		lx = -d.x, ly = -d.y, lz = -d.z, ux = u.x, uy = u.y, uz = u.z }
	r.m:SetTranslation(p)
	r.m:SetAngles(a)
	ent.kvnFige = r
	return r
end
function S.Oublier(ent) ent.kvnFige = nil end


function S.VersLocal(r, v)
	local dx, dy, dz = v.x - r.ox, v.y - r.oy, v.z - r.oz
	return dx * r.fx + dy * r.fy + dz * r.fz, dx * r.lx + dy * r.ly + dz * r.lz, dx * r.ux + dy * r.uy + dz * r.uz
end


function S.VersMonde(r, x, y, z, sortie)
	sortie:SetUnpacked(r.ox + x * r.fx + y * r.lx + z * r.ux, r.oy + x * r.fy + y * r.ly + z * r.uy, r.oz + x * r.fz + y * r.lz + z * r.uz)
	return sortie
end


function S.Loin(ent, d)
	local r = ent.kvnFige
	return S.Oeil():DistToSqr(r and r.pos or ent:GetPos()) > d * d
end





function S.Modele(ent, cle, chemin, peau)
	local l = ent.kvnModeles
	if not l then l = {} ent.kvnModeles = l end
	local m = l[cle]
	if IsValid(m) then return m end
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	if peau then m:SetSkin(peau) end
	l[cle] = m
	return m
end


function S.Placer(ent, m, lpos, lang)
	local p, a = LocalToWorld(lpos, lang or angle_zero, ent:GetPos(), ent:GetAngles())
	m:SetPos(p)
	m:SetAngles(a)
end


function S.Boucle(ent, cle, chemin, niveau)
	local l = ent.kvnSons
	if not l then l = {} ent.kvnSons = l end
	local s = l[cle]
	if not s then
		s = CreateSound(ent, chemin)
		if s and niveau then s:SetSoundLevel(niveau) end
		l[cle] = s
	end
	return s
end

function S.Emetteur(ent, pos)
	if not ent.kvnEmetteur then ent.kvnEmetteur = ParticleEmitter(pos, false) end
	return ent.kvnEmetteur
end


function S.Nettoyer(ent)
	for _, m in pairs(ent.kvnModeles or {}) do
		if IsValid(m) then m:Remove() end
	end
	ent.kvnModeles = nil
	for _, s in pairs(ent.kvnSons or {}) do s:Stop() end
	ent.kvnSons = nil
	if ent.kvnEmetteur then ent.kvnEmetteur:Finish() ent.kvnEmetteur = nil end
	for _, p in ipairs(ent.kvnProps or {}) do
		if IsValid(p) then p:Remove() end
	end
	ent.kvnProps = nil
end




local objets = {}
local nbObjets = 0
local PORTEE = 115 * 115

local themes = {}
local function themeJoueur()
	local o = G.MonOrga and G.MonOrga()
	if not o then return D.THEME_STAFF end
	local t = themes[o.id]
	if not t then t = D.ThemeOrga(o.id) themes[o.id] = t end
	return t
end


local touche, toucheA = "E", -1
local function laTouche()
	local t = RealTime()
	if t - toucheA > 5 then
		toucheA = t
		local b = input.LookupBinding("+use")
		touche = b and string.upper(b) or "E"
	end
	return touche
end


local SEG = 48
local COS, SIN = {}, {}
for i = 0, SEG do COS[i] = math.cos(-math.pi / 2 + i / SEG * math.pi * 2) SIN[i] = math.sin(-math.pi / 2 + i / SEG * math.pi * 2) end
local quad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function arc(cx, cy, r, e, frac, c, a)
	local n = math.Clamp(floor(frac * SEG + 0.5), 0, SEG)
	if n <= 0 then return end
	draw.NoTexture()
	D.Couleur(c, a)
	local ri = r - e
	for i = 0, n - 1 do
		quad[1].x, quad[1].y = cx + COS[i] * r, cy + SIN[i] * r
		quad[2].x, quad[2].y = cx + COS[i + 1] * r, cy + SIN[i + 1] * r
		quad[3].x, quad[3].y = cx + COS[i + 1] * ri, cy + SIN[i + 1] * ri
		quad[4].x, quad[4].y = cx + COS[i] * ri, cy + SIN[i] * ri
		surface.DrawPoly(quad)
	end
end

local appui = { ent = nil, texte = nil, debut = 0 }
local fondu = 0
local dernier = { texte = nil, duree = 0, touche = true }

local function cache()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or gui.IsGameUIVisible() then return true end
	local w = ply:GetActiveWeapon()
	if IsValid(w) and w:GetClass() == "gmod_camera" then return true end
	local e = G.EtatCasse

	return not (e and e.actif and not e.spectateur and (e.phase == "route" or e.phase == "tenue"))
end

local function dessinerInvite()
	if cache() then appui.ent = nil fondu = 0 return end
	local ply = LocalPlayer()
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	local texte, duree, avecTouche
	if IsValid(ent) and objets[ent] and tr.StartPos:DistToSqr(tr.HitPos) <= PORTEE and ent.InviteCasse then
		texte, duree, avecTouche = ent:InviteCasse(tr, G.EtatCasse)
	end
	local dt = FrameTime()
	if texte then
		dernier.texte, dernier.duree, dernier.touche = texte, duree or 0, avecTouche ~= false
		fondu = math.min(1, fondu + dt * 8)
	else
		fondu = math.max(0, fondu - dt * 6)
	end


	local frac = 0
	if texte and (duree or 0) > 0 and ply:KeyDown(IN_USE) then
		if appui.ent ~= ent then
			appui.ent, appui.texte, appui.debut, appui.fini = ent, texte, RealTime(), false
		elseif appui.texte ~= texte then
			appui.texte, appui.fini = texte, true
		end
		if not appui.fini then frac = math.min(1, (RealTime() - appui.debut) / duree) end
	else
		appui.ent = nil
	end
	if fondu <= 0 or not dernier.texte then return end

	local t = D.PoserTheme(themeJoueur())
	local k = D.k
	local L, H = ScrW(), ScrH()
	local a = fondu * 255

	if frac > 0 then
		local r = 21 * k
		arc(L / 2, H / 2, r, 3.5 * k, 1, t.texte, 46 * fondu)
		arc(L / 2, H / 2, r, 3.5 * k, frac, t.accent, 255 * fondu)
	end

	local css = 15
	local wt = D.Largeur(dernier.texte, "fort", css)
	local h = 34 * k
	local pad = 10 * k
	local wk = dernier.touche and D.LargeurTouche(laTouche(), 13, 22) or 0
	local w = pad + (wk > 0 and wk + 8 * k or 4 * k) + wt + pad + 2 * k
	local x, y = floor(L / 2 - w / 2), floor(H / 2 + 46 * k)
	D.Ombre(x, y, w, h, 17, 110 * fondu, 4)
	D.Boite(x, y, w, h, 17, t.fond, 222 * fondu)
	D.Filet(x, y, w, h, 17, t.filet, 44 * fondu)
	local cx = x + pad
	if wk > 0 then
		D.Touche(laTouche(), cx, y + (h - 22 * k) / 2 - 1 * k, 13, 22, fondu)
		cx = cx + wk + 8 * k
	else
		cx = cx + 4 * k
	end
	D.Texte(dernier.texte, "fort", css, cx, y + h / 2 + css * 0.36 * k, t.texte, 0, a)
end


function S.Inscrire(ent)
	if objets[ent] then return end
	objets[ent] = true
	nbObjets = nbObjets + 1
	if nbObjets == 1 then hook.Add("HUDPaint", "KvnGangs_ScnInvite", dessinerInvite) end
end


function S.Desinscrire(ent)
	if not objets[ent] then return end
	objets[ent] = nil
	nbObjets = nbObjets - 1
	if nbObjets <= 0 then
		nbObjets = 0
		hook.Remove("HUDPaint", "KvnGangs_ScnInvite")
	end
end



local vEtincelle = Vector()
local GRAVITE = Vector(0, 0, -420)

function S.Etincelles(ent, p, d, n, force)
	local em = S.Emetteur(ent, p)
	if not em then return end
	em:SetPos(p)
	for _ = 1, n do
		local q = em:Add("effects/spark", p)
		if q then
			vEtincelle:SetUnpacked(d.x + math.Rand(-0.6, 0.6), d.y + math.Rand(-0.6, 0.6), d.z + math.Rand(-0.2, 0.9))
			vEtincelle:Mul((force or 140) * math.Rand(0.5, 1.2))
			q:SetVelocity(vEtincelle)
			q:SetDieTime(math.Rand(0.25, 0.6))
			q:SetStartAlpha(255)
			q:SetEndAlpha(0)
			q:SetStartSize(math.Rand(0.8, 1.6))
			q:SetEndSize(0)
			q:SetStartLength(math.Rand(2, 5))
			q:SetEndLength(0)
			q:SetGravity(GRAVITE)
			q:SetCollide(true)
			q:SetBounce(0.35)
			q:SetColor(255, math.random(170, 230), 120)
		end
	end
end


function S.Son(ent, chemin, niveau, hauteur, volume)
	if S.Loin(ent, 2600) then return end
	ent:EmitSound(chemin, niveau or 75, hauteur or 100, volume or 1, CHAN_AUTO)
end

