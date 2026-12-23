-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_logo.lua







KvnEntreprises = KvnEntreprises or {}
KvnEntreprises.Logo = KvnEntreprises.Logo or {}
local KL = KvnEntreprises.Logo

KL.ParEntreprise = KL.ParEntreprise or {}
KL.Cache = KL.Cache or {}
KL.Demandes = KL.Demandes or {}
KL.CacheMax, KL.FichiersMax, KL.Relance = 48, 96, 30
local DOSSIER = "kvn_ent/logos"
local nCache = 0
for _ in pairs(KL.Cache) do nCache = nCache + 1 end

local function refSure(ref) return isstring(ref) and #ref <= 24 and string.match(ref, "^lg%d+$") ~= nil end

local function chemin(ref)
	for _, ext in ipairs({ "png", "jpg" }) do
		local f = DOSSIER .. "/" .. ref .. "." .. ext
		if file.Exists(f, "DATA") then return f end
	end
	return nil
end

local function charger(ref, f)
	local mat = Material("../data/" .. f, "smooth mips")
	if not mat or mat:IsError() then return nil end
	if nCache >= KL.CacheMax then
		local vieux, t = nil, math.huge
		for r, c in pairs(KL.Cache) do if c.vu < t then vieux, t = r, c.vu end end
		if vieux then KL.Cache[vieux] = nil nCache = nCache - 1 end
	end
	KL.Cache[ref] = { mat = mat, vu = CurTime() }
	nCache = nCache + 1
	return mat
end


function KL.Materiau(ref)
	local c = KL.Cache[ref]
	if c then c.vu = CurTime() return c.mat end
	if not refSure(ref) then return nil end
	local f = chemin(ref)
	if f then return charger(ref, f) end
	local d = KL.Demandes[ref]
	if not d or CurTime() - d > KL.Relance then
		KL.Demandes[ref] = CurTime()
		net.Start("kvn_ent_logo_demande")
		net.WriteString(ref)
		net.SendToServer()
	end
	return nil
end


function KL.DeEntreprise(id)
	local ref = KL.ParEntreprise[tonumber(id) or -1]
	return ref and KL.Materiau(ref) or nil
end

net.Receive("kvn_ent_logo_image", function()
	local ref = net.ReadString()
	local format = net.ReadString()
	local n = net.ReadUInt(16)
	if not refSure(ref) or (format ~= "png" and format ~= "jpg") or n < 32 or n > 60000 then return end
	local octets = net.ReadData(n)
	if not octets or #octets ~= n then return end

	local png = string.sub(octets, 1, 8) == "\137PNG\r\n\26\n"
	local jpg = string.byte(octets, 1) == 0xFF and string.byte(octets, 2) == 0xD8
	if (format == "png" and not png) or (format == "jpg" and not jpg) then return end
	file.CreateDir(DOSSIER)
	file.Write(DOSSIER .. "/" .. ref .. "." .. format, octets)
	KL.Demandes[ref] = nil
	charger(ref, DOSSIER .. "/" .. ref .. "." .. format)
	hook.Run("KvnEnt_LogoArrive", ref)
end)

net.Receive("kvn_ent_logo_actuels", function()
	local n = net.ReadUInt(12)
	for _ = 1, n do
		local id = net.ReadUInt(32)
		local ref = net.ReadString()
		if ref == "" then KL.ParEntreprise[id] = nil elseif refSure(ref) then KL.ParEntreprise[id] = ref end
	end
end)


