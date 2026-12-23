-- oink.industries
-- lua source: addons/kvn_mort/lua/weapons/kvn_defibrillateur.lua













AddCSLuaFile()

local C = KvnMort.Config
local D = C.Defib
local SONS = C.DefibSons

SWEP.PrintName = "Défibrillateur"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Maintiens clic gauche sur un corps pour le relever."
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = D.vueModele
SWEP.WorldModel = D.mondeModele
SWEP.ViewModelFOV = D.vueFOV
SWEP.UseHands = D.mains
SWEP.HoldType = D.prise
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false
SWEP.KvnDefib = true


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons[C.Arme] = { "Défibrillateur", "DEF", "util" }

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ChargeT0")
	self:NetworkVar("Float", 1, "PretA")
	self:NetworkVar("Float", 2, "ChocT")
	self:NetworkVar("Entity", 0, "Cible")
	self:NetworkVar("Vector", 0, "ChocPos")
end


local function animer(w, s)
	if s == nil then return 0 end
	local ply = w:GetOwner()
	local vm = IsValid(ply) and ply:IsPlayer() and ply:GetViewModel() or nil
	if not IsValid(vm) then return 0 end
	local seq = isnumber(s) and vm:SelectWeightedSequence(s) or vm:LookupSequence(s)
	if not seq or seq < 0 then return 0 end
	vm:SendViewModelMatchingSequence(seq)
	return vm:SequenceDuration(seq)
end


local function charge(w)
	local t0 = w:GetChargeT0()
	if t0 <= 0 then return 0 end
	return math.Clamp((CurTime() - t0) / C.DureeCharge, 0, 1)
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	local duree = animer(self, D.sequences.sortir)

	if duree <= 0 then
		animer(self, D.sequences.repos)
	elseif SERVER then
		self.kvnReposA = CurTime() + duree
	end
	return true
end


function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:ShouldDropOnDie() return false end



if SERVER then

	function SWEP:Arreter()
		local cible = self:GetCible()
		if IsValid(cible) then KvnMort.LacherCorps(cible, self.kvnMedecin) end
		self:SetChargeT0(0)
		self:SetCible(NULL)
		self.kvnGeste = nil
	end



	function SWEP:Gestes(t, t0)
		if self.kvnGeste == "choc" then return end
		if (D.contact or 0) > 0 and t - t0 >= C.DureeCharge - D.contact then
			self.kvnGeste = "choc"
			local duree = animer(self, D.sequences.choc)
			self.kvnReposA = duree > 0 and t + duree or nil
		elseif D.sequences.charger and t >= (self.kvnGesteFin or 0) then
			self.kvnGeste = "charge"
			self.kvnGesteFin = t + math.max(0.25, animer(self, D.sequences.charger))
			self.kvnReposA = nil
		end
	end

	function SWEP:Choquer(ply, cible)
		local pos = KvnMort.PositionCorps(cible)
		pos.z = pos.z + 8
		local geste = self.kvnGeste
		local ok = KvnMort.Choc(ply, cible)
		self:Arreter()
		if not ok then
			animer(self, D.sequences.repos)
			self.kvnReposA = nil
			return
		end
		local t = CurTime()
		self:SetPretA(t + C.Recharge)
		self:SetChocPos(pos)
		self:SetChocT(t)

		self.kvnBloque = true
		ply:ViewPunch(Angle(-2.5, 0, 0))
		ply:SetAnimation(PLAYER_ATTACK1)
		if geste ~= "choc" then
			local duree = animer(self, D.sequences.choc)
			self.kvnReposA = duree > 0 and t + duree or nil
		end
	end

	function SWEP:Think()
		local ply = self:GetOwner()
		if not IsValid(ply) or not ply:IsPlayer() then return end
		local t = CurTime()
		if self.kvnReposA and t >= self.kvnReposA then
			self.kvnReposA = nil
			animer(self, D.sequences.repos)
		end
		if t < (self.kvnProchain or 0) then return end
		self.kvnProchain = t + 0.05
		local appui = ply:KeyDown(IN_ATTACK)
		if not appui then self.kvnBloque = nil end
		local t0 = self:GetChargeT0()
		if t0 > 0 then
			local cible = self:GetCible()



			if not appui or not KvnMort.EstMedecin(ply) or not KvnMort.EstATerre(cible) or not KvnMort.Vise(ply, cible)
				or cible:GetNW2Entity("kvn_mort_med") ~= ply then

				local geste = self.kvnGeste
				self:Arreter()
				if geste then
					animer(self, D.sequences.repos)
					self.kvnReposA = nil
				end
			elseif t - t0 >= C.DureeCharge then
				self:Choquer(ply, cible)
			else
				self:Gestes(t, t0)
			end
		elseif appui and not self.kvnBloque and t >= self:GetPretA() and KvnMort.EstMedecin(ply) then
			local cible = KvnMort.CibleMedecin(ply)
			if cible and KvnMort.PrendreCorps(ply, cible) then
				self.kvnMedecin = ply
				self:SetCible(cible)
				self:SetChargeT0(t)
				self.kvnGeste, self.kvnGesteFin = nil, 0
				self:Gestes(t, t)
			end
		end
	end

	function SWEP:Holster()
		if self:GetChargeT0() > 0 then self:Arreter() end
		self.kvnReposA = nil
		return true
	end

	function SWEP:OnRemove()
		local cible = self:GetCible()
		if IsValid(cible) then KvnMort.LacherCorps(cible, self.kvnMedecin) end
	end
	return
