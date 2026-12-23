-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/61c-gyrophares-3d.lua



























KAVEN = KAVEN or {}
KAVEN.Gyros3D = KAVEN.Gyros3D or {}
local G = KAVEN.Gyros3D


for _, inst in pairs(G.Instances or {}) do
	for _, m in ipairs(inst.modules) do if IsValid(m.ent) then m.ent:Remove() end end
end
G.Instances = {}



local PERIODE = 0.8
local ECLAT, PAUSE = 0.065, 0.06
local LUMIERES_MAX = 8
local LUMIERES_DIST = 4000
local HALOS_DIST = 7000
local CLE = 9100

local cvLumieres = CreateClientConVar("kaven_gyros_lumieres", "1", true, false,
	"Gyrophares en 3D : 1 = les lumieres bleues eclairent le sol et les murs, 0 = halos seuls (plus leger)", 0, 1)

local MAT_HALO = Material("sprites/light_glow02_add_noz")
local MAT_COEUR = Material("sprites/light_ignorez")

local C_HALO = Color(30, 80, 255)
local C_TRAINEE = Color(40, 95, 255)
local C_COEUR = Color(190, 215, 255)

local LED = "kaven/psig/feux/led_bleu"
local VERRE = "kaven/psig/feux/verre_bleu"






local AV, AR = Vector(0, -1, 0), Vector(0, 1, 0)



local function vegaExterieur(s, suffixe)
	return {
		mats = { { "vega_bleu_" .. suffixe, LED }, { "vega_verre_" .. suffixe, VERRE } },
		points = {
			{ Vector(s * 18.5, -7.6, 0), AV }, { Vector(s * 24.7, -7.5, 0), AV },
			{ Vector(s * 27.8, -6.4, 0), Vector(s * 0.7, -0.7, 0) }, { Vector(s * 30.0, -1.2, 0), Vector(s, 0, 0) },
			{ Vector(s * 19.0, 5.0, 0), AR }, { Vector(s * 24.7, 5.0, 0), AR }, { Vector(s * 27.8, 4.0, 0), Vector(s * 0.7, 0.7, 0) },
		},
	}
end
local function vegaInterieur(s, suffixe)
	return {
		mats = { { "vega_bleu_" .. suffixe, LED }, { "vega_verre_" .. suffixe, VERRE } },
		points = {
			{ Vector(s * 3.5, -7.6, 0), AV }, { Vector(s * 10.4, -7.6, 0), AV },
			{ Vector(s * 3.5, 5.0, 0), AR }, { Vector(s * 9.5, 5.0, 0), AR },
		},
	}
end

G.Modules = {
	vega = {
		modele = "models/kaven/psig/rampe_5008.mdl",
		halo = 1,
		segments = { vegaExterieur(1, "ge"), vegaInterieur(1, "gi"), vegaInterieur(-1, "di"), vegaExterieur(-1, "de") },
	},

	tir3 = {
		modele = "models/w4nou/whelen_tir3.mdl",
		halo = 0.7,
		segments = { { mats = { { "clear_glass", LED } }, points = { { Vector(0, 1.1, 0), AR } } } },
	},
}




function G.Etat(veh)
	local s = veh.SV_States
	return s ~= nil and s.FlashingLights == true
end


local function eclat(t)
	return t < ECLAT or (t >= ECLAT + PAUSE and t < 2 * ECLAT + PAUSE)
end



local function indices(def, ent)
	if def.indices then return def.indices end
	local liste = ent:GetMaterials() or {}
	if #liste == 0 then return nil end
	def.indices = {}
	for _, seg in ipairs(def.segments) do
		for _, m in ipairs(seg.mats) do
			for i, chemin in ipairs(liste) do
				if string.EndsWith(string.lower(chemin), "/" .. m[1]) then def.indices[m[1]] = i - 1 break end
			end
		end
	end
	return def.indices
end

local function accrocher(veh, m)
	local e = m.ent
	if not IsValid(e) then return end
	if e:GetParent() ~= veh then
		e:SetParent(veh)
		e:SetLocalPos(m.pos)
		e:SetLocalAngles(m.ang)
	end
	if e:GetNoDraw() then e:SetNoDraw(false) end
end

