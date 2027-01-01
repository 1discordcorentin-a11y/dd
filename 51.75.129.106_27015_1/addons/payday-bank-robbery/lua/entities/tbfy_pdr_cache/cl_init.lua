-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_cache/cl_init.lua
include('shared.lua')

function ENT:Think()
	local Open, CacheTaken = self:GetUnlocked(), self:GetCacheTaken()
	if !CacheTaken then
		if !IsValid(self.Cache) then
			self.Cache = ClientsideModel(PDRobberyConfig.WeaponCacheModel, RENDERGROUP_OPAQUE);
			self.Cache:PhysicsInit(SOLID_NONE )
			self.Cache:SetMoveType(MOVETYPE_NONE)
			self.Cache:SetSolid(SOLID_NONE)
		else
			self.Cache:SetAngles(self.Entity:GetAngles())
			self.Cache:SetPos(self.Entity:GetPos() + self.Entity:GetUp()*-3)
			self.Cache:SetParent(self.Entity)	
		end		
	elseif IsValid(self.Cache) then
		self.Cache:Remove()
	end
	
	if Open then
		if !IsValid(self.CacheLID) then
			self.CacheLID = ClientsideModel("models/props_crates/supply_crate02_gib2.mdl", RENDERGROUP_OPAQUE);
			self.CacheLID:PhysicsInit(SOLID_NONE )
			self.CacheLID:SetMoveType(MOVETYPE_NONE)
			self.CacheLID:SetSolid(SOLID_NONE)			
		else
			local Ang = self.Entity:GetAngles()
			Ang:RotateAroundAxis(self:GetRight(), 135)
			
			self.CacheLID:SetAngles(Ang)
			self.CacheLID:SetPos(self.Entity:GetPos() + self.Entity:GetUp()*10.9 + self.Entity:GetForward()*-14.5)
			self.CacheLID:SetParent(self.Entity)	
		end
	elseif IsValid(self.CacheLID) then
		self.CacheLID:Remove()
	end
end

function ENT:Initialize ( )		
	self.Cache = ClientsideModel(PDRobberyConfig.WeaponCacheModel, RENDERGROUP_OPAQUE);
	self.Cache:PhysicsInit(SOLID_NONE)
	self.Cache:SetMoveType(MOVETYPE_NONE)
	self.Cache:SetSolid(SOLID_NONE)
end

function ENT:Draw()	
	self:DrawModel();
end

function ENT:OnRemove( )
    if (IsValid(self.Cache)) then
	    self.Cache:Remove()
    end
	if IsValid(self.CacheLID) then
		self.CacheLID:Remove()
	end	
end	

local LangTbl = PDRobberyConfig.Language[PDRobberyConfig.LanguageToUse]
function ENT:DrawHUD(x, y)
	if self:GetUnlocked() && !self:GetCacheTaken() then
		draw.SimpleTextOutlined(LangTbl.CacheWeapon, "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
	end
end

