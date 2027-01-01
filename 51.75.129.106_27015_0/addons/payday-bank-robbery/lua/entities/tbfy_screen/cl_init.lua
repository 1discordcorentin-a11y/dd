-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_screen/cl_init.lua
include('shared.lua')

net.Receive("PBankRB_toggle_tv", function()
	local Entity = net.ReadEntity()
	
	if Entity.TVOn then
		Entity.TVOn = false
	else
		Entity.TVOn = true
	end
end)

function ENT:Initialize()
	self.RTID = "tbfy_" .. self:EntIndex()
	self.RT = GetRenderTarget(self.RTID, 512, 512, false)
	self.RTMat = CreateMaterial(self.RTID, "UnlitGeneric",{
		['$basetexture'] = self.RT,
		['$ignorez'] = 0,
		['$vertexcolor'] = 1,
		['$nolod'] = 1,
	})
	self.NextPreRender = 0
	self.DrawScreen = false
	self.TVOn = true
end

local DrawLP = false
hook.Add("ShouldDrawLocalPlayer", "tbfy_ShouldDrawLP", function()
	if DrawLP then
		return DrawLP
	end
end)

local TBFY_PreRenderCD = CurTime()
hook.Add("PreRender", "tbfy_camera_prerender", function()
	local CTime = CurTime()
	if TBFY_PreRenderCD < CTime then
		TBFY_PreRenderCD = CTime + 0.1
		local Player = LocalPlayer()
		
		for k, v in pairs(ents.FindByClass("tbfy_screen")) do
			local Distance = Player:GetPos():Distance(v:GetPos())
			if Distance < PDRobberyConfig.CamDrawRange then
				v.DrawScreen = true
				if v.NextPreRender < CTime then
					v.NextPreRender = CurTime() + (PDRobberyConfig.CamRefreshRate or 0.2)		
					if !v:GetCamBroken() then
						local RT = render.GetRenderTarget()
						local OldW, OldH = ScrW(), ScrH()
						render.SetRenderTarget(v.RT)
						render.SetViewPort(0, 0, 512, 512)

						local Cam = v:GetCamera()
						if IsValid(Cam) then
							local LensPos,LensAng = Cam:GetBonePosition(3)
							Cam:SetNoDraw(true)
							cam.Start2D()
								DrawLP = true
								render.OverrideAlphaWriteEnable(true, true)
								render.RenderView( {
									origin = LensPos,
									angles = LensAng,
									x = 0,
									y = 0,
									w = ScrW(),
									h = ScrH(),
									fov = 60,
								})
								DrawLP = false
							cam.End2D()
							Cam:SetNoDraw(false)
						end

						render.SetRenderTarget(RT)
						render.SetViewPort(0, 0, OldW, OldH)
					end
				end	
			else
				v.DrawScreen = false
			end
		end
	end
end)

local OfflineScreen = Material("tobadforyou/tbfy_offline.png")
local ScreenTbl = {
["models/props_c17/tv_monitor01.mdl"] = {W = 437, H = 312, Pos = Vector(5.5,5.3,5.8), Ang = Angle(90,90,90), StatusPos = Vector(5.5,-2,2), StatusAng = Angle(0,90,90), TextPos = Vector(5.5,-9.3,6.4)},
["models/props_lab/monitor01b.mdl"] = {W = 274, H = 285, Pos = Vector(6.5,3.5,5.2), Ang = Angle(90,90,90), StatusPos = Vector(6.5,-1.5,1.5), StatusAng = Angle(0,90,90), TextPos = Vector(6.4,-6,5.8)},
["models/props/cs_office/computer_monitor.mdl"] = {W = 630, H = 487, Pos = Vector(3.3,10.5,25), Ang = Angle(90,90,90), StatusPos = Vector(3.3,0,18), StatusAng = Angle(0,90,90), TextPos = Vector(3.3,-10.7,25.3)},
["models/props/cs_office/tv_plasma.mdl"] = {W = 1708, H = 992, Pos = Vector(6.1,28,35.3), Ang = Angle(90,90,90), StatusPos = Vector(6.1,0,20), StatusAng = Angle(0,90,90), TextPos = Vector(6,-28.2,35.8)},
["models/props_lab/monitor01a.mdl"] = {W = 570, H = 465, Pos = Vector(11.8,9.4,11.5), Ang = Angle(86,0,0), StatusPos = Vector(12.5,0,5), StatusAng = Angle(0,90,90), TextPos = Vector(11.8,-9.7,11.8)},
["models/props_wasteland/controlroom_monitor001b.mdl"] = {W = 675, H = 555, Pos = Vector(16.5,12,2), Ang = Angle(103,0,0), StatusPos = Vector(15,0,-5), StatusAng = Angle(0,90,90), TextPos = Vector(16.5,-10.2,1.5)},
}
function ENT:Draw()	
	self:DrawModel()

	if self.DrawScreen then
		local STbl = ScreenTbl[self:GetModel()]
		if STbl then
			if self.TVOn then
				cam.Start3D2D(self:LocalToWorld(STbl.Pos), self:LocalToWorldAngles(STbl.Ang), 0.033)
					surface.SetDrawColor(255, 255, 255)
					if self:GetCamBroken() then
						surface.SetMaterial(OfflineScreen)
					else
						self.RTMat:SetTexture('$basetexture', self.RT)
						surface.SetMaterial(self.RTMat)
					end
					surface.DrawTexturedRect(0,0,STbl.H, STbl.W)
				cam.End3D2D()
			else			
				cam.Start3D2D(self:LocalToWorld(STbl.StatusPos), self:LocalToWorldAngles(STbl.StatusAng), 0.1)	
					draw.SimpleText("Press ALT+E to turn on", 'Drill_Text', 5,5, Color(255,255,255,255), 1, 1);
				cam.End3D2D();
			end
		end
	end
end

