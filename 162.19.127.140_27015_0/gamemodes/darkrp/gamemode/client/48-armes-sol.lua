-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/48-armes-sol.lua

















KAVEN.ArmesSol = KAVEN.ArmesSol or {}
local AS = KAVEN.ArmesSol

local infos = {}
local modeles = {}
AS.Modeles = modeles



function AS.Infos(classe)
	if not isstring(classe) then return false end
	local v = infos[classe]
	if v ~= nil then return v end
	v = false
	local s = weapons.GetStored(classe)
	if s and s.MirrorVMWM then
		local mdl = s.WorldModelMirror or s.ViewModel
		local o = s.WorldModelOffset or {}


		if isstring(mdl) and file.Exists(mdl, "GAME") then
			v = { mdl = mdl, pos = o.Pos or Vector(), ang = o.Ang or Angle(-5, 0, 180), echelle = o.Scale or 1 }
		end
	end
	infos[classe] = v
	return v
end

local function modele(ent, i)
	local m = modeles[ent]
	if IsValid(m) and m:GetModel() == i.mdl then return m end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(i.mdl, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return end
	m:SetNoDraw(true)
	local seq = m:LookupSequence("idle")
	if seq and seq >= 0 then m:ResetSequence(seq) end
	if i.echelle ~= 1 then
		local mat = Matrix()
		mat:Scale(Vector(1, 1, 1) * i.echelle)
		m:EnableMatrix("RenderMultiply", mat)
	end
	modeles[ent] = m
	return m
end




local function dessiner(m, pos, ang, lieu)
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetupBones()
	local l = render.GetLightColor(lieu + Vector(0, 0, 6))
	local r, g, b = math.min(l.x, 1), math.min(l.y, 1), math.min(l.z, 1)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(r * .55 + .06, g * .55 + .06, b * .55 + .06)
	render.SetModelLighting(BOX_TOP, r * 1.25 + .1, g * 1.25 + .1, b * 1.25 + .1)
	render.SetModelLighting(BOX_FRONT, r * .8 + .05, g * .8 + .05, b * .8 + .05)
	m:DrawModel()
	render.SuppressEngineLighting(false)
end





local mains = {}
local function main(mdl)
	local v = mains[mdl]
	if v ~= nil then return v end
	v = false
	local cm = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
	if IsValid(cm) then
		cm:SetNoDraw(true)
		cm:SetPos(vector_origin)
		cm:SetAngles(angle_zero)
		cm:SetupBones()
		local os = cm:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = os and cm:GetBoneMatrix(os)
		if mat then v = { pos = mat:GetTranslation(), ang = mat:GetAngles() } end
		cm:Remove()
	end
	mains[mdl] = v
	return v
end



function AS.Dessiner(ent, classe)
	local i = AS.Infos(classe)
	if not i then return false end
	local m = modele(ent, i)
	if not m then return false end

	local bpos, bang = ent:GetPos(), ent:GetAngles()
	local h = main(ent:GetModel())
	if h then bpos, bang = LocalToWorld(h.pos, h.ang, bpos, bang) end

	local p = i.pos * i.echelle
	local apos = LocalToWorld(Vector(p.x, -p.y, p.z), angle_zero, bpos, bang)
	local aang = Angle(bang.p, bang.y, bang.r)
	local av, dr, ha = aang:Forward(), aang:Right(), aang:Up()
	aang:RotateAroundAxis(av, i.ang.r)
	aang:RotateAroundAxis(dr, i.ang.p)
	aang:RotateAroundAxis(ha, i.ang.y)

	dessiner(m, apos, aang, ent:WorldSpaceCenter())
	return true
end










local COUCHEE = Angle(0, 0, 90)



local function arme(nom)
	return not (nom:find("Bip01") or nom:find("cam") or nom:find("INVALID") or nom:find("strap")
		or nom:find("_L_") or nom:find("_left"))
end
local formes = {}
local function forme(m)
	local mdl = m:GetModel()
	local v = formes[mdl]
	if v ~= nil then return v end
	v = false
	m:SetPos(vector_origin)
	m:SetAngles(COUCHEE)
	m:SetupBones()
	local mn, mx, n = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge), 0
	for b = 0, m:GetBoneCount() - 1 do
		local nom = m:GetBoneName(b) or ""
		local mat = arme(nom) and m:GetBoneMatrix(b)
		if mat then
			local q = mat:GetTranslation()
			mn = Vector(math.min(mn.x, q.x), math.min(mn.y, q.y), math.min(mn.z, q.z))
			mx = Vector(math.max(mx.x, q.x), math.max(mx.y, q.y), math.max(mx.z, q.z))
			n = n + 1
		end
	end

	if n > 0 then v = { centre = (mn + mx) / 2, demi = math.Clamp((mx.z - mn.z) / 2, 0, 2) + 1.1 } end
	formes[mdl] = v
	return v
end

local sols = {}
local function sol(ent)
	local c = ent:WorldSpaceCenter()
	local s = sols[ent]
	if s and s.pos:DistToSqr(c) < 1 then return s.z end
	local tr = util.TraceLine({ start = c + Vector(0, 0, 6), endpos = c - Vector(0, 0, 40), filter = ent, mask = MASK_SOLID })
	local z = tr.Hit and tr.HitPos.z or ent:WorldSpaceAABB().z
	sols[ent] = { pos = c, z = z }
	return z
end



