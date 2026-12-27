-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/entities/realistic_police_screen/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

local function GetCameras(Players)
    local TableEnt = {} 
    for k,v in pairs(ents.FindByClass("realistic_police_camera")) do 
        if IsValid(v:CPPIGetOwner()) then 
            if v:CPPIGetOwner() == Players then 
                if IsValid(v) then 
                    table.insert(TableEnt, v) 
                end   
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

        cam.Start3D2D(pos, ang, 0.25)
            if self:GetPos():DistToSqr(LocalPlayer():GetPos()) < 250^2 then 
                if self.CreateMaterialRPT == nil && self.RenderTarget == nil then 
                    self:CameraRender()
                end     
                if IsValid(self:CPPIGetOwner()) && self:CPPIGetOwner():IsPlayer() then
                    local cameras = GetCameras(self:CPPIGetOwner())
                    if istable(cameras) then 
                        if IsValid(cameras[self:GetNWInt("CameraId")]) then 
                            if not cameras[self:GetNWInt("CameraId")]:GetRptCam() then 
                                surface.SetDrawColor(Realistic_Police.Colors["white"])
                                surface.SetMaterial( self.CreateMaterialRPT ) 
                                surface.DrawTexturedRect( 0, 0, 227, 146 ) 
                            else 
                                draw.RoundedBox(0, 0, 0, 227, 146, Realistic_Police.Colors["black20"])
                                draw.DrawText(Realistic_Police.GetSentence("noSignal"), "rpt_font_19", 113.5, 53, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER)
                                draw.DrawText(Realistic_Police.GetSentence("connectionProblem"), "rpt_font_19", 113.5, 73, Realistic_Police.Colors["red"], TEXT_ALIGN_CENTER)
                            end 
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

function ENT:CameraRender()
    self.RenderTarget = GetRenderTarget("rptcamera1"..self:EntIndex(), 500, 500, false)
    self.CreateMaterialRPT = CreateMaterial("rptcamera1"..self:EntIndex(), "UnlitGeneric", {["$basetexture"] = self.RenderTarget,})
    
    timer.Create("rptcamera1"..self:EntIndex(), Realistic_Police.CameraUpdateRate, 0, function()
        if not IsValid(self) then
            timer.Remove("rptcamera1"..self:EntIndex())
            return 
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873
        
        RPTPlayerDraw = true 
        render.PushRenderTarget( self.RenderTarget ) 
            render.ClearDepth()

            if IsValid(self:CPPIGetOwner()) && self:CPPIGetOwner():IsPlayer() then 
                local cameras = GetCameras(self:CPPIGetOwner())
                if istable(cameras) then 
                    if IsValid( cameras[self:GetNWInt("CameraId")] ) then 
                        local Angs = cameras[self:GetNWInt("CameraId")]:GetAngles()
                        Angs:RotateAroundAxis(Angs:Up(), -90) 

                        local pos = cameras[self:GetNWInt("CameraId")]:GetPos() + Angs:Forward() * 25 + Angs:Up() * 10 
                        
                        render.RenderView({
                            x = 0,
                            y = 0,
                            w = 1920,
                            h = 1080,
                            origin = pos,
                            angles = Angs,
                            viewid = 2,
                            drawviewmodel = false,
                        })
                    end 
                end 
            end 
        render.UpdateScreenEffectTexture()
        render.PopRenderTarget()
        if IsValid(self) then 
            if self.RenderTarget != nil then 
                self.CreateMaterialRPT:SetTexture( '$basetexture', self.RenderTarget)
            end 
        end 
        RPTPlayerDraw = false 
    end) 
end 

function ENT:Initialize()
    self:CameraRender()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

