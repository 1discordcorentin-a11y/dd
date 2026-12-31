-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_bagged_item/cl_init.lua
include('shared.lua')

net.Receive("PBankRB_EntGrabbedBy", function()
 	local Player, Entity, Cache = net.ReadEntity(), net.ReadEntity(), net.ReadString() 
	
	Entity.CarriedBy = Player
	if Cache != "" and Cache then
		Entity.Weapon = Cache
	end
end)

function ENT:Draw()
	local owner = self.CarriedBy
	
	if !IsValid(owner) then self:DrawModel() return end
	if owner == LocalPlayer() then return end
	
	local boneindex = owner:LookupBone("ValveBiped.Bip01_Spine")
	if boneindex then
		local pos, ang = owner:GetBonePosition(boneindex)
		if pos and pos ~= owner:GetPos() then	

			if self.Weapon then
			    ang:RotateAroundAxis(ang:Right(),-45)
			    ang:RotateAroundAxis(ang:Up(),0)
			    ang:RotateAroundAxis(ang:Forward(),90)
				
			    self.Entity:SetPos(pos + ang:Right()*-5 + ang:Up()*2.5 + ang:Forward()*5 )	
            else
			    ang:RotateAroundAxis(ang:Right(),45)
				ang:RotateAroundAxis(ang:Forward(),90)
				self:SetModelScale(0.85,0)

			    self.Entity:SetPos(pos + ang:Right()*6 + ang:Up()*7 + ang:Forward()*5)		
            end			
					
			self.Entity:SetAngles(ang)
		end
    end
	self.Entity:DrawModel()
end

function ENT:DrawHUD(x, y)
	draw.SimpleTextOutlined(self:GetItemName(), "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
	if self:GetAmount() > 0 then
		draw.SimpleTextOutlined(PD_FormatMoney(self:GetAmount()), "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
	end
end
