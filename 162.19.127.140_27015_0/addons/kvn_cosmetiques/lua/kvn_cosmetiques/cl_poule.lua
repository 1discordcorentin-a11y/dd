-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_poule.lua











local P = KvnCosm.Poule
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau

local R = {
	taille = 6.0,
	enfonce = 0.5,
	recul = 0.5,
}
P.Hauteur = 5.43



local places = {}
P.Places = places

local function mesurer(mdl, corps, tete)
	local L = Pe.Os(mdl, corps, tete)
	if not L or #L < 40 then return nil end
	local xmax = -math.huge
	for i = 1, #L, 4 do if L[i + 3] > 0.5 and L[i] > xmax then xmax = L[i] end end
	if xmax == -math.huge then return nil end
	local ys, zs = {}, {}
	for i = 1, #L, 4 do
		if L[i + 3] > 0.5 and L[i] > xmax - 1.2 then ys[#ys + 1] = L[i + 1] zs[#zs + 1] = L[i + 2] end
		if i % 400 == 1 then Pe.Pause() end
	end
	table.sort(ys) table.sort(zs)
	local yc, zc = ys[math.ceil(#ys / 2)], zs[math.ceil(#zs / 2)]
	return { xmax - R.enfonce, yc + R.recul, zc }
end

local DEFAUT = { 7.5, 0.5, 0 }
local function place(ent, tete)
	local mdl = ent:GetModel() or ""
	local corps = Pe.Corps(ent)
	local cle = mdl .. "|" .. corps
	local p = places[cle]
	if p then return p end
	if p == nil then
		places[cle] = false
		Pe.Executer(function() return mesurer(mdl, corps, tete) end, function(res)
			places[cle] = res or DEFAUT
		end, "poule " .. cle)
	end
	return DEFAUT
end



if P.CS then for _, m in pairs(P.CS) do if IsValid(m) then m:Remove() end end end
P.CS = nil
local function modeles()
	local M = P.CS
	if M and IsValid(M.poule) and IsValid(M.oeuf) then return M end
	if P.absent and RealTime() < P.absent then return nil end
	if not (file.Exists(P.Modele, "GAME") and file.Exists(P.ModeleOeuf, "GAME")) then P.absent = RealTime() + 30 return nil end
	M = { poule = ClientsideModel(P.Modele, RENDERGROUP_OPAQUE), oeuf = ClientsideModel(P.ModeleOeuf, RENDERGROUP_OPAQUE) }
	if not (IsValid(M.poule) and IsValid(M.oeuf)) then return nil end
	M.poule:SetNoDraw(true) M.oeuf:SetNoDraw(true)
	P.CS = M
	return M
end



local pontes = setmetatable({}, { __mode = "k" })
local L = Matrix()
local function dessinerPoule(ent, e, porteur)
	local M = modeles()
	if not M then return end
	local tete = e.tete
	if not tete or e.mdl ~= ent:GetModel() then
		tete = ent:LookupBone("ValveBiped.Bip01_Head1")
		e.tete, e.mdl = tete, ent:GetModel()
	end
	if not tete then return end
	local m = ent:GetBoneMatrix(tete)
	if not m then return end
	local p = place(ent, tete)
	local s = m:GetForward():Length()
	local now = RealTime()
	local Up, Face, Droite = m:GetForward(), m:GetRight(), m:GetUp()
	if s > 0 then Up:Div(s) Face:Div(s) Droite:Div(s) end
	local o = m:GetTranslation() + Up * (p[1] * s) - Face * (p[2] * s) + Droite * (p[3] * s)

	local lacet = 18 * math.sin(now * 0.55 + (e.phase or 0)) + 8 * math.sin(now * 1.7)
	local leve = 0
	local tp = pontes[porteur]
	if tp and now - tp < 0.8 then leve = math.sin((now - tp) / 0.8 * math.pi) * 1.6 end
	if e.cot and now - e.cot < 0.3 then leve = leve + math.sin((now - e.cot) / 0.3 * math.pi) * 0.5 end
	L:Identity()
	L:SetForward(Face) L:SetRight(Droite) L:SetUp(Up)
	L:SetTranslation(o + Up * (leve * s))
	L:Rotate(Angle(0, lacet, 0))
	local ech = s * R.taille / P.Hauteur
	local md = M.poule
	if md.kvnEch ~= ech then md:SetModelScale(ech, 0) md.kvnEch = ech end
	md:SetPos(L:GetTranslation()) md:SetAngles(L:GetAngles())
	md:SetupBones() md:DrawModel()
	e.sous = o - Face * (2.8 * s) + Up * (1.2 * s)
	e.vu = now

	if (porteur:IsPlayer() or (porteur.KvnMannequin and not porteur.KvnApercu)) and now > (e.prochain or 0) then
		e.prochain = now + math.Rand(8, 16)
		e.phase = e.phase or math.Rand(0, 6)
		if EyePos():DistToSqr(o) < 500 * 500 and porteur ~= LocalPlayer() or (porteur == LocalPlayer() and math.random() < 0.5) then
			e.cot = now
			sound.Play(P.SonCot, o, 62, math.random(94, 108), 0.7)
		end
	end
end

CL.poule = {
	distance = 1500,
	dessiner = function(ply, e) dessinerPoule(ply, e, ply) end,
	ragdoll = function(rag, ply, e) dessinerPoule(rag, e, ply) end,
}



local oeufs = {}
P.Oeufs = oeufs
local MATTACHE = Material(P.Tache)
local TR = { mask = MASK_SOLID_BRUSHONLY }
local TRR = {}
TR.output = TRR

net.Receive("kvn_cosm_poule", function()
	local ply = net.ReadEntity()
	if not IsValid(ply) then return end
	local now = RealTime()
	pontes[ply] = now
	local e = KvnCosm.Etat(ply, "poule")
	local vu = e.sous and now - (e.vu or 0) < 0.5
	local o = vu and e.sous or (ply:EyePos() + Vector(0, 0, 8))
	sound.Play(P.SonPonte, o, 72, math.random(96, 104), 1)



	local cap = ply:EyeAngles().y
	if cap == 0 then cap = ply:GetAngles().y end
	local recul = -Angle(0, cap, 0):Forward()
	timer.Simple(0.35, function()
		if not IsValid(ply) then return end
		local e2 = KvnCosm.Etat(ply, "poule")
		local p0 = (e2.sous and RealTime() - (e2.vu or 0) < 0.5) and e2.sous or o
		oeufs[#oeufs + 1] = { pos = Vector(p0), vit = recul * 55 + ply:GetVelocity() * 0.5 + Vector(0, 0, 25),
			ang = Angle(math.Rand(0, 360), math.Rand(0, 360), 0), vrot = Angle(math.Rand(-300, 300), math.Rand(-200, 200), 0), t0 = RealTime(),
			ignore = ply }
	end)
end)

local function casser(o)
	sound.Play(P.SonCasse, o.pos, 68, math.random(92, 108), 0.9)
	if MATTACHE and not MATTACHE:IsError() then
		util.DecalEx(MATTACHE, game.GetWorld(), o.pos + Vector(0, 0, 1), Vector(0, 0, 1), Color(255, 255, 255, 255), 0.6, 0.6)
	end
	local em = ParticleEmitter(o.pos)
	if em then
		for _ = 1, 10 do
			local q = em:Add("effects/fleck_glass" .. math.random(1, 3), o.pos + Vector(0, 0, 1))
			if q then
				q:SetVelocity(VectorRand() * 40 + Vector(0, 0, 50))
				q:SetDieTime(math.Rand(0.6, 1.0))
				q:SetStartAlpha(255) q:SetEndAlpha(0)
				q:SetStartSize(math.Rand(0.4, 0.8)) q:SetEndSize(0.3)
				q:SetColor(235, 220, 190)
				q:SetGravity(Vector(0, 0, -400))
				q:SetCollide(true) q:SetBounce(0.2)
				q:SetRoll(math.Rand(0, 360)) q:SetRollDelta(math.Rand(-8, 8))
			end
		end
		em:Finish()
	end
end

hook.Add("PostDrawTranslucentRenderables", "KvnCosm_PouleOeufs", function(profondeur, ciel)
	if profondeur or ciel or #oeufs == 0 then return end
	local M = modeles()
	local now = RealTime()
	local dt = math.Clamp(FrameTime(), 0, 1 / 20)
	for i = #oeufs, 1, -1 do
		local o = oeufs[i]
		o.vit.z = o.vit.z - 600 * dt
		local fin = o.pos + o.vit * dt
		TR.start, TR.endpos = o.pos, fin
		util.TraceLine(TR)
		if TRR.Hit or now - o.t0 > 4 then
			if TRR.Hit then o.pos = TRR.HitPos casser(o) end
			table.remove(oeufs, i)
		else
			o.pos = fin
			o.ang = o.ang + o.vrot * dt
			if M then
				local md = M.oeuf

				if md.kvnEch ~= 1.6 then md:SetModelScale(1.6, 0) md.kvnEch = 1.6 end
				md:SetPos(o.pos) md:SetAngles(o.ang)
				md:SetupBones() md:DrawModel()
			end
		end
	end
end)