local function creer(veh, f3d)
	local inst = { veh = veh, modules = {}, lumieres = f3d.lumieres or {}, decalage = (veh:EntIndex() * 0.137) % PERIODE,
		jour = 0, A = false, B = false, allumee = false, dist = 0, segs = { A = {}, B = {} } }
	for _, p in ipairs(f3d.modules or {}) do
		local def = G.Modules[p.type]
		if def then
			local e = ClientsideModel(def.modele, RENDERGROUP_BOTH)
			if IsValid(e) then
				local echelle = p.echelle or 1
				local m = { ent = e, def = def, pos = p.pos, ang = p.ang or angle_zero }
				if echelle ~= 1 then
					local mat = Matrix()
					mat:Scale(Vector(echelle, echelle, echelle))
					e:EnableMatrix("RenderMultiply", mat)
				end
				accrocher(veh, m)
				inst.modules[#inst.modules + 1] = m
				local idx = indices(def, e) or {}

				for _, sd in ipairs(def.segments) do
					local seg = { ent = e, mats = {}, points = {}, allume = false }
					for _, mt in ipairs(sd.mats) do
						if idx[mt[1]] then seg.mats[#seg.mats + 1] = { idx[mt[1]], mt[2] } end
					end
					local x = 0
					for _, pt in ipairs(sd.points) do
						local dir = Vector(pt[2])
						dir:Normalize()


						local lp = LocalToWorld((pt[1] + dir * 0.6) * echelle, angle_zero, p.pos, m.ang)
						dir:Rotate(m.ang)
						seg.points[#seg.points + 1] = { lp = lp, ld = dir, vis = util.GetPixelVisibleHandle(), taille = def.halo }
						x = x + lp.x
					end
					local cote = x < 0 and "g" or "d"
					local phase = p.phase or (p.phases or { g = "A", d = "B" })[cote]
					local liste = inst.segs[phase]
					if liste then liste[#liste + 1] = seg end
				end
			end
		end
	end
	G.Instances[veh] = inst
	return inst
end

local function detruire(veh)
	local inst = G.Instances[veh]
	if not inst then return end
	for _, m in ipairs(inst.modules) do if IsValid(m.ent) then m.ent:Remove() end end
	G.Instances[veh] = nil
end



local function donnees(ent)
	local vp = KAVEN.VoituresPolice
	local v = vp and ((vp.DeVehicule and vp.DeVehicule(ent)) or (vp.ParModele and vp.ParModele[string.lower(ent:GetModel() or "")]))
	return v and v.feux3d
end

local function examiner(ent)
	if not (IsValid(ent) and ent:IsVehicle()) or G.Instances[ent] then return end
	local f3d = donnees(ent)
	if f3d then creer(ent, f3d) end
end

hook.Add("NetworkEntityCreated", "kaven_gyros3d", function(ent)

	timer.Simple(0, function() examiner(ent) end)
end)

hook.Add("EntityRemoved", "kaven_gyros3d", function(ent) if G.Instances[ent] then detruire(ent) end end)

hook.Add("NotifyShouldTransmit", "kaven_gyros3d", function(ent, present)
	local inst = G.Instances[ent]
	if not inst then return end
	for _, m in ipairs(inst.modules) do
		if present then accrocher(ent, m) elseif IsValid(m.ent) then m.ent:SetNoDraw(true) end
	end
end)

G.Classes = G.Classes or { "prop_vehicle_jeep*" }


timer.Create("kaven_gyros3d", 1, 0, function()
	for veh, inst in pairs(G.Instances) do
		if not IsValid(veh) then
			detruire(veh)
		elseif veh:IsDormant() then
			for _, m in ipairs(inst.modules) do if IsValid(m.ent) and not m.ent:GetNoDraw() then m.ent:SetNoDraw(true) end end
		else
			for _, m in ipairs(inst.modules) do accrocher(veh, m) end
		end
	end
	for _, c in ipairs(G.Classes) do
		for _, ent in ipairs(ents.FindByClass(c)) do examiner(ent) end
	end
end)





local actives = {}
local prochaineLumiere = 0

local function eteindre(inst)
	for _, ph in pairs(inst.segs) do
		for _, seg in ipairs(ph) do
			if seg.allume then
				seg.allume = false
				if IsValid(seg.ent) then for _, mt in ipairs(seg.mats) do seg.ent:SetSubMaterial(mt[1]) end end
			end
		end
	end
	inst.A, inst.B = false, false
end

local function parDistance(a, b) return a.dist < b.dist end

timer.Create("kaven_gyros3d_actives", 0.25, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local oeil = ply:EyePos()
	local lire = CurTime() >= prochaineLumiere
	if lire then prochaineLumiere = CurTime() + 0.5 end
	for k = #actives, 1, -1 do actives[k] = nil end
	for veh, inst in pairs(G.Instances) do
		local on = IsValid(veh) and not veh:IsDormant() and G.Etat(veh)
		if on then
			inst.dist = veh:GetPos():Distance(oeil)
			on = inst.dist < HALOS_DIST
		end
		if on then
			actives[#actives + 1] = inst
			if lire then

				local l = render.GetLightColor(veh:GetPos() + veh:GetUp() * 100)
				inst.jour = math.Clamp((math.max(l.x, l.y, l.z) - 0.05) / 0.6, 0, 1)
			end
		elseif inst.allumee then
			eteindre(inst)
		end
		inst.allumee = on
	end
	table.sort(actives, parDistance)
end)



local utilisees = 0

local function poserVerres(liste, on)
	for _, seg in ipairs(liste) do
		if seg.allume ~= on and IsValid(seg.ent) then
			seg.allume = on
			for _, mt in ipairs(seg.mats) do
				if on then seg.ent:SetSubMaterial(mt[1], mt[2]) else seg.ent:SetSubMaterial(mt[1]) end
			end
		end
	end
end

hook.Add("Think", "kaven_gyros3d", function()
	if #actives == 0 and utilisees == 0 then return end
	local t0 = CurTime()
	local n = 0
	local lumieres = cvLumieres:GetBool()
	for _, inst in ipairs(actives) do
		local veh = inst.veh
		if IsValid(veh) then
			local t = (t0 + inst.decalage) % PERIODE
			inst.A = eclat(t)
			inst.B = eclat((t + PERIODE * 0.5) % PERIODE)

			if G.Fige then inst.A, inst.B = G.Fige == "A", G.Fige == "B" end
			poserVerres(inst.segs.A, inst.A)
			poserVerres(inst.segs.B, inst.B)
			if lumieres and inst.dist < LUMIERES_DIST and (inst.A or inst.B) then
				for _, l in ipairs(inst.lumieres) do
					local ph = l.phase or "AB"
					if n < LUMIERES_MAX and ((inst.A and ph ~= "B") or (inst.B and ph ~= "A")) then
						local d = DynamicLight(CLE + n)
						if d then
							d.pos = veh:LocalToWorld(l.pos)
							d.r, d.g, d.b = 25, 70, 255





							d.nomodel = true
							d.brightness = (l.force or 3) * (1 - 0.85 * inst.jour)
							d.size = l.taille or 400
							d.decay = 0
							d.dietime = t0 + 0.2
							n = n + 1
						end
					end
				end
			end
		end
	end

	for k = n, utilisees - 1 do
		local d = DynamicLight(CLE + k)
		if d then d.dietime = 0 d.size = 0 d.brightness = 0 end
	end
	utilisees = n
end)



local function intensite(p, oeil)
	local vers = oeil - p.wpos
	local dist = vers:Length()
	if dist < 1 then return 0, dist end

	local f = (p.wd:Dot(vers) / dist + 0.25) / 1.25
	if f <= 0 then return 0, dist end
	return f ^ 1.5, dist
end

local function halos(liste, veh, ang, oeil, jour)
	for _, seg in ipairs(liste) do
		for _, p in ipairs(seg.points) do
			p.wpos = veh:LocalToWorld(p.lp)
			p.wd = p.wd or Vector()
			p.wd:Set(p.ld)
			p.wd:Rotate(ang)
			local k, dist = intensite(p, oeil)
			if k > 0 then k = k * util.PixelVisible(p.wpos, 1.5, p.vis) end
			p.k = k
			if k > 0.01 then

				local s = p.taille * (1 + math.min(dist / 3000, 1) * 0.8) * (1 - 0.15 * jour)
				C_HALO.a = 255 * k
				render.DrawSprite(p.wpos, 85 * s, 85 * s, C_HALO)
				render.DrawSprite(p.wpos, 30 * s, 30 * s, C_HALO)
				local nuit = (1 - 0.6 * jour) * k
				if nuit > 0.05 then

					C_TRAINEE.a = 200 * nuit
					render.DrawSprite(p.wpos, 280 * s, 10 * s, C_TRAINEE)
				end
			end
		end
	end
end

local function coeurs(liste, jour)
	for _, seg in ipairs(liste) do
		for _, p in ipairs(seg.points) do
			if p.k and p.k > 0.01 then
				local s = p.taille * (1 - 0.3 * jour)
				C_COEUR.a = 255 * p.k
				render.DrawSprite(p.wpos, 9 * s, 9 * s, C_COEUR)
			end
		end
	end
end

hook.Add("PostDrawTranslucentRenderables", "kaven_gyros3d", function(profondeur, ciel)
	if profondeur or ciel or #actives == 0 then return end
	local oeil = EyePos()
	render.SetMaterial(MAT_HALO)
	for _, inst in ipairs(actives) do
		local veh = inst.veh
		if IsValid(veh) then
			for _, seg in ipairs(inst.segs.A) do for _, p in ipairs(seg.points) do p.k = nil end end
			for _, seg in ipairs(inst.segs.B) do for _, p in ipairs(seg.points) do p.k = nil end end
			local ang = veh:GetAngles()
			if inst.A then halos(inst.segs.A, veh, ang, oeil, inst.jour) end
			if inst.B then halos(inst.segs.B, veh, ang, oeil, inst.jour) end
		end
	end
	render.SetMaterial(MAT_COEUR)
	for _, inst in ipairs(actives) do
		if IsValid(inst.veh) then
			if inst.A then coeurs(inst.segs.A, inst.jour) end
			if inst.B then coeurs(inst.segs.B, inst.jour) end
		end
	end
end)


for _, c in ipairs(G.Classes) do
	for _, ent in ipairs(ents.FindByClass(c)) do examiner(ent) end
end

