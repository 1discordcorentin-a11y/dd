-- oink.industries
-- lua source: addons/gms_police/lua/entities/realistic_police_screen/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:Draw()
    if IsValid(self) && IsEntity(self) then 
        self:DrawModel()   
        -- SUNSET PERF 22/12/2026 : pose 3D2D calculee seulement a moins de 250 unites (rien n'est dessine
        -- au-dela), et liste des cameras gardee 0,5 s (ents.FindByClass a chaque image avant)
        if self:GetPos():DistToSqr(LocalPlayer():GetPos()) < 250^2 then 
            local pos = self:GetPos() + self:GetAngles():Forward() * 6.1 + self:GetAngles():Up() * 37 + self:GetAngles():Right() * 29 
            local ang = self:GetAngles()
            ang:RotateAroundAxis( ang:Up(), -90 )
            ang:RotateAroundAxis( ang:Right(), 180 )
            ang:RotateAroundAxis( ang:Forward(), 270 )

            cam.Start3D2D(pos, ang, 0.25)
                if self.CreateMaterialRPT == nil && self.RenderTarget == nil then 
                    self:CameraRender()
                end     
                if IsValid(self:CPPIGetOwner()) && self:CPPIGetOwner():IsPlayer() then
                    local cameras = self.tCamRPT
                    if cameras == nil or CurTime() >= self.fCamRPT then
                        cameras = GetCameras(self:CPPIGetOwner())
                        self.tCamRPT, self.fCamRPT = cameras, CurTime() + 0.5
                    end
                    if istable(cameras) then 
                        if IsValid(cameras[self:GetNWInt("CameraId")]) then 
                            if not cameras[self:GetNWInt("CameraId")]:GetRptCam() then 
                                surface.SetDrawColor(Realistic_Police.Colors["white"])
                                surface.SetMaterial( self.CreateMaterialRPT ) 
                                surface.DrawTexturedRect( 0, 0, 227, 146 ) 
                                self.fVuRPT = CurTime()
                                -- SUNSET 22/12/2026 : image plus vieille que la cadence normale (retour du regard) : rendu tout de suite
                                if CurTime() - (self.fImageRPT or 0) > Realistic_Police.CameraUpdateRate + 0.1 then
                                    timer.Adjust("rptcamera1"..self:EntIndex(), 0)
                                end
                            else 
                                draw.RoundedBox(0, 0, 0, 227, 146, Realistic_Police.Colors["black20"])
                                draw.DrawText(Realistic_Police.GetSentence("noSignal"), "rpt_font_19", 113.5, 53, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER)
                                draw.DrawText(Realistic_Police.GetSentence("connectionProblem"), "rpt_font_19", 113.5, 73, Realistic_Police.Colors["red"], TEXT_ALIGN_CENTER)
                            end 
                        end  
                    end 
                end 
            cam.End3D2D()
        elseif self.CreateMaterialRPT != nil && self.RenderTarget != nil then
            hook.Remove( "HUDPaint", "RPTCamera:Render"..self:EntIndex() )
            -- SUNSET PERF 24/09/2026 : le timer de rendu restait actif a vie (render.RenderView complet toutes les X s, meme loin de l'ecran)
            timer.Remove("rptcamera1"..self:EntIndex())
            self.CreateMaterialRPT = nil
            self.RenderTarget = nil
        end
    end 
end 

function ENT:CameraRender()
    self.RenderTarget = GetRenderTarget("rptcamera1"..self:EntIndex(), 500, 500, false)
    self.CreateMaterialRPT = CreateMaterial("rptcamera1"..self:EntIndex(), "UnlitGeneric", {["$basetexture"] = self.RenderTarget,})
    
    timer.Create("rptcamera1"..self:EntIndex(), Realistic_Police.CameraUpdateRate, 0, function()
        if not IsValid(self) then
            timer.Remove("rptcamera1"..self:EntIndex())
            return
        end

        -- SUNSET PERF 24/09/2026 : ENT:Draw n'est plus appele quand l'ecran sort du champ de vision ; on arrete donc aussi le rendu ici
        -- des que le joueur est a plus de 250 unites (meme seuil et meme remise a zero que dans ENT:Draw, qui relance le rendu au retour)
        local lp = LocalPlayer()
        if IsValid(lp) && self:GetPos():DistToSqr(lp:GetPos()) >= 250^2 then
            timer.Remove("rptcamera1"..self:EntIndex())
            if self.CreateMaterialRPT != nil && self.RenderTarget != nil then
                hook.Remove( "HUDPaint", "RPTCamera:Render"..self:EntIndex() )
                self.CreateMaterialRPT = nil
                self.RenderTarget = nil
            end
            return
        end

        -- SUNSET PERF 22/12/2026 : chaque passage redessine toute la scene (~1 image de plus d'un coup). Inutile
        -- si l'ecran n'a pas montre l'image de la camera depuis 0,5 s (dans le dos, hors de vue, camera cassee).
        if CurTime() - (self.fVuRPT or 0) > 0.5 then return end
        self.fImageRPT = CurTime()
        timer.Adjust("rptcamera1"..self:EntIndex(), Realistic_Police.CameraUpdateRate) -- cadence normale (voir ENT:Draw)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807
        
        RPTPlayerDraw = true 
        render.PushRenderTarget( self.RenderTarget ) 
            render.ClearDepth()

            if IsValid(self:CPPIGetOwner()) && self:CPPIGetOwner():IsPlayer() then 
                local cameras = GetCameras(self:CPPIGetOwner())
                if istable(cameras) then 
                    if IsValid( cameras[self:GetNWInt("CameraId")] ) then 
                        local Angs = cameras[self:GetNWInt("CameraId")]:GetAngles()
                        Angs:RotateAroundAxis(Angs:Up(), -90) 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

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