end



local CH = C.DefibCharge
local LUEUR = Material(CH.lueur)
local ARC = Material(CH.arc)
local TEINTE = Color(CH.couleur.r, CH.couleur.g, CH.couleur.b, 255)

local MAT = D.materiau and "!kvn_mort_defib_1" or nil
if D.materiau then CreateMaterial("kvn_mort_defib_1", "VertexLitGeneric", D.materiau) end


local attaches = { modele = nil }
local function pointsVue(vm)
	local m = vm:GetModel()
	if attaches.modele ~= m then
		attaches.modele = m
		for i, nom in ipairs(D.attaches or {}) do attaches[i] = vm:LookupAttachment(nom) end
	end
	return attaches[1], attaches[2]
end

local function lueur(pos, taille, a)
	TEINTE.a = a
	render.SetMaterial(LUEUR)
	render.DrawSprite(pos, taille, taille, TEINTE)
end


function SWEP:PreDrawViewModel(vm)
	if MAT then vm:SetSubMaterial(0, MAT) end
end

function SWEP:PostDrawViewModel(vm)
	if MAT then vm:SetSubMaterial() end
	local k = charge(self)
	local eclat = 1 - math.Clamp((CurTime() - self:GetChocT()) / 0.2, 0, 1)
	if k <= 0 and eclat <= 0 then return end
	local i1, i2 = pointsVue(vm)
	if not i1 or i1 <= 0 then return end
	local a1, a2 = vm:GetAttachment(i1), i2 and i2 > 0 and vm:GetAttachment(i2) or nil
	if not a1 then return end
	local scintille = 0.75 + 0.25 * math.sin(CurTime() * 40)
	local taille = 3 + 5 * k + 9 * eclat
	local a = math.min(255, 70 + 150 * k * scintille + 255 * eclat)
	lueur(a1.Pos, taille, a)
	if a2 then
		lueur(a2.Pos, taille, a)

		if k > 0.55 or eclat > 0 then
			TEINTE.a = eclat > 0 and 255 or 90 + 140 * (k - 0.55) / 0.45
			render.SetMaterial(ARC)
			local u = math.random()
			render.DrawBeam(a1.Pos, a2.Pos, 1.2 + 1.5 * k + 2 * eclat, u, u + 1, TEINTE)
		end
	end
end


function SWEP:DrawWorldModel(flags)
	if MAT and not self.kvnMat then
		self:SetSubMaterial(0, MAT)
		self.kvnMat = true
	end
	self:DrawModel(flags)
	local k = charge(self)
	if k <= 0 then return end
	local ply = self:GetOwner()
	local os_ = IsValid(ply) and ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local pos = os_ and ply:GetBonePosition(os_)
	if pos then lueur(pos, 6 + 8 * k, 80 + 150 * k * (0.75 + 0.25 * math.sin(CurTime() * 40))) end
end


function SWEP:CalcView(ply, pos, ang, fov)
	local k = charge(self)
	if k > 0 then
		local t, amp = CurTime(), CH.vibration * k * k
		ang.p = ang.p + (math.sin(t * 53) + math.sin(t * 37)) * 0.5 * amp
		ang.y = ang.y + math.sin(t * 47 + 1.3) * 0.5 * amp
	end
	return pos, ang, fov
end