function AS.Poser(ent, classe)
	local i = AS.Infos(classe)
	if not i then return false end
	local m = modele(ent, i)
	if not m then return false end
	local f = forme(m)
	if not f then return AS.Dessiner(ent, classe) end

	local ang = Angle(0, ent:GetAngles().y, 90)
	local c = ent:WorldSpaceCenter()
	local voulu = Vector(c.x, c.y, sol(ent) + f.demi * i.echelle)

	local centre = LocalToWorld(f.centre * i.echelle, angle_zero, vector_origin, Angle(0, ang.y, 0))
	dessiner(m, voulu - centre, ang, c)
	return true
end

hook.Add("EntityRemoved", "kaven_armes_sol", function(ent)
	sols[ent] = nil
	local m = modeles[ent]
	if m then
		if IsValid(m) then m:Remove() end
		modeles[ent] = nil
	end
end)



local rouge, blanc = Color(140, 0, 0, 100), color_white



hook.Add("onDrawSpawnedWeapon", "kaven_armes_sol", function(ent)
	if not AS.Poser(ent, ent:GetWeaponClass()) then return end

	if not ent.KavenSansOmbre then ent:DrawShadow(false) ent:DestroyShadow() ent.KavenSansOmbre = true end

	local n = ent:Getamount()
	if n ~= 1 then
		local pos, ang = ent:GetPos(), ent:GetAngles()
		local texte = DarkRP.getPhrase("amount") .. n
		surface.SetFont("HUDNumber5")
		local l = surface.GetTextSize(texte)
		ang:RotateAroundAxis(ang:Forward(), 90)
		cam.Start3D2D(pos + ang:Up(), ang, 0.11)
			draw.WordBox(2, 0, -40, texte, "HUDNumber5", rouge, blanc)
		cam.End3D2D()
		ang:RotateAroundAxis(ang:Right(), 180)
		cam.Start3D2D(pos + ang:Up() * 3, ang, 0.11)
			draw.WordBox(2, -l, -40, texte, "HUDNumber5", rouge, blanc)
		cam.End3D2D()
	end
	return true
end)






local function caisses()
	local stock = scripted_ents.GetStored("spawned_shipment")
	local t = stock and stock.t
	if not t or t.KavenArmesSol then return end
	local origine = t.drawFloatingGun
	t.KavenArmesSol = true

	local function flottante(self)
		local contenu = CustomShipments[self:Getcontents() or ""]
		local arme = self:GetgunModel()
		if not (contenu and IsValid(arme) and AS.Infos(contenu.entity) and self:Getgunspawn() < CurTime() - 2) then
			return origine(self)
		end
		arme:SetNoDraw(true)
		local pos, ang = self:GetPos(), self:GetAngles()
		arme:SetPos(pos + ang:Up() * 40 + ang:Up() * (math.sin(CurTime() * 3) * 8))
		ang:RotateAroundAxis(ang:Up(), (CurTime() * 180) % 360)
		arme:SetAngles(ang)
		AS.Dessiner(arme, contenu.entity)
	end

	t.drawFloatingGun = flottante

	for _, e in ipairs(ents.FindByClass("spawned_shipment")) do e.drawFloatingGun = flottante end
end

hook.Add("InitPostEntity", "kaven_armes_sol", function() caisses() end)
if IsValid(LocalPlayer()) then caisses() end



local MODELE_LIASSE = "models/props/cs_assault/money.mdl"
local ROUGE_LIASSE = Color(140, 0, 0, 100)

local function liassesPour(montant)
	montant = tonumber(montant) or 0
	if montant < 5000 then return 1 end
	return math.Clamp(1 + math.floor(math.log10(montant / 5000) * 2.5 + 0.5), 1, 8)
end

local function liasses()
	local stock = scripted_ents.GetStored("spawned_money")
	if not stock or not stock.t then return end
	local t = stock.t
	local function dessiner(self)
		self:DrawModel()
		if self:GetModel() ~= MODELE_LIASSE then return end
		local pos, ang = self:GetPos(), self:GetAngles()
		local n = liassesPour(self.Getamount and self:Getamount())
		local haut, droite, avant = ang:Up(), ang:Right(), ang:Forward()
		for i = 2, n do
			local a = Angle(ang.p, ang.y, ang.r)
			a:RotateAroundAxis(haut, ((i * 37) % 24) - 12)
			render.Model({ model = MODELE_LIASSE, pos = pos + haut * (1.55 * (i - 1)) + droite * (((i * 13) % 5) - 2) * 0.35 + avant * (((i * 7) % 5) - 2) * 0.35, angle = a })
		end
		local dessus = pos + haut * (1.55 * (n - 1) + 0.82)
		surface.SetFont("ChatFont")
		local texte = DarkRP.formatMoney(self:Getamount())
		local tw = surface.GetTextSize(texte)
		cam.Start3D2D(dessus, ang, 0.1)
			draw.WordBox(2, -tw * 0.5, -10, texte, "ChatFont", ROUGE_LIASSE, color_white)
		cam.End3D2D()
		local dessous = Angle(ang.p, ang.y, ang.r)
		dessous:RotateAroundAxis(dessous:Right(), 180)
		cam.Start3D2D(pos, dessous, 0.1)
			draw.WordBox(2, -tw * 0.5, -10, texte, "ChatFont", ROUGE_LIASSE, color_white)
		cam.End3D2D()
	end
	t.Draw = dessiner
	for _, e in ipairs(ents.FindByClass("spawned_money")) do e.Draw = dessiner end
end

hook.Add("InitPostEntity", "kaven_liasses", function() liasses() end)
if IsValid(LocalPlayer()) then liasses() end

