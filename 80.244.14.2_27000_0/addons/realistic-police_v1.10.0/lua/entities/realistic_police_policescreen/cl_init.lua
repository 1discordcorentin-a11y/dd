-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/entities/realistic_police_policescreen/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/

include("shared.lua")

local function GetCameras()
    local TableEnt = {} 
    for k,v in pairs(ents.FindByClass("realistic_police_camera")) do 
        if not IsValid(v:CPPIGetOwner()) then 
            if IsValid(v) then 
                table.insert(TableEnt, v) 
            end   
        end 
    end 
    return TableEnt 
end 

function ENT:Draw()
    if IsValid(self) && IsEntity(self) then 
        self:DrawModel()   
        local pos = self:GetPos() + self:GetAngles():Forward() * 6.1 + self:GetAngles():Up() * 37 + self:GetAngles():Right() * 29 
        local ang = self:GetAngles()
        ang:RotateAroundAxis( ang:Up(), -90 )
        ang:RotateAroundAxis( ang:Right(), 180 )
        ang:RotateAroundAxis( ang:Forward(), 270 )

        cam.Start3D2D(pos, ang, 0.25)
            if self:GetPos():DistToSqr(LocalPlayer():GetPos()) < 250^2 then 
                local cameras = GetCameras()

                if self.CreateMaterialRPT == nil && self.RenderTarget == nil then 
                    self:CameraRender(cameras)
                end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523

                if istable(cameras) then 
                    if IsValid(cameras[self:GetNWInt("CameraId")]) then 
                        if not cameras[self:GetNWInt("CameraId")]:GetRptCam() then 
                            surface.SetDrawColor(Realistic_Police.Colors["white"])
                            surface.SetMaterial(self.CreateMaterialRPT) 
                            surface.DrawTexturedRect(0, 0, 227, 146) 
                        else 
                            draw.RoundedBox(0, 0, 0, 227, 146, Realistic_Police.Colors["black20"])
                            draw.DrawText(Realistic_Police.GetSentence("noSignal"), "rpt_font_19", 113.5, 53, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER)
                            draw.DrawText(Realistic_Police.GetSentence("connectionProblem"), "rpt_font_19", 113.5, 73, Realistic_Police.Colors["red"], TEXT_ALIGN_CENTER)
                        end 
                    end  
                end  
            else 
                if self.CreateMaterialRPT != nil && self.RenderTarget != nil then 
                    hook.Remove( "HUDPaint", "RPTCamera:Render"..self:EntIndex() ) 
                    self.CreateMaterialRPT = nil 
                    self.RenderTarget = nil
                end 
            end 
        cam.End3D2D()
    end 
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

function ENT:CameraRender(camera)
    self.RenderTarget = GetRenderTarget("rptcamera1"..self:EntIndex(), 500, 500, true)
    self.CreateMaterialRPT = CreateMaterial("rptcamera1"..self:EntIndex(), "UnlitGeneric", {["$basetexture"] = self.RenderTarget,})
    
    timer.Create("rptcamera1"..self:EntIndex(), Realistic_Police.CameraUpdateRate, 0, function()
        if not IsValid(self) then
            timer.Remove("rptcamera1"..self:EntIndex())
            return 
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523
        
        local cameraId = self:GetNWInt("CameraId")

        if not istable(camera) then return end 
        if not IsValid(self) then return end 
        if not isnumber(cameraId) then return end 
        if not IsValid(camera[cameraId]) then return end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ff2e56c03ac0379f5ba20b0eee5c3c51932f105e418d3b3b22798ac714529f5b

        RPTPlayerDraw = false 

        render.PushRenderTarget(self.RenderTarget) 
            cam.Start2D()
                render.OverrideAlphaWriteEnable( true, true )

                render.ClearDepth()
                render.Clear(0, 0, 0, 0)

                local ang = camera[cameraId]:GetAngles()
                ang:RotateAroundAxis(ang:Up(), -90) 
                local pos = camera[cameraId]:GetPos() + ang:Forward() * 25 + ang:Up() * 10 
            
                render.RenderView({
                    x = 0,
                    y = 0,
                    w = 1920,
                    h = 1080,
                    origin = pos,
                    angles = ang,
                    viewid = 2,
                    drawviewmodel = false,
                })

                render.OverrideAlphaWriteEnable(false)
            cam.End2D()
        render.PopRenderTarget()

        if IsValid(self) then 
            if self.RenderTarget != nil then 
                self.CreateMaterialRPT:SetTexture( '$basetexture', self.RenderTarget  )
            end 
        end 
        RPTPlayerDraw = false 
    end) 
end 

function ENT:Initialize()
    self:CameraRender()
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379546
 

