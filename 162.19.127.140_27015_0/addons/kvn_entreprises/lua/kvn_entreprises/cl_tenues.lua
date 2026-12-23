-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_tenues.lua










KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Tenues = E.Tenues or {}
local T = E.Tenues


for _, m in pairs(T.CS or {}) do if IsValid(m) then m:Remove() end end
T.CS = {}
T.Codes = {}

local NW = "kvn_ent_tenue"
local DEMANDE, ETAT = "kvn_ent_tenue", "kvn_ent_tenue_etat"
local OPS = { tenue_catalogue = 1, tenue_enfiler = 2, tenue_retirer = 3, tenue_choisir = 4, tenue_accessoire = 5,
	tenue_logo = 6, tenue_acheter = 7 }
local GENRES = { couleur = 0, pack = 1, logo = 2, accessoire = 3 }
local MAT_OR = "kaven/entreprises/tenues/casque_or"

local function cfg() return E.Config or {} end





function T.Action(nom, d)
	local op = OPS[nom]
	if not op then return end
	d = istable(d) and d or {}
	local a = math.Clamp(math.floor(tonumber(d.palier) or 0), 0, 7)
	local b = 0
	if op == 5 or op == 6 then b = (d.actif == true or d.actif == "true" or d.actif == 1) and 1 or 0 end
	if op == 7 then b = GENRES[d.genre] or 0 end
	local s = op == 4 and d.variante or d.id or ""
	s = string.sub(tostring(s), 1, 24)
	if not string.match(s, "^[%w_]*$") then s = "" end
	net.Start(DEMANDE)
	net.WriteUInt(op, 3)
	net.WriteUInt(a, 3)
	net.WriteUInt(b, 2)
	net.WriteString(s)
	net.SendToServer()
end

hook.Add("KvnEnt_OrdiAction", "KvnEnt_Tenues", function(nom, json)
	if not isstring(nom) or not OPS[nom] then return end
	local d = isstring(json) and #json < 400 and util.JSONToTable(json) or {}
	T.Action(nom, d)
end)

net.Receive(ETAT, function()
	local n = net.ReadUInt(16)
	if n < 1 or n > 60000 then return end
	local brut = net.ReadData(n)
	local json = brut and util.Decompress(brut, 200000)
	local d = json and util.JSONToTable(json)
	if not istable(d) then return end
	T.Etat = d
	hook.Run("KvnEnt_TenuesEtat", d)
	local O = E.Ordi
	if O and isfunction(O.VersPage) then O.VersPage("tenues", d) end
end)



local function accessoireDef(id)
	for _, a in ipairs(cfg().TenuesAccessoires or {}) do if a.id == id then return a end end
end


local function lire(code)
	local dom, palier, rang, accs, logo, dore = string.match(code, "^([%w_]+):(%d):(%d)|([%w_,]*)|(%d+)|(%d)$")
	if not dom then return nil end
	local r = { code = code, acc = {}, attaches = {}, logo = tonumber(logo) or 0, dore = dore == "1" }
	for id in string.gmatch(accs, "[%w_]+") do
		local a = accessoireDef(id)
		if a and isstring(a.modele) then r.acc[#r.acc + 1] = a end
	end
	local liste = cfg().TenuesEntreprise and cfg().TenuesEntreprise[dom]
	local def = liste and liste[tonumber(palier)]
	if def and rang == "1" then
		for _, a in ipairs(def.attaches or {}) do r.attaches[#r.attaches + 1] = a end
	end
	return r
end



local present = {}
local function existe(chemin)
	local v = present[chemin]
	if v == nil then v = file.Exists(chemin, "GAME") == true present[chemin] = v end
	return v
end

local function modele(chemin)
	local m = T.CS[chemin]
	if m == nil then
		if not existe(chemin) then T.CS[chemin] = false return false end
		m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
		if not IsValid(m) then T.CS[chemin] = false return false end
		m:SetNoDraw(true)
		T.CS[chemin] = m
	end
	return m
end

local function poser(ply, a)
	local idx = ply:LookupBone(a.os or "ValveBiped.Bip01_Head1")
	local mat = idx and ply:GetBoneMatrix(idx)
	if not mat then return nil end
	local pos, ang = mat:GetTranslation(), mat:GetAngles()
	local p, an = a.pos, a.ang
	if p then pos = pos + ang:Forward() * p.x + ang:Right() * p.y + ang:Up() * p.z end
	if an then
		ang:RotateAroundAxis(ang:Up(), an.y)
		ang:RotateAroundAxis(ang:Right(), an.p)
		ang:RotateAroundAxis(ang:Forward(), an.r)
	end
	return pos, ang
end

local function dessinerModele(ply, a, materiau)
	local m = modele(a.modele)
	if not m then return end
	local pos, ang = poser(ply, a)
	if not pos then return end
	m:SetRenderOrigin(pos)
	m:SetRenderAngles(ang)
	m:SetSkin(a.skin or 0)
	if materiau then m:SetMaterial(materiau) end
	m:SetupBones()
	m:DrawModel()
	if materiau then m:SetMaterial("") end
end

local function dessinerLogo(ply, id)
	local KL = E.Logo
	local mat = KL and KL.DeEntreprise and KL.DeEntreprise(id)
	if not mat then return end
	local L = cfg().TenuesLogo or {}
	local idx = ply:LookupBone(L.os or "ValveBiped.Bip01_Spine2")
	local pos = idx and ply:GetBonePosition(idx)
	if not pos then return end
	local a = ply:GetRenderAngles() or ply:GetAngles()
	local face = Angle(0, a.y, 0)
	pos = pos + face:Forward() * (L.avant or 7) + face:Right() * (L.cote or -3.5) + face:Up() * (L.haut or 3.5)
	face:RotateAroundAxis(face:Up(), 90)
	face:RotateAroundAxis(face:Forward(), 90)
	local cote = (L.taille or 3.4) * 20
	cam.Start3D2D(pos, face, 0.05)
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(-cote / 2, -cote / 2, cote, cote)
	cam.End3D2D()
end

hook.Add("PostPlayerDraw", "KvnEnt_Tenues", function(ply)
	local code = ply:GetNW2String(NW, "")
	if code == "" then
		if T.Codes[ply] then T.Codes[ply] = nil end
		return
	end
	local r = T.Codes[ply]
	if not r or r.code ~= code then
		r = lire(code) or { code = code, acc = {}, attaches = {}, logo = 0 }
		T.Codes[ply] = r
	end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local d = cfg().TenuesAccessoiresDistance or 1200
	if moi:EyePos():DistToSqr(ply:GetPos()) > d * d then return end
	for i = 1, #r.attaches do
		local a = r.attaches[i]
		dessinerModele(ply, a, (a.casque and r.dore) and MAT_OR or nil)
	end
	for i = 1, #r.acc do dessinerModele(ply, r.acc[i]) end
	if r.logo > 0 then
		local L = cfg().TenuesLogo or {}
		local dl = L.distance or 900
		if moi:EyePos():DistToSqr(ply:GetPos()) <= dl * dl then dessinerLogo(ply, r.logo) end
	end
end)

hook.Add("EntityRemoved", "KvnEnt_Tenues", function(e)
	if T.Codes[e] then T.Codes[e] = nil end
end)

