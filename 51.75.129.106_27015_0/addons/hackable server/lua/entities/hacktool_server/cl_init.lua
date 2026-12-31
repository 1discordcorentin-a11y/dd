-- oink.industries
-- lua source: addons/hackable server/lua/entities/hacktool_server/cl_init.lua
include("sh_init.lua")

hook.Add("CanTool","HacktoolServerRemove", function(ply, tr, tool)
	if tool == "remover" and IsValid( tr.Entity ) and tr.Entity:GetClass() == "hacktool_server" then
		if not ply:IsSuperAdmin() then
			return false
		end
	end
end)

local doorModel = "models/enities/hacktool/hacktool_serv_door.mdl"
local models = {
	inside = "models/enities/hacktool/hacktool_serv_in.mdl",
	clip = doorModel,
	room = "models/enities/hacktool/hacktool_serv_box.mdl"
}

-- Chaque modèle client peut disparaître indépendamment des deux autres.
local function ensureModels(self)
	if IsValid(self.clip) and IsValid(self.inside) and IsValid(self.room) then return end
	if (self.nextModelRetry or 0) > CurTime() then return end
	self.nextModelRetry = CurTime() + 1
	for key, path in pairs(models) do
		if not IsValid(self[key]) then
			local model = ClientsideModel(path)
			if IsValid(model) then
				model:SetNoDraw(true)
				if key == "clip" then
					model:SetRenderMode(RENDERMODE_TRANSALPHA)
					model:ResetSequence(self:GetIsOpen() and "open" or "close")
					model:SetCycle(0)
				end
				self[key] = model
			end
		end
	end
	if IsValid(self.clip) and IsValid(self.inside) and IsValid(self.room) then
		self.nextModelRetry = nil
	end
end

function ENT:Think()
	ensureModels(self)
	if IsValid(self.clip) then
		if (self.clip:GetSequenceName(self.clip:GetSequence()) == "open") ~= self:GetIsOpen() then
			self:ChageSequence(self:GetIsOpen() and "open" or "close")
		else
			self.clip:FrameAdvance()
		end
	end
	if self:GetAlert() and (SysTime() > (self.nextBeep or 0)) then
		self.nextBeep = SysTime() + 2.42
		self:EmitSound("npc/attack_helicopter/aheli_megabomb_siren1.wav", 100, 133, 1, CHAN_AUTO)
	end
	if self:GetAlert() then
		local dlight = DynamicLight( self:EntIndex() )
		if dlight then
			dlight.pos = self:LocalToWorld(Vector(0,50,80))
			dlight.r = 255
			dlight.g = 0
			dlight.b = 0
			dlight.brightness = 5
			dlight.Size = 100
			dlight.Decay = 1
			dlight.style = 11
			dlight.DieTime = CurTime()+1
		end		
	end
end

function ENT:ChageSequence(seq)
	self.clip:ResetSequence(seq)
	self.clip:SetCycle(0)
end

function ENT:Initialize()
	self:SetModel(doorModel)
	ensureModels(self)
end

function ENT:OnRemove()
	for key in pairs(models) do
		if IsValid(self[key]) then self[key]:Remove() end
		self[key] = nil
	end
end

local colorWhite = Color(255,0,0,0)
function ENT:DrawClip()
	render.SetColorMaterial()

	local V1,V2,V3,V4 = Vector(-13,-1.6,0),Vector(13,-1.6,0),Vector(13,-1.6,78),Vector(-13,-1.6,78)
	render.DrawQuad(self:LocalToWorld(V1),self:LocalToWorld(V2),self:LocalToWorld(V3),self:LocalToWorld(V4), colorWhite)
end


function ENT:DrawInside()
	local flashLight = LocalPlayer():FlashlightIsOn()
		self.room:SetAngles(self:GetAngles())
		self.room:SetPos(self:GetPos())

		self.inside:SetPos(self:GetPos())
		self.inside:SetAngles(self:GetAngles())

		self.room:DrawModel()
		self.inside:DrawModel()

		if flashLight then
			render.PushFlashlightMode(true)
			self.room:DrawModel()
			self.inside:DrawModel()
			render.PopFlashlightMode()
		end

end

local matGreen = "models/hacktool/hacktool_serv_inside"
local matRed = "models/hacktool/hacktool_serv_inside_red"


function ENT:Draw()
	if not IsValid(self.clip) then return end
	if IsValid(self.inside) and IsValid(self.room) and halo.RenderedEntity() ~= self then
		self.inside:SetMaterial(self:GetAlert() and matRed or matGreen)

		render.SetStencilWriteMask( 0xFF )
		render.SetStencilTestMask( 0xFF )
		render.SetStencilReferenceValue( 1 )
		render.SetStencilCompareFunction( STENCIL_ALWAYS )
		render.SetStencilPassOperation( STENCIL_KEEP )
		render.SetStencilFailOperation( STENCIL_KEEP )
		render.SetStencilZFailOperation( STENCIL_KEEP )
		render.ClearStencil()
		render.SetStencilEnable( true )
			render.SetStencilCompareFunction( STENCIL_ALWAYS )
			render.SetStencilPassOperation( STENCIL_REPLACE )

			self:DrawClip()

			render.SetStencilPassOperation( STENCIL_KEEP )
			render.SetStencilCompareFunction( STENCIL_EQUAL )

			render.ClearBuffersObeyStencil(255,0,0,255, true)

			render.OverrideDepthEnable( true, true )

			self:DrawInside()
			self:DrawClip()
			render.OverrideDepthEnable( false )
		render.SetStencilEnable( false )
		render.ClearStencil()
	end

	self.clip:SetPos(self:GetPos())
	self.clip:SetAngles(self:GetAngles())
	self.clip:DrawModel()

end
