-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_police_herse.lua
















AddCSLuaFile()

SWEP.PrintName = "Herse"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : jeter la herse · Clic droit : barrage de plots · R : tout replier"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/w_medkit.mdl"
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Posee")
	self:NetworkVar("Float", 0, "FinHerse")
	self:NetworkVar("Float", 1, "FinPlots")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

local function HS() return KvnPolice and KvnPolice.Herse end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	if CLIENT then return end
	local H = HS()
	local ply = self:GetOwner()
	if not (H and H.PoserHerse and IsValid(ply)) then return end
	if H.PoserHerse(ply) then
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		ply:SetAnimation(PLAYER_ATTACK1)
	end
	self:MajEtat()
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if CLIENT then return end
	local H = HS()
	local ply = self:GetOwner()
	if not (H and H.PoserPlots and IsValid(ply)) then return end
	if H.PoserPlots(ply) then ply:SetAnimation(PLAYER_ATTACK1) end
	self:MajEtat()
end

function SWEP:Reload()
	if CLIENT or (self.KvnRecharge or 0) > CurTime() then return end
	self.KvnRecharge = CurTime() + 1
	local H = HS()
	local ply = self:GetOwner()
	if not (H and H.ToutReplier and IsValid(ply)) then return end
	H.ToutReplier(ply, "Herse et plots repliés.")
	self:MajEtat()
end

if SERVER then

	function SWEP:MajEtat()
		local H = HS()
		local e = H and H.Poses and H.Poses[self:GetOwner()]
		local h = e and e.herse
		local posee = IsValid(h) and h:GetRepli() == 0
		self:SetPosee(posee)
		self:SetFinHerse(posee and e.finHerse or 0)
		self:SetFinPlots(e and e.plots and IsValid(e.plots[1]) and e.finPlots or 0)
	end

	function SWEP:Think()
		if (self.KvnEtatT or 0) > CurTime() then return end
		self.KvnEtatT = CurTime() + 0.25
		self:MajEtat()
	end



	function SWEP:OnRemove()
		local ply = self:GetOwner()
		local H = HS()
		if not (IsValid(ply) and H and H.ToutReplier) then return end
		if ply:Alive() and KvnPolice.EnServicePSIG and KvnPolice.EnServicePSIG(ply) then return end
		H.ToutReplier(ply)
	end
	return
end



function SWEP:MajEtat() end

local MX = KvnPolice and KvnPolice.Maille
local matrice = Matrix()
local ECHELLE_VUE = Vector(0.92, 0.66, 0.72)