do
	local fichiers = file.Find(DOSSIER .. "/*", "DATA")
	if fichiers and #fichiers > KL.FichiersMax then
		local avec = {}
		for _, f in ipairs(fichiers) do avec[#avec + 1] = { f = f, t = file.Time(DOSSIER .. "/" .. f, "DATA") or 0 } end
		table.sort(avec, function(a, b) return a.t > b.t end)
		for i = KL.FichiersMax + 1, #avec do file.Delete(DOSSIER .. "/" .. avec[i].f) end
	end
end








KL.Formats = {
	["models/kaven/entreprises/cadre_photo.mdl"] = 0.74,
	["models/kaven/entreprises/enseigne_totem.mdl"] = 0.59,
	["models/kaven/entreprises/pupitre_voiturier.mdl"] = 1.77,
	["models/kaven/entreprises/panneau_a_vendre.mdl"] = 1.18,
}
KL.Lumineux = { ["models/kaven/entreprises/enseigne_totem.mdl"] = true }
KL.SurModele = KL.SurModele or {}
KL.IndexModele = KL.IndexModele or {}
local FOND_LOGO = { 236, 236, 232 }

local function matiereSurModele(ref, mat, format, lumineux)
	local cle = ref .. "_" .. math.floor(format * 100) .. (lumineux and "_l" or "")
	local nom = KL.SurModele[cle]
	if nom then return nom end
	local rt = GetRenderTargetEx("kvn_ent_logo_rt_" .. cle, 512, 512, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 2, 0,
		IMAGE_FORMAT_RGB888)

	local w, h = 400, 400
	if format >= 1 then w = 400 / format else h = 400 * format end
	render.PushRenderTarget(rt)
	render.Clear(FOND_LOGO[1], FOND_LOGO[2], FOND_LOGO[3], 255)
	cam.Start2D()
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(256 - w / 2, 256 - h / 2, w, h)
	cam.End2D()
	render.PopRenderTarget()
	local m = CreateMaterial("kvn_ent_logo_mdl_" .. cle, "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$model"] = 1,
		["$selfillum"] = lumineux and 1 or 0 })
	m:SetTexture("$basetexture", rt)
	nom = "!kvn_ent_logo_mdl_" .. cle
	KL.SurModele[cle] = nom
	return nom
end


function KL.PoserSurModele(ent, id)
	if not IsValid(ent) then return false end
	local mdl = ent:GetModel()
	local idx = KL.IndexModele[mdl]
	if idx == nil then
		idx = false
		for i, mat in ipairs(ent:GetMaterials() or {}) do
			if string.sub(mat, -5) == "/logo" then idx = i - 1 break end
		end
		KL.IndexModele[mdl] = idx
	end
	if not idx then return false end
	local ref = KL.ParEntreprise[tonumber(id) or -1]
	local mat = ref and KL.Materiau(ref)
	if not mat then ent:SetSubMaterial(idx, "") return false end
	ent:SetSubMaterial(idx, matiereSurModele(ref, mat, KL.Formats[mdl] or 1, KL.Lumineux[mdl]))
	return true
end





local TOTEM = "models/kaven/entreprises/enseigne_totem.mdl"
local totemPresent
function KL.DessinerTotem(porteur, base, face, cote)
	if totemPresent == nil then totemPresent = file.Exists(TOTEM, "GAME") == true end
	if not totemPresent then return end


	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	local m = porteur.kvnTotem
	if not IsValid(m) then
		m = ClientsideModel(TOTEM, RENDERGROUP_OPAQUE)
		if not IsValid(m) then totemPresent = false return end
		m:SetNoDraw(true)
		local f = math.rad(face)
		local p = Vector(base.x + math.sin(f) * cote, base.y - math.cos(f) * cote, base.z + 8)
		local tr = util.TraceLine({ start = p, endpos = p - Vector(0, 0, 400), mask = MASK_PLAYERSOLID_BRUSHONLY or 81931 })
		m:SetPos(tr.Hit and tr.HitPos or p)
		m:SetAngles(Angle(0, face, 0))
		m:SetupBones()
		porteur.kvnTotem = m
		porteur.kvnTotemLogo = false
	end
	if not porteur.kvnTotemLogo and CurTime() > (porteur.kvnTotemEssai or 0) then
		porteur.kvnTotemEssai = CurTime() + 1
		local moi = KvnEntreprises.Moi
		porteur.kvnTotemLogo = KL.PoserSurModele(m, moi and moi.id)

		if not porteur.kvnTotemLogo then KL.PoserEmbleme(m, moi and moi.domaine) end
	end
	m:DrawModel()
end


function KL.PoserEmbleme(ent, dom)
	if not (IsValid(ent) and isstring(dom) and string.match(dom, "^%l+$")) then return false end
	local mdl = ent:GetModel()
	local idx = KL.IndexModele[mdl]
	if not idx then return false end
	local mat = Material("kaven/entreprises/emblemes/" .. dom .. ".png", "smooth mips")
	if not mat or mat:IsError() then return false end
	ent:SetSubMaterial(idx, matiereSurModele("embleme_" .. dom, mat, KL.Formats[mdl] or 1, KL.Lumineux[mdl]))
	return true
end

