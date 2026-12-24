-- oink.industries
-- lua source: addons/common_computer/lua/entities/cc_phone/cl_init.lua
local L = ComComp.GetLang

include("shared.lua")

local aColor = Color(31, 33, 31)
local bColor = Color(73, 84, 66)

local shownPerPage = 4
local phoneList = {}
local phoneRevision = 0
local phoneListDirty = true
local nearbyPhones = {}
local activePanels = {}
local nextNearbyCheck = 0
local nearbyRevision, nearbyViewer, nearbyOrigin
local renderPass = 0

-- Refresh the phone directory only when a phone is created or removed (-> table, number).
local function getPhoneList()
    if phoneListDirty then
        phoneList = ents.FindByClass("cc_phone")
        phoneRevision = phoneRevision + 1
        phoneListDirty = false
        for _, ent in ipairs(phoneList) do
            -- Retire panels left behind by a Lua auto-refresh.
            if IsValid(ent) and IsValid(ent.panel) then
                if not ent.panel.CCPhoneDirectoryVersion then
                    ent.panel:Remove()
                    ent.panel = nil
                elseif phoneRevision == 1 then
                    ent.panel.CCPhoneRevision = nil
                    ent.panel:SetVisible(false)
                end
            end
        end
    end
    return phoneList, phoneRevision
end

hook.Add("NetworkEntityCreated", "CC:Phone:DirectoryCreated", function(ent)
    if IsValid(ent) and ent:GetClass() == "cc_phone" then phoneListDirty = true end
end)

hook.Add("EntityRemoved", "CC:Phone:DirectoryRemoved", function(ent)
    if ent:GetClass() == "cc_phone" then
        phoneListDirty = true
        local panel = activePanels[ent]
        if IsValid(panel) then panel:SetVisible(false) end
        activePanels[ent] = nil
    end
end)

hook.Add("InitPostEntity", "CC:Phone:DirectoryInit", function()
    phoneListDirty = true
end)

-- Keep a broad-phase list at 10 Hz; movement and directory changes refresh it
-- immediately. Exact interaction distance is still checked when drawing.
-- Player, Vector, table, number -> table.
local function getNearbyPhones(viewer, viewerPos, phones, revision)
    local now = RealTime()
    if now < nextNearbyCheck and nearbyRevision == revision and nearbyViewer == viewer
        and nearbyOrigin and nearbyOrigin:DistToSqr(viewerPos) <= 32 * 32 then
        return nearbyPhones
    end

    nextNearbyCheck = now + 0.1
    nearbyRevision, nearbyViewer, nearbyOrigin = revision, viewer, viewerPos
    local count = 0
    for _, ent in ipairs(phones) do
        if IsValid(ent) then
            local reach = ent.AvailableDistance + 64
            if viewerPos:DistToSqr(ent:GetPos()) <= reach * reach then
                count = count + 1
                nearbyPhones[count] = ent
            end
        end
    end
    for i = #nearbyPhones, count + 1, -1 do nearbyPhones[i] = nil end
    return nearbyPhones
end

