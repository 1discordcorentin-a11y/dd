-- oink.industries
-- lua source: addons/kvn_armes_visibles/lua/kvn_armes_visibles/sh_choix.lua








local AV = KvnArmesVisibles





function AV.InfoDe(classe, stored)
	if type(classe) ~= "string" then return nil end
	local t = AV.Armes[classe]
	local typ, rang
	if t then
		typ, rang = t[1], t[2]
	elseif type(stored) == "table" and string.sub(classe, 1, 5) == "arc9_" and stored.MirrorVMWM
		and type(stored.WorldModelMirror) == "string" then
		typ, rang = AV.TypeParTenue[stored.HoldType or ""], 1
	end
	if not typ or not AV.PosesDefaut[typ] then return nil end
	return { type = typ, rang = rang or 0, longue = not AV.Poing[typ] }
end

local function avant(a, b)
	if a.rang ~= b.rang then return a.rang > b.rang end
	return a.classe < b.classe
end


function AV.Ranger(liste)
	table.sort(liste, avant)
	return liste
end








local MAX_ATTS = 24
local MAX_ENTREES = 8

local function segment(sorte, e, avecAtts)
	local s = sorte .. e.classe .. "|"
	if avecAtts and e.atts then
		local l = {}
		for i, a in ipairs(e.atts) do
			if i > MAX_ATTS then break end
			l[#l + 1] = a[1] .. ":" .. a[2]
		end
		s = s .. table.concat(l, ",")
	end
	return s
end




function AV.Encoder(longues, poings)

	local parts = {}
	for i = 1, math.min(#longues, AV.ParSorte) do parts[#parts + 1] = { "L", longues[i], i, true, true } end
	for i = 1, math.min(#poings, AV.ParSorte) do parts[#parts + 1] = { "P", poings[i], i, true, true } end
	local function rendu()
		local l = {}
		for _, p in ipairs(parts) do
			if p[5] then l[#l + 1] = segment(p[1], p[2], p[4]) end
		end
		return table.concat(l, ";")
	end
	local s = rendu()
	if #s <= AV.MaxLongueur then return s end


	local ordre = {}
	for rang = AV.ParSorte, 1, -1 do
		for i = #parts, 1, -1 do
			if parts[i][3] == rang then ordre[#ordre + 1] = parts[i] end
		end
	end
	for _, champ in ipairs({ 4, 5 }) do
		for _, p in ipairs(ordre) do
			if #s <= AV.MaxLongueur then return s end
			p[champ] = false
			s = rendu()
		end
	end
	return s
end




function AV.Decoder(s)
	local r = { longues = {}, poings = {} }
	if type(s) ~= "string" or s == "" then return r end
	local n = 0
	for seg in string.gmatch(string.sub(s, 1, AV.MaxLongueur + 11), "[^;]+") do
		n = n + 1
		if n > MAX_ENTREES then break end
		local sorte, classe, reste = string.match(seg, "^([LP])([%w_]+)|(.*)$")
		if sorte and #classe <= 64 then
			local e = { classe = classe, cle = seg, atts = {} }
			local k = 0
			for emp, id in string.gmatch(reste, "(%d+):(%d+)") do
				k = k + 1
				if k > MAX_ATTS then break end
				emp, id = tonumber(emp), tonumber(id)
				if emp and id and emp >= 1 and emp <= 64 then e.atts[emp] = id end
			end
			local liste = sorte == "L" and r.longues or r.poings
			liste[#liste + 1] = e
		end
	end
	return r
end


function AV.Choisir(etat, classeActive)
	local longue, poing
	for _, e in ipairs(etat.longues) do
		if e.classe ~= classeActive then longue = e break end
	end
	for _, e in ipairs(etat.poings) do
		if e.classe ~= classeActive then poing = e break end
	end
	return longue, poing
end






local M = {}
AV.M = M
local sin, cos, atan2, sqrt, rad, deg = math.sin, math.cos, math.atan2, math.sqrt, math.rad, math.deg

function M.Neuve()
	return { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 }
end


function M.DepuisAngle(p, y, r, x, yy, z, out)
	out = out or {}
	local sp, cp = sin(rad(p)), cos(rad(p))
	local sy, cy = sin(rad(y)), cos(rad(y))
	local sr, cr = sin(rad(r)), cos(rad(r))
	out[1], out[5], out[9] = cp * cy, cp * sy, -sp
	out[2], out[6], out[10] = sr * sp * cy - cr * sy, sr * sp * sy + cr * cy, sr * cp
	out[3], out[7], out[11] = cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
	out[4], out[8], out[12] = x or 0, yy or 0, z or 0
	return out
end


function M.VersAngle(m)
	local xy = sqrt(m[1] * m[1] + m[5] * m[5])
	if xy > 0.001 then
		return deg(atan2(-m[9], xy)), deg(atan2(m[5], m[1])), deg(atan2(m[10], m[11]))
	end
	return deg(atan2(-m[9], xy)), deg(atan2(-m[2], m[6])), 0
end


function M.Composer(a, b, out)
	out = out or {}
	local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 =
		a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12]
	local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 =
		b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
	out[1] = a1 * b1 + a2 * b5 + a3 * b9
	out[2] = a1 * b2 + a2 * b6 + a3 * b10
	out[3] = a1 * b3 + a2 * b7 + a3 * b11
	out[4] = a1 * b4 + a2 * b8 + a3 * b12 + a4
	out[5] = a5 * b1 + a6 * b5 + a7 * b9
	out[6] = a5 * b2 + a6 * b6 + a7 * b10
	out[7] = a5 * b3 + a6 * b7 + a7 * b11
	out[8] = a5 * b4 + a6 * b8 + a7 * b12 + a8
	out[9] = a9 * b1 + a10 * b5 + a11 * b9
	out[10] = a9 * b2 + a10 * b6 + a11 * b10
	out[11] = a9 * b3 + a10 * b7 + a11 * b11
	out[12] = a9 * b4 + a10 * b8 + a11 * b12 + a12
	return out
end


function M.PointLocal(m, x, y, z)
	local dx, dy, dz = x - m[4], y - m[8], z - m[12]
	return m[1] * dx + m[5] * dy + m[9] * dz, m[2] * dx + m[6] * dy + m[10] * dz, m[3] * dx + m[7] * dy + m[11] * dz
end



function M.PoseArme(pose, gx, gy, gz, out)
	local o = M.DepuisAngle(pose.ang[1], pose.ang[2], pose.ang[3], pose.pos[1], pose.pos[2], pose.pos[3])
	return M.Composer(o, { 1, 0, 0, -gx, 0, 1, 0, -gy, 0, 0, 1, -gz }, out)
end

