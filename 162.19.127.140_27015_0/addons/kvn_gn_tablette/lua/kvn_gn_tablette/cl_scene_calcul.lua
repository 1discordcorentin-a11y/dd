-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_scene_calcul.lua












KvnGnTab = KvnGnTab or {}
KvnGnTab.SceneCalcul = KvnGnTab.SceneCalcul or {}
local C = KvnGnTab.SceneCalcul

local sin, cos, tan, atan, sqrt, abs, floor, ceil, exp = math.sin, math.cos, math.tan, math.atan, math.sqrt, math.abs, math.floor, math.ceil, math.exp
local mmin, mmax, pi = math.min, math.max, math.pi
local atan2 = math.atan2 or function(y, x) return atan(y, x) end
local function rad(d) return d * pi / 180 end
local function deg(r) return r * 180 / pi end
local function borne(v, a, b) if v < a then return a elseif v > b then return b end return v end
C.Borne = borne



C.ECART = 30
C.RECUL = 30
C.MONTANT = 22
C.EN_PLACE = 80
C.EN_PLACE_Z = 96
C.MEMBRES_MAX = 8
C.PLONGEE_MIN, C.PLONGEE_MAX = 12, 86
C.VFOV = 26
C.PAGE_L, C.PAGE_H = 1440, 960





function C.ZoneEcran(rx, ry, rw, zx, zy, zw, zh)
	local k = rw / C.PAGE_L
	local x, y = floor(rx + zx * k + 0.5), floor(ry + zy * k + 0.5)
	local w, h = floor(zw * k + 0.5), floor(zh * k + 0.5)
	if w < 8 then w = 8 end
	if h < 8 then h = 8 end
	return x, y, w, h
end



function C.TailleRendu(w, h, cote, maxi)
	local k = mmin(maxi or 2, cote / w, cote / h)
	if k < 0.25 then k = 0.25 end
	return mmax(8, floor(w * k)), mmax(8, floor(h * k)), k
end




function C.Camera()
	return { cx = 0, cy = 0, cz = 0, lacet = 0, plongee = 35, dist = 1000, vfov = C.VFOV,
		px = 0, py = 0, pz = 0, fx = 1, fy = 0, fz = 0, rx = 0, ry = -1, rz = 0, ux = 0, uy = 0, uz = 1,
		foc = 1, w = 1, h = 1 }
end

function C.CameraCopier(de, vers)
	vers.cx, vers.cy, vers.cz, vers.lacet, vers.plongee, vers.dist, vers.vfov = de.cx, de.cy, de.cz, de.lacet, de.plongee, de.dist, de.vfov
	return vers
end


function C.CameraCalculer(c, w, h)
	local y, p = rad(c.lacet), rad(c.plongee)
	local cy_, sy_, cp, sp = cos(y), sin(y), cos(p), sin(p)
	c.fx, c.fy, c.fz = cp * cy_, cp * sy_, -sp
	c.rx, c.ry, c.rz = sy_, -cy_, 0
	c.ux, c.uy, c.uz = sp * cy_, sp * sy_, cp
	c.px, c.py, c.pz = c.cx - c.fx * c.dist, c.cy - c.fy * c.dist, c.cz - c.fz * c.dist
	c.w, c.h = w, h
	c.foc = (h / 2) / tan(rad(c.vfov) / 2)
	return c
end



function C.Projeter(c, x, y, z)
	local dx, dy, dz = x - c.px, y - c.py, z - c.pz
	local prof = dx * c.fx + dy * c.fy + dz * c.fz
	if prof < 1 then return -1e6, -1e6, prof end
	local k = c.foc / prof
	return c.w / 2 + (dx * c.rx + dy * c.ry + dz * c.rz) * k, c.h / 2 - (dx * c.ux + dy * c.uy + dz * c.uz) * k, prof
end


function C.Rayon(c, sx, sy)
	local a, b = sx - c.w / 2, -(sy - c.h / 2)
	local dx = c.fx * c.foc + c.rx * a + c.ux * b
	local dy = c.fy * c.foc + c.ry * a + c.uy * b
	local dz = c.fz * c.foc + c.rz * a + c.uz * b
	local l = sqrt(dx * dx + dy * dy + dz * dz)
	return c.px, c.py, c.pz, dx / l, dy / l, dz / l
end


function C.RayonSol(ox, oy, oz, dx, dy, dz, z0, loin)
	local dh = z0 - oz
	if abs(dz) < 1e-5 then return nil end
	local t = dh / dz
	if t <= 0 or t > (loin or 60000) then return nil end
	return ox + dx * t, oy + dy * t
end


function C.DistancePour(r, w, h, vfov, marge)
	local dv = rad(vfov or C.VFOV) / 2
	local dh = atan(tan(dv) * w / h)
	local d = mmin(dv, dh)
	return r / sin(d) * (marge or 1.08)
end