function SWEP:GetViewModelPosition(pos, ang)
	local d = D.vueDecalage
	if d then pos = pos + ang:Right() * d.x + ang:Forward() * d.y + ang:Up() * d.z end
	local k = charge(self)
	if k > 0 then
		local t = CurTime()
		pos = pos + ang:Right() * (math.sin(t * 61) * 0.1 * k) + ang:Up() * (math.sin(t * 43 + 0.7) * 0.1 * k)
	end
	return pos, ang
end





local sonnants = {}

local function arreterSon(w)
	if w.kvnSon then
		w.kvnSon:FadeOut(0.12)
		w.kvnSon = nil
	end
	sonnants[w] = nil
end

local function effetChoc(w)
	local pos = w:GetChocPos()
	local sons = SONS.chocs
	sound.Play(sons[math.random(#sons)], pos, 75, math.random(96, 104), 1)
	if SONS.impact then sound.Play(SONS.impact, pos, 70, 100, 0.6) end
	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetNormal(vector_up)
	util.Effect("StunstickImpact", ed, true, true)

	local lum = DynamicLight(w:EntIndex())
	if lum then
		lum.pos = pos
		lum.r, lum.g, lum.b = CH.couleur.r, CH.couleur.g, CH.couleur.b
		lum.brightness = 3
		lum.size = 170
		lum.decay = 1400
		lum.dietime = CurTime() + 0.25
	end
end


local function lumiereCharge(w, p, moi, k)
	local lum = DynamicLight(w:EntIndex() + 60000)
	if not lum then return end
	local pos
	if moi and not p:ShouldDrawLocalPlayer() then
		pos = p:EyePos() + p:GetAimVector() * 18 - vector_up * 10
	else
		local os_ = p:LookupBone("ValveBiped.Bip01_R_Hand")
		pos = os_ and p:GetBonePosition(os_) or p:WorldSpaceCenter()
	end
	lum.pos = pos
	lum.r, lum.g, lum.b = CH.couleur.r, CH.couleur.g, CH.couleur.b
	lum.brightness = CH.lumiere * k
	lum.size = 50 + 70 * k
	lum.decay = 0
	lum.dietime = CurTime() + 0.12
end

local function suivre(w, p, moi)
	local maintenant = CurTime()
	local choc = w:GetChocT()
	if w.kvnVuChoc == nil then w.kvnVuChoc = choc end
	local vientDeChoquer = false
	if choc ~= w.kvnVuChoc then
		w.kvnVuChoc = choc
		if choc > 0 and maintenant - choc < 1 then
			effetChoc(w)
			vientDeChoquer = true
		end
	end
	local t0 = w:GetChargeT0()
	if t0 > 0 then
		lumiereCharge(w, p, moi, charge(w))
		if w.kvnVuT0 ~= t0 then

			w.kvnVuT0 = t0
			if w.kvnSon then w.kvnSon:Stop() end
			w.kvnSon = CreateSound(w, SONS.charge)
			if w.kvnSon then
				w.kvnSon:PlayEx(0.4, 75)
				w.kvnSon:ChangePitch(160, C.DureeCharge)
				w.kvnSon:ChangeVolume(0.85, C.DureeCharge)
				sonnants[w] = true
			end
		end
	elseif (w.kvnVuT0 or 0) > 0 then

		w.kvnVuT0 = 0
		arreterSon(w)
		if moi and not vientDeChoquer and SONS.perdu then p:EmitSound(SONS.perdu, 60, 100, 0.35) end
	end

	if moi then
		local pret = w:GetPretA()
		if pret > 0 and w.kvnPretVu ~= pret and maintenant >= pret then
			w.kvnPretVu = pret
			if maintenant - pret < 0.5 and SONS.pret then p:EmitSound(SONS.pret, 60, 100, 0.5) end
		end
	end
end

timer.Create("kvn_defib_effets", 0.05, 0, function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	for _, p in player.Iterator() do
		local w = p:GetActiveWeapon()
		if IsValid(w) and w.KvnDefib and not w:IsDormant() then suivre(w, p, p == moi) end
	end

	for w in pairs(sonnants) do
		if not IsValid(w) then
			sonnants[w] = nil
		else
			local proprio = w:GetOwner()
			if w:IsDormant() or not IsValid(proprio) or proprio:GetActiveWeapon() ~= w then
				w.kvnVuT0 = 0
				arreterSon(w)
			end
		end
	end
end)

function SWEP:OnRemove()
	arreterSon(self)
end

