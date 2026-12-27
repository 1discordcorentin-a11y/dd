-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d88b54814716.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_police/lua/","realistic_police/sh_rpt_materials.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police.Colors = Realistic_Police.Colors or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807

Realistic_Police.Colors["white"] = Color( 255, 255, 255 )
Realistic_Police.Colors["white250"] = Color( 255, 255, 255, 250 )
Realistic_Police.Colors["white240"] = Color( 255, 255, 255, 240 )
Realistic_Police.Colors["white200"] = Color( 255, 255, 255, 200 )
Realistic_Police.Colors["white150"] = Color( 255, 255, 255, 150 )
Realistic_Police.Colors["gray"] = Color( 230, 230, 230 )
Realistic_Police.Colors["gray240"] = Color( 240, 240, 240 )
Realistic_Police.Colors["gray220"] = Color( 220, 220, 220 )
Realistic_Police.Colors["gray200"] = Color( 240, 240, 240, 200 )
Realistic_Police.Colors["gray150"] = Color( 240, 240, 240, 150 )
Realistic_Police.Colors["gray100"] = Color( 100, 100, 100, 255 )
Realistic_Police.Colors["black"] = Color(0, 0, 0)
Realistic_Police.Colors["black240"] = Color(25, 28, 29, 240)
Realistic_Police.Colors["black100"] = Color(0, 0, 0, 100)
Realistic_Police.Colors["black49"] = Color(49, 49, 49, 240)
Realistic_Police.Colors["black25"] = Color(25, 28, 29)
Realistic_Police.Colors["black25200"] = Color(25, 28, 29, 200)
Realistic_Police.Colors["black25150"] = Color(25, 28, 29, 150)
Realistic_Police.Colors["black13"] = Color(13, 13, 13, 240)
Realistic_Police.Colors["black180"] = Color(0, 0, 0, 180)
Realistic_Police.Colors["black15"] = Color(13, 13, 15, 255)
Realistic_Police.Colors["black2510"] = Color(25, 28, 29, 10)
Realistic_Police.Colors["black49"] = Color(40, 40, 40, 240)
Realistic_Police.Colors["black49255"] = Color(40, 40, 40, 255)
Realistic_Police.Colors["black20"] = Color(20, 20, 20, 255)
Realistic_Police.Colors["black15200"] = Color(13, 13, 15, 200)
Realistic_Police.Colors["gray50"] = Color(50, 50, 50)
Realistic_Police.Colors["gray60"] = Color( 60, 60, 60, 255 ) 
Realistic_Police.Colors["gray60200"] = Color( 60, 60, 60, 255 ) 
Realistic_Police.Colors["green"] = Color(39, 174, 96, 240)
Realistic_Police.Colors["red"] = Color(232, 17, 35)
Realistic_Police.Colors["lightblue"] = Color(53,156,224)
Realistic_Police.Colors["darkblue"] = Color(34, 47, 62)
Realistic_Police.Colors["bluetool"] = Color(52, 73, 94) 
Realistic_Police.Colors["blue41200"] = Color(41, 128, 185, 200)
Realistic_Police.Colors["black41200"] = Color(41,42,53,200)
Realistic_Police.Colors["black41200"] = Color(41,42,53,200)
Realistic_Police.Colors["white240"] = Color(255,255,255,210)
Realistic_Police.Colors["black18220"] = Color(18, 30, 42, 220)

-- SUNSET PERF 17/12/2026 : images de la tablette chargees a la premiere utilisation et plus pendant
-- l'ecran de connexion (0,4 s, dont une image de 5 Mo). Realistic_Police.Colors["Material1"] marche comme avant.
local tImages = {
    ["Material1"] = { "rpt_trash.png" },
    ["Material2"] = { "rpt_background_v2.png", "smooth" },
    ["Material3"] = { "rpt_toolbar.png" },
    ["Material4"] = { "rpt_keybord.png" },
    ["Material5"] = { "rpt_camerahud.png" },
    ["Material6"] = { "rpt_turnoff.png" },
    ["Material7"] = { "rpt_bell.png" },
    ["Material8"] = { "rpt_resize.png" },
    ["Material9"] = { "rpt_logo_police.png" },
    ["Material10"] = { "rpt_tablette_background.png" },
}
if CLIENT then
    setmetatable(Realistic_Police.Colors, { __index = function(t, k)
        local tImage = tImages[k]
        if not tImage then return end
        local m = Material(tImage[1], tImage[2])
        rawset(t, k, m)
        return m
    end })
else
    for k, tImage in pairs(tImages) do Realistic_Police.Colors[k] = Material(tImage[1], tImage[2]) end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_police/lua/","realistic_police/shared/sh_functions.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/


