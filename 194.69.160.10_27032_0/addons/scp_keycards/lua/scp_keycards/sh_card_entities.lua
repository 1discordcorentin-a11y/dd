-- oink.industries
-- lua source: addons/scp_keycards/lua/scp_keycards/sh_card_entities.lua
-- Entites physiques des cartes, independantes des SWEP portes par les joueurs.
local Cfg = SCPKC.Config
local base = {
	Type = "anim",
	Base = "base_gmodentity",
	Category = "SCP - Keycards",
	Author = "LockDown",
	Spawnable = false,
	AdminOnly = true,
}

if SERVER then
	-- Verifie un job DarkRP (number) a partir de constantes resolues au moment de l'usage.
	-- @return boolean
	local function IsAllowedJob(teamID, jobs)
		for _, name in ipairs(jobs) do
			if _G[name] == teamID then return true end
		end
		return false
	end

	-- Cree la carte (Entity) sur la surface visee par l'administrateur (Player).
	function base:SpawnFunction(ply, tr, class)
		if not self.Spawnable or not tr.Hit then return end
		local ent = ents.Create(class)
		if not IsValid(ent) then return end
		ent:SetPos(tr.HitPos + tr.HitNormal * 4)
		ent:Spawn()
		return ent
	end

	-- Initialise le modele, la physique et l'interaction E (aucun retour).
	function base:Initialize()
		if not self.CardWeapon then self:Remove() return end
		self:SetModel(Cfg.Model)
		self:SetSkin(self.CardSkin)
		self:PhysicsInit(SOLID_VPHYSICS)
		if not IsValid(self:GetPhysicsObject()) then
			self:PhysicsInitBox(self:OBBMins(), self:OBBMaxs())
		end
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetCollisionGroup(COLLISION_GROUP_NONE)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
	end

	-- Retablit la carte apres le delai, en conservant sa position et sa physique.
	function base:Think()
		if self.RespawnAt and os.time() >= self.RespawnAt then
			self:SetNoDraw(false)
			self:SetNotSolid(false)
			local phys = self:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableMotion(self.CardWasMoveable == true)
				if self.CardWasMoveable then phys:Wake() end
			end
			self.CardWasMoveable = nil
			self.RespawnAt = nil
			self.Claimed = nil
		end
		self:NextThink(CurTime() + 1)
		return true
	end

	-- Remet le SWEP au joueur autorise (Player), puis rend la carte indisponible.
	function base:Use(ply)
		if self.Claimed or not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
		local cfg = Cfg.MapCards
		if not IsAllowedJob(ply:Team(), cfg.AllowedJobs) then return end

		for _, weapon in ipairs(ply:GetWeapons()) do
			local meta = weapon.SCPKC
			if weapon:GetClass() == self.CardWeapon or (meta and meta.Omni)
				or (self.CardLevel and meta and isnumber(meta.Level) and meta.Level >= self.CardLevel) then
				ply:ChatPrint("Vous avez déjà une carte identique ou supérieure.")
				return
			end
		end

		local minimum = self.CardLevel and cfg.MinimumIT[self.CardLevel] or 0
		if minimum > 0 then
			local count = 0
			for _, online in ipairs(player.GetAll()) do
				if IsAllowedJob(online:Team(), cfg.ITJobs) then count = count + 1 end
			end
			if count < minimum then
				ply:ChatPrint(string.format("Vous ne pouvez pas prendre cette carte. IT connectés : %d/%d requis.", count, minimum))
				return
			end
		end

		self.Claimed = true
		ply:Give(self.CardWeapon, true)
		if not ply:HasWeapon(self.CardWeapon) then
			self.Claimed = nil
			return
		end
		sound.Play("items/itempickup.wav", self:GetPos())
		self.RespawnAt = os.time() + cfg.RespawnDelay
		self:SetNoDraw(true)
		self:SetNotSolid(true)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			self.CardWasMoveable = phys:IsMoveable()
			phys:EnableMotion(false)
		end
	end
else
	-- Affiche le modele physique (aucun retour).
	function base:Draw()
		self:DrawModel()
	end
end

scripted_ents.Register(base, "scpkc_card_base")

-- Enregistre une entite pour le SWEP (string), son libelle, son skin et son niveau optionnel.
-- @return nil
local function RegisterCard(weapon, name, skin, level)
	local class = string.Replace(weapon, "weapon_scpkc_", "scpkc_card_")
	scripted_ents.Register({
		Type = "anim",
		Base = "scpkc_card_base",
		PrintName = name,
		Category = "SCP - Keycards",
		Author = "LockDown",
		Spawnable = true,
		AdminOnly = true,
		CardWeapon = weapon,
		CardSkin = skin,
		CardLevel = level,
	}, class)
end

for level = 0, 5 do
	RegisterCard("weapon_scpkc_lvl" .. level, "Keycard LVL " .. level, level, level)
end
RegisterCard("weapon_scpkc_omni", "Keycard Omni", 6, Cfg.MaxLevel)
for _, accred in ipairs(SCPKC.Accreds) do
	RegisterCard(accred.class, "Keycard " .. accred.name, accred.skin)
end