function C.Bornes(b, x0, y0, z0, x1, y1, z1, rayon, w, h)
	local pleine = C.DistancePour(rayon, w, h)
	b.x0, b.y0, b.x1, b.y1 = x0 - rayon * 0.35, y0 - rayon * 0.35, x1 + rayon * 0.35, y1 + rayon * 0.35
	b.z0, b.z1 = z0, z1
	b.distMin = mmax(140, rayon * 0.22)
	b.distMax = pleine * 1.9
	b.pleine = pleine
	return b
end



function C.Cadrer(c, cx, cy, cz, rayon, cap, w, h)
	c.cx, c.cy, c.cz = cx, cy, cz
	c.lacet = C.Lacet((cap or 215) + 180 + 32)
	c.plongee = 34
	c.dist = C.DistancePour(rayon, w, h)
	c.vfov = C.VFOV
	return c
end


function C.Lacet(a)
	a = (a + 180) % 360 - 180
	return a
end


function C.EcartLacet(de, vers)
	return C.Lacet(vers - de)
end


function C.Tourner(c, dx, dy, b)
	c.lacet = C.Lacet(c.lacet - dx * 0.32)
	c.plongee = borne(c.plongee + dy * 0.24, C.PLONGEE_MIN, C.PLONGEE_MAX)
end


function C.Deplacer(c, dx, dy, b)
	local y = rad(c.lacet)
	local k = c.dist / mmax(1, c.foc)
	local sp = mmax(0.35, sin(rad(c.plongee)))
	local rx, ry = sin(y), -cos(y)
	local hx, hy = cos(y), sin(y)
	c.cx = c.cx - rx * dx * k + hx * dy * k / sp
	c.cy = c.cy - ry * dx * k + hy * dy * k / sp
	if b then
		c.cx, c.cy = borne(c.cx, b.x0, b.x1), borne(c.cy, b.y0, b.y1)
	end
end


function C.Zoomer(c, crans, b)
	c.dist = c.dist * (0.86 ^ crans)
	if b then c.dist = borne(c.dist, b.distMin, b.distMax) end
end


function C.Lisser(c, v, dt, raideur)
	local k = 1 - exp(-(raideur or 14) * mmax(0, mmin(dt, 0.1)))
	local el = C.EcartLacet(c.lacet, v.lacet)
	local bouge = abs(el) > 0.02 or abs(v.plongee - c.plongee) > 0.02 or abs(v.dist - c.dist) > 0.2
		or abs(v.cx - c.cx) > 0.2 or abs(v.cy - c.cy) > 0.2 or abs(v.cz - c.cz) > 0.2
	if not bouge then
		c.lacet, c.plongee, c.dist, c.cx, c.cy, c.cz = v.lacet, v.plongee, v.dist, v.cx, v.cy, v.cz
		return false
	end
	c.lacet = C.Lacet(c.lacet + el * k)
	c.plongee = c.plongee + (v.plongee - c.plongee) * k
	c.dist = c.dist + (v.dist - c.dist) * k
	c.cx, c.cy, c.cz = c.cx + (v.cx - c.cx) * k, c.cy + (v.cy - c.cy) * k, c.cz + (v.cz - c.cz) * k
	return true
end





function C.Ancre(a, entree, point)
	if entree then
		local cap = tonumber(entree.cap) or 0
		local fx, fy = entree.fx, entree.fy
		if not fx or not fy or (fx * fx + fy * fy) < 0.01 then

			fx, fy = -sin(rad(cap)), cos(rad(cap))
		else
			local l = sqrt(fx * fx + fy * fy)
			fx, fy = fx / l, fy / l
		end
		a.libre, a.x, a.y, a.z, a.cap, a.fx, a.fy = false, entree.x, entree.y, entree.z, cap, fx, fy
		a.largeur = mmax(24, tonumber(entree.largeur) or 48)
		return a
	elseif point and point.x and point.y and point.z then
		a.libre, a.x, a.y, a.z, a.cap, a.fx, a.fy, a.largeur = true, point.x, point.y, point.z, tonumber(point.cap) or 0, 0, 0, 0
		return a
	end
	return nil
end




function C.Place(a, rang)
	local i = mmax(1, rang) - 1
	if a.libre then
		local c, s = cos(rad(a.cap)), sin(rad(a.cap))
		return a.x - c * C.ECART * i, a.y - s * C.ECART * i, a.z, a.cap
	end
	local ox, oy = cos(rad(a.cap)), sin(rad(a.cap))
	local d = a.largeur / 2 + C.MONTANT + C.ECART * i
	return a.x + ox * C.RECUL + a.fx * d, a.y + oy * C.RECUL + a.fy * d, a.z, deg(atan2(-a.fy, -a.fx))
end


function C.CapVers(x, y, cx, cy)
	if abs(cx - x) < 0.01 and abs(cy - y) < 0.01 then return 0 end
	return deg(atan2(cy - y, cx - x))
end


function C.EnPlace(x, y, z, px, py, pz)
	local dx, dy = x - px, y - py
	return dx * dx + dy * dy <= C.EN_PLACE * C.EN_PLACE and abs(z - pz) <= C.EN_PLACE_Z
end