--[[ Make sure sentence exist and also langage exist]]
function Realistic_Police.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(Realistic_Police.Language[Realistic_Police.Lang]) and Realistic_Police.Language[Realistic_Police.Lang][string] or "Lang Problem"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

    if istable(Realistic_Police.Language[Realistic_Police.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(Realistic_Police.Language["en"]) and isstring(Realistic_Police.Language["en"][sentence]) then
        result = Realistic_Police.Language["en"][sentence]
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

    return result
end
]=])
A("addons/gms_realistic_cardealer/lua/","darkrp_modules/rcd_job_module/sh_job_modules.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

TEAM_CARDEALER = DarkRP.createJob("Cardealer Job", {
    color = Color(158, 38, 228),
    model = {"models/player/odessa.mdl"},
    description = [[ Sell vehicle to other people ! ]],
    weapons = {},
    command = "cardealer",
    max = 1,
    salary = 20,
    admin = 0,
    vote = false,
    category = "Citizens",
    hasLicense = false
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

DarkRP.createCategory{
	name = "Cardealer Job", 
	categorises = "entities",
	startExpanded = true,
	color = Color(158, 38, 228),
	canSee = function(ply) return true end,
	sortOrder = 100,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

DarkRP.createEntity("Showcase", {
	ent = "rcd_showcase",
	model = "models/dimitri/kobralost/stand.mdl",
	price = 500,
	max = 2,
	cmd = "rcd_showcase",
	allowed = {TEAM_CARDEALER},
    category = "Cardealer Job",
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

DarkRP.createEntity("Printer", {
	ent = "rcd_printer",
	model = "models/dimitri/kobralost/printer.mdl",
	price = 500,
	max = 2,
	cmd = "rcd_printer",
	allowed = {TEAM_CARDEALER},
    category = "Cardealer Job",
})
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_3d2d_lib.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD = RCD or {}

RCD.JobButtons = RCD.JobButtons or {}
RCD.JobButtons.List = RCD.JobButtons.List or {}

RCD.ClientSideMenu = RCD.ClientSideMenu or {}
RCD.ClientSideMenu.ModelId = RCD.ClientSideMenu.ModelId or 0

function RCD.JobButtons:addView(posView, angView, idView, ndrawView, scaleView)
    if !self.List[idView] then
        self.List[idView] = {
            posView = posView,
            angView = angView,
            buttonsView = {},
            drawView = ndrawView,
            scaleView = scaleView or 0.07
        }
    else
        self.List[idView].posView = posView
        self.List[idView].angView = angView
        self.List[idView].ndrawView = ndrawView
        self.List[idView].scaleView = scaleView or 0.07
    end
end

function RCD.JobButtons:removeView(id)
    if !self.List[id] then return end
    for _, v in pairs(self.List[id].buttonsView or {}) do
        if v and v.Remove then
            v:Remove()
        end
    end
    self.List[id] = nil
    RCD.ClientSideMenu.ModelId = 0
end

function RCD.JobButtons:insertElement(id, button)
    table.insert(self.List[id].buttonsView, button)
end

function RCD.JobButtons:getXCursor(scaleView)
    return self.cursorPos and (self.cursorPos.x/scaleView) or 0
end

function RCD.JobButtons:getYCursor(scaleView)
    return self.cursorPos and (self.cursorPos.y/-scaleView) or 0
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

local meta = {
    SetPos = function(self, x, y)
        self.x = x
        self.y = y
    end,
    SetSize = function(self, w, h)
        self.w = w
        self.h = h
    end,
    GetPos = function(self)
        return self.x, self.y
    end,
    GetWide = function(self)
        return self.w
    end,
    GetTall = function(self)
        return self.h
    end,
    GetSize = function(self)
        return self.w, self.h
    end,
    SetIdView = function(self, id)
        self.RenderViewID = id
        RCD.JobButtons:insertElement(id, self)
    end,
    Remove = function(self)
        if self.OnRemove then
            self:OnRemove()
        end
        if self.ParentLayout then
            self:RemoveToLayout()
        end
        if self.Children then
            for k, v in pairs(self.Children) do
                if !v then continue end
                v:Remove()
            end
        end
        table.RemoveByValue(RCD.JobButtons.List[self.RenderViewID].buttonsView, self)
    end,
    IsCliked = function(self)
        if !self.PaintManual and self:IsHovered() then
            if input.IsMouseDown(MOUSE_LEFT) and !self.antiClick and !RCD.JobButtons.IsDragging then
                if isfunction(self.DoClick) then
                    RCD.JobButtons.IsDragging = self.DoClick(self) != true // If return true we don't block the next button
                    self.antiClick = true
                end
                return true
            elseif !input.IsMouseDown(MOUSE_LEFT) then
                self.antiClick = false
            end
        else
            return false
        end
    end,
    IsHovered = function(self)
        if RCD.JobButtons.List[self.RenderViewID] and RCD.JobButtons:getXCursor(RCD.JobButtons.List[self.RenderViewID].scaleView) > self.x and RCD.JobButtons:getXCursor(RCD.JobButtons.List[self.RenderViewID].scaleView) < self.x + self.w and RCD.JobButtons:getYCursor(RCD.JobButtons.List[self.RenderViewID].scaleView) > self.y and RCD.JobButtons:getYCursor(RCD.JobButtons.List[self.RenderViewID].scaleView) < self.y + self.h then
            return true
        else
            return false
        end
    end,
    RenderModel = function(self)
        if self.Model and IsValid(self.Model) then
            -- SUNSET PERF 22/12/2026 : rtSize = taille de la texture de rendu (4000x4000 par vehicule sinon, jamais
            -- liberee). La taille a l'ecran (w / h) ne change pas. Nom different : une texture garde sa 1re taille.
            local dModelPanelRT = GetRenderTarget("dModelPanelRT" .. self.customMaterial:GetName() .. (self.rtSize and ("_" .. self.rtSize) or ""), self.rtSize or self.w, self.rtSize or self.h)
            render.PushRenderTarget(dModelPanelRT)
                render.OverrideAlphaWriteEnable(true, true)
                render.ClearDepth()
                render.Clear(0, 0, 0, 0)

                local mn, mx = self.Model:GetRenderBounds()
                local size = 0
                size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                size = math.max(size, math.abs(mn.z) + math.abs(mx.z))

                local lookat = (mn + mx) * 0.5
                local campos = Vector(size, size, size)
                local move = (lookat-campos):Angle()

                cam.Start3D(campos + move:Forward() * -200, (lookat-campos):Angle(), self:GetFOV(), 0, 0, ScrW(), ScrH(), 5, 4096)
                    render.SuppressEngineLighting(true)
                    render.SetLightingOrigin(self.Model:GetPos())
                    render.ResetModelLighting(1, 1, 1)
                    self.ColorModel = self.Model:GetColor()
                    if self.ColorModel then
                        render.SetColorModulation(self.ColorModel.r/255, self.ColorModel.g/255, self.ColorModel.b/255)
                    end
                    render.SetBlend(1)
                    for i = 0, 6 do
                        if (col) then
                            render.SetModelLighting(i, 1, 1, 1)
                        end
                    end
                    self.Model:DrawModel()
                    render.SuppressEngineLighting(false)
                cam.End3D()
                render.OverrideAlphaWriteEnable(false)
            render.PopRenderTarget()
            self.customMaterial:SetTexture("$basetexture", dModelPanelRT:GetName())
            self.Updated = true
        end
    end,
    RenderChildren = function(self, draws)
        local base = ((self.y + self.marginTop) - (self.scrollValue * (self.canvasLenght - (self.h - self.marginTop - self.marginBot))))
        local first = (self.y + self.marginTop)
        local lastOffset = 0
        for k, v in pairs(self.childrenLayout) do
            if !v.startDragging then
                v.y = base
            end
            local x, y = self.x, math.max(v.y, self.y + self.marginTop)
            local w, h = self.w, math.max(0, math.min(v.h - (y-v.y), (self.h - self.marginBot) - (y - self.y)))
            if !RCD.JobButtons:IsHovered(x, y, w, h, v.RenderViewID) and !v.alwaysClick then
                v.antiClick = true
            end
            if draws and !v.startDragging then
                RCD.JobButtons:DrawStencil(function()
                    if v.y < self.y + self.h - self.marginBot and ((v.y + v.h) - (self.y  +self.marginTop)) >= 0 then
                        draw.RoundedBox(0, x, y, w, h, color_white)
                    end
                end,
                function()
                    v:Render3D()
                end)
            end
            if !v.line then
                base = base + v.h + self.spaceY + v.offsetLayoutY
                first = first + v.h + self.spaceY + v.offsetLayoutY
                lastOffset = v.offsetLayoutY
            end
        end
        first = (first - (self.y + self.marginTop) - self.spaceY - lastOffset)
        if true then
            self.scrollBar.h = (((self.h - self.marginTop - self.marginBot) / (first)) * (self.h - self.marginTop - self.marginBot))
            if self.scrollBar.h > (self.h - self.marginTop - self.marginBot) || self.scrollBar.h < 0 then
                self.scrollBar.h = 0.0001
                self.scrollValue = 0
            elseif self.startDown then
                self.scrollValue = 1
                self.scrollBar.y = self.y + self.marginTop + self.h - self.marginBot - self.scrollBar.h
            end
            self.scrollBar.y = math.Clamp(self.scrollBar.y, self.scrollBar.baseY, self.scrollBar.baseY + ((self.h - self.marginTop - self.marginBot) - self.scrollBar.h))
            self.scrollValue = (self.scrollBar.y - self.scrollBar.baseY) / ((self.h - self.marginTop - self.marginBot) - self.scrollBar.h)
            self.canvasLenght = first
        end
    end,
    Render3D = function(self)
        if isfunction(self.Paint) then self.Paint(self, self.w, self.h, self.x, self.y) end
        //self:IsHovered()
        if isfunction(self.Think) then self.Think(self) end
        if self.startAnimation then self:AnimThink() end
        if self.childrenLayout then
            self:RenderChildren(true)

            for k, v in pairs(self.childrenLayout) do
                if v.startDragging then
                    v:Render3D()
                end
            end
        elseif self.Model and self.customMaterial then
            surface.SetDrawColor(RCD.Colors["white"])
            surface.SetMaterial(self.customMaterial)
            surface.DrawTexturedRect(self.x, self.y, self.w, self.h)
        elseif self.openSizeX then
            if self.OpenBySize then
                self.h = Lerp(10/(1/FrameTime()), self.h, self.openSizeX)
            else
                self.h = Lerp(10/(1/FrameTime()), self.h, self.baseOpenX)
            end
        end
    end,
    CreateLayout = function(self, frame, marginTop, marginBot, spaceY, sizeBtnX, marginBtnX, startDown, barColor)
        self.childrenLayout = {}
        self.scrollValue = 0
        self.canvasLenght = 0
        self.marginTop = marginTop
        self.marginBot = marginBot
        self.spaceY = spaceY
        self.mouseFrame = frame
        self.startDown = startDown
        local scrollBar = RCD.JobButtons:createButton()
        scrollBar:SetSize(sizeBtnX, 0)
        scrollBar:SetPos(self.x + self.w - marginBtnX, self.y + self.marginTop)
        scrollBar.baseY = self.y + self.marginTop
        scrollBar.parentLayout = self
        scrollBar:SetIdView(self.RenderViewID)
        scrollBar:AddRemoveParent(self)
        scrollBar.Paint = function(self, w, h, x, y)
            if self.Disable then return end
            draw.RoundedBox(30, x, y, w, h, barColor or color_white)
            if self.IsDragging then
                if !isnumber(self.IsDragging) then
                    self.IsDragging = RCD.JobButtons:getYCursor(RCD.JobButtons.List[self.RenderViewID].scaleView) - y
                end
                local y = RCD.JobButtons:getYCursor(RCD.JobButtons.List[self.RenderViewID].scaleView) - self.IsDragging
                y = math.Clamp(y, self.baseY, self.baseY + ((self.parentLayout.h - marginTop - marginBot) - self.h))
                self.parentLayout.scrollValue = (y - self.baseY) / ((self.parentLayout.h - marginTop - marginBot) - self.h)
                self:SetPos(self.x, y)
                if !input.IsMouseDown(MOUSE_LEFT) then
                    self.IsDragging = false
                    RCD.JobButtons.IsDragging = false
                end
            elseif self.IsWheeled and self.parentLayout:IsHovered() then
                self.y = math.Clamp(self.y - self.IsWheeled, self.baseY, self.baseY + ((self.parentLayout.h - marginTop - marginBot) - self.h))
                self.parentLayout.scrollValue = (y - self.baseY) / ((self.parentLayout.h - marginTop - marginBot) - self.h)
            end
            self.IsWheeled = false
        end
        scrollBar.DoClick = function(self)
            self.IsDragging = true
            RCD.JobButtons.IsDragging = true
        end
        self.OnRemove = function(self)
            if IsValid(RCD.tempFrame) then
                RCD.tempFrame:Remove()
            end
        end
        if !IsValid(frame) and !IsValid(RCD.tempFrame) then
            frame = vgui.Create("DFrame")
            frame:SetSize(ScrW(),ScrH())
            frame.Temp = true
            frame:ShowCloseButton(false)
            frame:SetTitle("")
            frame:SetDraggable(false)
            frame.Paint = function()
            end
            RCD.tempFrame = frame
        elseif IsValid(RCD.tempFrame) then
            frame = RCD.tempFrame
        end
        if IsValid(frame) then
            local save = frame.OnMouseWheeled or function() end
            frame.OnMouseWheeled = function(_, delta)
                self.scrollBar.IsWheeled = self.scrollBar.IsWheeled and self.scrollBar.IsWheeled + (delta/math.abs(delta))*self.scrollBar.h/10 or (delta/math.abs(delta))*self.scrollBar.h/10
                save(_, delta)
            end
        end
        self.scrollBar = scrollBar
    end,
    AddToLayout = function(self, children, pos)
        if pos then
            table.insert(self.childrenLayout, pos, children)
        else
            self.childrenLayout[#self.childrenLayout + 1] = children
        end
        children.RenderViewID = self.RenderViewID
        children.ParentLayout = self
        self.scrollBar.h = 0
        self.scrollBar.y = self.scrollBar.baseY
        self.scrollValue = 0
    end,
    RemoveToLayout = function(self)
        self.ParentLayout.scrollBar.h = 0
        self.ParentLayout.scrollValue = 0
        self.ParentLayout.scrollBar.y = self.ParentLayout.scrollBar.baseY
        table.RemoveByValue(self.ParentLayout.childrenLayout, self)
    end,
    AnimThink = function(self)
        local vector = LerpVector(self.animTime, Vector(self.x, self.y, 0), Vector(self.endPosX, self.endPosY, 0))
        self:SetPos(vector.x, vector.y)
    end,
    MoveTo = function(self, x, y, second)
        self.endPosX = x
        self.endPosY = y
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

        self.animTime = second ^ -3

        self.startAnimation = true
        return self
    end,
    SetTextEntry = function(self, text, frame, multi, base)
        self.textDraw = text
        self.baseText = text
        self.DoClick = function(self)
            if self.textDraw == text then
                self.textDraw = base and tostring(base) or ""
                self.isReady = true
            end
            local removeFrame = false
            if !IsValid(frame) then
                frame = vgui.Create("DFrame")
                frame:SetSize(ScrW(), ScrH())
                frame:MakePopup()
                frame:ShowCloseButton(false)
                frame:SetTitle("")
                frame:SetDraggable(false)
                frame.Paint = function() end
                removeFrame = true
            end
            self.mEntry = vgui.Create("DTextEntry", frame)
            self.mEntry:SetSize(300, ScrW()/20)
            self.mEntry:SetText(self.textDraw)
            self.mEntry:SetCaretPos(#self.textDraw)
            self.mEntry:SetMultiline(multi or false)
            self.mEntry.Paint = function(selfs)
                self.textDraw = selfs:GetText()
                if !selfs:HasFocus() then
                    if self.textDraw == "" then
                        self.textDraw = self.baseText
                    end
                    selfs:Remove()
                    if removeFrame and IsValid(frame) then
                        frame:Remove()
                    end
                    RCD.JobButtons.IsDragging = true
                end
            end
            self.mEntry.OnEnter = function()
                if self.OnEnter then
                    self:OnEnter()
                end
            end
            if self.entryLoad then
                self.entryLoad(self.mEntry)
                if multi then
                    self.mEntry.AllowInput = function(selfs, stringValue)
                        surface.SetFont(selfs.drawFont or "ADCFont::1")
                        local w, h = surface.GetTextSize(selfs:GetText() .. stringValue)
                        if h > self.h-10 then
                            return true
                        end
                        if (w >= self.w-20) then
                            w, h = surface.GetTextSize(selfs:GetText() .. "\n test")
                            if h > self.h-10 then
                                return true
                            end
                            selfs:SetText(selfs:GetText() .. "\n")
                            self.textDraw = selfs:GetText()
                            selfs:SetCaretPos(#self.textDraw)
                        end
                    end
                else
                    self.mEntry.AllowInput = function(self, stringValue)
                        if (self:CheckNumeric(stringValue)) then return true end
                        if self:GetNumeric() and stringValue == "-" then return true end
                        if self.maxChar then
                            if #self:GetText() >= self.maxChar then return true end
                        end
                        if self.nameEntry then
                            return RCD.Func:AvailableChar(stringValue)
                        end
                    end
                end
            end
            self.mEntry:RequestFocus()
        end
    end,
    DrawTextEntry = function(self, x, y, bl, textAdd)
        if IsValid(self.mEntry) then
            if math.floor(CurTime()*2)%2 == 0 or input.IsKeyDown(KEY_RIGHT) or input.IsKeyDown(KEY_LEFT) then
                local firstText, lastText = RCD:StringSeparate(self.textDraw, self.mEntry:GetCaretPos())
                surface.SetFont(self.drawFont or "ADCFont::1")
                local explodeText = string.Explode("\n", firstText)
                firstText = explodeText[#explodeText]
                local sizeX, sizeY = surface.GetTextSize(firstText)
                draw.RoundedBox(0, x + sizeX, y + sizeY*(#explodeText-1), 1, sizeY, color_white)
            end
        end
        if self.textDraw == self.baseText then
            draw.DrawText(self.textDraw .. (textAdd or ""), self.drawFont or "ADCFont::1", x, y, RCD.ClientSideMenu.Colors["grey"], TEXT_ALIGN_LEFT)
            return
        end
        if (self.isReady and self.customCheck and self.customCheck(self.textDraw)) then
            draw.DrawText(self.textDraw .. (textAdd or ""), self.drawFont or "ADCFont::1", x, y, RCD.ClientSideMenu.Colors["red"], TEXT_ALIGN_LEFT)
        else
            draw.DrawText(self.textDraw .. (textAdd or ""), self.drawFont or "ADCFont::1", x, y, color_white, TEXT_ALIGN_LEFT)
        end
    end,
    GetText = function(self)
        return self.textDraw
    end,
    SetText = function(self, txt)
        self.textDraw = txt
    end,
    AddRemoveParent = function(self, parent)
        parent.Children = parent.Children or {}
        parent.Children[#parent.Children + 1] = self
    end,
    CreateDModelPanel = function(self, model)
        if IsValid(self.Model) then
            self.Model:Remove()
        end
        self.Model = ClientsideModel(Model(model), RENDERGROUP_OPAQUE)
        self.Model:SetNoDraw(true)
        self.Model:SetIK(false)
        self.CreateModelId = RCD.ClientSideMenu.ModelId
        RCD.ClientSideMenu.ModelId = RCD.ClientSideMenu.ModelId + 1
        self.OnRemove = function(self)
            if IsValid(self.Model) then
                self.Model:Remove()
            end
        end
        self.customMaterial = CreateMaterial("dModelPanelRTEG" .. self.CreateModelId, "UnlitGeneric", {
            ["$translucent"] = 1,
            ["$vertexcolor"] = 1
        })
    end,
    SetColorModel = function(self, color)
        self.ColorModel = color
    end,
    SetOpenSize = function(self, x)
        if !self.baseOpenX then
            self.baseOpenX = self.h
        end
        self.openSizeX = x
    end,
    GetOpenSize = function(self)
        return self.openSizeX
    end,
    SetOpen = function(self, bool)
        self.OpenBySize = bool
    end,
    GetOpen = function(self)
        return self.OpenBySize
    end,
}
AccessorFunc(meta, "FOVValue", "FOV", FORCE_NUMBER)
AccessorFunc(meta, "CamPosValue", "CamPos", FORCE_VECTOR)
AccessorFunc(meta, "LookAtValue", "LookAt", FORCE_VECTOR)

meta.__index = meta

function RCD.JobButtons:createButton()
    local button = {}
    button.x = 0
    button.y = 0
    button.w = 0
    button.h = 0
    button.RenderViewID = nil
    button.offsetLayoutY = 0
    setmetatable(button, meta)
    return button
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

function RCD.JobButtons:drawView(posView, angView, fovView, ...)
    local x, y = input.GetCursorPos()
    local arrayButton = {}
    if #{...} >= 1 then // Draw only the vargs
        for k, v in pairs({...}) do
            arrayButton[v] = self.List[v]
        end
    else
        arrayButton = self.List
    end
    for _, v in pairs(arrayButton) do
        if v.ndrawView then continue end
        local aimDirec = util.AimVector(angView or LocalPlayer():EyeAngles(), fovView or 85, x, y, ScrW(), ScrH())
        local collidePos = util.IntersectRayWithPlane(posView or LocalPlayer():EyePos(), aimDirec, v.posView, v.angView:Up())

        if collidePos then
            self.cursorPos = WorldToLocal(collidePos, Angle(0, 0, 0), v.posView, v.angView)
        end

        if self.IsDragging and !input.IsMouseDown(MOUSE_LEFT) then
            self.IsDragging = false
        end

        for _, j in ipairs(v.buttonsView) do
            if j.Model and !j.Updated then
                j:RenderModel()
            end
        end

        cam.Start3D2D(v.posView, v.angView, v.scaleView or 0.07)
        for _, j in ipairs(v.buttonsView) do
            if IsValid(j) and ispanel(j) then // For spawnicon
                j:PaintManual()
            elseif !j.PaintManual then
                j:Render3D()
            end
        end
        cam.End3D2D()
        -- SUNSET PERF 22/12/2026 : listes parcourues de la fin au debut, sans SortedPairs (une table et un tri par
        -- image). Un clic peut vider la liste pendant le parcours : on teste nil.
        local tBoutons = v.buttonsView
        for i = #tBoutons, 1, -1 do
            local j = tBoutons[i]
            if j and !ispanel(j) then
                if j.childrenLayout then
                    local tEnfants = j.childrenLayout
                    for n = #tEnfants, 1, -1 do
                        local child = tEnfants[n]
                        if child and child:IsCliked() then
                            break
                        end
                    end
                elseif j:IsCliked() then
                    break
                end
            end
        end
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e

function RCD.JobButtons:IsHovered(x, y, w, h, RenderViewID)
    if RCD.JobButtons.List[RenderViewID] and RCD.JobButtons:getXCursor(RCD.JobButtons.List[RenderViewID].scaleView) > x and RCD.JobButtons:getXCursor(RCD.JobButtons.List[RenderViewID].scaleView) < x + w and RCD.JobButtons:getYCursor(RCD.JobButtons.List[RenderViewID].scaleView) > y and RCD.JobButtons:getYCursor(RCD.JobButtons.List[RenderViewID].scaleView) < y + h then
        return true
    else
        return false
    end
end

function RCD.JobButtons:DrawStencil(calcFunc, drawFunc, id)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(id or 0)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()

    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(id and (id + 1) or 1)
    render.SetStencilCompareFunction(STENCIL_NEVER)
    render.SetStencilFailOperation(STENCIL_REPLACE)
    calcFunc()
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilFailOperation(STENCIL_KEEP)
    drawFunc()
    render.SetStencilEnable(false)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function RCD:StringSeparate(text, pos) // 3D2D TextEntry cursor position
    return utf8.sub(text, 1, pos), utf8.sub(text, pos+1)
end
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_admin.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local scrollVehicles, scrollGroups, groupMenu, vehicleMenu, npcMenu, adminMenu

local function reloadVehicles()
    if not IsValid(scrollVehicles) then return end
    scrollVehicles:Clear()
    
    for k,v in pairs(RCD.GetVehicles()) do
        if not istable(v) then continue end
        
        local vehicleButton = vgui.Create("DButton", scrollVehicles)
        vehicleButton:SetSize(0, RCD.ScrH*0.037)
        vehicleButton:Dock(TOP)
        vehicleButton:DockMargin(0, 0, 0, RCD.ScrH*0.005)
        vehicleButton:SetText("")
        vehicleButton.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
        end
        
        local vehicleName = vgui.Create("DLabel", vehicleButton)
        vehicleName:SetSize(RCD.ScrW*0.19, RCD.ScrH*0.037)
        vehicleName:SetPos(RCD.ScrW*0.008, 0)
        vehicleName:SetTextColor(RCD.Colors["white100"])
        vehicleName:SetFont("RCD:Font:13")
        vehicleName.Think = function(self)
            local groupName = RCD.VehicleGroupGetName(v.groupId) or RCD.GetSentence("undefined")
            
            self:SetText("("..v.id..") ".."["..groupName.."] "..(v.name or "nil"))
        end
        
        local editButton = vgui.Create("RCD:SlideButton", vehicleButton)
        editButton:SetSize(RCD.ScrH*0.032, RCD.ScrH*0.032)
        editButton:SetPos(RCD.ScrW*0.2053, RCD.ScrH*0.0033)
        editButton:SetText("")
        editButton.MinMaxLerp = {5, 7}
        editButton:SetIconMaterial(nil)
        editButton:SetButtonColor(RCD.Colors["white5"])
        editButton.PaintOver = function(self,w,h)
            surface.SetDrawColor(RCD.Colors["white100"])
            surface.SetMaterial(RCD.Materials["icon_edit"])
            surface.DrawTexturedRect(w/2-((w/2)/2), h/2-((h/2)/2), w/2, h/2)
        end
        editButton.DoClick = function()
            RCD.CreateVehicle(v)
            if IsValid(adminMenu) then adminMenu:Remove() end
        end
        
        local removeButton = vgui.Create("RCD:SlideButton", vehicleButton)
        removeButton:SetSize(RCD.ScrH*0.032, RCD.ScrH*0.032)
        removeButton:SetPos(RCD.ScrW*0.2253, RCD.ScrH*0.0033)
        removeButton:SetText("")
        removeButton.MinMaxLerp = {60, 120}
        removeButton:SetIconMaterial(nil)
        removeButton:SetButtonColor(RCD.Colors["purple120"])
        removeButton.PaintOver = function(self,w,h)
            surface.SetDrawColor(RCD.Colors["white100"])
            surface.SetMaterial(RCD.Materials["icon_delete"])
            surface.DrawTexturedRect(w/2-((w/2)/2), h/2-((h/2)/2), w/2, h/2)
        end
        removeButton.DoClick = function()
            local vehicleId = tonumber(v.id)
            if not isnumber(vehicleId) then return end
            
            net.Start("RCD:Admin:Configuration")
                net.WriteUInt(4, 4)
                net.WriteUInt(vehicleId, 32)
            net.SendToServer()
            
            removePanel = vehicleButton
        end 
    end
end

local function reloadGroups()
    if not IsValid(scrollGroups) then return end
    scrollGroups:Clear()
    
    for k,v in pairs(RCD.GetAllVehicleGroups()) do
        local groupButton = vgui.Create("DButton", scrollGroups)
        groupButton:SetSize(0, RCD.ScrH*0.037)
        groupButton:Dock(TOP)
        groupButton:DockMargin(0, 0, 0, RCD.ScrH*0.005)
        groupButton:SetText("")
        groupButton.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
        end
        
        local groupName = vgui.Create("DLabel", groupButton)
        groupName:SetSize(RCD.ScrW*0.19, RCD.ScrH*0.037)
        groupName:SetPos(RCD.ScrW*0.008, 0)
        groupName:SetText(v.name or "nil")
        groupName:SetTextColor(RCD.Colors["white100"])
        groupName:SetFont("RCD:Font:13")

        local editButton = vgui.Create("RCD:SlideButton", groupButton)
        editButton:SetSize(RCD.ScrH*0.032, RCD.ScrH*0.032)
        editButton:SetPos(RCD.ScrW*0.204, RCD.ScrH*0.0033)
        editButton:SetText("")
        editButton.MinMaxLerp = {5, 7}
        editButton:SetIconMaterial(nil)
        editButton:SetButtonColor(RCD.Colors["white5"])
        editButton.PaintOver = function(self,w,h)
            surface.SetDrawColor(RCD.Colors["white100"])
            surface.SetMaterial(RCD.Materials["icon_edit"])
            surface.DrawTexturedRect(w/2-((w/2)/2), h/2-((h/2)/2), w/2, h/2)
        end
        editButton.DoClick = function()
            RCD.CreateGroup(v)
        end

        local removeButton = vgui.Create("RCD:SlideButton", groupButton)
        removeButton:SetSize(RCD.ScrH*0.032, RCD.ScrH*0.032)
        removeButton:SetPos(RCD.ScrW*0.22375, RCD.ScrH*0.0033)
        removeButton:SetText("")
        removeButton.MinMaxLerp = {60, 120}
        removeButton:SetIconMaterial(nil)
        removeButton:SetButtonColor(RCD.Colors["purple120"])
        removeButton.PaintOver = function(self,w,h)
            surface.SetDrawColor(RCD.Colors["white100"])
            surface.SetMaterial(RCD.Materials["icon_delete"])
            surface.DrawTexturedRect(w/2-((w/2)/2), h/2-((h/2)/2), w/2, h/2)
        end
        removeButton.DoClick = function()
            removePanel = groupButton

            net.Start("RCD:Admin:Configuration")
                net.WriteUInt(2, 4)
                net.WriteUInt(v.id, 32)
            net.SendToServer()
        end
    end
end

function RCD.AdminMenu()
    if IsValid(adminMenu) then adminMenu:Remove() end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    adminMenu = vgui.Create("DFrame")
    adminMenu:SetSize(RCD.ScrW*0.503, RCD.ScrH*0.603)
    adminMenu:SetDraggable(false)
    adminMenu:MakePopup()
    adminMenu:SetTitle("")
    adminMenu:ShowCloseButton(false)
    adminMenu:Center()
    adminMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.02, RCD.ScrW*0.49, RCD.ScrH*0.062, RCD.Colors["white20"])

        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.13, RCD.ScrW*0.243, RCD.ScrH*0.045, RCD.Colors["white20"])
        draw.RoundedBox(0, RCD.ScrW*0.2515, h*0.13, RCD.ScrW*0.245, RCD.ScrH*0.045, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("adminMenuConfig"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("configureGroupsVehicles"), "RCD:Font:11", w*0.025, h*0.07, RCD.Colors["white100"], TEXT_ALIGN_LEFT)

        draw.DrawText(RCD.GetSentence("groups"), "RCD:Font:18", w*0.25, h*0.145, RCD.Colors["white"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("vehicles"), "RCD:Font:18", w*0.75, h*0.145, RCD.Colors["white"], TEXT_ALIGN_CENTER)
    end

    scrollGroups = vgui.Create("RCD:DScroll", adminMenu)
    scrollGroups:SetSize(adminMenu:GetWide()/2.07, RCD.ScrH*0.417)
    scrollGroups:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.1285)

    reloadGroups()

    scrollVehicles = vgui.Create("RCD:DScroll", adminMenu)
    scrollVehicles:SetSize(adminMenu:GetWide()/2.055, RCD.ScrH*0.417)
    scrollVehicles:SetPos(adminMenu:GetWide()/2, RCD.ScrH*0.1285)

    reloadVehicles()

    local createGroup = vgui.Create("RCD:SlideButton", adminMenu)
    createGroup:SetSize(adminMenu:GetWide()/2.072, RCD.ScrH*0.041)
    createGroup:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.552)
    createGroup:SetText(RCD.GetSentence("createGroup"))
    createGroup:SetFont("RCD:Font:12")
    createGroup:SetTextColor(RCD.Colors["white"])
    createGroup:InclineButton(0)
    createGroup:SetIconMaterial(nil)
    createGroup.MinMaxLerp = {100, 200}
    createGroup:SetIconMaterial(nil)
    createGroup:SetButtonColor(RCD.Colors["purple"])
    createGroup.DoClick = function()
        RCD.CreateGroup()
        if IsValid(adminMenu) then adminMenu:Remove() end
    end

    local createVehicle = vgui.Create("RCD:SlideButton", adminMenu)
    createVehicle:SetSize(adminMenu:GetWide()/2.055, RCD.ScrH*0.041)
    createVehicle:SetPos(adminMenu:GetWide()/2, RCD.ScrH*0.552)
    createVehicle:SetText(RCD.GetSentence("createVehicle"))
    createVehicle:SetFont("RCD:Font:12")
    createVehicle:SetTextColor(RCD.Colors["white"])
    createVehicle:InclineButton(0)
    createVehicle.MinMaxLerp = {100, 200}
    createVehicle:SetIconMaterial(nil)
    createVehicle:SetButtonColor(RCD.Colors["purple"])
    createVehicle.DoClick = function()
        RCD.CreateVehicle()
        if IsValid(adminMenu) then adminMenu:Remove() end
    end

    local closeLerp = 50
    local close = vgui.Create("DButton", adminMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(adminMenu:GetWide()*0.94, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        adminMenu:Remove()
    end
end

function RCD.NPCMenu(npcId, infoTable)
    if IsValid(npcMenu) then npcMenu:Remove() end

    RCD.npcInformation = {
        ["name"] = "",
        ["model"] = "",
        ["class"] = "",
        ["plateforms"] = {},
        ["groups"] = {},
    }

    local plateformsCount = 0
    if infoTable then
        local plateformsTable = infoTable["plateforms"] or {}

        plateformsCount = #plateformsTable
        RCD.npcInformation["plateforms"] = plateformsTable
    end

    npcMenu = vgui.Create("DFrame")
    npcMenu:SetSize(RCD.ScrW*0.27, RCD.ScrH*0.9)
    npcMenu:SetDraggable(false)
    npcMenu:MakePopup()
    npcMenu:SetTitle("")
    npcMenu:ShowCloseButton(false)
    npcMenu:Center()
    npcMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.258/2, h*0.013, RCD.ScrW*0.2585, RCD.ScrH*0.062, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("dealerConfiguration"), "RCD:Font:10", w*0.045, h*0.013, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("configureGroupsVehicles"), "RCD:Font:11", w*0.045, h*0.045, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
    end

    local npcSettings = vgui.Create("RCD:DScroll", npcMenu)
    npcSettings:SetPos(RCD.ScrW*0.0055, RCD.ScrH*0.078)
    npcSettings:SetSize(RCD.ScrW*0.259, RCD.ScrH*0.8)

    local entryName = vgui.Create("RCD:TextEntry", npcSettings)
    entryName:SetSize(0, RCD.ScrH*0.048)
    entryName:Dock(TOP)
    entryName:DockMargin(0, 0, 0, RCD.ScrH*0.005)
    entryName:SetPlaceHolder(RCD.GetSentence("enterDealerName"))
    if infoTable && isstring(infoTable["name"]) then
        entryName:SetText(infoTable["name"])
    end

    local entryModel = vgui.Create("RCD:TextEntry", npcSettings)
    entryModel:SetSize(0, RCD.ScrH*0.048)
    entryModel:Dock(TOP)
    entryModel:DockMargin(0, 0, 0, RCD.ScrH*0.005)
    entryModel:SetPlaceHolder("models/breen.mdl")
    if infoTable && isstring(infoTable["model"]) then
        entryModel:SetText(infoTable["model"])
    end

    local disableGarage = vgui.Create("DButton", npcSettings)
    disableGarage:SetSize(0, RCD.ScrH*0.048)
    disableGarage:Dock(TOP)
    disableGarage:DockMargin(0, 0, 0, RCD.ScrH*0.005)
    disableGarage:SetText("")
    disableGarage.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
        draw.SimpleText(RCD.GetSentence("disableGarage"), "RCD:Font:13", w*0.015, h*0.5, RCD.Colors["white100"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local checkBoxGarage = vgui.Create("RCD:CheckBox", disableGarage)
    checkBoxGarage:SetSize(RCD.ScrH*0.023, RCD.ScrH*0.023)
    checkBoxGarage:SetPos(RCD.ScrW*0.24,  disableGarage:GetTall()/2 - checkBoxGarage:GetTall()/2)
    checkBoxGarage.OnChange = function()
        local active = checkBoxGarage:GetActive()

        RCD.npcInformation["disableGarage"] = active
    end

    disableGarage.DoClick = function()
        local active = checkBoxGarage:GetActive()
        
        RCD.npcInformation["disableGarage"] = !active

        checkBoxGarage:SetActive(RCD.npcInformation["disableGarage"])
    end

    if infoTable && infoTable["disableGarage"] then
        RCD.npcInformation["disableGarage"] = infoTable["disableGarage"]

        checkBoxGarage:SetActive(infoTable["disableGarage"])
    end

    local disableShop = vgui.Create("DButton", npcSettings)
    disableShop:SetSize(0, RCD.ScrH*0.048)
    disableShop:Dock(TOP)
    disableShop:DockMargin(0, 0, 0, RCD.ScrH*0.005)
    disableShop:SetText("")
    disableShop.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
        draw.SimpleText(RCD.GetSentence("disableShop"), "RCD:Font:13", w*0.015, h*0.5, RCD.Colors["white100"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local checkBoxShop = vgui.Create("RCD:CheckBox", disableShop)
    checkBoxShop:SetSize(RCD.ScrH*0.023, RCD.ScrH*0.023)
    checkBoxShop:SetPos(RCD.ScrW*0.24,  disableShop:GetTall()/2 - checkBoxShop:GetTall()/2)
    checkBoxShop.OnChange = function()
        local active = checkBoxShop:GetActive()

        RCD.npcInformation["disableShop"] = active
    end

    disableShop.DoClick = function()
        local active = checkBoxShop:GetActive()
        
        RCD.npcInformation["disableShop"] = !active

        checkBoxShop:SetActive(RCD.npcInformation["disableShop"])
    end

    if infoTable && infoTable["disableShop"] then
        RCD.npcInformation["disableShop"] = infoTable["disableShop"]

        checkBoxShop:SetActive(infoTable["disableShop"])
    end

    local tableCount = math.Clamp(table.Count(RCD.AdvancedConfiguration["groupsList"]), 0, 8)
    local sizeY = RCD.ScrH*0.05 + tableCount*RCD.ScrH*0.037 + tableCount*RCD.ScrH*0.0039
    
    local groupsConfig = vgui.Create("DPanel", npcSettings)
    groupsConfig:SetSize(0, sizeY)
    groupsConfig:Dock(TOP)
    groupsConfig.Paint = function(self,w,h) 
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white2"])
    end
    groupsConfig:SizeTo(-1, sizeY, 0.5)
    
    local fakeButton = vgui.Create("DButton", groupsConfig)
    fakeButton:SetSize(RCD.ScrW*0.26, RCD.ScrH*0.05)
    fakeButton:SetText("")
    fakeButton.Deploy = true
    fakeButton.Paint = function(self,w,h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white20"])
        draw.DrawText(RCD.GetSentence("groupsConfig"), "RCD:Font:18", w*0.02, RCD.ScrH*0.012, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText("▼", "RCD:Font:17", w*0.925, RCD.ScrH*0.0145, RCD.Colors["grey30"], TEXT_ALIGN_LEFT)
    end

    fakeButton.DoClick = function()
        fakeButton.Deploy = !fakeButton.Deploy

        groupsConfig:SizeTo(-1, fakeButton.Deploy and sizeY or RCD.ScrH*0.05, 0.5)
    end

    local scrollGroup = vgui.Create("RCD:DScroll", groupsConfig)
    scrollGroup:SetPos(0, RCD.ScrH*0.054)
    scrollGroup:SetSize(RCD.ScrW*0.26, sizeY - RCD.ScrH*0.05)
    
    for k,v in pairs(RCD.GetAllVehicleGroups()) do
        local groupButton = vgui.Create("DButton", scrollGroup)
        groupButton:SetSize(0, RCD.ScrH*0.037)
        groupButton:Dock(TOP)
        groupButton:DockMargin(0, 0, 0, RCD.ScrH*0.005)
        groupButton:SetText("")
        groupButton.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white2"])
            draw.SimpleText(v.name, "RCD:Font:13", w*0.025, h*0.45, RCD.Colors["white100"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        local checkBox = vgui.Create("RCD:CheckBox", groupButton)
        checkBox:SetSize(RCD.ScrH*0.023, RCD.ScrH*0.023)
        checkBox:SetPos(RCD.ScrW*0.24, groupButton:GetTall()/2 - checkBox:GetTall()/2)
        checkBox.OnChange = function()
            local active = checkBox:GetActive()

            RCD.npcInformation["groups"][k] = active
        end
        
        groupButton.DoClick = function()
            local active = checkBox:GetActive()
            
            checkBox:SetActive(!active)
            RCD.npcInformation["groups"][k] = !active
        end

        if infoTable then
            local groupsTable = infoTable["groups"] or {}

            if groupsTable[k] then
                checkBox:SetActive(true)
                RCD.npcInformation["groups"][k] = true
            end
        end
    end

    local newPlateform = vgui.Create("RCD:SlideButton", npcSettings)
    newPlateform:SetSize(0, RCD.ScrH*0.041)
    newPlateform:DockMargin(0, RCD.ScrH*0.005, 0, 0)
    newPlateform:Dock(TOP)
    newPlateform:SetText(RCD.GetSentence("newPlateforms"))
    newPlateform:SetFont("RCD:Font:12")
    newPlateform:SetTextColor(RCD.Colors["white"])
    newPlateform:InclineButton(0)
    newPlateform.MinMaxLerp = {100, 200}
    newPlateform:SetIconMaterial(nil)
    newPlateform:SetButtonColor(RCD.Colors["purple"])
    newPlateform.DoClick = function()
        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(7, 4)
            net.WriteUInt(npcId, 32)
        net.SendToServer()

        npcMenu:Remove()
    end

    local deletePlateform = vgui.Create("RCD:SlideButton", npcSettings)
    deletePlateform:SetSize(0, RCD.ScrH*0.041)
    deletePlateform:DockMargin(0, RCD.ScrH*0.005, 0, 0)
    deletePlateform:Dock(TOP)
    deletePlateform:SetText(RCD.GetSentence("deletePlateforms").."("..plateformsCount..")")
    deletePlateform:SetFont("RCD:Font:12")
    deletePlateform:SetTextColor(RCD.Colors["white"])
    deletePlateform:InclineButton(0)
    deletePlateform.MinMaxLerp = {100, 200}
    deletePlateform:SetIconMaterial(nil)
    deletePlateform:SetButtonColor(RCD.Colors["grey69"])
    deletePlateform.DoClick = function()
        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(9, 4)
            net.WriteUInt(npcId, 32)
            net.WriteString("rcd_cardealer")
        net.SendToServer()

        npcMenu:Remove()
    end

    local bottomScroll = vgui.Create("RCD:DScroll", npcMenu)
    bottomScroll:SetPos(RCD.ScrW*0.0055, RCD.ScrH*0.7999)
    bottomScroll:SetSize(RCD.ScrW*0.259, RCD.ScrH*0.25)

    local deleteNpc = vgui.Create("RCD:SlideButton", bottomScroll)
    deleteNpc:SetSize(0, RCD.ScrH*0.041)
    deleteNpc:DockMargin(0, RCD.ScrH*0.005, 0, 0)
    deleteNpc:Dock(TOP)
    deleteNpc:SetText(RCD.GetSentence("deleteNPC"))
    deleteNpc:SetFont("RCD:Font:12")
    deleteNpc:SetTextColor(RCD.Colors["white"])
    deleteNpc:InclineButton(0)
    deleteNpc.MinMaxLerp = {100, 200}
    deleteNpc:SetIconMaterial(nil)
    deleteNpc:SetButtonColor(RCD.Colors["grey69"])

    deleteNpc.DoClick = function()        
        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(6, 4)
            net.WriteUInt(npcId, 32)
            net.WriteString("rcd_cardealer")
        net.SendToServer()

        npcMenu:Remove()
    end

    local saveNpc = vgui.Create("RCD:SlideButton", bottomScroll)
    saveNpc:SetSize(0, RCD.ScrH*0.041)
    saveNpc:DockMargin(0, RCD.ScrH*0.005, 0, 0)
    saveNpc:Dock(TOP)
    saveNpc:SetText(RCD.GetSentence("saveInformations"))
    saveNpc:SetFont("RCD:Font:12")
    saveNpc:SetTextColor(RCD.Colors["white"])
    saveNpc:InclineButton(0)
    saveNpc.MinMaxLerp = {100, 200}
    saveNpc:SetIconMaterial(nil)
    saveNpc:SetButtonColor(RCD.Colors["purple"])
    saveNpc.DoClick = function()
        RCD.npcInformation["name"] = entryName:GetText()
        RCD.npcInformation["model"] = entryModel:GetText()

        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(5, 4)
            net.WriteUInt(npcId, 32)
            net.WriteString(RCD.npcInformation["name"])
            net.WriteString(RCD.npcInformation["model"])
            net.WriteString("rcd_cardealer")
            net.WriteUInt(#RCD.npcInformation["plateforms"], 12)
            for k, v in pairs(RCD.npcInformation["plateforms"]) do
                net.WriteVector(v.pos)
                net.WriteAngle(v.ang)
            end
            net.WriteUInt(table.Count(RCD.npcInformation["groups"]), 12)
            for k, v in pairs(RCD.npcInformation["groups"]) do
                net.WriteUInt(k, 32)
                net.WriteBool(v)
            end
            net.WriteBool(RCD.npcInformation["disableGarage"])
            net.WriteBool(RCD.npcInformation["disableShop"])
        net.SendToServer()

        npcMenu:Remove()
    end
    
    local closeLerp = 50
    local close = vgui.Create("DButton", npcMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(RCD.ScrW*0.241, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        npcMenu:Remove()
    end
end

function RCD.NPCResellerMenu(npcId, infoTable)
    if IsValid(npcMenu) then npcMenu:Remove() end

    RCD.npcInformation = {
        ["name"] = "",
        ["model"] = "",
        ["class"] = "",
    }

    npcMenu = vgui.Create("DFrame")
    npcMenu:SetSize(RCD.ScrW*0.27, RCD.ScrH*0.9)
    npcMenu:SetDraggable(false)
    npcMenu:MakePopup()
    npcMenu:SetTitle("")
    npcMenu:ShowCloseButton(false)
    npcMenu:Center()
    npcMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.258/2, h*0.013, RCD.ScrW*0.2585, RCD.ScrH*0.062, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("resellerConfigTitle"), "RCD:Font:10", w*0.045, h*0.013, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("resellerDesc"), "RCD:Font:11", w*0.045, h*0.045, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
    end

    local npcSettings = vgui.Create("RCD:DScroll", npcMenu)
    npcSettings:SetPos(RCD.ScrW*0.0055, RCD.ScrH*0.078)
    npcSettings:SetSize(RCD.ScrW*0.259, RCD.ScrH*0.8)

    local entryName = vgui.Create("RCD:TextEntry", npcSettings)
    entryName:SetSize(0, RCD.ScrH*0.048)
    entryName:Dock(TOP)
    entryName:DockMargin(0, 0, 0, RCD.ScrH*0.005)
    entryName:SetPlaceHolder(RCD.GetSentence("enterDealerName"))
    if infoTable && isstring(infoTable["name"]) then
        entryName:SetText(infoTable["name"])
    end

    local entryModel = vgui.Create("RCD:TextEntry", npcSettings)
    entryModel:SetSize(0, RCD.ScrH*0.048)
    entryModel:Dock(TOP)
    entryModel:DockMargin(0, 0, 0, RCD.ScrH*0.005)
    entryModel:SetPlaceHolder("models/breen.mdl")
    if infoTable && isstring(infoTable["model"]) then
        entryModel:SetText(infoTable["model"])
    end
    
    local bottomScroll = vgui.Create("RCD:DScroll", npcMenu)
    bottomScroll:SetPos(RCD.ScrW*0.0055, RCD.ScrH*0.7999)
    bottomScroll:SetSize(RCD.ScrW*0.259, RCD.ScrH*0.25)

    local deleteNpc = vgui.Create("RCD:SlideButton", bottomScroll)
    deleteNpc:SetSize(0, RCD.ScrH*0.041)
    deleteNpc:DockMargin(0, RCD.ScrH*0.005, 0, 0)
    deleteNpc:Dock(TOP)
    deleteNpc:SetText(RCD.GetSentence("deleteNPC"))
    deleteNpc:SetFont("RCD:Font:12")
    deleteNpc:SetTextColor(RCD.Colors["white"])
    deleteNpc:InclineButton(0)
    deleteNpc.MinMaxLerp = {100, 200}
    deleteNpc:SetIconMaterial(nil)
    deleteNpc:SetButtonColor(RCD.Colors["grey69"])

    deleteNpc.DoClick = function()
        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(6, 4)
            net.WriteUInt(npcId, 32)
            net.WriteString("rcd_reseller")
        net.SendToServer()

        npcMenu:Remove()
    end

    local saveNpc = vgui.Create("RCD:SlideButton", bottomScroll)
    saveNpc:SetSize(0, RCD.ScrH*0.041)
    saveNpc:DockMargin(0, RCD.ScrH*0.005, 0, 0)
    saveNpc:Dock(TOP)
    saveNpc:SetText(RCD.GetSentence("saveInformations"))
    saveNpc:SetFont("RCD:Font:12")
    saveNpc:SetTextColor(RCD.Colors["white"])
    saveNpc:InclineButton(0)
    saveNpc.MinMaxLerp = {100, 200}
    saveNpc:SetIconMaterial(nil)
    saveNpc:SetButtonColor(RCD.Colors["purple"])
    saveNpc.DoClick = function()
        RCD.npcInformation["name"] = entryName:GetText()
        RCD.npcInformation["model"] = entryModel:GetText()

        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(5, 4)
            net.WriteUInt(npcId, 32)
            net.WriteString(RCD.npcInformation["name"])
            net.WriteString(RCD.npcInformation["model"])
            net.WriteString("rcd_reseller")
        net.SendToServer()

        npcMenu:Remove()
    end
    
    local closeLerp = 50
    local close = vgui.Create("DButton", npcMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(RCD.ScrW*0.241, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        npcMenu:Remove()
    end
end

function RCD.CreateGroup(editTable)
    if IsValid(adminMenu) then adminMenu:Remove() end
    if IsValid(groupMenu) then groupMenu:Remove() end

    local editGroup = istable(editTable)
    
    RCD.groupTable = {
        ["name"] = "",
        ["jobAccess"] = {},
        ["rankAccess"] = {},
    }

    groupMenu = vgui.Create("DFrame")
    groupMenu:SetSize(RCD.ScrW*0.503, RCD.ScrH*0.603)
    groupMenu:SetDraggable(false)
    groupMenu:MakePopup()
    groupMenu:SetTitle("")
    groupMenu:ShowCloseButton(false)
    groupMenu:Center()
    groupMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10)

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.02, self:GetWide()*0.978, RCD.ScrH*0.062, RCD.Colors["white20"])

        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.215, RCD.ScrW*0.243, RCD.ScrH*0.045, RCD.Colors["white20"])
        draw.RoundedBox(0, RCD.ScrW*0.2515, h*0.215, RCD.ScrW*0.245, RCD.ScrH*0.045, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("adminMenuConfig"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("configureGroups"), "RCD:Font:11", w*0.025, h*0.07, RCD.Colors["white100"], TEXT_ALIGN_LEFT)

        draw.DrawText(RCD.GetSentence("rankAccess"), "RCD:Font:18", w*0.25, h*0.23, RCD.Colors["white"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("jobAccess"), "RCD:Font:18", w*0.75, h*0.23, RCD.Colors["white"], TEXT_ALIGN_CENTER)
    end

    local entryName = vgui.Create("RCD:TextEntry", groupMenu)
    entryName:SetSize(groupMenu:GetWide()-RCD.ScrW*0.0062*2, RCD.ScrH*0.046)
    entryName:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.0785)
    entryName:SetPlaceHolder(RCD.GetSentence("enterGroupName"))
    entryName.OnChange = function()
        RCD.groupTable["name"] = entryName:GetText()
    end
    if editGroup then 
        local groupName = editTable["name"]
        entryName:SetText(groupName)

        RCD.groupTable["name"] = groupName
        RCD.groupTable["id"] = editTable["id"]
    end

    local scrollRanks = vgui.Create("RCD:DScroll", groupMenu)
    scrollRanks:SetSize(groupMenu:GetWide()/2.07, RCD.ScrH*0.365)
    scrollRanks:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.179)

    local userTable = CAMI and CAMI.GetUsergroups() or {}
    for k,v in pairs(userTable) do
        local ranksButton = vgui.Create("DButton", scrollRanks)
        ranksButton:SetSize(0, RCD.ScrH*0.037)
        ranksButton:Dock(TOP)
        ranksButton:DockMargin(0, 0, 0, RCD.ScrH*0.005)
        ranksButton:SetText("")
        ranksButton.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
            draw.SimpleText(k, "RCD:Font:13", w*0.035, h*0.45, RCD.Colors["white100"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        local checkBox = vgui.Create("RCD:CheckBox", ranksButton)
        checkBox:SetSize(RCD.ScrH*0.023, RCD.ScrH*0.023)
        checkBox:SetPos(RCD.ScrW*0.225, ranksButton:GetTall()/2 - checkBox:GetTall()/2)
        if editGroup && editTable["rankAccess"][k] then
            checkBox:SetActive(true)
            RCD.groupTable["rankAccess"][k] = true
        end

        checkBox.OnChange = function()
            local active = checkBox:GetActive()

            RCD.groupTable["rankAccess"][k] = active and true or nil
        end

        ranksButton.DoClick = function()
            local active = checkBox:GetActive()

            checkBox:SetActive(!active)
            RCD.groupTable["rankAccess"][k] = !active and true or nil
        end
    end

    local scrollJobs = vgui.Create("RCD:DScroll", groupMenu)
    scrollJobs:SetSize(groupMenu:GetWide()/2.055, RCD.ScrH*0.365)
    scrollJobs:SetPos(groupMenu:GetWide()/2, RCD.ScrH*0.179)

    for k,v in pairs(team.GetAllTeams()) do
        if not v.Joinable then continue end

        local jobsButton = vgui.Create("DButton", scrollJobs)
        jobsButton:SetSize(0, RCD.ScrH*0.037)
        jobsButton:Dock(TOP)
        jobsButton:DockMargin(0, 0, 0, RCD.ScrH*0.005)
        jobsButton:SetText("")
        jobsButton.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
            draw.SimpleText(v.Name, "RCD:Font:13", w*0.035, h*0.5, RCD.Colors["white100"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local checkBox = vgui.Create("RCD:CheckBox", jobsButton)
        checkBox:SetSize(RCD.ScrH*0.023, RCD.ScrH*0.023)
        checkBox:SetPos(RCD.ScrW*0.225, jobsButton:GetTall()/2 - checkBox:GetTall()/2)
        if editGroup && editTable["jobAccess"][v.Name] then
            checkBox:SetActive(true)
            RCD.groupTable["jobAccess"][v.Name] = true
        end

        checkBox.OnChange = function()
            local active = checkBox:GetActive()

            RCD.groupTable["jobAccess"][v.Name] = active and true or nil
        end

        jobsButton.DoClick = function()
            local active = checkBox:GetActive()

            checkBox:SetActive(!active)
            RCD.groupTable["jobAccess"][v.Name] = !active and true or nil
        end
    end

    local cancel = vgui.Create("RCD:SlideButton", groupMenu)
    cancel:SetSize(groupMenu:GetWide()/2.072, RCD.ScrH*0.041)
    cancel:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.552)
    cancel:SetText(RCD.GetSentence("cancel"))
    cancel:SetFont("RCD:Font:12")
    cancel:SetTextColor(RCD.Colors["white"])
    cancel:InclineButton(0)
    cancel:SetIconMaterial(nil)
    cancel.MinMaxLerp = {100, 200}
    cancel:SetIconMaterial(nil)
    cancel:SetButtonColor(RCD.Colors["grey69"])
    cancel.DoClick = function()
        RCD.AdminMenu()
        if IsValid(groupMenu) then groupMenu:Remove() end
    end

    local createGroup = vgui.Create("RCD:SlideButton", groupMenu)
    createGroup:SetSize(groupMenu:GetWide()/2.055, RCD.ScrH*0.041)
    createGroup:SetPos(groupMenu:GetWide()/2, RCD.ScrH*0.552)
    createGroup:SetText(RCD.GetSentence("validateCreateGroup"))
    createGroup:SetFont("RCD:Font:12")
    createGroup:SetTextColor(RCD.Colors["white"])
    createGroup:InclineButton(0)
    createGroup.MinMaxLerp = {100, 200}
    createGroup:SetIconMaterial(nil)
    createGroup:SetButtonColor(RCD.Colors["purple"])
    createGroup.DoClick = function()
        RCD.groupTable["name"] = entryName:GetText()

        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(1, 4)
            net.WriteBool(editGroup)
            net.WriteUInt((RCD.groupTable["id"] or 0), 32)
            net.WriteString(RCD.groupTable["name"])

            net.WriteUInt(table.Count(RCD.groupTable["rankAccess"]), 8)
            for rank, _ in pairs(RCD.groupTable["rankAccess"]) do
                net.WriteString(rank)
            end

            net.WriteUInt(table.Count(RCD.groupTable["jobAccess"]), 8)
            for job, _ in pairs(RCD.groupTable["jobAccess"]) do
                net.WriteString(job)
            end
        net.SendToServer()
    end

    local closeLerp = 50
    local close = vgui.Create("DButton", groupMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(groupMenu:GetWide()*0.94, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        groupMenu:Remove()
    end
end

function RCD.CreateVehicle(editVehicle)    
    if IsValid(adminMenu) then adminMenu:Remove() end
    if IsValid(vehicleMenu) then vehicleMenu:Remove() end

    RCD.vehicleConfig = {}

    vehicleMenu = vgui.Create("DFrame")
    vehicleMenu:SetSize(RCD.ScrW*0.55, RCD.ScrH*0.695)
    vehicleMenu:SetDraggable(false)
    vehicleMenu:MakePopup()
    vehicleMenu:SetTitle("")
    vehicleMenu:ShowCloseButton(false)
    vehicleMenu:Center()
    vehicleMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10)

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-self:GetWide()*0.978/2, h*0.02,self:GetWide()*0.978, RCD.ScrH*0.062,RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("adminMenuConfig"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("configureVehicleInformations"), "RCD:Font:11", w*0.025, h*0.06, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
    end

    local scrollInfo = vgui.Create("RCD:DScroll", vehicleMenu)
    scrollInfo:SetSize(vehicleMenu:GetWide()/2.07, RCD.ScrH*0.20)
    scrollInfo:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.08)
    scrollInfo:GetVBar():SetWide(0)

    local previewVehicle = vgui.Create("DPanel", vehicleMenu)
    previewVehicle:SetSize(vehicleMenu:GetWide()/2.05, RCD.ScrH*0.20)
    previewVehicle:SetPos(vehicleMenu:GetWide()/2, RCD.ScrH*0.08)
    previewVehicle.Paint = function(self,w,h)
        draw.DrawText(RCD.GetSentence("preview"), "RCD:Font:18", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
    end

    local vehicleModel = vgui.Create("RCD:DModel", previewVehicle)
    vehicleModel:SetModel("models/airboat.mdl")
    vehicleModel:Dock(FILL)
    vehicleModel:DockMargin(0, 0, RCD.ScrH*0.01, RCD.ScrH*0.01)
    vehicleModel:SetFOV(50)
    
    if editVehicle && isstring(editVehicle["class"]) && isstring(RCD.VehiclesList[editVehicle["class"]]["Model"]) then
        vehicleModel:SetModel(RCD.VehiclesList[editVehicle["class"]]["Model"])
    end
    
    vehicleModel.PaintOver = function()
        RCD.GenerateWheels(vehicleModel.Entity, RCD.vehicleConfig["class"])
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local chooseVehicle = vgui.Create("RCD:DComboBox", scrollInfo)
    chooseVehicle:SetSize(0, RCD.ScrH*0.048)
    chooseVehicle:Dock(TOP)
    chooseVehicle:SetText(RCD.GetSentence("chooseVehicleClass"))
    chooseVehicle:DockMargin(0, 0, 0, RCD.ScrH*0.0045)

    local chooseGroup = vgui.Create("RCD:DComboBox", scrollInfo)
    chooseGroup:SetSize(0, RCD.ScrH*0.048)
    chooseGroup:Dock(TOP)
    chooseGroup:SetText(RCD.GetSentence("chooseVehicleGroup"))
    chooseGroup:DockMargin(0, 0, 0, RCD.ScrH*0.0045)
    for k,v in pairs(RCD.GetAllVehicleGroups()) do 
        chooseGroup:AddChoice(v.name, v.id)
        if editVehicle && isnumber(editVehicle["groupId"]) && editVehicle["groupId"] == v.id then
            chooseGroup:ChooseOption(v.name)

            RCD.vehicleConfig["groupId"] = v.id
        end
    end
    chooseGroup.OnSelect = function(pnl, index, data)
        local optionData = chooseGroup:GetOptionData(index)
       
        RCD.vehicleConfig["groupId"] = optionData
    end

    local entryName = vgui.Create("RCD:TextEntry", scrollInfo)
    entryName:SetSize(0, RCD.ScrH*0.048)
    entryName:Dock(TOP)
    entryName:DockMargin(0, 0, 0, RCD.ScrH*0.0045)
    entryName:SetPlaceHolder(RCD.GetSentence("enterVehicleName"))
    for k,v in pairs(RCD.VehiclesList) do 
        chooseVehicle:AddChoice(v.Name, k)
        
        if editVehicle && isstring(editVehicle["class"]) && editVehicle["class"] == k then
            chooseVehicle:ChooseOption(v.Name)
            entryName:SetText(v.Name)
            RCD.vehicleConfig["class"] = editVehicle["class"]
        end
    end
    
    if editVehicle && isstring(editVehicle["name"]) then
        entryName:SetText(editVehicle["name"])
    end
    
    local entryPrice = vgui.Create("RCD:TextEntry", scrollInfo)
    entryPrice:SetSize(0, RCD.ScrH*0.048)
    entryPrice:Dock(TOP)
    entryPrice:DockMargin(0, 0, 0, RCD.ScrH*0.0045)
    entryPrice:SetPlaceHolder(RCD.GetSentence("enterVehiclePrice"))  
    entryPrice:SetNumeric(true)
    if editVehicle then
        local price = tostring(editVehicle["price"])
        entryPrice:SetText(price)
    end
    
    local scrollConfig = vgui.Create("RCD:DScroll", vehicleMenu)
    scrollConfig:SetSize(vehicleMenu:GetWide()*0.9785, RCD.ScrH*0.3518)
    scrollConfig:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.285)
    scrollConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)

    --[[ Fiche véhicule façon Gran Turismo (marque, pays, photos...) - voir sh_gt_config.lua ]]
    local identitySettings = vgui.Create("RCD:Accordion", scrollConfig)
    identitySettings:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    identitySettings:Dock(TOP)
    identitySettings:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    identitySettings:SetText("vehicleIdentity")
    identitySettings:InitializeCategory("vehicleIdentity", vehicleModel, false, editVehicle)

    local vehicleView = vgui.Create("RCD:Accordion", scrollConfig)
    vehicleView:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    vehicleView:Dock(TOP)
    vehicleView:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    vehicleView:SetText("vehicleView")
    vehicleView:InitializeCategory("vehiclePosition", vehicleModel, false, editVehicle)

    local generalSettings = vgui.Create("RCD:Accordion", scrollConfig)
    generalSettings:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    generalSettings:Dock(TOP)
    generalSettings:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    generalSettings:SetText("generalSettings")
    generalSettings:InitializeCategory("vehicleSettings", vehicleModel, false, editVehicle)

    local priceSettings = vgui.Create("RCD:Accordion", scrollConfig)
    priceSettings:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    priceSettings:Dock(TOP)
    priceSettings:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    priceSettings:SetText("priceSettings")
    priceSettings:InitializeCategory("priceSettings", vehicleModel, false, editVehicle)

    local cardealerVehc = vgui.Create("RCD:Accordion", scrollConfig)
    cardealerVehc:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    cardealerVehc:Dock(TOP)
    cardealerVehc:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    cardealerVehc:SetText("cardealerJobSettings")
    cardealerVehc:InitializeCategory("cardealerVehicles", vehicleModel, false, editVehicle)

    chooseVehicle.OnSelect = function(pnl, index, data)
        local optionData = chooseVehicle:GetOptionData(index)
        if not istable(RCD.VehiclesList[optionData]) then return end
        
        local model = RCD.VehiclesList[optionData]["Model"] or "models/airboat.mdl"
        
        vehicleModel:RemoveWheels()
        vehicleModel:SetModel(model)

        if RCD.GetVehicleAddon(optionData) == "simfphys" then
            RCD.GenerateWheels(vehicleModel.Entity, optionData)
        end
        
        entryName:SetText(RCD.VehiclesList[optionData]["Name"])
        RCD.vehicleConfig["class"] = optionData

        vehicleView:InitializeCategory("vehiclePosition", vehicleModel, true)
        generalSettings:InitializeCategory("vehicleSettings", vehicleModel, true)
        priceSettings:InitializeCategory("priceSettings", vehicleModel, true)
    end

    local cancel = vgui.Create("RCD:SlideButton", vehicleMenu)
    cancel:SetSize(vehicleMenu:GetWide()/2.072, RCD.ScrH*0.041)
    cancel:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.6425)
    cancel:SetText(RCD.GetSentence("cancel"))
    cancel:SetFont("RCD:Font:12")
    cancel:SetTextColor(RCD.Colors["white"])
    cancel.MinMaxLerp = {100, 200}
    cancel:SetIconMaterial(nil)
    cancel:SetButtonColor(RCD.Colors["grey69"])
    cancel.DoClick = function()
        RCD.AdminMenu()
        if IsValid(vehicleMenu) then vehicleMenu:Remove() end
    end

    local createVehc = vgui.Create("RCD:SlideButton", vehicleMenu)
    createVehc:SetSize(vehicleMenu:GetWide()/2.055, RCD.ScrH*0.041)
    createVehc:SetPos(vehicleMenu:GetWide()/1.995, RCD.ScrH*0.6425)
    createVehc:SetText(RCD.GetSentence("validateCreateVehicle"))
    createVehc:SetFont("RCD:Font:12")
    createVehc:SetTextColor(RCD.Colors["white"])
    createVehc:InclineButton(0)
    createVehc.MinMaxLerp = {50, 200}
    createVehc:SetIconMaterial(nil)
    createVehc:SetButtonColor(RCD.Colors["purple"])
    createVehc.DoClick = function()
        local vehicleName = entryName:GetText()
        local vehicleClass = RCD.vehicleConfig["class"]
        local groupId = RCD.vehicleConfig["groupId"]
        local vehiclePrice = tonumber(entryPrice:GetText())

        if not isstring(vehicleClass) or vehicleClass == "" or vehicleClass == "default" then RCD.Notification(5, RCD.GetSentence("invalidVehicleClass")) return end
        if not isnumber(groupId) then RCD.Notification(5, RCD.GetSentence("invalidGroupVehicle")) return end
        if not isstring(vehicleName) or vehicleName == "" or vehicleName == "default" then RCD.Notification(5, RCD.GetSentence("invalidVehicleName")) return end
        if not isnumber(vehiclePrice) or vehiclePrice < 0 or vehiclePrice > 99999999999 then RCD.Notification(5, RCD.GetSentence("invalidVehiclePrice")) return end

        local options = {}
        for k,v in pairs(RCD.vehicleConfig) do    
            options[k] = v
        end
        
        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(3, 4)
            net.WriteString(vehicleName)
            net.WriteString(tostring(vehiclePrice))
            net.WriteString(vehicleClass)
            net.WriteUInt(groupId, 32)
            net.WriteUInt(table.Count(options), 12)
            for k,v in pairs(options) do
                local valueType = type(v)

                net.WriteString(valueType)
                net.WriteString(k)
                net["Write"..RCD.TypeNet[valueType]](v, ((RCD.TypeNet[valueType] == "Int") and 32))
            end
            net.WriteBool(editVehicle)
            if editVehicle then
                net.WriteUInt(editVehicle["id"], 32)
            end
        net.SendToServer()
    end

    local closeLerp = 50
    local close = vgui.Create("DButton", vehicleMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(vehicleMenu:GetWide()*0.945, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        vehicleMenu:Remove()
    end
end

function RCD.Settings()    
    if IsValid(settingsMenu) then settingsMenu:Remove() end

    settingsMenu = vgui.Create("DFrame")
    settingsMenu:SetSize(RCD.ScrW*0.55, RCD.ScrH*0.695)
    settingsMenu:SetDraggable(false)
    settingsMenu:MakePopup()
    settingsMenu:SetTitle("")
    settingsMenu:ShowCloseButton(false)
    settingsMenu:Center()
    settingsMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-self:GetWide()*0.978/2, h*0.02, self:GetWide()*0.978, RCD.ScrH*0.062, RCD.Colors["white20"])

        draw.DrawText(RCD.GetSentence("adminMenuConfig"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("configureAddon"), "RCD:Font:11", w*0.025, h*0.06, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
    end

    local scrollConfig = vgui.Create("RCD:DScroll", settingsMenu)
    scrollConfig:SetSize(settingsMenu:GetWide()*0.9785, RCD.ScrH*0.55)
    scrollConfig:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.083)
    scrollConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)

    if RCD && RCD.ParametersConfig && RCD.ParametersConfig["compatibilities"] && #RCD.ParametersConfig["compatibilities"] > 0 then
        local compatibilities = vgui.Create("RCD:Accordion", scrollConfig)
        compatibilities:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
        compatibilities:Dock(TOP)
        compatibilities:DockMargin(0, 0, 0, RCD.ScrH*0.006)
        compatibilities:SetText("compatibilities")
        compatibilities:InitializeCategory("compatibilities", nil, false, nil)
    end

    local generalSettings = vgui.Create("RCD:Accordion", scrollConfig)
    generalSettings:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    generalSettings:Dock(TOP)
    generalSettings:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    generalSettings:SetText("generalSettings")
    generalSettings:InitializeCategory("generalSettings", nil, false, nil)

    local insuranceConfig = vgui.Create("RCD:Accordion", scrollConfig)
    insuranceConfig:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    insuranceConfig:Dock(TOP)
    insuranceConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    insuranceConfig:SetText("insuranceSettings")
    insuranceConfig:InitializeCategory("insuranceSettings", nil, false, nil)

    local beltConfig = vgui.Create("RCD:Accordion", scrollConfig)
    beltConfig:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    beltConfig:Dock(TOP)
    beltConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    beltConfig:SetText("beltConfig")
    beltConfig:InitializeCategory("beltConfig", nil, false, nil)

    local engineConfig = vgui.Create("RCD:Accordion", scrollConfig)
    engineConfig:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    engineConfig:Dock(TOP)
    engineConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    engineConfig:SetText("engineConfig")
    engineConfig:InitializeCategory("engineModule", nil, false, nil)
    
    local nitroConfig = vgui.Create("RCD:Accordion", scrollConfig)
    nitroConfig:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    nitroConfig:Dock(TOP)
    nitroConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    nitroConfig:SetText("nitroConfig")
    nitroConfig:InitializeCategory("nitroConfig", nil, false, nil)

    local speedometerConfig = vgui.Create("RCD:Accordion", scrollConfig)
    speedometerConfig:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    speedometerConfig:Dock(TOP)
    speedometerConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    speedometerConfig:SetText("speedometerConfig")
    speedometerConfig:InitializeCategory("speedometerModule", nil, false, nil)
    
    local driveConfig = vgui.Create("RCD:Accordion", scrollConfig)
    driveConfig:SetSize(RCD.ScrW*0.538, RCD.ScrH*0.03)
    driveConfig:Dock(TOP)
    driveConfig:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    driveConfig:SetText("driveConfig")
    driveConfig:InitializeCategory("driveModule", nil, false, nil)

    local configureVehc = vgui.Create("RCD:SlideButton", settingsMenu)
    configureVehc:SetSize(settingsMenu:GetWide()/2.072, RCD.ScrH*0.041)
    configureVehc:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.6425)
    configureVehc:SetFont("RCD:Font:12")
    configureVehc:SetTextColor(RCD.Colors["white"])
    configureVehc.MinMaxLerp = {100, 200}
    configureVehc:SetIconMaterial(nil)
    configureVehc:SetButtonColor(RCD.Colors["grey69"])
    configureVehc.DoClick = function()
        if IsValid(settingsMenu) then settingsMenu:Remove() end
        RCD.AdminMenu()
    end
    configureVehc.Think = function(self)
        self:SetText(RCD.GetSentence("configureCarDealers"))
    end

    local saveSettings = vgui.Create("RCD:SlideButton", settingsMenu)
    saveSettings:SetSize(settingsMenu:GetWide()/2.055, RCD.ScrH*0.041)
    saveSettings:SetPos(settingsMenu:GetWide()/1.995, RCD.ScrH*0.6425)
    saveSettings:SetFont("RCD:Font:12")
    saveSettings:SetTextColor(RCD.Colors["white"])
    saveSettings:InclineButton(0)
    saveSettings.MinMaxLerp = {50, 200}
    saveSettings:SetIconMaterial(nil)
    saveSettings:SetButtonColor(RCD.Colors["purple"])
    saveSettings.DoClick = function()
        RCD.AdvancedConfiguration["settings"] = RCD.AdvancedConfiguration["settings"] or {}
        
        net.Start("RCD:Admin:Configuration")
            net.WriteUInt(10, 4)
            net.WriteUInt(table.Count(RCD.AdvancedConfiguration["settings"]), 12)
            for k,v in pairs(RCD.AdvancedConfiguration["settings"]) do
                local valueType = type(v)
    
                net.WriteString(valueType)
                net.WriteString(k)
                net["Write"..RCD.TypeNet[valueType]](v, ((RCD.TypeNet[valueType] == "Int") and 32))
            end
        net.SendToServer()
    end
    saveSettings.Think = function(self)
        self:SetText(RCD.GetSentence("validateSaveSettings"))
    end

    local closeLerp = 50
    local close = vgui.Create("DButton", settingsMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(settingsMenu:GetWide()*0.945, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        settingsMenu:Remove()
    end
end

local playerList, searchSteamId
local function addPlayer(steamId)
    if not IsValid(playerList) then return end

    local ply = player.GetBySteamID64(steamId)
    
    local playerButton = vgui.Create("DButton", playerList)
    playerButton:SetSize(0, RCD.ScrH*0.048)
    playerButton:Dock(TOP)
    playerButton:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    playerButton:SetText("")
    playerButton.Paint = function(self,w,h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
    end

    local playerAvatar = vgui.Create("RCD:CircularAvatar", playerButton)
    playerAvatar:SetSize(RCD.ScrH*0.04, RCD.ScrH*0.04)
    playerAvatar:SetPos(RCD.ScrW*0.0025, RCD.ScrH*0.005)
    if IsValid(ply) then
        playerAvatar.RCDAvatar:SetPlayer(ply, 64)
    end
    
    local playerName = vgui.Create("DLabel", playerButton)
    playerName:SetSize(RCD.ScrW*0.19, RCD.ScrH*0.028)
    playerName:SetPos(RCD.ScrW*0.0305, 0)
    playerName:SetText((ply and ply:Name() or "DISCONNECTED"))
    playerName:SetTextColor(RCD.Colors["white100"])
    playerName:SetFont("RCD:Font:12")

    local playerId = vgui.Create("DLabel", playerButton)
    playerId:SetSize(RCD.ScrW*0.19, RCD.ScrH*0.028)
    playerId:SetPos(RCD.ScrW*0.0305, RCD.ScrH*0.018)
    playerId:SetText((steamId or "71111111111111111"))
    playerId:SetTextColor(RCD.Colors["white100"])
    playerId:SetFont("RCD:Font:13")

    local editButton = vgui.Create("RCD:SlideButton", playerButton)
    editButton:SetSize(RCD.ScrH*0.04, RCD.ScrH*0.04)
    editButton:SetPos(RCD.ScrW*0.2185, RCD.ScrH*0.004)
    editButton:SetText("")
    editButton.MinMaxLerp = {5, 7}
    editButton:SetIconMaterial(nil)
    editButton:SetButtonColor(RCD.Colors["white5"])
    editButton.PaintOver = function(self,w,h)
        surface.SetDrawColor(RCD.Colors["white100"])
        surface.SetMaterial(RCD.Materials["icon_edit"])
        surface.DrawTexturedRect(w/2-((w/2)/2), h/2-((h/2)/2), w/2, h/2)
    end
    editButton.DoClick = function()
        net.Start("RCD:Admin:Players")
            net.WriteUInt(1, 4)
            net.WriteString(steamId)
        net.SendToServer()
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

local function reloadPlayers()
    playerList:Clear()

    local playerList = table.Copy(player.GetAll())
    table.sort(playerList, function(a, b) return a:Nick():lower() < b:Nick():lower() end)

    for k,v in ipairs(playerList) do
        if v:IsBot() then continue end

        addPlayer(v:SteamID64())
    end
end

function RCD.ManagePlayers()
    if IsValid(managePlayer) then managePlayer:Remove() end

    managePlayer = vgui.Create("DFrame")
    managePlayer:SetSize(RCD.ScrW*0.503, RCD.ScrH*0.603)
    managePlayer:SetDraggable(false)
    managePlayer:MakePopup()
    managePlayer:SetTitle("")
    managePlayer:ShowCloseButton(false)
    managePlayer:Center()
    managePlayer.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.02, RCD.ScrW*0.49, RCD.ScrH*0.062, RCD.Colors["white20"])

        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.13, RCD.ScrW*0.243, RCD.ScrH*0.045, RCD.Colors["white20"])
        draw.RoundedBox(0, RCD.ScrW*0.2515, h*0.13, RCD.ScrW*0.245, RCD.ScrH*0.045, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("adminMenuPlayer"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("adminMenuPlayerDesc"), "RCD:Font:11", w*0.025, h*0.07, RCD.Colors["white100"], TEXT_ALIGN_LEFT)

        draw.DrawText(RCD.GetSentence("connectedPlayers"), "RCD:Font:18", w*0.25, h*0.145, RCD.Colors["white"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("searchDisconnected"), "RCD:Font:18", w*0.75, h*0.145, RCD.Colors["white"], TEXT_ALIGN_CENTER)
    end

    playerList = vgui.Create("RCD:DScroll", managePlayer)
    playerList:SetSize(managePlayer:GetWide()/2.07, RCD.ScrH*0.417)
    playerList:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.1285)

    reloadPlayers()

    searchSteamId = vgui.Create("RCD:DScroll", managePlayer)
    searchSteamId:SetSize(managePlayer:GetWide()/2.055, RCD.ScrH*0.417)
    searchSteamId:SetPos(managePlayer:GetWide()/2, RCD.ScrH*0.1285)
    
    local entryName = vgui.Create("RCD:TextEntry", searchSteamId)
    entryName:SetSize(0, RCD.ScrH*0.048)
    entryName:Dock(TOP)
    entryName:DockMargin(0, 0, 0, RCD.ScrH*0.006)
    entryName:SetPlaceHolder(RCD.GetSentence("searchSteamId2"))

    local searchAccept = vgui.Create("RCD:SlideButton", searchSteamId)
    searchAccept:SetSize(0, RCD.ScrH*0.042)
    searchAccept:Dock(TOP)
    searchAccept:SetText(RCD.GetSentence("searchPlayer"))
    searchAccept:SetFont("RCD:Font:12")
    searchAccept:SetTextColor(RCD.Colors["white"])
    searchAccept:InclineButton(0)
    searchAccept.MinMaxLerp = {100, 200}
    searchAccept:SetIconMaterial(nil)
    searchAccept:SetButtonColor(RCD.Colors["purple"])
    searchAccept.DoClick = function()
        if entryName:GetText() == RCD.GetSentence("searchSteamId2") then return end

        net.Start("RCD:Admin:Players")
            net.WriteUInt(1, 4)
            net.WriteString(entryName:GetText())
        net.SendToServer()
    end

    local cancel = vgui.Create("RCD:SlideButton", managePlayer)
    cancel:SetSize(managePlayer:GetWide()/2.072, RCD.ScrH*0.041)
    cancel:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.552)
    cancel:SetText(RCD.GetSentence("cancel"))
    cancel:SetFont("RCD:Font:12")
    cancel:SetTextColor(RCD.Colors["white"])
    cancel:InclineButton(0)
    cancel:SetIconMaterial(nil)
    cancel.MinMaxLerp = {100, 200}
    cancel:SetIconMaterial(nil)
    cancel:SetButtonColor(RCD.Colors["grey69"])
    cancel.DoClick = function()
        if IsValid(managePlayer) then managePlayer:Remove() end
        RCD.Settings()
    end

    local refreshButton = vgui.Create("RCD:SlideButton", managePlayer)
    refreshButton:SetSize(managePlayer:GetWide()/2.055, RCD.ScrH*0.041)
    refreshButton:SetPos(managePlayer:GetWide()/2, RCD.ScrH*0.552)
    refreshButton:SetText(RCD.GetSentence("refreshList"))
    refreshButton:SetFont("RCD:Font:12")
    refreshButton:SetTextColor(RCD.Colors["white"])
    refreshButton:InclineButton(0)
    refreshButton.MinMaxLerp = {100, 200}
    refreshButton:SetIconMaterial(nil)
    refreshButton:SetButtonColor(RCD.Colors["purple"])
    refreshButton.DoClick = function()
        reloadPlayers()
    end

    local closeLerp = 50
    local close = vgui.Create("DButton", managePlayer)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(managePlayer:GetWide()*0.94, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        managePlayer:Remove()
    end
end

function RCD.UpdateOwnedVehicles(steamId, vehiclesOwned)
    vehiclesOwned = vehiclesOwned or {}

    if IsValid(managePlayer) then managePlayer:Remove() end

    local tableToSend = {}
    managePlayer = vgui.Create("DFrame")
    managePlayer:SetSize(RCD.ScrW*0.503, RCD.ScrH*0.603)
    managePlayer:SetDraggable(false)
    managePlayer:MakePopup()
    managePlayer:SetTitle("")
    managePlayer:ShowCloseButton(false)
    managePlayer:Center()
    managePlayer.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 

        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.02, RCD.ScrW*0.49, RCD.ScrH*0.062, RCD.Colors["white20"])

        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.13, RCD.ScrW*0.243, RCD.ScrH*0.045, RCD.Colors["white20"])
        draw.RoundedBox(0, RCD.ScrW*0.2515, h*0.13, RCD.ScrW*0.245, RCD.ScrH*0.045, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("adminMenuPlayer"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("adminMenuPlayerDesc"), "RCD:Font:11", w*0.025, h*0.07, RCD.Colors["white100"], TEXT_ALIGN_LEFT)

        draw.DrawText(RCD.GetSentence("selectedPlayer"), "RCD:Font:18", w*0.25, h*0.145, RCD.Colors["white"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("allVehicles"), "RCD:Font:18", w*0.75, h*0.145, RCD.Colors["white"], TEXT_ALIGN_CENTER)
    end

    playerList = vgui.Create("RCD:DScroll", managePlayer)
    playerList:SetSize(managePlayer:GetWide()/2.07, RCD.ScrH*0.417)
    playerList:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.1285)

    addPlayer(steamId)

    scrollVehicles = vgui.Create("RCD:DScroll", managePlayer)
    scrollVehicles:SetSize(managePlayer:GetWide()/2.055, RCD.ScrH*0.417)
    scrollVehicles:SetPos(managePlayer:GetWide()/2, RCD.ScrH*0.1285)

    for k,v in pairs(RCD.GetVehicles()) do
        local vehicleButton = vgui.Create("DButton", scrollVehicles)
        vehicleButton:SetSize(0, RCD.ScrH*0.037)
        vehicleButton:Dock(TOP)
        vehicleButton:DockMargin(0, 0, 0, RCD.ScrH*0.005)
        vehicleButton:SetText("")
        vehicleButton.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["white5"])
        end

        local vehicleName = vgui.Create("DLabel", vehicleButton)
        vehicleName:SetSize(RCD.ScrW*0.19, RCD.ScrH*0.037)
        vehicleName:SetPos(RCD.ScrW*0.008, 0)
        vehicleName:SetTextColor(RCD.Colors["white100"])
        vehicleName:SetFont("RCD:Font:13")
        vehicleName.Think = function(self)
            local groupName = RCD.VehicleGroupGetName(v.groupId) or RCD.GetSentence("undefined")
            
            self:SetText("["..groupName.."] "..(v.name or "nil"))
        end

        local checkBox = vgui.Create("RCD:CheckBox", vehicleButton)
        checkBox:SetSize(RCD.ScrH*0.023, RCD.ScrH*0.023)
        checkBox:SetPos(RCD.ScrW*0.225, vehicleButton:GetTall()/2 - checkBox:GetTall()/2)
        vehicleButton.DoClick = function()
            local active = checkBox:GetActive()
            
            checkBox:SetActive(!active)
            tableToSend[v.id] = !active
        end

        checkBox.OnChange = function()
            local active = checkBox:GetActive()

            tableToSend[v.id] = active
        end

        if vehiclesOwned[v.id] then
            checkBox:SetActive(true)
        end
    end

    local cancel = vgui.Create("RCD:SlideButton", managePlayer)
    cancel:SetSize(managePlayer:GetWide()/2.072, RCD.ScrH*0.041)
    cancel:SetPos(RCD.ScrW*0.0065, RCD.ScrH*0.552)
    cancel:SetText(RCD.GetSentence("cancel"))
    cancel:SetFont("RCD:Font:12")
    cancel:SetTextColor(RCD.Colors["white"])
    cancel:InclineButton(0)
    cancel:SetIconMaterial(nil)
    cancel.MinMaxLerp = {100, 200}
    cancel:SetIconMaterial(nil)
    cancel:SetButtonColor(RCD.Colors["grey69"])    
    cancel.DoClick = function()
        RCD.ManagePlayers()
    end

    local saveInformations = vgui.Create("RCD:SlideButton", managePlayer)
    saveInformations:SetSize(managePlayer:GetWide()/2.055, RCD.ScrH*0.041)
    saveInformations:SetPos(managePlayer:GetWide()/2, RCD.ScrH*0.552)
    saveInformations:SetText(RCD.GetSentence("savePlayerInfo"))
    saveInformations:SetFont("RCD:Font:12")
    saveInformations:SetTextColor(RCD.Colors["white"])
    saveInformations:InclineButton(0)
    saveInformations.MinMaxLerp = {100, 200}
    saveInformations:SetIconMaterial(nil)
    saveInformations:SetButtonColor(RCD.Colors["purple"])
    saveInformations.DoClick = function()
        net.Start("RCD:Admin:Players")
            net.WriteUInt(2, 4)
            net.WriteString(steamId)
            net.WriteUInt(table.Count(tableToSend), 12)
            for k,v in pairs(tableToSend) do
                if v == nil then continue end
                net.WriteUInt(k, 32)
                net.WriteBool(v)
            end
        net.SendToServer()
    end

    local closeLerp = 50
    local close = vgui.Create("DButton", managePlayer)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(managePlayer:GetWide()*0.94, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))

        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        managePlayer:Remove()
    end
end

net.Receive("RCD:Admin:Players", function(len, ply)
    local uInt = net.ReadUInt(4)

    if uInt == 1 then
        local steamId64 = net.ReadString()
        local vehiclesOwnedCounts = net.ReadUInt(12)

        local vehiclesOwned = {}
        for i=1, vehiclesOwnedCounts do
            local vehicleId = net.ReadUInt(32)

            vehiclesOwned[vehicleId] = true
        end

        RCD.UpdateOwnedVehicles(steamId64, vehiclesOwned)
    elseif uInt == 2 then
        RCD.ManagePlayers()
    end
end)

net.Receive("RCD:Admin:Configuration", function()
    local uInt = net.ReadUInt(4)

    --[[ Add into the table all vehicle groups ]]
    if uInt == 1 then
        local bytesAmount = net.ReadUInt(32)
        local unCompressTable = util.Decompress(net.ReadData(bytesAmount)) or ""
        local groupsTable = util.JSONToTable(unCompressTable)

        RCD.AdvancedConfiguration["groupsList"] = groupsTable

    --[[ Add/Edit only one vehicle groups ]]
    elseif uInt == 2 then
        local groupId = net.ReadUInt(32)
        local groupName = net.ReadString()
        
        local countRankAccess = net.ReadUInt(8)
        local rankAccess = {}
        for i=1, countRankAccess do
            local rankName = net.ReadString()
            
            rankAccess[rankName] = true
        end
        
        local countJobAccess = net.ReadUInt(8)
        local jobAccess = {}
        for i=1, countJobAccess do
            local jobName = net.ReadString()
            
            jobAccess[jobName] = true
        end
        
        local groupTable = {
            ["id"] =  groupId,
            ["name"] = groupName,
            ["rankAccess"] = rankAccess,
            ["jobAccess"] = jobAccess
        }
        
        RCD.AdvancedConfiguration["groupsList"] = RCD.AdvancedConfiguration["groupsList"] or {}
        RCD.AdvancedConfiguration["groupsList"][groupId] = groupTable

        if IsValid(groupMenu) then groupMenu:Remove() end
        RCD.AdminMenu()

    --[[ Remove and update groups ]]
    elseif uInt == 3 then
        local groupId = net.ReadUInt(32)

        RCD.AdvancedConfiguration["groupsList"][groupId] = nil
        reloadGroups()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
    
    --[[ Open the admin menu ]]
    elseif uInt == 4 then
        RCD.Settings()

    --[[ Add into the table all vehicles ]]
    elseif uInt == 5 then
        local bytesAmount = net.ReadUInt(32)
        local unCompressTable = util.Decompress(net.ReadData(bytesAmount)) or ""
        local vehicleTable = util.JSONToTable(unCompressTable)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        RCD.AdvancedConfiguration["vehiclesList"] = vehicleTable

        hook.Run("RCD:VehiclesLoaded")

    --[[ Add into the table one vehicle ]]
    elseif uInt == 6 then
        local name = net.ReadString()
        local price = net.ReadUInt(32)
        local class = net.ReadString()
        local optionsCount = net.ReadUInt(12)

        local options = {}
        for i=1, optionsCount do
            local valueType = net.ReadString()
            local key = net.ReadString()

            local value = net["Read"..RCD.TypeNet[valueType]](((RCD.TypeNet[valueType] == "Int") and 32))
            options[key] = value
        end
        
        local groupId = net.ReadUInt(32)
        local vehicleId = net.ReadUInt(32)

        local tableToAdd = {
            ["name"] = name,
            ["price"] = price,
            ["class"] = class,
            ["options"] = options,
            ["groupId"] = groupId,
            ["id"] = vehicleId,
        }

        RCD.AdvancedConfiguration["vehiclesList"] = RCD.AdvancedConfiguration["vehiclesList"] or {}
        RCD.AdvancedConfiguration["vehiclesList"][vehicleId] = tableToAdd
        
        if IsValid(vehicleMenu) then vehicleMenu:Remove() end
        RCD.AdminMenu()

    --[[ Remove one vehicle with his uniqueid ]]
    elseif uInt == 7 then
        local vehicleId = net.ReadUInt(32)

        RCD.AdvancedConfiguration["vehiclesList"][vehicleId] = nil
        reloadVehicles()
        
    --[[ Open the npc menu to edit infos ]]
    elseif uInt == 8 then
        local npcId = net.ReadUInt(32)
        local model = net.ReadString()
        local name = net.ReadString()
        local disableShop = net.ReadBool()
        local disableGarage = net.ReadBool()
        local class = net.ReadString()

        if class == "rcd_cardealer" then
            local groupsCount = net.ReadUInt(12)
            local npcGroups = {}
            for i=1, groupsCount do
                local groupsId = net.ReadUInt(32)
                local groupActivate = net.ReadBool()

                npcGroups[groupsId] = groupActivate
            end

            local plateformsCount = net.ReadUInt(12)
            local plateforms = {}
            for i=1, plateformsCount do
                local pos, ang = net.ReadVector(), net.ReadAngle()

                plateforms[#plateforms + 1] = {
                    ["pos"] = pos,
                    ["ang"] = ang
                }
            end

            local infoTable = {
                ["id"] = npcId,
                ["model"] = model,
                ["name"] = name,
                ["groups"] = npcGroups,
                ["plateforms"] = plateforms,
                ["disableShop"] = disableShop,
                ["disableGarage"] = disableGarage,
            }

            RCD.NPCMenu(npcId, infoTable)
        else
            local infoTable = {
                ["id"] = npcId,
                ["model"] = model,
                ["name"] = name,
            }

            RCD.NPCResellerMenu(npcId, infoTable)
        end

    --[[ Place all plateforms ]]
    elseif uInt == 9 then
        local plateformTableCount = net.ReadUInt(12)

        for i=1, plateformTableCount do
            local pos, ang = net.ReadVector(), net.ReadAngle()

            RCD.CreateRCDPlateform(pos, ang)
        end

    --[[ Load settings ]]
    elseif uInt == 10 then
        local settingsCount = net.ReadUInt(12)

        for i=1, settingsCount do
            local valueType = net.ReadString()
            local key = net.ReadString()
            local value = net["Read"..RCD.TypeNet[valueType]](((RCD.TypeNet[valueType] == "Int") and 32))

            RCD.DefaultSettings[key] = value
        end

        if istable(simfphys) then
            RunConsoleCommand("cl_simfphys_hud", RCD.DefaultSettings["activateSimfphysSpeedometer"] and 1 or 0)
        end
    end
end)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_admin_html.lua",[=[
--[[
    Template HTML/CSS/JS du menu admin (/rcd) — même habillage que le menu joueur.
    Injecté par cl_admin_menu.lua (__PAYLOAD__). Pont JS -> Lua : gmod.* ; Lua -> JS : window.RCD_Admin*.
]]

RCD.AdminHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Sunset Auto — Administration</title>
<link href="https://fonts.googleapis.com/css2?family=Barlow:ital,wght@0,500;0,600;0,700;0,800;1,800&family=Noto+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
:root{
  --page:#e3e4e7;--card:#ffffff;--line:#d6d8dc;--line2:#c2c5cb;
  --ink:#17181b;--ink2:#34363c;--muted:#6f727a;--faint:#a3a6ad;
  --top:#0d0d10;--red:#d5202f;--yellow:#f5c400;--gold:#c98a12;
  --green:#22a24a;--green-bg:#e8f6ec;--blue:#2f78c4;--blue-bg:#e6f0fb;
  --sun1:#ffb155;--sun2:#ff7a48;--sun3:#ff4d6d;
  --fh:'Barlow','Segoe UI',Arial,sans-serif;--fb:'Noto Sans','Segoe UI',Arial,sans-serif;
}
html{font-size:calc(100vw / 120)}
@media (max-width:1300px){html{font-size:10px}}
*{box-sizing:border-box;margin:0;padding:0}
html,body{height:100%;width:100%}
body{font-family:var(--fb);color:var(--ink);background:var(--page);overflow:hidden;-webkit-font-smoothing:antialiased;-webkit-user-select:none;user-select:none;opacity:1;transition:opacity .18s}
body.closing{opacity:0}
button,input,select{font:inherit;color:inherit}
button{cursor:pointer;background:none;border:0}
svg{display:block}
input,select{-webkit-user-select:text;user-select:text}
#app{height:100%;display:flex;flex-direction:column}

/* ---------- barre noire ---------- */
#topbar{height:3.1rem;background:var(--top);color:#fff;display:flex;align-items:stretch;flex:none;font-family:var(--fh);position:relative;z-index:5}
#topbar .seg{display:flex;align-items:center;padding:0 1rem;border-right:1px solid rgba(255,255,255,.1)}
#topbar .seg>*+*{margin-left:.6rem}
#topbar .seg.push{margin-left:auto}
#topbar .seg:last-child{border-right:0}
#topbar .lab{font-size:.68rem;letter-spacing:.08em;text-transform:uppercase;color:#9d9fa8;line-height:1}
#topbar .val{font-size:.95rem;font-weight:700;letter-spacing:.02em;line-height:1.1;white-space:nowrap}
#topbar .stack{display:flex;flex-direction:column}
#topbar .stack>*+*{margin-top:.18rem}
#topbar .logo img{width:2.1rem;height:2.1rem;border-radius:.4rem;object-fit:cover;background:#222}
#topbar .logo b{font-style:italic;font-weight:800;font-size:1.05rem;letter-spacing:.02em;white-space:nowrap}
#topbar .logo small{display:block;font-size:.62rem;color:#9d9fa8;letter-spacing:.14em;text-transform:uppercase;font-style:normal;font-weight:600;white-space:nowrap}
#topbar .tag{font-size:.7rem;padding:.18rem .5rem;border-radius:.25rem;background:#2b2b31;color:#dcdde3;letter-spacing:.06em;text-transform:uppercase;font-weight:600}
#topbar .close{width:2.2rem;height:2.2rem;border-radius:.4rem;display:flex;align-items:center;justify-content:center}
#topbar .close svg{width:1rem;height:1rem;fill:#c9cad0}
#topbar .close:hover{background:#2a2a30} #topbar .close:hover svg{fill:#fff}

/* ---------- structure ---------- */
#body{flex:1;min-height:0;display:grid;grid-template-columns:15rem 1fr;grid-gap:1.2rem;gap:1.2rem;padding:1.1rem 2.4rem 1.4rem}
.nav{background:#fff;border:1px solid var(--line);border-radius:.7rem;padding:.6rem;display:flex;flex-direction:column;align-self:start}
.nav button{display:flex;align-items:center;padding:.65rem .8rem;border-radius:.45rem;font-family:var(--fh);text-transform:uppercase;letter-spacing:.08em;font-size:.78rem;font-weight:700;color:var(--ink2);text-align:left;margin-bottom:.2rem;white-space:nowrap}
.nav button svg{width:1rem;height:1rem;fill:var(--muted);margin-right:.6rem;flex:none}
.nav button b{margin-left:auto;font-size:.7rem;color:var(--faint);font-weight:700}
.nav button:hover{background:#f3f3f6}
.nav button.on{background:var(--ink);color:#fff} .nav button.on svg{fill:#fff} .nav button.on b{color:#bbb}
.nav .wm{padding:.4rem .8rem .9rem;border-bottom:1px solid var(--line);margin-bottom:.5rem}
.nav .wm .mark{font-family:var(--fh);font-style:italic;font-weight:800;font-size:1.5rem;line-height:1;color:#1d1e22;white-space:nowrap}
.nav .wm .mark em{font-style:italic;color:var(--sun2)}
.nav .wm small{display:block;font-family:var(--fh);font-size:.62rem;letter-spacing:.14em;text-transform:uppercase;color:var(--muted);font-weight:600;margin-top:.2rem}
.panel{background:#fff;border:1px solid var(--line);border-radius:.7rem;min-height:0;overflow-y:auto;display:flex;flex-direction:column;position:relative}
.panel::-webkit-scrollbar{width:.45rem}.panel::-webkit-scrollbar-thumb{background:#c9ccd2;border-radius:99px}
.phead{display:flex;align-items:center;padding:.9rem 1.3rem;border-bottom:1px solid var(--line);position:sticky;top:0;background:#fff;z-index:2}
.phead>*+*{margin-left:1rem}
.phead h2{font-family:var(--fh);font-weight:800;font-size:1.2rem;text-transform:uppercase;letter-spacing:.06em;white-space:nowrap}
.phead .sub{font-size:.74rem;color:var(--muted)}
.spacer{flex:1}
.back{display:inline-flex;align-items:center;font-family:var(--fh);text-transform:uppercase;letter-spacing:.1em;font-size:.76rem;font-weight:700;color:var(--ink2);padding:.4rem .2rem;white-space:nowrap}
.back svg{width:.8rem;height:.8rem;fill:var(--ink2);margin-right:.5rem}
.back:hover{color:var(--red)} .back:hover svg{fill:var(--red)}

/* ---------- composants ---------- */
.search{display:flex;align-items:center;background:#fff;border:1px solid var(--line2);border-radius:.4rem;padding:0 .7rem;height:2.2rem;min-width:14rem}
.search svg{width:.9rem;height:.9rem;fill:var(--muted);margin-right:.5rem;flex:none}
.search input{border:0;outline:0;background:none;flex:1;min-width:0;font-size:.85rem}
.search input::placeholder{color:var(--faint)}
.btn{height:2.5rem;border-radius:.45rem;font-family:var(--fh);font-weight:700;text-transform:uppercase;letter-spacing:.08em;font-size:.8rem;display:inline-flex;align-items:center;justify-content:center;padding:0 1rem;border:1px solid transparent;white-space:nowrap;transition:transform .1s}
.btn svg{width:1rem;height:1rem;fill:currentColor;margin-right:.5rem;flex:none}
.btn:hover{transform:translateY(-1px)}
.btn.primary{background:linear-gradient(90deg,var(--sun1),var(--sun2),var(--sun3));color:#fff;box-shadow:0 .4rem 1rem rgba(255,122,72,.3)}
.btn.dark{background:var(--ink);color:#fff}
.btn.ghost{background:#fff;border-color:var(--line2);color:var(--ink2)}
.btn.danger{background:#fff;border-color:#f3c3c8;color:var(--red)}
.btn.sm{height:2.1rem;font-size:.72rem;padding:0 .75rem}
.btn.disabled{background:#f0f1f3;color:var(--faint);border-color:var(--line);cursor:default;box-shadow:none}
.btn.disabled:hover{transform:none}
.rows{display:flex;flex-direction:column}
.row{display:grid;align-items:center;grid-gap:1rem;gap:1rem;padding:.6rem 1.3rem;border-bottom:1px solid var(--line)}
.row:hover{background:#f7f7f9}
.row .name{font-family:var(--fh);font-weight:700;font-size:.98rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .cell{font-size:.78rem;color:var(--ink2);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .cell small{display:block;font-size:.62rem;color:var(--muted);text-transform:uppercase;letter-spacing:.08em}
.row .acts{display:flex;justify-content:flex-end}
.row .acts>*+*{margin-left:.4rem}
.ib{width:2.1rem;height:2.1rem;border-radius:.4rem;border:1px solid var(--line2);background:#fff;display:inline-flex;align-items:center;justify-content:center}
.ib svg{width:.9rem;height:.9rem;fill:var(--ink2)}
.ib:hover{border-color:var(--ink)} .ib.del:hover{border-color:var(--red)} .ib.del:hover svg{fill:var(--red)}
.thumb{width:5.4rem;padding-bottom:62%;border-radius:.3rem;position:relative;overflow:hidden;background:radial-gradient(120% 90% at 50% 20%,#fbfbfc,#dfe1e5)}
.thumb img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.thumb .ph{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center}
.thumb .ph svg{width:1.6rem;height:1.6rem;fill:#c3c6cc}
.thumb.none img{display:none}
.warn{font-family:var(--fh);font-size:.6rem;font-weight:700;letter-spacing:.08em;text-transform:uppercase;padding:.18rem .42rem;border-radius:.22rem;background:#fff4e0;color:#b25e00;border:1px solid #f3d9a8;display:inline-block;margin:.1rem .3rem .1rem 0;white-space:nowrap}
.warn.ok{background:var(--green-bg);color:var(--green);border-color:#bfe4cb}
.warn.gold{background:#fff7e0;color:var(--gold);border-color:#f0d9a0}
.empty{text-align:center;color:var(--muted);padding:3rem 0;font-size:.9rem}
.form{padding:1rem 1.3rem 1.4rem;display:grid;grid-gap:1rem;gap:1rem}
.fs{border:1px solid var(--line);border-radius:.6rem;padding:1rem 1.1rem;display:grid;grid-gap:.8rem;gap:.8rem}
.fs h3{font-family:var(--fh);font-weight:800;text-transform:uppercase;letter-spacing:.12em;font-size:.76rem;color:var(--ink2);display:flex;align-items:center;cursor:pointer}
.fs h3::before{content:"";width:.5rem;height:.5rem;border-right:2px solid var(--red);border-bottom:2px solid var(--red);transform:rotate(45deg);margin-right:.6rem;transition:transform .12s}
.fs.closed h3::before{transform:rotate(-45deg)}
.fs.closed>*:not(h3){display:none}
.fs h3 small{font-weight:500;letter-spacing:0;text-transform:none;color:var(--muted);font-size:.7rem;margin-left:.5rem}
.g2{display:grid;grid-template-columns:1fr 1fr;grid-gap:.8rem;gap:.8rem} .g3{display:grid;grid-template-columns:1fr 1fr 1fr;grid-gap:.8rem;gap:.8rem}
.f label{display:block;font-size:.64rem;text-transform:uppercase;letter-spacing:.1em;color:var(--muted);font-weight:700;margin-bottom:.3rem}
.f label b{color:var(--red)}
.f input,.f select{width:100%;height:2.4rem;border:1px solid var(--line2);border-radius:.4rem;padding:0 .7rem;font-size:.85rem;background:#fff;outline:0}
.f input:focus,.f select:focus{border-color:var(--ink)}
.f .help{font-size:.66rem;color:var(--muted);margin-top:.3rem}
.line{display:flex;align-items:center;justify-content:space-between;padding:.5rem .7rem;border:1px solid var(--line);border-radius:.4rem;min-height:2.9rem}
.line .t{font-size:.8rem;font-weight:600;padding-right:.8rem}
.line .t small{display:block;font-size:.64rem;color:var(--muted);font-weight:500}
.line .r{display:flex;align-items:center;flex:none}
.line .r>*+*{margin-left:.5rem}
.line input,.line select{height:2rem;border:1px solid var(--line2);border-radius:.35rem;padding:0 .5rem;font-size:.8rem;background:#fff;outline:0}
.line input.num{width:7rem;text-align:right}
.line input.txt{width:14rem}
.line select{max-width:14rem}
.tg{width:2.6rem;height:1.4rem;border-radius:99px;background:#cfd2d8;position:relative;cursor:pointer;flex:none}
.tg::after{content:"";position:absolute;top:.2rem;left:.2rem;width:1rem;height:1rem;border-radius:50%;background:#fff;transition:left .12s;box-shadow:0 1px 2px rgba(0,0,0,.2)}
.tg.on{background:var(--green)} .tg.on::after{left:1.4rem}
.kbd{font-family:Consolas,monospace;font-size:.78rem;background:#f3f3f5;border:1px solid var(--line2);border-radius:.3rem;padding:.3rem .55rem;min-width:6rem;text-align:center}
.kbd.cap{background:#fff4e0;border-color:#f3d9a8;color:#b25e00;font-family:var(--fh);text-transform:uppercase;letter-spacing:.06em;font-weight:700}
.chk{display:grid;grid-template-columns:repeat(3,1fr);grid-gap:.4rem;gap:.4rem}
.ck{display:flex;align-items:center;padding:.5rem .6rem;border:1px solid var(--line);border-radius:.4rem;font-size:.8rem;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ck i{width:1rem;height:1rem;border-radius:.25rem;border:1px solid var(--line2);margin-right:.5rem;flex:none;display:flex;align-items:center;justify-content:center;font-style:normal}
.ck i svg{width:.7rem;height:.7rem;fill:#fff;display:none}
.ck.on{border-color:var(--green);background:var(--green-bg)} .ck.on i{background:var(--green);border-color:var(--green)} .ck.on i svg{display:block}
.swatches{display:grid;grid-template-columns:repeat(12,1fr);grid-gap:.35rem;gap:.35rem;flex:1;margin-right:.8rem}
.sw{padding-bottom:100%;border-radius:.3rem;border:2px solid transparent;cursor:pointer;box-shadow:inset 0 0 0 1px rgba(0,0,0,.12)}
.sw.on{border-color:var(--ink)}
.cprev{width:2rem;height:2rem;border-radius:.35rem;box-shadow:inset 0 0 0 1px rgba(0,0,0,.15);flex:none}
.hexin{width:6.5rem!important;font-family:Consolas,monospace}
.picker{position:relative}
.picker .list{position:absolute;left:0;right:0;top:100%;margin-top:.2rem;background:#fff;border:1px solid var(--line2);border-radius:.4rem;max-height:14rem;overflow-y:auto;z-index:9;box-shadow:0 .6rem 1.2rem rgba(0,0,0,.14)}
.picker .list div{padding:.45rem .7rem;font-size:.8rem;cursor:pointer;border-bottom:1px solid var(--line)}
.picker .list div small{display:block;color:var(--muted);font-size:.64rem}
.picker .list div:hover{background:#f3f3f6}
.stage{position:relative;border-radius:.6rem;overflow:hidden;background:radial-gradient(90% 70% at 40% 40%,#5e6470 0%,#2c2f36 45%,#101114 100%);padding-bottom:62%}
.stage .hint{position:absolute;left:.8rem;bottom:.6rem;font-size:.66rem;color:#b9bbc4;letter-spacing:.06em;font-family:var(--fh);text-transform:uppercase}
.stage .nomodel{position:absolute;left:0;right:0;top:44%;text-align:center;color:#8d9096;font-size:.8rem}
#stagehole{position:absolute;left:0;top:0;right:0;bottom:1.8rem}
.rng{display:grid;grid-template-columns:6rem 1fr 3.4rem;align-items:center;grid-gap:.6rem;gap:.6rem;font-size:.7rem;color:var(--ink2);text-transform:uppercase;letter-spacing:.08em;font-family:var(--fh);font-weight:600}
.rng input{-webkit-appearance:none;appearance:none;height:.45rem;border-radius:99px;background:#dfe1e5;outline:0;width:100%}
.rng input::-webkit-slider-thumb{-webkit-appearance:none;width:1rem;height:1rem;border-radius:50%;background:var(--ink);cursor:pointer}
.rng b{text-align:right;font-family:Consolas,monospace;font-weight:600}
.ffoot{display:flex;justify-content:flex-end;position:sticky;bottom:0;background:#fff;padding:.8rem 1.3rem;border-top:1px solid var(--line);z-index:2}
.ffoot>*+*{margin-left:.6rem}
.two{display:grid;grid-template-columns:1fr 1.25fr;grid-gap:1rem;gap:1rem;align-items:start}
.note{font-size:.72rem;color:var(--muted);padding:.2rem 0}
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(10,10,14,.62);display:none;align-items:center;justify-content:center;z-index:50}
#modal.show{display:flex}
#modal .box{width:30rem;max-width:90%;background:#fff;color:var(--ink);border-radius:.7rem;padding:1.4rem 1.5rem;box-shadow:0 1rem 2rem rgba(0,0,0,.35)}
#modal h3{font-family:var(--fh);font-weight:800;font-size:1.2rem;text-transform:uppercase;letter-spacing:.04em;margin-bottom:.5rem}
#modal p{font-size:.86rem;color:var(--ink2);line-height:1.45}
#modal .mbtn{display:grid;grid-template-columns:1fr 1fr;grid-gap:.6rem;gap:.6rem;margin-top:1.2rem}
.toast{position:absolute;right:1.4rem;bottom:1.4rem;background:var(--ink);color:#fff;padding:.6rem 1rem;border-radius:.45rem;font-size:.8rem;z-index:60;display:none}
.toast.show{display:block}
/* ---------- écrans étroits ---------- */
@media (max-width:1300px){
  #body{grid-template-columns:11rem 1fr;padding:.8rem 1rem 1rem}
  .two{grid-template-columns:1fr}
  .row{grid-template-columns:5.4rem 1fr auto !important}
  .row .cell{display:none}
  .chk{grid-template-columns:1fr 1fr}
  .g3{grid-template-columns:1fr 1fr}
  .swatches{grid-template-columns:repeat(8,1fr)}
  .phead .sub{display:none}
}
</style>
</head>
<body>
<svg width="0" height="0" style="position:absolute">
  <symbol id="i-car" viewBox="0 0 24 24"><path d="M18.9 6.5A1.5 1.5 0 0 0 17.5 5.5h-11c-.6 0-1.2.4-1.4 1L3 12v8a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-1h12v1a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-8l-2.1-5.5zM6.5 16a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zm11 0a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zM5 11l1.5-4h11l1.5 4H5z"/></symbol>
  <symbol id="i-list" viewBox="0 0 24 24"><path d="M3 5h18v3H3zm0 5.5h18v3H3zM3 16h18v3H3z"/></symbol>
  <symbol id="i-cog" viewBox="0 0 24 24"><path d="M19.4 13a7.6 7.6 0 0 0 0-2l2.1-1.6-2-3.5-2.5 1a7.6 7.6 0 0 0-1.7-1L15 3H9l-.3 2.9a7.6 7.6 0 0 0-1.7 1l-2.5-1-2 3.5L4.6 11a7.6 7.6 0 0 0 0 2l-2.1 1.6 2 3.5 2.5-1a7.6 7.6 0 0 0 1.7 1L9 21h6l.3-2.9a7.6 7.6 0 0 0 1.7-1l2.5 1 2-3.5-2.1-1.6zM12 15.5a3.5 3.5 0 1 1 0-7 3.5 3.5 0 0 1 0 7z"/></symbol>
  <symbol id="i-users" viewBox="0 0 24 24"><path d="M16 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm-8 0a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm0 2c-2.3 0-7 1.2-7 3.5V19h14v-2.5C15 14.2 10.3 13 8 13zm8 0h-.9c1.2.8 1.9 1.9 1.9 3.5V19h6v-2.5c0-2.3-4.7-3.5-7-3.5z"/></symbol>
  <symbol id="i-pin" viewBox="0 0 24 24"><path d="M12 2a7 7 0 0 0-7 7c0 5.2 7 13 7 13s7-7.8 7-13a7 7 0 0 0-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/></symbol>
  <symbol id="i-plus" viewBox="0 0 24 24"><path d="M11 5h2v6h6v2h-6v6h-2v-6H5v-2h6z"/></symbol>
  <symbol id="i-edit" viewBox="0 0 24 24"><path d="M3 17.3V21h3.7L17.8 9.9l-3.7-3.7L3 17.3zm17.7-10.2a1 1 0 0 0 0-1.4l-2.4-2.4a1 1 0 0 0-1.4 0l-1.8 1.8 3.7 3.7 1.9-1.7z"/></symbol>
  <symbol id="i-del" viewBox="0 0 24 24"><path d="M6 19a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"/></symbol>
  <symbol id="i-search" viewBox="0 0 24 24"><path d="M15.5 14h-.8l-.3-.3A6.5 6.5 0 1 0 14 15.5l.3.3v.8l5 5 1.5-1.5-5-5zm-6 0a4.5 4.5 0 1 1 0-9 4.5 4.5 0 0 1 0 9z"/></symbol>
  <symbol id="i-back" viewBox="0 0 24 24"><path d="M20 11H7.8l5.6-5.6L12 4l-8 8 8 8 1.4-1.4L7.8 13H20z"/></symbol>
  <symbol id="i-close" viewBox="0 0 24 24"><path d="M19 6.4 17.6 5 12 10.6 6.4 5 5 6.4l5.6 5.6L5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6z"/></symbol>
  <symbol id="i-check" viewBox="0 0 24 24"><path d="M9.5 16.2 5.3 12l-1.4 1.4 5.6 5.6 12-12-1.4-1.4z"/></symbol>
  <symbol id="i-user" viewBox="0 0 24 24"><path d="M12 12a5 5 0 1 0 0-10 5 5 0 0 0 0 10zm0 2c-3.3 0-10 1.7-10 5v3h20v-3c0-3.3-6.7-5-10-5z"/></symbol>
  <symbol id="i-save" viewBox="0 0 24 24"><path d="M17 3H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V7l-4-4zm-5 16a3 3 0 1 1 0-6 3 3 0 0 1 0 6zm3-10H5V5h10v4z"/></symbol>
  <symbol id="i-refresh" viewBox="0 0 24 24"><path d="M17.6 6.4A8 8 0 0 0 4.3 10h2.1a6 6 0 0 1 9.8-2.2L13.5 10H20V3.5l-2.4 2.9zM6.4 17.6A8 8 0 0 0 19.7 14h-2.1a6 6 0 0 1-9.8 2.2l2.7-2.2H4v6.5l2.4-2.9z"/></symbol>
</svg>

<div id="app">
  <header id="topbar">
    <div class="seg logo">
      <img id="tb-logo" alt="" src="">
      <div><b>SUNSET <span style="color:#ffb155">AUTO</span></b><small>Administration</small></div>
    </div>
    <div class="seg"><div class="stack"><span class="lab">Connecté</span><span class="val" id="tb-name"></span></div><span class="tag" id="tb-group"></span></div>
    <div class="seg push"><span class="lab" id="tb-hint">Échap = retour / fermer</span></div>
    <div class="seg"><button class="close" id="btn-close" title="Fermer"><svg><use href="#i-close"/></svg></button></div>
  </header>
  <div id="body">
    <nav class="nav" id="nav"></nav>
    <div class="panel" id="panel"></div>
  </div>
</div>
<div id="modal"></div>
<div class="toast" id="toast"></div>

<script>
var P = __PAYLOAD__;
var st = {view:'vehicles', q:'', form:null, gform:null, sdraft:{}, pdata:null, pchanges:{}, npc:null, capture:null, modelInfo:null, modal:false, onOk:null, pick:'', closed:{}};
var NB = ' ';
var SWATCHES=['#f8f7fc','#e8e8e8','#9aa3ad','#5b5f66','#2b2d33','#101318','#f2c40c','#f0b429','#ff7a48','#e0342b','#d5202f','#8b1a1a','#ff4d6d','#c02c7c','#7a2fb8','#3a3d9e','#1d5bd6','#2c63c9','#00b5c9','#2f7d4a','#22a24a','#8bc34a','#8b5a2b','#e9d27a'];

function G(fn){var a=Array.prototype.slice.call(arguments,1);try{if(window.gmod&&gmod[fn])return gmod[fn].apply(null,a);}catch(e){}}
function snd(){G('PlaySound','click');}
function $(s){return document.querySelector(s);}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function fmt(n){n=Math.round(n||0);var neg=n<0;n=Math.abs(n);return (neg?'-':'')+String(n).replace(/\B(?=(\d{3})+(?!\d))/g,NB);}
function money(n){return (P.currency==='€')?(fmt(n)+' €'):(P.currency||'$')+fmt(n);}
function copy(o){return JSON.parse(JSON.stringify(o==null?null:o));}
function L(k){return (P.labels&&P.labels[k])||k;}
function groupName(id){for(var i=0;i<P.groups.length;i++)if(P.groups[i].id==id)return P.groups[i].name;return '?';}
function vehById(id){for(var i=0;i<P.vehicles.length;i++)if(P.vehicles[i].id==id)return P.vehicles[i];return null;}
function grpById(id){for(var i=0;i<P.groups.length;i++)if(P.groups[i].id==id)return P.groups[i];return null;}
function classById(c){for(var i=0;i<(P.classes||[]).length;i++)if(P.classes[i].c===c)return P.classes[i];return null;}
function hex2rgb(h){h=String(h||'').replace('#','');if(h.length===3)h=h[0]+h[0]+h[1]+h[1]+h[2]+h[2];if(!/^[0-9a-fA-F]{6}$/.test(h))return null;return {r:parseInt(h.substr(0,2),16),g:parseInt(h.substr(2,2),16),b:parseInt(h.substr(4,2),16)};}
function rgb2hex(c){if(!c)return '#ffffff';var h=function(n){n=Math.max(0,Math.min(255,Math.round(n||0)));return ('0'+n.toString(16)).slice(-2);};return '#'+h(c.r)+h(c.g)+h(c.b);}
function toast(t){var el=$('#toast');el.textContent=t;el.className='toast show';clearTimeout(st.toastT);st.toastT=setTimeout(function(){el.className='toast';},2200);}

/* ---------- navigation ---------- */
var NAV=[['vehicles','i-car','Véhicules'],['groups','i-list','Groupes'],['settings','i-cog','Paramètres'],['players','i-users','Joueurs']];
function navKey(v){return {vehicle:'vehicles',group:'groups',player:'players'}[v]||v;}
function renderNav(){
  var h='<div class="wm"><div class="mark">SUNSET <em>AUTO</em></div><small>Admin · concessionnaire</small></div>';
  for(var i=0;i<NAV.length;i++){var n=NAV[i],cnt=n[0]==='vehicles'?P.vehicles.length:n[0]==='groups'?P.groups.length:n[0]==='players'?P.players.length:'';h+='<button class="'+(navKey(st.view)===n[0]?'on':'')+'" data-nav="'+n[0]+'"><svg><use href="#'+n[1]+'"/></svg>'+n[2]+(cnt!==''?'<b>'+cnt+'</b>':'')+'</button>';}
  if(st.npc)h+='<button class="'+(st.view==='npc'?'on':'')+'" data-nav="npc"><svg><use href="#i-pin"/></svg>PNJ #'+st.npc.id+'</button>';
  $('#nav').innerHTML=h;
}
function show(view){
  st.view=view; renderNav();
  if(view!=='vehicle')G('SetStage','');
  var r={vehicles:renderVehicles,vehicle:renderVehicleForm,groups:renderGroups,group:renderGroupForm,settings:renderSettings,players:renderPlayers,player:renderPlayer,npc:renderNPC}[view];
  if(r)r();
  $('#panel').scrollTop=0;
}

/* ---------- véhicules : liste ---------- */
function thumb(v){var u=(v.options||{}).image1||'';return '<div class="thumb'+(u?'':' none')+'">'+(u?'<img src="'+esc(u)+'" onerror="this.parentNode.className+=\' none\'">':'')+'<div class="ph"><svg><use href="#i-car"/></svg></div></div>';}
function vehWarn(v){
  var o=v.options||{},w='',miss=0;
  ['brand','country','year','category','drivetrain','aspiration'].forEach(function(k){if(!(o[k]||'').trim())miss++;});
  var ph=[o.image1,o.image2,o.image3].filter(function(u){return !!(u||'').trim();}).length;
  if(ph<3)w+='<span class="warn">Photos '+ph+'/3</span>';
  if(miss)w+='<span class="warn">'+miss+' info'+(miss>1?'s':'')+' N/C</span>';
  if(o.coinsEnabled&&+o.coinsPrice>0)w+='<span class="warn gold">'+fmt(+o.coinsPrice)+' Suncoins</span>';
  if(o.cantBuyVehicle)w+='<span class="warn">Non achetable</span>';
  if(!w)w='<span class="warn ok">Complet</span>';
  return w;
}
function renderVehicles(){
  var q=st.q.toLowerCase(), list=P.vehicles.filter(function(v){return !q||((v.name||'')+' '+(v.class||'')+' '+((v.options||{}).brand||'')+' '+groupName(v.groupId)).toLowerCase().indexOf(q)>=0;});
  var h='<div class="phead"><h2>'+esc(L('vehicles'))+'</h2><span class="sub">'+P.vehicles.length+' véhicules · '+P.vehicles.filter(function(v){return vehWarn(v).indexOf('warn ok')<0;}).length+' à compléter</span><div class="spacer"></div><label class="search"><svg><use href="#i-search"/></svg><input id="vq" placeholder="Filtrer…" value="'+esc(st.q)+'"></label><button class="btn dark sm" data-act="newvehicle"><svg><use href="#i-plus"/></svg>'+esc(L('createVehicle'))+'</button></div><div class="rows">';
  if(!list.length)h+='<div class="empty">Aucun véhicule.</div>';
  for(var i=0;i<list.length;i++){var v=list[i],o=v.options||{};
    h+='<div class="row" style="grid-template-columns:5.4rem 1.4fr 1fr .9fr .9fr 1.4fr auto" data-edit="'+v.id+'">'+thumb(v)
      +'<div><div class="name">'+esc(v.name)+'</div><div class="cell" style="color:var(--muted)">#'+v.id+' · '+esc(o.brand||'N/C')+'</div></div>'
      +'<div class="cell"><small>Classe</small>'+esc(v.class)+'</div><div class="cell"><small>Groupe</small>'+esc(groupName(v.groupId))+'</div>'
      +'<div class="cell"><small>Prix</small>'+money(v.price)+'</div><div>'+vehWarn(v)+'</div>'
      +'<div class="acts"><button class="ib" data-edit="'+v.id+'" title="Modifier"><svg><use href="#i-edit"/></svg></button><button class="ib del" data-delveh="'+v.id+'" title="Supprimer"><svg><use href="#i-del"/></svg></button></div></div>';
  }
  $('#panel').innerHTML=h+'</div>';
}

/* ---------- véhicules : formulaire ---------- */
function newForm(v){
  var f={id:v?v.id:null,name:v?v.name:'',class:v?v.class:'',groupId:v?v.groupId:(P.groups[0]?P.groups[0].id:0),price:v?v.price:0,options:copy(v?v.options:{})||{}};
  P.vehicleSchema.forEach(function(sec){(sec.items||[]).forEach(function(it){if(f.options[it.k]==null)f.options[it.k]=copy(it.def);});});
  if(!f.options.angle)f.options.angle={p:0,y:0,r:0};
  if(f.options.scale==null)f.options.scale=1;
  return f;
}
function previewPayload(){var f=st.form,o=f.options;return {class:f.class,angle:o.angle,scale:o.scale,color:o.defaultColor,skin:o.skin||0,bodygroups:o.defaultBodygroups||{}};}
var pvT=null;function pushPreview(){clearTimeout(pvT);pvT=setTimeout(function(){if(st.view==='vehicle'&&st.form&&st.form.class)G('Preview',JSON.stringify(previewPayload()));},40);}
function syncStage(){if(st.view!=='vehicle'||st.modal){G('SetStage','');return;}var el=$('#stagehole');if(!el)return;var r=el.getBoundingClientRect();G('SetStage',JSON.stringify({x:Math.round(r.left),y:Math.round(r.top),w:Math.round(r.width),h:Math.round(r.height)}));}
window.addEventListener('resize',function(){setTimeout(syncStage,50);});
function field(it,val,scope){
  var k=it.k,id='data-o="'+k+'"';
  if(it.t==='bool')return '<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><div class="tg'+(val?' on':'')+'" '+id+'></div></div></div>';
  if(it.t==='number')return '<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><input class="num" type="number" step="any" '+id+' value="'+esc(val==null?'':val)+'"></div></div>';
  if(it.t==='text')return '<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><input class="txt" type="text" '+id+' value="'+esc(val==null?'':val)+'"></div></div>';
  if(it.t==='select'){var h='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><select '+id+'><option value="">N/C — non configuré</option>';(it.opts||[]).forEach(function(o){var c=o[0],n=o[1];h+='<option value="'+esc(c)+'"'+(String(val)===String(c)?' selected':'')+'>'+esc(n)+'</option>';});return h+'</select></div></div>';}
  if(it.t==='color'){var hx=rgb2hex(val),h2='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r" style="flex:1;justify-content:flex-end"><div class="swatches">';SWATCHES.forEach(function(s){h2+='<div class="sw'+(hx===s?' on':'')+'" data-col="'+k+'" data-hex="'+s+'" style="background:'+s+'"></div>';});return h2+'</div><div class="cprev" style="background:'+hx+'"></div><input class="hexin" type="text" data-hex-in="'+k+'" value="'+hx+'"></div></div>';}
  if(it.t==='skin'){var n=(st.modelInfo&&st.modelInfo.skins)||0,h3='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><select '+id+'>';if(!n)h3+='<option value="'+esc(val||0)+'">'+esc(L('skin'))+' '+esc(val||0)+'</option>';for(var i=0;i<n;i++)h3+='<option value="'+i+'"'+(+val===i?' selected':'')+'>'+esc(L('skin'))+' '+i+'</option>';return h3+'</select></div></div>';}
  if(it.t==='nitro'){var h4='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><select '+id+'>';for(var j=0;j<=3;j++)h4+='<option value="'+j+'"'+(+val===j?' selected':'')+'>'+(j===0?esc(L('none')):esc(L('nitro'))+' '+j)+'</option>';return h4+'</select></div></div>';}
  if(it.t==='bodygroups'){var bgs=(st.modelInfo&&st.modelInfo.bodygroups)||[];if(!bgs.length)return '<div class="line"><div class="t">'+esc(it.l)+'<small>'+(st.form.class?'Aucun bodygroup sur ce modèle':'Choisis d\'abord une classe')+'</small></div></div>';var h5='';bgs.forEach(function(bg){var cur=+((val||{})[String(bg.id)]||0);h5+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+esc(bg.name)+'</small></div><div class="r"><select data-bg="'+bg.id+'">';for(var x=0;x<bg.num;x++)h5+='<option value="'+x+'"'+(cur===x?' selected':'')+'>'+x+' — '+esc((bg.subs||[])[x]||'')+'</option>';h5+='</select></div></div>';});return h5;}
  return '';
}
function renderVehicleForm(){
  var f=st.form; if(!f){st.form=f=newForm(null);}
  var cls=classById(f.class), a=f.options.angle||{p:0,y:0,r:0};
  var h='<div class="phead"><button class="back" data-nav="vehicles"><svg><use href="#i-back"/></svg>Liste</button><h2>'+(f.id?'Modifier · '+esc(f.name):esc(L('createVehicle')))+'</h2><span class="sub">'+(f.id?'id #'+f.id+' — les champs vides s\'affichent « N/C » côté joueur':'')+'</span></div>';
  h+='<div class="form"><div class="two"><div>';
  h+='<div class="fs"><h3 data-sec="view">'+esc(L('vehicleView'))+'<small>cliquer-glisser pour tourner</small></h3><div class="stage"><div id="stagehole"></div>'+(f.class?'':'<div class="nomodel">Choisis une classe pour voir le modèle</div>')+'<div class="hint">Aperçu 3D</div></div>'
    +'<div class="rng"><span>Angle P</span><input type="range" min="-180" max="180" step="1" data-ang="p" value="'+(a.p||0)+'"><b>'+(a.p||0)+'</b></div>'
    +'<div class="rng"><span>Angle Y</span><input type="range" min="-180" max="180" step="1" data-ang="y" value="'+(a.y||0)+'"><b>'+(a.y||0)+'</b></div>'
    +'<div class="rng"><span>Angle R</span><input type="range" min="-180" max="180" step="1" data-ang="r" value="'+(a.r||0)+'"><b>'+(a.r||0)+'</b></div>'
    +'<div class="rng"><span>Échelle</span><input type="range" min="0.1" max="2" step="0.05" data-scale="1" value="'+(f.options.scale||1)+'"><b>'+(f.options.scale||1)+'</b></div>'
    +'<div class="note">L\'angle est appliqué au modèle dans l\'atelier joueur. Le cadrage caméra est automatique.</div></div>';
  h+='</div><div>';
  h+='<div class="fs"><h3 data-sec="core">Identité<small>* obligatoire</small></h3>'
    +'<div class="f"><label>'+esc(L('enterVehicleName'))+' <b>*</b></label><input type="text" data-core="name" value="'+esc(f.name)+'"></div>'
    +'<div class="f picker"><label>'+esc(L('chooseVehicleClass'))+' <b>*</b></label><input type="text" id="clsq" placeholder="Rechercher une classe…" value="'+esc(cls?(cls.n+' ('+cls.c+')'):(f.class||''))+'"><div class="list" id="clslist" style="display:none"></div><div class="help">'+(f.class?esc(f.class)+(cls?' · '+esc(cls.m):''):'Tape pour filtrer parmi '+(P.classes||[]).length+' classes')+'</div></div>'
    +'<div class="g2"><div class="f"><label>'+esc(L('chooseVehicleGroup'))+' <b>*</b></label><select data-core="groupId">';
  P.groups.forEach(function(g){h+='<option value="'+g.id+'"'+(g.id==f.groupId?' selected':'')+'>'+esc(g.name)+'</option>';});
  h+='</select></div><div class="f"><label>'+esc(L('enterVehiclePrice'))+'</label><input type="number" step="1" min="0" data-core="price" value="'+esc(f.price)+'"></div></div></div>';
  P.vehicleSchema.forEach(function(sec){h+='<div class="fs'+(st.closed[sec.id]?' closed':'')+'"><h3 data-sec="'+sec.id+'">'+esc(sec.title)+'</h3>';(sec.items||[]).forEach(function(it){h+=field(it,f.options[it.k]);});h+='</div>';});
  h+='</div></div></div>';
  h+='<div class="ffoot">'+(f.id?'<button class="btn danger" data-delveh="'+f.id+'">Supprimer</button>':'')+'<div class="spacer"></div><button class="btn ghost" data-nav="vehicles">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="savevehicle"><svg><use href="#i-save"/></svg>Enregistrer le véhicule</button></div>';
  $('#panel').innerHTML=h;
  setTimeout(syncStage,60); pushPreview();
}
function renderClassList(q){
  var box=$('#clslist'); if(!box)return; q=(q||'').toLowerCase().trim();
  var list=(P.classes||[]).filter(function(c){return !q||(c.n+' '+c.c).toLowerCase().indexOf(q)>=0;}).slice(0,60);
  if(!q&&!list.length){box.style.display='none';return;}
  box.innerHTML=list.map(function(c){return '<div data-cls="'+esc(c.c)+'">'+esc(c.n)+'<small>'+esc(c.c)+' · '+esc(c.m)+'</small></div>';}).join('')||'<div>Aucune classe</div>';
  box.style.display='block';
}
function saveVehicle(){
  var f=st.form; if(!f.name.trim()){toast('Nom obligatoire');return;} if(!f.class){toast('Classe obligatoire');return;} if(!f.groupId){toast('Groupe obligatoire');return;}
  var o=copy(f.options); for(var k in o){if(typeof o[k]==='string')o[k]=o[k].trim();}
  P.vehicleSchema.forEach(function(sec){(sec.items||[]).forEach(function(it){if(it.t==='number')o[it.k]=+o[it.k]||0;});});
  G('SaveVehicle',JSON.stringify({id:f.id,name:f.name.trim(),class:f.class,groupId:+f.groupId,price:Math.max(0,Math.floor(+f.price||0)),options:o}));
  toast('Enregistrement…');
}

/* ---------- groupes ---------- */
function renderGroups(){
  var h='<div class="phead"><h2>'+esc(L('groups'))+'</h2><span class="sub">'+P.groups.length+' groupes · accès par rang et par métier</span><div class="spacer"></div><button class="btn dark sm" data-act="newgroup"><svg><use href="#i-plus"/></svg>'+esc(L('createGroup'))+'</button></div><div class="rows">';
  if(!P.groups.length)h+='<div class="empty">Aucun groupe. Crée-en un pour y ranger des véhicules.</div>';
  P.groups.forEach(function(g){var nv=P.vehicles.filter(function(v){return v.groupId==g.id;}).length;
    h+='<div class="row" style="grid-template-columns:1.2fr 1fr 1fr .6fr auto" data-editgrp="'+g.id+'"><div><div class="name">'+esc(g.name)+'</div><div class="cell" style="color:var(--muted)">#'+g.id+'</div></div>'
      +'<div class="cell"><small>Rangs</small>'+esc(g.ranks.indexOf('*')>=0?'Tous':(g.ranks.join(', ')||'Aucun'))+'</div><div class="cell"><small>Métiers</small>'+esc(g.jobs.indexOf('*')>=0?'Tous':(g.jobs.join(', ')||'Aucun'))+'</div><div class="cell"><small>Véhicules</small>'+nv+'</div>'
      +'<div class="acts"><button class="ib" data-editgrp="'+g.id+'"><svg><use href="#i-edit"/></svg></button><button class="ib del" data-delgrp="'+g.id+'"><svg><use href="#i-del"/></svg></button></div></div>';});
  $('#panel').innerHTML=h+'</div>';
}
function checkList(items,sel,key){var h='<div class="chk">';items.forEach(function(it){var on=sel.indexOf(it)>=0;h+='<div class="ck'+(on?' on':'')+'" data-'+key+'="'+esc(it)+'"><i><svg><use href="#i-check"/></svg></i>'+esc(it)+'</div>';});return h+'</div>';}
function renderGroupForm(){
  var g=st.gform;
  var h='<div class="phead"><button class="back" data-nav="groups"><svg><use href="#i-back"/></svg>Liste</button><h2>'+(g.id?'Modifier · '+esc(g.name):esc(L('createGroup')))+'</h2></div><div class="form">'
    +'<div class="fs"><h3>Groupe</h3><div class="f"><label>'+esc(L('enterGroupName'))+' <b>*</b></label><input type="text" data-g="name" value="'+esc(g.name)+'"></div></div>'
    +'<div class="fs"><h3>'+esc(L('rankAccess'))+'<small>aucun coché = personne · « * » = tous</small></h3>'+checkList(['*'].concat(P.ranks||[]),g.ranks,'rank')+'</div>'
    +'<div class="fs"><h3>'+esc(L('jobAccess'))+'<small>aucun coché = personne · « * » = tous</small></h3>'+checkList(['*'].concat(P.jobs||[]),g.jobs,'job')+'</div></div>'
    +'<div class="ffoot">'+(g.id?'<button class="btn danger" data-delgrp="'+g.id+'">Supprimer</button>':'')+'<div class="spacer"></div><button class="btn ghost" data-nav="groups">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="savegroup"><svg><use href="#i-save"/></svg>Enregistrer le groupe</button></div>';
  $('#panel').innerHTML=h;
}

/* ---------- paramètres ---------- */
function sVal(k){return (k in st.sdraft)?st.sdraft[k]:P.settings[k];}
function sChanged(){var c={};for(var k in st.sdraft){if(JSON.stringify(st.sdraft[k])!==JSON.stringify(P.settings[k]))c[k]=st.sdraft[k];}return c;}
function renderSettings(){
  var nc=Object.keys(sChanged()).length;
  var h='<div class="phead"><h2>Paramètres</h2><span class="sub">'+esc(L('configureAddon'))+'</span><div class="spacer"></div><span class="sub">'+(nc?nc+' modification'+(nc>1?'s':'')+' non enregistrée'+(nc>1?'s':''):'Aucune modification')+'</span></div><div class="form">';
  P.schema.forEach(function(sec){
    h+='<div class="fs'+(st.closed[sec.id]?' closed':'')+'"><h3 data-sec="'+sec.id+'">'+esc(sec.title)+'</h3>';
    if(sec.buttons){sec.buttons.forEach(function(b){h+='<div class="line"><div class="t">'+esc(b.l)+'</div><div class="r"><button class="btn ghost sm" data-cmd="'+esc(b.cmd)+'">'+esc(L('import'))+'</button></div></div>';});}
    (sec.items||[]).forEach(function(it){var v=sVal(it.k),k=it.k,id='data-s="'+k+'"';
      if(it.t==='bool')h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><div class="tg'+(v?' on':'')+'" '+id+'></div></div></div>';
      else if(it.t==='number')h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><input class="num" type="number" step="any" '+id+' value="'+esc(v==null?'':v)+'"></div></div>';
      else if(it.t==='text')h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><input class="txt" type="text" '+id+' value="'+esc(v==null?'':v)+'"></div></div>';
      else if(it.t==='select'){h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><select '+id+'>';(it.opts||[]).forEach(function(o){h+='<option value="'+esc(o)+'"'+(String(v)===String(o)?' selected':'')+'>'+esc(o)+'</option>';});h+='</select></div></div>';}
      else if(it.t==='key'){var nm=(st.capture===k)?'Appuie sur une touche… (Échap = annuler)':((k in st.sdraft)?(st.knames&&st.knames[k])||('code '+v):(P.keyNames&&P.keyNames[k])||('code '+v));h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><span class="kbd'+(st.capture===k?' cap':'')+'">'+esc(nm)+'</span><button class="btn ghost sm" data-key="'+k+'">Modifier</button></div></div>';}
      else if(it.t==='maxvehicles'){var t=v||{};h+='<div class="line" style="display:block"><div class="t">'+esc(it.l)+'<small>'+k+' — véhicules sortis simultanément, par rang (défaut 1)</small></div><div class="chk" style="margin-top:.6rem">';(it.ranks||[]).forEach(function(r){h+='<div class="line" style="min-height:2.4rem;padding:.3rem .6rem"><div class="t" style="font-weight:500">'+esc(r)+'</div><div class="r"><input class="num" type="number" min="0" step="1" data-mv="'+esc(r)+'" value="'+esc(t[r]!=null?t[r]:1)+'"></div></div>';});h+='</div></div>';}
    });
    h+='</div>';
  });
  h+='</div><div class="ffoot"><button class="btn ghost" data-act="playersfromsettings"><svg><use href="#i-users"/></svg>'+esc(L('adminMenuPlayer'))+'</button><div class="spacer"></div><button class="btn ghost" data-act="resetsettings">Annuler les modifications</button><button class="btn primary'+(nc?'':' disabled')+'" data-act="savesettings"><svg><use href="#i-save"/></svg>'+esc(L('validateSaveSettings'))+'</button></div>';
  $('#panel').innerHTML=h;
}
function updHead(){var el=document.querySelector('.phead .sub:last-child');var nc=Object.keys(sChanged()).length;if(el&&st.view==='settings')el.textContent=nc?nc+' modification'+(nc>1?'s':'')+' non enregistrée'+(nc>1?'s':''):'Aucune modification';var b=document.querySelector('[data-act="savesettings"]');if(b)b.className='btn primary'+(nc?'':' disabled');}

/* ---------- joueurs ---------- */
function renderPlayers(){
  var h='<div class="phead"><h2>'+esc(L('adminMenuPlayer'))+'</h2><span class="sub">Donner ou retirer des véhicules</span><div class="spacer"></div><button class="btn ghost sm" data-act="refreshplayers"><svg><use href="#i-refresh"/></svg>'+esc(L('refreshList'))+'</button></div><div class="form"><div class="two">'
    +'<div class="fs"><h3>'+esc(L('connectedPlayers'))+'<small>'+P.players.length+'</small></h3><div class="rows" style="margin:0 -1.1rem">';
  if(!P.players.length)h+='<div class="empty">Personne en ligne.</div>';
  P.players.forEach(function(p){h+='<div class="row" style="grid-template-columns:2.2rem 1fr auto;padding:.5rem 1.1rem;cursor:pointer" data-player="'+esc(p.sid)+'"><div class="ib" style="border:0;background:#f3f3f6"><svg><use href="#i-user"/></svg></div><div><div class="name">'+esc(p.name)+'</div><div class="cell" style="color:var(--muted)">'+esc(p.sid)+' · '+esc(p.group||'')+'</div></div><div class="acts"><button class="ib" data-player="'+esc(p.sid)+'"><svg><use href="#i-edit"/></svg></button></div></div>';});
  h+='</div></div><div class="fs"><h3>'+esc(L('searchDisconnected'))+'</h3><div class="f"><label>'+esc(L('searchSteamId2'))+'</label><input type="text" id="psearch" placeholder="STEAM_0:… ou 7656119…"></div><button class="btn dark" data-act="searchplayer"><svg><use href="#i-search"/></svg>'+esc(L('searchPlayer'))+'</button><div class="note">Fonctionne aussi pour un joueur déconnecté (SteamID ou SteamID64).</div></div></div></div>';
  $('#panel').innerHTML=h;
}
function renderPlayer(){
  var p=st.pdata; if(!p){show('players');return;}
  var owned=p.owned||[];
  var h='<div class="phead"><button class="back" data-nav="players"><svg><use href="#i-back"/></svg>Joueurs</button><h2>'+esc(p.name||'Joueur')+'</h2><span class="sub">'+esc(p.sid)+' · '+owned.length+' véhicule'+(owned.length>1?'s':'')+' possédé'+(owned.length>1?'s':'')+'</span></div><div class="form"><div class="fs"><h3>'+esc(L('allVehicles'))+'<small>coché = possédé</small></h3><div class="chk">';
  var list=P.vehicles.slice().sort(function(a,b){return String(a.name).localeCompare(String(b.name));});
  list.forEach(function(v){var on=(v.id in st.pchanges)?st.pchanges[v.id]:owned.indexOf(v.id)>=0;h+='<div class="ck'+(on?' on':'')+'" data-pv="'+v.id+'"><i><svg><use href="#i-check"/></svg></i>'+esc(v.name)+' <span style="color:var(--muted);margin-left:.3rem">· '+esc(groupName(v.groupId))+'</span></div>';});
  h+='</div></div></div><div class="ffoot"><div class="spacer"></div><button class="btn ghost" data-nav="players">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="saveplayer"><svg><use href="#i-save"/></svg>'+esc(L('savePlayerInfo'))+'</button></div>';
  $('#panel').innerHTML=h;
}

/* ---------- PNJ ---------- */
function renderNPC(){
  var n=st.npc; if(!n){show('vehicles');return;}
  var dealer=n.class!=='rcd_reseller';
  var h='<div class="phead"><h2>'+esc(dealer?L('dealerConfiguration'):L('resellerConfigTitle'))+'</h2><span class="sub">PNJ #'+n.id+' · '+esc(n.class)+'</span></div><div class="form">'
    +'<div class="fs"><h3>PNJ</h3><div class="g2"><div class="f"><label>'+esc(L('enterDealerName'))+'</label><input type="text" data-n="name" value="'+esc(n.name)+'"></div><div class="f"><label>Modèle</label><input type="text" data-n="model" value="'+esc(n.model)+'" placeholder="models/breen.mdl"></div></div></div>';
  if(dealer){
    h+='<div class="fs"><h3>Mode</h3><div class="g2"><div class="line"><div class="t">'+esc(L('disableGarage'))+'<small>le PNJ ne sort/range pas les véhicules</small></div><div class="r"><div class="tg'+(n.disableGarage?' on':'')+'" data-n="disableGarage"></div></div></div><div class="line"><div class="t">'+esc(L('disableShop'))+'<small>le PNJ ne vend pas</small></div><div class="r"><div class="tg'+(n.disableShop?' on':'')+'" data-n="disableShop"></div></div></div></div></div>';
    h+='<div class="fs"><h3>'+esc(L('groupsConfig'))+'<small>groupes de véhicules proposés par ce PNJ</small></h3><div class="chk">';
    P.groups.forEach(function(g){var on=!!n.groups[String(g.id)];h+='<div class="ck'+(on?' on':'')+'" data-ng="'+g.id+'"><i><svg><use href="#i-check"/></svg></i>'+esc(g.name)+'</div>';});
    h+='</div></div><div class="fs"><h3>Plateformes de spawn<small>'+n.plateforms+' configurée'+(n.plateforms>1?'s':'')+'</small></h3><div class="g2"><button class="btn dark" data-act="npcplat"><svg><use href="#i-pin"/></svg>'+esc(L('newPlateforms'))+'</button><button class="btn danger" data-act="npcclearplat">'+esc(L('deletePlateforms'))+' ('+n.plateforms+')</button></div><div class="note">« Nouvelle plateforme » ferme ce menu et te donne le toolgun en mode placement.</div></div>';
  }
  h+='</div><div class="ffoot"><button class="btn danger" data-act="npcdelete">'+esc(L('deleteNPC'))+'</button><div class="spacer"></div><button class="btn ghost" id="btn-close2">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="npcsave"><svg><use href="#i-save"/></svg>'+esc(L('saveInformations'))+'</button></div>';
  $('#panel').innerHTML=h;
}

/* ---------- modale ---------- */
function modal(o){st.modal=true;st.onOk=o.onOk||null;$('#modal').innerHTML='<div class="box"><h3>'+o.title+'</h3><p>'+o.text+'</p><div class="mbtn"><button class="btn ghost" data-m="cancel">Annuler</button><button class="btn '+(o.cls||'dark')+'" data-m="ok">'+o.ok+'</button></div></div>';$('#modal').className='show';syncStage();}
function closeModal(){st.modal=false;st.onOk=null;$('#modal').className='';setTimeout(syncStage,30);}

/* ---------- événements ---------- */
document.addEventListener('click',function(e){
  var t=e.target.closest('[data-m],[data-nav],[data-act],[data-edit],[data-delveh],[data-editgrp],[data-delgrp],[data-o],[data-s],[data-col],[data-sec],[data-rank],[data-job],[data-key],[data-cmd],[data-player],[data-pv],[data-n],[data-ng],[data-cls],#btn-close,#btn-close2');
  var pk=$('#clslist'); if(pk&&!(e.target.closest('.picker')))pk.style.display='none';
  if(!t)return; var ds=t.dataset;
  if(ds.m){snd();var f=st.onOk;closeModal();if(ds.m==='ok'&&f)f();return;}
  if(st.modal)return;
  if(t.id==='btn-close'||t.id==='btn-close2'){snd();G('Close');return;}
  if(ds.nav){snd();if(ds.nav==='vehicles')st.form=null;if(ds.nav==='players')st.pchanges={};show(ds.nav);return;}
  if(ds.sec){var fs=t.closest('.fs');if(fs&&ds.sec!=='view'&&ds.sec!=='core'){fs.classList.toggle('closed');st.closed[ds.sec]=fs.classList.contains('closed');}return;}
  if(ds.edit){snd();var v=vehById(ds.edit);if(!v)return;st.form=newForm(v);st.modelInfo=null;show('vehicle');return;}
  if(ds.delveh){snd();var dv=vehById(ds.delveh);modal({title:'Supprimer ce véhicule ?',text:'<b>'+esc(dv?dv.name:'#'+ds.delveh)+'</b> sera retiré du concessionnaire et des garages des joueurs qui le possèdent.',ok:'Supprimer',cls:'danger',onOk:function(){G('DeleteVehicle',+ds.delveh);st.form=null;show('vehicles');}});return;}
  if(ds.editgrp){snd();var g=grpById(ds.editgrp);if(!g)return;st.gform={id:g.id,name:g.name,ranks:g.ranks.slice(),jobs:g.jobs.slice()};show('group');return;}
  if(ds.delgrp){snd();var dg=grpById(ds.delgrp);modal({title:'Supprimer ce groupe ?',text:'<b>'+esc(dg?dg.name:'#'+ds.delgrp)+'</b> — les véhicules de ce groupe ne seront plus accessibles tant qu\'ils ne sont pas réaffectés.',ok:'Supprimer',cls:'danger',onOk:function(){G('DeleteGroup',+ds.delgrp);show('groups');}});return;}
  if(ds.act){snd();
    if(ds.act==='newvehicle'){st.form=newForm(null);st.modelInfo=null;show('vehicle');}
    else if(ds.act==='savevehicle')saveVehicle();
    else if(ds.act==='newgroup'){st.gform={id:null,name:'',ranks:['*'],jobs:['*']};show('group');}
    else if(ds.act==='savegroup'){var gf=st.gform;if(!gf.name.trim()){toast('Nom obligatoire');return;}G('SaveGroup',JSON.stringify({id:gf.id,name:gf.name.trim(),ranks:gf.ranks,jobs:gf.jobs}));toast('Enregistrement…');}
    else if(ds.act==='savesettings'){var ch=sChanged();if(!Object.keys(ch).length)return;G('SaveSettings',JSON.stringify(ch));st.sdraft={};toast('Paramètres envoyés');}
    else if(ds.act==='resetsettings'){st.sdraft={};renderSettings();}
    else if(ds.act==='playersfromsettings'){show('players');}
    else if(ds.act==='refreshplayers'){G('RefreshPlayers');}
    else if(ds.act==='searchplayer'){var q=($('#psearch').value||'').trim();if(!q){toast('Entre un SteamID');return;}G('SearchPlayer',q);toast('Recherche…');}
    else if(ds.act==='saveplayer'){G('SavePlayerVehicles',st.pdata.sid,JSON.stringify(st.pchanges));toast('Enregistrement…');}
    else if(ds.act==='npcsave'){G('NPCSave',JSON.stringify(st.npc));}
    else if(ds.act==='npcdelete'){modal({title:'Supprimer ce PNJ ?',text:'Le PNJ #'+st.npc.id+' sera supprimé définitivement.',ok:'Supprimer',cls:'danger',onOk:function(){G('NPCDelete',st.npc.id,st.npc.class);}});}
    else if(ds.act==='npcplat'){G('NPCNewPlateform',st.npc.id);}
    else if(ds.act==='npcclearplat'){modal({title:'Supprimer toutes les plateformes ?',text:'Les '+st.npc.plateforms+' plateformes de spawn de ce PNJ seront effacées.',ok:'Supprimer',cls:'danger',onOk:function(){G('NPCClearPlateforms',st.npc.id);}});}
    return;}
  if(ds.o!=null&&t.classList.contains('tg')){snd();st.form.options[ds.o]=!t.classList.contains('on');t.classList.toggle('on');return;}
  if(ds.s!=null&&t.classList.contains('tg')){snd();st.sdraft[ds.s]=!t.classList.contains('on');t.classList.toggle('on');updHead();return;}
  if(ds.n!=null&&t.classList.contains('tg')){snd();st.npc[ds.n]=!t.classList.contains('on');t.classList.toggle('on');return;}
  if(ds.col){snd();var c=hex2rgb(ds.hex);st.form.options[ds.col]=c;var line=t.closest('.line');line.querySelector('.cprev').style.background=ds.hex;line.querySelector('.hexin').value=ds.hex;var sws=line.querySelectorAll('.sw');for(var i=0;i<sws.length;i++)sws[i].classList.toggle('on',sws[i].dataset.hex===ds.hex);if(ds.col==='defaultColor')pushPreview();return;}
  if(ds.rank!=null){snd();var arr=st.gform.ranks,ix=arr.indexOf(ds.rank);if(ix>=0)arr.splice(ix,1);else arr.push(ds.rank);t.classList.toggle('on');return;}
  if(ds.job!=null){snd();var arj=st.gform.jobs,ij=arj.indexOf(ds.job);if(ij>=0)arj.splice(ij,1);else arj.push(ds.job);t.classList.toggle('on');return;}
  if(ds.ng!=null){snd();st.npc.groups[ds.ng]=!st.npc.groups[ds.ng];t.classList.toggle('on');return;}
  if(ds.pv!=null){snd();var id=+ds.pv,cur=t.classList.contains('on');st.pchanges[id]=!cur;t.classList.toggle('on');return;}
  if(ds.key){snd();st.capture=ds.key;G('CaptureKey',ds.key);renderSettings();return;}
  if(ds.cmd){snd();G('RunCommand',ds.cmd);toast('Import lancé : '+ds.cmd);return;}
  if(ds.player){snd();G('SearchPlayer',ds.player);toast('Chargement…');return;}
  if(ds.cls){snd();st.form.class=ds.cls;st.modelInfo=null;var cl=classById(ds.cls);if(cl&&!st.form.name.trim())st.form.name=cl.n;renderVehicleForm();return;}
});
document.addEventListener('input',function(e){
  var t=e.target,ds=t.dataset||{};
  if(t.id==='clsq'){renderClassList(t.value);return;}
  if(t.id==='vq'){st.q=t.value;var list=$('#panel .rows');renderVehicles();var q=$('#vq');if(q){q.focus();q.setSelectionRange(q.value.length,q.value.length);}return;}
  if(ds.core!=null){st.form[ds.core]=(ds.core==='price'||ds.core==='groupId')?+t.value:t.value;return;}
  if(ds.o!=null){var v=t.value;if(t.type==='number')v=(v===''?'':+v);st.form.options[ds.o]=v;if(ds.o==='skin')pushPreview();return;}
  if(ds.bg!=null){st.form.options.defaultBodygroups=st.form.options.defaultBodygroups||{};st.form.options.defaultBodygroups[String(ds.bg)]=+t.value;pushPreview();return;}
  if(ds.hexIn!=null){var c=hex2rgb(t.value);if(c){st.form.options[ds.hexIn]=c;var line=t.closest('.line');line.querySelector('.cprev').style.background=rgb2hex(c);if(ds.hexIn==='defaultColor')pushPreview();}return;}
  if(ds.ang!=null){st.form.options.angle=st.form.options.angle||{p:0,y:0,r:0};st.form.options.angle[ds.ang]=+t.value;t.parentNode.querySelector('b').textContent=t.value;pushPreview();return;}
  if(ds.scale!=null){st.form.options.scale=+t.value;t.parentNode.querySelector('b').textContent=t.value;pushPreview();return;}
  if(ds.s!=null){var sv=t.value;if(t.type==='number')sv=(sv===''?'':+sv);st.sdraft[ds.s]=sv;updHead();return;}
  if(ds.mv!=null){var cur=copy(sVal('maxPlayerVehicles')||{});cur[ds.mv]=+t.value||0;st.sdraft.maxPlayerVehicles=cur;updHead();return;}
  if(ds.n!=null){st.npc[ds.n]=t.value;return;}
  if(ds.g!=null){st.gform[ds.g]=t.value;return;}
});
document.addEventListener('change',function(e){
  var t=e.target,ds=t.dataset||{};
  if(t.tagName==='SELECT'){
    if(ds.core!=null){st.form[ds.core]=(ds.core==='groupId')?+t.value:t.value;}
    else if(ds.o!=null){var v=t.value;if(ds.o==='skin'||ds.o==='defaultNitro')v=+v;st.form.options[ds.o]=v;if(ds.o==='skin')pushPreview();}
    else if(ds.bg!=null){st.form.options.defaultBodygroups=st.form.options.defaultBodygroups||{};st.form.options.defaultBodygroups[String(ds.bg)]=+t.value;pushPreview();}
    else if(ds.s!=null){st.sdraft[ds.s]=t.value;updHead();}
  }
});
document.addEventListener('focusin',function(e){if(e.target.id==='clsq')renderClassList(e.target.value);});
document.addEventListener('keydown',function(e){
  if(e.key==='Escape'||e.keyCode===27){
    if(st.capture)return;
    if(st.modal){closeModal();return;}
    var pk=$('#clslist');if(pk&&pk.style.display!=='none'){pk.style.display='none';return;}
    if(st.view==='vehicle'){st.form=null;show('vehicles');return;}
    if(st.view==='group'){show('groups');return;}
    if(st.view==='player'){st.pchanges={};show('players');return;}
    G('Close');
  }
});

/* ---------- init + appels Lua -> JS ---------- */
function applyExtra(view,extra){
  extra=extra||{};
  if(view==='vehicle'){var v=extra.id?vehById(extra.id):null;st.form=newForm(v);st.modelInfo=null;}
  if(view==='group'){var g=extra.id?grpById(extra.id):null;st.gform=g?{id:g.id,name:g.name,ranks:g.ranks.slice(),jobs:g.jobs.slice()}:{id:null,name:'',ranks:['*'],jobs:['*']};}
  if(view==='player'&&extra.player){st.pdata=extra.player;st.pchanges={};}
  if(view==='npc'&&extra.npc){st.npc=extra.npc;}
}
(function init(){
  var lg=$('#tb-logo'); if(P.logo){lg.src=P.logo;lg.onerror=function(){lg.style.display='none';};}else lg.style.display='none';
  $('#tb-name').textContent=(P.player||{}).name||''; $('#tb-group').textContent=(P.player||{}).group||'';
  var view=P.view||'vehicles'; applyExtra(view,P.extra); show(view);
})();
window.RCD_AdminData=function(d){
  d=d||{}; if(d.vehicles)P.vehicles=d.vehicles; if(d.groups)P.groups=d.groups; if(d.players)P.players=d.players;
  if(d.settings){var changed=JSON.stringify(d.settings)!==JSON.stringify(P.settings);P.settings=d.settings;P.keyNames=d.keyNames||P.keyNames;if(changed)st.sdraft={};}
  if(d.view){applyExtra(d.view,d.extra);show(d.view);return;}
  renderNav();
  if(st.view==='vehicles'||st.view==='groups'||st.view==='players'||st.view==='settings')show(st.view);
};
window.RCD_AdminModelInfo=function(info){if(st.view!=='vehicle'||!st.form||info.class!==st.form.class)return;st.modelInfo=info;renderVehicleForm();};
window.RCD_AdminKey=function(k){st.capture=null;if(!k.cancel){st.sdraft[k.key]=k.code;st.knames=st.knames||{};st.knames[k.key]=k.name;}if(st.view==='settings')renderSettings();};
window.RCD_Close=function(){document.body.className='closing';};
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]
]=])

