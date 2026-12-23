-- oink.industries
-- lua source: addons/kvn_pompiers/lua/weapons/kvn_pompiers_hache.lua




AddCSLuaFile()

local O = KvnPompiers and KvnPompiers.Config and KvnPompiers.Config.Outils and KvnPompiers.Config.Outils.hache or {}

SWEP.PrintName = "Hache"
SWEP.Author = "KAVEN"
SWEP.Category = "KAVEN - Pompiers"
SWEP.Instructions = "Clic gauche sur une porte verrouillée, devant un feu."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModelFOV = O.fov or 62
SWEP.ViewModel = O.vue or "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = O.monde or "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true
SWEP.HoldType = O.tenue or "melee2"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.KvnPompOutil = true

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	local O = KvnPompiers.Config.Outils.hache
	self.KvnPompRepos = CurTime() + KvnPompiers.JouerVue(self, O.seq.sortie)
	return true
end

function SWEP:Think()
	if self.KvnPompRepos and CurTime() >= self.KvnPompRepos then
		self.KvnPompRepos = nil
		KvnPompiers.JouerVue(self, KvnPompiers.Config.Outils.hache.seq.repos)
	end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end


local function feuPres(pos, rayon)
	for _, I in pairs(KvnPompiers.Incidents or {}) do

		if I.etat == "actif" and I.genre == "batiment" then
			for _, f in ipairs(I.foyers) do
				if f.i > 0 and f.pos:DistToSqr(pos) <= rayon * rayon then return true end
			end
		end
	end
	return false
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local H = KvnPompiers.Config.Hache
	self:SetNextPrimaryFire(CurTime() + H.cadence)
	owner:SetAnimation(PLAYER_ATTACK1)

	local coups = KvnPompiers.Config.Outils.hache.seq.coups
	self.KvnPompCoup = (self.KvnPompCoup or 0) % #coups + 1
	self.KvnPompRepos = CurTime() + KvnPompiers.JouerVue(self, coups[self.KvnPompCoup])
	if not SERVER then return end
	owner:LagCompensation(true)
	local depart = owner:GetShootPos()
	local tr = util.TraceLine({ start = depart, endpos = depart + owner:GetAimVector() * H.portee, filter = owner, mask = MASK_SHOT_HULL })
	owner:LagCompensation(false)
	local porte = tr.Entity
	if not tr.Hit then
		self:EmitSound("weapons/iceaxe/iceaxe_swing1.wav", 60, math.random(95, 105), 0.6)
		return
	end
	if not (IsValid(porte) and porte.isDoor and porte:isDoor()) then
		self:EmitSound("physics/wood/wood_plank_impact_hard" .. math.random(1, 5) .. ".wav", 70, math.random(95, 105), 0.7)
		return
	end
	self:EmitSound("physics/wood/wood_box_impact_hard" .. math.random(1, 3) .. ".wav", 75, math.random(90, 100))
	if not porte:isLocked() then return end

	if not owner.KvnPompService then return KvnPompiers.Indice(owner, "Seul un pompier en service force une porte") end
	if not feuPres(tr.HitPos, H.rayonFeu) then
		KvnPompiers.Indice(owner, "Aucun feu derrière cette porte")
		return
	end

	local cle = porte:EntIndex()
	local c = owner.KvnPompCoups
	if not c or c.porte ~= cle or CurTime() - c.t > 6 then
		c = { porte = cle, n = 0 }
		owner.KvnPompCoups = c
	end
	c.n, c.t = c.n + 1, CurTime()
	if c.n < H.coups then
		KvnPompiers.Indice(owner, "Encore " .. (H.coups - c.n) .. " coup" .. (H.coups - c.n > 1 and "s" or ""))
		return
	end
	owner.KvnPompCoups = nil
	porte:keysUnLock()
	porte:Fire("open", "", 0)
	porte:EmitSound("physics/wood/wood_crate_break" .. math.random(1, 5) .. ".wav", 80, 100)
	KvnPompiers.Indice(owner, "Porte forcée")
end

if CLIENT then
	function SWEP:DrawWeaponSelection(x, y, w, h, a)
		if KvnPompiers.DessinerSelection then KvnPompiers.DessinerSelection("hache", x, y, w, h, a) end
	end
end