function C.DistanceBoite(x, y, x0, y0, x1, y1)
	local dx = (x < x0) and (x0 - x) or ((x > x1) and (x - x1) or 0)
	local dy = (y < y0) and (y0 - y) or ((y > y1) and (y - y1) or 0)
	return sqrt(dx * dx + dy * dy)
end


function C.Metres(u)
	return u * 0.0254
end





function C.PlusProche(liste, n, mx, my, rayon)
	local mieux, dMieux = 0, 1e18
	for i = 1, n do
		local e = liste[i]
		if e.visible then
			local dx, dy = e.sx - mx, e.sy - my
			local d = dx * dx + dy * dy
			local r = e.rayon or rayon
			if d <= r * r and d < dMieux then mieux, dMieux = i, d end
		end
	end
	return mieux
end




function C.EntreeVisible(etageVue, e)
	if etageVue == nil then return e.dehors ~= false end
	return e.etage == etageVue
end


local NIDX, NIDY = {}, {}
for k = 0, 5 do NIDX[k], NIDY[k] = cos(k * pi / 3), sin(k * pi / 3) end







function C.Ecarter(liste, n, ecart, zw, zh)
	local e2 = (ecart - 0.01) * (ecart - 0.01)
	local marge = ecart / 2
	local deplacees = 0
	for i = 1, n do
		local a = liste[i]
		if a.visible then
			local ox, oy = a.sx, a.sy
			local x, y = ox, oy
			local anneau, k, j = 0, 0, 0
			while true do
				local libre = true
				if anneau > 0 and zw and (x < marge or y < marge or x > zw - marge or y > zh - marge) then libre = false end
				if libre then
					for q = 1, i - 1 do
						local b = liste[q]
						if b.visible then
							local dx, dy = b.sx - x, b.sy - y
							if dx * dx + dy * dy < e2 then libre = false break end
						end
					end
				end
				if libre then break end

				if anneau == 0 then
					anneau, k, j = 1, 0, 0
				else
					j = j + 1
					if j >= anneau then
						j, k = 0, k + 1
						if k > 5 then k, anneau = 0, anneau + 1 end
					end
				end
				if anneau > 3 then x, y = ox, oy break end
				local k2 = (k + 2) % 6
				x = ox + ecart * (anneau * NIDX[k] + j * NIDX[k2])
				y = oy + ecart * (anneau * NIDY[k] + j * NIDY[k2])
			end
			if x ~= ox or y ~= oy then deplacees = deplacees + 1 end
			a.sx, a.sy = x, y
		end
	end
	return deplacees
end


function C.Ramener(x, y, w, h, m)
	local nx, ny = borne(x, m, w - m), borne(y, m, h - m)
	return nx, ny, (nx ~= x or ny ~= y)
end







function C.Ranger(liste, n, marge, crans, zw, zh)
	marge = marge or 4
	crans = crans or 4
	for i = 1, n do
		local p = liste[i]
		local x = p.ax - p.w / 2
		if zw then x = borne(x, 2, mmax(2, zw - p.w - 2)) end
		local pose = false
		if not p.petite then
			for k = 0, crans do
				local y = p.ay - p.h - k * (p.h + marge)
				if zh then y = borne(y, 2, mmax(2, zh - p.h - 2)) end
				local libre = true
				for j = 1, i - 1 do
					local q = liste[j]
					if not q.reduite and x < q.plx + q.w + marge and q.plx < x + p.w + marge
						and y < q.ply + q.h + marge and q.ply < y + p.h + marge then
						libre = false
						break
					end
				end
				if libre then
					p.plx, p.ply, pose = x, y, true
					break
				end
			end
		end
		p.reduite = not pose
		if not pose then p.plx, p.ply = p.ax - p.w / 2, p.ay - p.h end
	end
end



local TEXTES = {}

function C.TexteSecondes(n)
	n = mmax(0, floor(n))
	local t = TEXTES[n]
	if not t then
		if n < 60 then t = tostring(n) else t = floor(n / 60) .. ":" .. (n % 60 < 10 and "0" or "") .. (n % 60) end
		TEXTES[n] = t
	end
	return t
end



function C.Decompte(top, maintenant, tenue)
	if not top then return nil, 0 end
	local reste = top - maintenant
	if reste > 0 then
		if reste > 600 then return nil, 0 end
		return "compte", ceil(reste)
	end
	if -reste <= (tenue or 2.5) then return "top", 0 end
	return nil, 0
end




function C.Affectation(inter, sid)
	if not inter or not inter.colonnes then return nil end
	for _, col in ipairs(inter.colonnes) do
		local m = col.membres
		if m then
			for rang = 1, #m do
				if m[rang].sid == sid then return col, rang, m[rang].role end
			end
		end
	end
	return nil
end


function C.Entree(fiche, id)
	if not fiche or not fiche.entrees or id == nil then return nil end
	for _, e in ipairs(fiche.entrees) do
		if e.id == id then return e end
	end
	return nil
end


function C.Couleur(n)
	n = floor(tonumber(n) or 1)
	return ((n - 1) % 6) + 1
end