local poseVue = CreateClientConVar("kvn_herse_pose", "0 0 0 0 0 0", false, false, "Décalage du boîtier de la herse en vue à la 1re personne")
local cache = {}
local function lirePose()
	local brut = poseVue:GetString()
	if cache.brut ~= brut then
		local n = {}
		for x in string.gmatch(brut, "[-%d%.]+") do n[#n + 1] = tonumber(x) or 0 end
		cache.brut, cache.p, cache.a = brut, Vector(n[1] or 0, n[2] or 0, n[3] or 0), Angle(n[4] or 0, n[5] or 0, n[6] or 0)
	end
	return cache.p, cache.a
end


local VUE_P, VUE_A = Vector(3.2, 0.3, 0), Angle(0, 0, 0)
local MONDE_P, MONDE_A = Vector(4, -2, 0), Angle(0, 0, 90)

local function dessinerBoitier(pos, ang, echelle)
	MX = MX or KvnPolice.Maille
	local P = KvnPolice.HerseMaillages and KvnPolice.HerseMaillages()
	if not (P and MX) then return end
	local B = HS().BOITIER

	local p = LocalToWorld(Vector(0, 0, -B.z / 2 * (echelle and echelle.z or 1)), angle_zero, pos, ang)
	matrice:Identity()
	matrice:SetTranslation(p)
	matrice:SetAngles(ang)
	if echelle then matrice:Scale(echelle) end
	MX.Dessiner(P.boitier, matrice, MX.Lumiere(pos, 0.5))
end


function SWEP:PreDrawViewModel(vm)
	render.SetBlend(0)
end

hook.Add("PreDrawPlayerHands", "KvnPolice_HerseMains", function(mains, vm, ply, arme)
	if IsValid(arme) and arme:GetClass() == "kvn_police_herse" then render.SetBlend(1) end
end)

function SWEP:PostDrawViewModel(vm)
	render.SetBlend(1)
	if self:GetPosee() then return end
	local id = vm:LookupBone("medkit_bone")
	local m = id and vm:GetBoneMatrix(id)
	if not m then return end
	local dp, da = lirePose()
	local p0, a0 = LocalToWorld(VUE_P, VUE_A, m:GetTranslation(), m:GetAngles())
	local pos, ang = LocalToWorld(dp, da, p0, a0)
	dessinerBoitier(pos, ang, ECHELLE_VUE)
end

function SWEP:DrawWorldModel()
	if self:GetPosee() then return end
	local ply = self:GetOwner()
	local pos, ang
	if IsValid(ply) then
		local id = ply:LookupAttachment("anim_attachment_RH")
		local att = id and id > 0 and ply:GetAttachment(id)
		if att then pos, ang = att.Pos, att.Ang end
	end
	if not pos then pos, ang = self:GetPos(), self:GetAngles() end
	local p, a = LocalToWorld(MONDE_P, MONDE_A, pos, ang)
	dessinerBoitier(p, a, ECHELLE_VUE)
end




local apercu = { t = 0 }
local VERT = Color(90, 230, 140, 200)
local ROUGE = Color(240, 80, 70, 200)
local BLANC = Color(255, 255, 255, 120)
local leve = Vector(0, 0, 1.5)

local function majApercu(ply)
	if apercu.t > CurTime() then return end
	apercu.t = CurTime() + 0.1

	local r1, r2, r3, _, r5, r6 = HS().Calcul(ply)
	if r1 then
		apercu.ok, apercu.raison, apercu.depart, apercu.pts, apercu.n = true, nil, r1, r3, #r3
	else
		apercu.ok, apercu.raison, apercu.depart, apercu.pts, apercu.n = false, r2, r3, r5, r6
	end
end

local function dessinerApercu()
	local ply = LocalPlayer()
	local arme = IsValid(ply) and ply:GetActiveWeapon()
	if not (IsValid(arme) and arme:GetClass() == "kvn_police_herse") then
		hook.Remove("PostDrawTranslucentRenderables", "KvnPolice_HerseApercu")
		return
	end
	if arme:GetPosee() or not ply:Alive() then return end
	majApercu(ply)
	local pts, n = apercu.pts, apercu.n or 0
	if not (apercu.depart and pts and n > 0) then return end
	local c = apercu.ok and VERT or ROUGE
	render.SetColorMaterial()
	local prec = apercu.depart + leve
	render.StartBeam(n + 1)
	render.AddBeam(prec, 3, 0, c)
	for i = 1, n do
		render.AddBeam(pts[i] + leve, 3, i, c)
	end
	render.EndBeam()

	local fin = pts[n] + leve
	local cote = Angle(0, ply:EyeAngles().y + 90, 0):Forward() * 9
	render.DrawBeam(fin - cote, fin + cote, 2, 0, 1, BLANC)
end

function SWEP:Deploy()
	if CLIENT and IsFirstTimePredicted() then
		hook.Add("PostDrawTranslucentRenderables", "KvnPolice_HerseApercu", function(prof, ciel)
			if prof or ciel then return end
			dessinerApercu()
		end)
	end
	return true
end



local function minutes(s)
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local hud = {}
local morceaux = { { "Clic G", "Jeter la herse" }, { "Clic D", "Plots" }, { "R", "Tout replier" } }

function SWEP:DrawHUD()
	local D = KvnPolice.Dessin
	if not D then return end

	if not (hook.GetTable().PostDrawTranslucentRenderables or {}).KvnPolice_HerseApercu then self:Deploy() end
	local k = D.k
	local t = D.ThemeDe and D.ThemeDe(LocalPlayer()) or D.T
	local cx = ScrW() / 2
	local y = ScrH() - 210 * k

	local posee = self:GetPosee()
	local rh = posee and math.floor(self:GetFinHerse() - CurTime()) or -1
	local rp = self:GetFinPlots() > 0 and math.floor(self:GetFinPlots() - CurTime()) or -1
	if hud.posee ~= posee or hud.rh ~= rh or hud.rp ~= rp or hud.raison ~= apercu.raison then
		hud.posee, hud.rh, hud.rp, hud.raison = posee, rh, rp, apercu.raison
		local etat = posee and ("Herse posée · se replie dans " .. minutes(rh)) or apercu.raison or "Herse prête"
		if rp >= 0 then etat = etat .. " · plots " .. minutes(rp) end
		hud.etat = etat
	end
	local etat = hud.etat
	local alerte = not self:GetPosee() and apercu.raison ~= nil
	D.TexteHaut(etat, "fort", 17, cx, y, alerte and D.ROUGE_CLAIR or t.texte, 1, 235)

	local y2 = y + 30 * k
	local h = 24
	local total = 0
	for _, m in ipairs(morceaux) do
		total = total + D.LargeurTouche(m[1], 13, h) + 6 * k + D.Largeur(m[2], "fort", 14) + 18 * k
	end
	local x = cx - total / 2
	for _, m in ipairs(morceaux) do
		x = x + D.Touche(m[1], x, y2, 13, h, 220) + 6 * k
		x = x + D.Texte(m[2], "fort", 14, x, y2 + 17 * k, t.texte, 0, 190) + 18 * k
	end
end

