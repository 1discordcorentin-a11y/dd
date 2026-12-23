-- oink.industries
-- lua source: addons/kvn_pompiers/lua/weapons/kvn_pompiers_extincteur.lua



AddCSLuaFile()

local O = KvnPompiers and KvnPompiers.Config and KvnPompiers.Config.Outils and KvnPompiers.Config.Outils.extincteur or {}

SWEP.PrintName = "Extincteur"
SWEP.Author = "KAVEN"
SWEP.Category = "KAVEN - Pompiers"
SWEP.Instructions = "Clic gauche : vider l'extincteur sur le feu."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModelFOV = O.fov or 62
SWEP.ViewModel = O.vue or "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = O.monde or "models/weapons/w_bugbait.mdl"
SWEP.UseHands = true
SWEP.HoldType = O.tenue or "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.KvnPompExtincteur = true
SWEP.KvnPompOutil = true


local FACTEURS = { petit = 1.6, moyen = 0.7, grand = 0.35 }
local points = { Vector(), Vector() }

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Jet")
	self:NetworkVar("Float", 0, "Charge")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then self:SetCharge(1) end
end

function SWEP:Deploy()
	self:SetJet(false)
	local O = KvnPompiers.Config.Outils.extincteur
	self.KvnPompAnimSuite = CurTime() + KvnPompiers.JouerVue(self, O.seq.sortie)
	self.KvnPompAnimProchaine = self:GetCharge() > 0 and O.seq.repos or O.seq.vide
	self.KvnPompEtatAnim = self:GetCharge() > 0 and "repos" or "vide"
	return true
end

function SWEP:Holster()
	self:SetJet(false)
	return true
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local E = KvnPompiers.Config.Extincteur
	local veut = owner:KeyDown(IN_ATTACK) and self:GetCharge() > 0 and not owner:InVehicle()
	if self:GetJet() ~= veut then self:SetJet(veut) end
	KvnPompiers.AnimerJet(self, veut, KvnPompiers.Config.Outils.extincteur.seq, self:GetCharge() <= 0)
	if not SERVER then return end
	local t = CurTime()
	local dt = math.min(t - (self.KvnPompT or t), 0.3)
	self.KvnPompT = t
	if veut then
		self:SetCharge(math.max(0, self:GetCharge() - dt / E.duree))
		self.KvnPompPas = (self.KvnPompPas or 0) + dt
		if self.KvnPompPas >= 0.1 then
			local pas = self.KvnPompPas
			self.KvnPompPas = 0
			local depart = owner:GetShootPos()
			local fin = depart + owner:GetAimVector() * E.portee
			local tr = util.TraceLine({ start = depart, endpos = fin, mask = MASK_SHOT_HULL, filter = owner })
			points[1]:Set(depart)
			points[2]:Set(tr.HitPos)
			KvnPompiers.Arroser(owner, points, 2, E.efficace * pas, 48, 1, FACTEURS)
		end
		if self:GetCharge() <= 0 then KvnPompiers.Indice(owner, "Extincteur vide : il se recharge près d'un fourgon") end
	end
end



if CLIENT then
	function SWEP:DrawWeaponSelection(x, y, w, h, a)
		if KvnPompiers.DessinerSelection then KvnPompiers.DessinerSelection("extincteur", x, y, w, h, a) end
	end




	local MAT = "particle/particle_smokegrenade"
	local SON = "ambient/gas/cannister_loop.wav"
	local PAR_SECONDE, DISTANCE = 45, 1500
	local emetteur
	local sons = setmetatable({}, { __mode = "k" })
	local reste = 0


	local function buse(ply, aim)
		if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
			local a = ply:EyeAngles()
			return ply:EyePos() + a:Forward() * 26 + a:Right() * 7 - a:Up() * 9
		end
		local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
		local p = os and ply:GetBonePosition(os)
		return (p or ply:GetShootPos()) + aim * 14
	end

	local function couperSon(ply)
		local s = sons[ply]
		if s then s:FadeOut(0.25) sons[ply] = nil end
	end




	local candidats, prochainTri = {}, 0

	hook.Add("Think", "KvnPompiers_Extincteurs", function()
		local oeil = EyePos()
		local dt = RealFrameTime()
		local actifs = 0
		local maintenant = RealTime()
		if maintenant >= prochainTri then
			prochainTri = maintenant + 0.25
			for i = #candidats, 1, -1 do candidats[i] = nil end
			for _, ply in player.Iterator() do
				local w = ply:GetActiveWeapon()
				if (IsValid(w) and w.KvnPompExtincteur) or sons[ply] then candidats[#candidats + 1] = ply end
			end
		end
		for _, ply in ipairs(candidats) do
			if not IsValid(ply) then continue end
			local w = ply:GetActiveWeapon()
			local jet = IsValid(w) and w.KvnPompExtincteur and w:GetJet() and ply:Alive()
				and ply:GetPos():DistToSqr(oeil) < DISTANCE * DISTANCE
			if jet then
				actifs = actifs + 1
				if not sons[ply] then
					local s = CreateSound(ply, SON)
					s:PlayEx(0.35, 125)
					sons[ply] = s
				end
				emetteur = emetteur or ParticleEmitter(oeil)
				local aim = ply:GetAimVector()
				local depart = buse(ply, aim)
				reste = reste + dt * PAR_SECONDE
				while reste >= 1 do
					reste = reste - 1
					local p = emetteur:Add(MAT, depart)
					if p then
						local v = (aim + VectorRand() * 0.09):GetNormalized() * math.Rand(380, 520)
						p:SetVelocity(v + ply:GetVelocity() * 0.6)
						p:SetAirResistance(260)
						p:SetGravity(Vector(0, 0, -25))
						p:SetDieTime(math.Rand(0.7, 1.1))
						p:SetStartAlpha(150)
						p:SetEndAlpha(0)
						p:SetStartSize(math.Rand(2, 4))
						p:SetEndSize(math.Rand(26, 40))
						p:SetRoll(math.Rand(0, 360))
						p:SetRollDelta(math.Rand(-1.5, 1.5))
						local g = math.random(230, 250)
						p:SetColor(g, g, g)
						p:SetLighting(true)
					end
				end
			elseif sons[ply] then
				couperSon(ply)
			end
		end
		if actifs == 0 then
			reste = 0
			if emetteur and emetteur:GetNumActiveParticles() == 0 then emetteur:Finish() emetteur = nil end
		end
	end)
end

