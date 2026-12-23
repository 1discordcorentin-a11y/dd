-- oink.industries
-- lua source: addons/kvn_bateaux/lua/entities/kvn_bateau_police.lua












AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "gtav_dinghy"
ENT.PrintName = "Semi-rigide de la police"
ENT.Author = "KAVEN"
ENT.Spawnable = false
ENT.AdminOnly = true



local ETAT = "kvn_gyro"

function ENT:KvnGyro()
	return self:GetNW2Int(ETAT, 0)
end

if SERVER then


	function ENT:OnSeatInput(seatIndex, action, pressed)
		if seatIndex > 1 then return end
		if action == "horn" then
			self:SetIsHonking(pressed)
		elseif action == "siren" and pressed then
			self:SetNW2Int(ETAT, (self:KvnGyro() + 1) % 3)
		end
	end

	function ENT:KvnPoserGyro(etat)
		self:SetNW2Int(ETAT, math.Clamp(math.floor(tonumber(etat) or 0), 0, 2))
	end
end

if CLIENT then
	local BaseClass = baseclass.Get("gtav_dinghy")

	local BLEU = Color(30, 70, 255, 255)
	local CYCLE = 0.8
	local DUREE = 0.3


	local FEUX = {
		{ pos = Vector(-122, 14, 110), debut = 0 },
		{ pos = Vector(-122, -14, 110), debut = 0.5 },
	}
	local SIRENE = "svmod/siren/french_police.wav"

	local function volume()
		local C = Glide.Config
		return (C and isfunction(C.GetVolume)) and (tonumber(C.GetVolume("hornVolume")) or 1) or 1
	end



	function ENT:OnUpdateSounds()
		BaseClass.OnUpdateSounds(self)
		local sons = self.sounds
		if not istable(sons) then return end
		if self:KvnGyro() == 2 then
			if not sons.siren then
				self:CreateLoopingSound("siren", SIRENE, 90, self):PlayEx(0.9 * volume(), 100)
			end
		elseif sons.siren then
			sons.siren:Stop()
			sons.siren = nil
		end
	end


	function ENT:OnUpdateMisc()
		BaseClass.OnUpdateMisc(self)
		if self:KvnGyro() < 1 then return end
		local t = (CurTime() % CYCLE) / CYCLE
		local allume = false
		for _, f in ipairs(FEUX) do
			if t >= f.debut and t < f.debut + DUREE then
				Glide.DrawLightSprite(self:LocalToWorld(f.pos), nil, 45, BLEU)
				allume = true
			end
		end
		if allume then Glide.DrawLight(self:LocalToWorld(FEUX[1].pos), BLEU, 220) end
	end
end