function ENT:CreatePanel()
    local page = 0

    local panel = vgui.Create("DPanel")
    panel:SetSize(55, 100)
    panel:SetPaintedManually(true)
    panel.List = {}
    panel.CCPhoneDirectoryVersion = true

    -- Last nonempty page, including directories with fewer than four entries (-> number).
    local function lastPage()
        return math.max(0, math.ceil(#panel.List / shownPerPage) - 1)
    end

    local lClick = 0
    local function onClick(fnc) -- Used to make a delay between clicks
        return function()
            if (lClick + 0.1) <= CurTime() then
                lClick = CurTime()
                fnc()
            end
        end
    end

    local upBtn = panel:Add("Panel")
    upBtn:Dock(TOP)
    upBtn:SetTall(14)
    upBtn.Paint = function(self, w, h)
        draw.SimpleText("▲", "DermaDefault", w/2, 0, aColor, TEXT_ALIGN_CENTER)
    end
    upBtn.OnMousePressed = onClick(function()
        page = math.Clamp(page - 1, 0, lastPage())
    end)

    local downBtn = panel:Add("Panel")
    downBtn:Dock(BOTTOM)
    downBtn:SetTall(14)
    downBtn.Paint = function(self, w, h)
        draw.SimpleText("▼", "DermaDefault", w/2, 1, aColor, TEXT_ALIGN_CENTER)
    end
    downBtn.OnMousePressed = onClick(function()
        page = math.Clamp(page + 1, 0, lastPage())
    end)

    for i = 1, shownPerPage do
        local pBtn = panel:Add("Panel")
        pBtn:Dock(TOP)
        pBtn:SetTall((panel:GetTall() - downBtn:GetTall() - upBtn:GetTall())/shownPerPage)
        pBtn.GetPhone = function()
            return panel.List[i + page * shownPerPage]
        end
        pBtn.Paint = function(self, w, h)
            local phone = pBtn:GetPhone()
            if IsValid(phone) then
                if self.Hovered then
                    surface.SetDrawColor(bColor:Unpack())
                    surface.DrawRect(0, 0, w, h)
                end
                draw.SimpleText(phone:GetPhoneName():sub(1, 9), "Default", w/2, h/2, self.Hovered and aColor or bColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        pBtn.OnMousePressed = onClick(function()
            local phone = pBtn:GetPhone()
            if IsValid(phone) then
                net.Start("ComCompPhoneCall")
                net.WriteEntity(self)
                net.WriteEntity(phone)
                net.SendToServer()
            end
        end)
    end

    panel.Paint = function(self, w, h)
        surface.SetDrawColor(aColor:Unpack())
        surface.DrawRect(0, upBtn:GetTall(), w, h - upBtn:GetTall() - downBtn:GetTall())

        surface.SetDrawColor(bColor:Unpack())
        surface.DrawRect(0, 0, w, upBtn:GetTall())
        surface.DrawRect(0, h - downBtn:GetTall(), w, downBtn:GetTall())
    end

    panel.UpdatePhones = function(_, phones, revision)
        if not phones then phones, revision = getPhoneList() end
        local count = 0
        for _, phone in ipairs(phones) do
            if phone ~= self and IsValid(phone) then
                count = count + 1
                panel.List[count] = phone
            end
        end
        for i = #panel.List, count + 1, -1 do panel.List[i] = nil end
        panel.CCPhoneRevision = revision
        page = math.min(page, lastPage())
    end

    self.panel = panel

    return panel
end

function ENT:OnRemove()
    if IsValid(self.panel) then
        self.panel:Remove()
    end
end

function ENT:Draw()
    self:DrawModel()

    if IsValid(self:GetInCall()) then
        local pos = self:GetPos()
        local angles = self:GetAngles()
        angles:RotateAroundAxis(angles:Up(), 180)

        pos = pos + angles:Forward() * -2.7
        if not self:IsWall() then
            pos = pos + angles:Up() * 3.62
            pos = pos + angles:Right() * -4.33

            angles:RotateAroundAxis(angles:Forward(), 45)
        else
            pos = pos + angles:Up() * 1.25
            pos = pos + angles:Right() * -5.05
        end

        cam.Start3D2D(pos, angles, 0.025)
            surface.SetDrawColor(51, 59, 45)
            surface.DrawRect(0, 0, 200, 56)

            surface.SetTextPos(5, 0)
            surface.SetFont("DermaDefaultBold")
            surface.SetTextColor(0, 0, 0)

            if self:GetAnswered() then
                surface.DrawText(L("phone_incall"))
            else
                surface.DrawText(self:GetIsCaller() and L("phone_dialing") or L("phone_incomingcall"))
            end

            surface.SetFont("DermaDefault")
            surface.SetTextPos(5, 13)
            surface.DrawText(self:GetInCall():GetPhoneName())

            draw.SimpleText(os.date("%H:%M"), "DermaDefault", 200 - 10, 0, color_black, TEXT_ALIGN_RIGHT)
            draw.SimpleText("====", "DermaDefaultBold", 100 + 160 * TimedSin(1, 0, 1, 1), 56 - 20, color_black, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

hook.Add("PreDrawHUD", "CC:Phone:Tooltip", function()
    local viewer = LocalPlayer()
    if not IsValid(viewer) then return end
    local ent = viewer:GetEyeTrace().Entity
    if (IsValid(ent) and ent:GetClass() == "cc_phone" and ent:IsInRange(viewer) and IsValid(ent:GetInCall())) then

        cam.Start2D()
            local data2D = ent:GetPos():ToScreen()
            if data2D.visible then
                if(not (ent:GetIsCaller() and not ent:GetAnswered())) then
                    ComComp.DrawKey(ent:GetAnswered() and L("phone_decline") or L("phone_answer"), "ComComp20", input.LookupBinding("use"), data2D.x, data2D.y, 32)
                end
            end
	    cam.End2D()
    end
end)

hook.Add("PostDrawTranslucentRenderables", "CC:Phone:3DMenu", function(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local viewer = LocalPlayer()
    if not IsValid(viewer) then return end

    local phonesEnt, revision = getPhoneList()
    local viewerPos = viewer:GetPos()
    local nearby = getNearbyPhones(viewer, viewerPos, phonesEnt, revision)
    renderPass = renderPass + 1
    for _, ent in ipairs(nearby) do
        if not IsValid(ent) then continue end
        local pos = ent:GetPos()
        local reach = ent.AvailableDistance
        if viewerPos:DistToSqr(pos) > reach * reach then continue end

        local panel = ent.panel
        if not IsValid(panel) then
            panel = ent:CreatePanel()
        end

        if panel.CCPhoneRevision ~= revision then
            panel:UpdatePhones(phonesEnt, revision)
        end

        if not panel:IsVisible() then panel:SetVisible(true) end
        activePanels[ent] = panel
        panel.CCPhoneRenderPass = renderPass

        local angles = ent:GetAngles()
        local wall = ent:IsWall()

        pos = pos + angles:Forward() * (wall and -4 or -6.5)
        pos = pos + angles:Up() * 1
        pos = pos + angles:Right() * 5

        angles:RotateAroundAxis(angles:Up(), 180)

        if wall then
            angles:RotateAroundAxis(angles:Right(), 15)
        end

        vgui.Start3D2D(pos, angles, 0.1)
            panel:Paint3D2D()
        vgui.End3D2D()

    end

    -- Hide menus outside interaction range so 3D2D input cannot target stale panels.
    for ent, panel in pairs(activePanels) do
        if not IsValid(panel) or panel.CCPhoneRenderPass ~= renderPass then
            if IsValid(panel) then panel:SetVisible(false) end
            activePanels[ent] = nil
        end
    end
end)

hook.Add("CC:Applications:Loaded", "CC:Phone:Help", function()
	local help = ComComp.Apps:GetMeta("helpcenter")
	if not help then return end

	local doc = help:NewDocumentation("phone", L("phone"))
		:AddPage(L("phone_configure_title"))
		:AddText(L("phone_configure"))
        :AddImage("common_computer/helpcenter/phone.jpg")
end)

