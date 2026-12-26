-- oink.industries
-- lua source: addons/parachute/lua/entities/npc_parachute/cl_init.lua
include("shared.lua")

local pinSelected = nil
local mainFrame = nil
local mapFrame = nil
local adminMode = false
local adminAllowed = false
local multiDeploy = false
local draggingPin = nil
local currentEntityIndex = 0
local candidatePanel = nil
local candidatePlayers = {}
local pinButtons = {}
local nextCandidateRefresh = 0
local mapView = nil -- {center=Vector, mult=number, znear=number, zfar=number} — rendu top-down courant
local GRID_DIVISIONS = 8 -- quadrillage : colonnes A..H, lignes 1..8
local strategyFrame = nil -- cadrage calibré repris de la table stratégique (frames.json)

local soundHatch = Sound("hatchopening.wav")
local soundPassing = Sound("planepassingby.wav")

-- Rendu orthographique du monde vu du dessus, calqué sur la minimap CTF.
-- Convention d'axes reprise telle quelle (angles 90,0,0) : world.y -> écran X,
-- world.x -> écran Y. Comme le pin ET le rendu partagent ces maths, la position
-- affichée = la position monde réelle, sans calibration.
local function MapTo2D(pos)
    if not IsValid(mapFrame) or not mapView then return 0, 0 end
    local half = mapFrame:GetWide() / 2
    return half + (mapView.center.y - pos.y) / mapView.mult / 2,
           half + (mapView.center.x - pos.x) / mapView.mult / 2
end

-- Inverse exact de MapTo2D : point écran (local au mapFrame) -> position monde.
local function MapFrom2D(lx, ly)
    if not IsValid(mapFrame) or not mapView then return vector_origin end
    local half = mapFrame:GetWide() / 2
    return Vector(
        mapView.center.x - (ly - half) * mapView.mult * 2,
        mapView.center.y - (lx - half) * mapView.mult * 2,
        0
    )
end

-- CADRAGE : même modèle que la table stratégique — un cadre {cx, cy, half}.
-- Les bornes du worldspawn sont inutilisables (grille Hammer ±16384), donc on
-- sonde le terrain réel : traces verticales sur une grille XY, la boîte
-- englobante des impacts = zone jouable. Calculé une fois par map, mis en cache.
local RADIUS_MIN, RADIUS_MAX = 1500, 40000
local frameCache, frameTried = {}, {}

local function ProbeMapFrame()
    local mapName = game.GetMap() or "?"
    if frameTried[mapName] then return frameCache[mapName] end
    frameTried[mapName] = true

    local LIMIT, STEP = 16384, 512
    local TOP, BOTTOM = 16000, -16000

    -- Deux boîtes : « sèche » (terre ferme) et brute. L'eau n'est pas solide :
    -- la trace la traverse et touche le fond, ce qui gonflerait la boîte.
    local dminx, dminy, dmaxx, dmaxy = math.huge, math.huge, -math.huge, -math.huge
    local rminx, rminy, rmaxx, rmaxy = math.huge, math.huge, -math.huge, -math.huge
    local dry, raw = 0, 0

    local tr = {mask = MASK_SOLID_BRUSHONLY}
    for x = -LIMIT, LIMIT, STEP do
        for y = -LIMIT, LIMIT, STEP do
            tr.start = Vector(x, y, TOP)
            tr.endpos = Vector(x, y, BOTTOM)
            local res = util.TraceLine(tr)

            if res.Hit and not res.HitSky then
                raw = raw + 1
                if x < rminx then rminx = x end
                if x > rmaxx then rmaxx = x end
                if y < rminy then rminy = y end
                if y > rmaxy then rmaxy = y end

                local above = res.HitPos + Vector(0, 0, 8)
                if bit.band(util.PointContents(above), CONTENTS_WATER) == 0 then
                    dry = dry + 1
                    if x < dminx then dminx = x end
                    if x > dmaxx then dmaxx = x end
                    if y < dminy then dminy = y end
                    if y > dmaxy then dmaxy = y end
                end
            end
        end
    end

    local minx, miny, maxx, maxy, used
    if dry > 20 and dmaxx > dminx and dmaxy > dminy then
        minx, miny, maxx, maxy, used = dminx, dminy, dmaxx, dmaxy, dry
    else
        minx, miny, maxx, maxy, used = rminx, rminy, rmaxx, rmaxy, raw
    end

    local f
    if used > 4 and maxx > minx and maxy > miny then
        f = {
            cx = (minx + maxx) * 0.5,
            cy = (miny + maxy) * 0.5,
            half = math.Clamp(math.max(maxx - minx, maxy - miny) * 0.5 * 1.06 + STEP, RADIUS_MIN, RADIUS_MAX)
        }
    end

    frameCache[mapName] = f
    return f
end

-- Repli : boîte englobante des zones de largage (+ marge).
local function PointsFrame()
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    for _, d in pairs(LBDH_PARACHUTE_POINTS or {}) do
        local p = d.worldPos
        if p then
            minX = math.min(minX, p.x)
            maxX = math.max(maxX, p.x)
            minY = math.min(minY, p.y)
            maxY = math.max(maxY, p.y)
        end
    end
    if minX == math.huge then return nil end

    return {
        cx = (minX + maxX) * 0.5,
        cy = (minY + maxY) * 0.5,
        half = math.Clamp(math.max(maxX - minX, maxY - minY) * 0.5 * 1.35 + 2500, RADIUS_MIN, RADIUS_MAX)
    }
end

-- Priorité : cadrage calibré de la table stratégique > sondage auto > points.
local function ComputeMapView()
    if not IsValid(mapFrame) then return end

    local f = strategyFrame or ProbeMapFrame() or PointsFrame()
    if not f then return end

    local half = math.Clamp(f.half, RADIUS_MIN, RADIUS_MAX)

    local worldTopZ = 16384
    local world = game.GetWorld()
    if IsValid(world) then
        local _, rmax = world:GetRenderBounds()
        if rmax and rmax.z and rmax.z > 0 then worldTopZ = rmax.z end
    end

    local baseZ = LocalPlayer():GetPos().z or 0

    mapView = {
        center = Vector(f.cx, f.cy, math.max(baseZ + 4096, worldTopZ + 64)),
        mult = half / mapFrame:GetWide(), -- ortho ∓w*mult == ∓half
        znear = 8,
        zfar = 32768
    }
end

local COLORS = {
    white = Color(255, 255, 255),
    whiteDim = Color(255, 255, 255, 145),
    panel = Color(18, 18, 18, 220),
    panelSoft = Color(18, 18, 18, 185),
    green = Color(71, 177, 89),
    red = Color(145, 45, 45),
    orange = Color(220, 150, 45)
}

local function GetFont(size)
    return "Parachutage.Equipement.Font" .. size
end

for _, size in ipairs({8, 9, 10, 11, 12, 14, 16, 18, 20, 22}) do
    surface.CreateFont(GetFont(size), {
        size = size * 2,
        weight = 300,
        antialias = true,
        font = "Outfit",
        extended = true
    })
end

local function ApplyPinsJSON(raw)
    if not raw or raw == "" then return end

    local data = util.JSONToTable(raw)
    if not istable(data) then return end

    for id, pin in pairs(data) do
        id = tonumber(id)
        local point = id and LBDH_PARACHUTE_POINTS[id]
        if point and istable(pin) and tonumber(pin.x) and tonumber(pin.y) then
            local z = point.worldPos and point.worldPos.z or 0
            point.worldPos = Vector(LBDH_Parachute_ClampWorldX(pin.x), LBDH_Parachute_ClampWorldY(pin.y), z)
        end
    end
end

local function RepositionPinButton(id)
    if not IsValid(mapFrame) then return end

    local data = LBDH_PARACHUTE_POINTS[id]
    local btn = pinButtons[id]
    if not data or not data.worldPos or not IsValid(btn) then return end

    local size = math.max(mapFrame:GetWide() / 18, 34)
    btn:SetSize(size, size)

    -- La pointe du pin (bas du marqueur, local w/2 ; h) pointe pile sur le worldPos.
    local sx, sy = MapTo2D(data.worldPos)
    btn:SetPos(sx - size / 2, sy - size)
end

local function RepositionAllPins()
    for id in pairs(pinButtons) do
        RepositionPinButton(id)
    end
end

local function RequestCandidates()
    if currentEntityIndex <= 0 then return end

    net.Start("LBDH_Parachute_RequestCandidates")
    net.WriteUInt(currentEntityIndex, 16)
    net.SendToServer()
end

function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) or ply:GetPos():DistToSqr(self:GetPos()) > 400 * 400 then return end

    local pos = self:GetPos() + Vector(-4, 0, 42)
    cam.Start3D2D(pos, Angle(0, ply:EyeAngles().y - 90, 90), 0.1)
        surface.SetDrawColor(color_white)
        surface.SetMaterial(Material("IconParachutage.png", "smooth"))
        surface.DrawTexturedRect(-18, -54, 36, 36)
        draw.SimpleText("Parachutages", GetFont(18), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

local function DrawBorderButton(x, y, w, h, borderColor, text, bgColor, textColor, font)
    textColor = textColor or COLORS.white
    font = font or GetFont(10)

    surface.SetDrawColor(bgColor)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(borderColor)
    surface.DrawOutlinedRect(x, y, w, h, 2)
    draw.SimpleText(text, font, x + w / 2, y + h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawBorderButtonTwoLines(x, y, w, h, borderColor, line1, line2, bgColor, textColor)
    textColor = textColor or COLORS.white

    surface.SetDrawColor(bgColor)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(borderColor)
    surface.DrawOutlinedRect(x, y, w, h, 2)
    draw.SimpleText(line1, GetFont(8), x + w / 2, y + h * 0.34, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(line2, GetFont(8), x + w / 2, y + h * 0.66, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function CloseMenu()
    pinSelected = nil
    adminMode = false
    adminAllowed = false
    multiDeploy = false
    draggingPin = nil
    currentEntityIndex = 0
    candidatePlayers = {}
    pinButtons = {}
    mapFrame = nil
    mapView = nil
    candidatePanel = nil

    if IsValid(mainFrame) then
        mainFrame:AlphaTo(0, 0.2, 0, function(_, pnl)
            if IsValid(pnl) then pnl:Remove() end
            mainFrame = nil
        end)
    end
end

local function SavePins()
    if not adminAllowed or not LocalPlayer():IsSuperAdmin() then return end

    net.Start("LBDH_Parachute_SavePins")
    net.WriteUInt(table.Count(LBDH_PARACHUTE_POINTS or {}), 4)

    for id, data in SortedPairs(LBDH_PARACHUTE_POINTS or {}) do
        local wp = data.worldPos or vector_origin
        net.WriteUInt(id, 4)
        net.WriteFloat(LBDH_Parachute_ClampWorldX(wp.x))
        net.WriteFloat(LBDH_Parachute_ClampWorldY(wp.y))
    end

    net.SendToServer()
    surface.PlaySound("buttons/button14.wav")
end

local function RefreshCandidatePanel()
    if not IsValid(candidatePanel) then return end

    candidatePanel:Clear()

    local title = vgui.Create("DLabel", candidatePanel)
    title:SetPos(14, 10)
    title:SetSize(candidatePanel:GetWide() - 28, 28)
    title:SetFont(GetFont(12))
    title:SetTextColor(COLORS.white)
    title:SetText("Déploiement multiple")

    local otherCount = math.max(#candidatePlayers - 1, 0)
    local info = vgui.Create("DLabel", candidatePanel)
    info:SetPos(14, 42)
    info:SetSize(candidatePanel:GetWide() - 28, 54)
    info:SetFont(GetFont(9))
    info:SetTextColor(COLORS.whiteDim)
    info:SetWrap(true)
    info:SetText(otherCount .. " joueur(s) proche(s) avec le bon job. Le serveur revérifie au lancement.")

    local y = 102
    for _, data in ipairs(candidatePlayers) do
        local row = vgui.Create("DPanel", candidatePanel)
        row:SetPos(12, y)
        row:SetSize(candidatePanel:GetWide() - 24, 28)
        row.Paint = function(_, w, h)
            surface.SetDrawColor(data.self and COLORS.green or COLORS.panelSoft)
            surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(0, 0, 0, 130)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local label = vgui.Create("DLabel", row)
        label:SetPos(8, 0)
        label:SetSize(row:GetWide() - 16, row:GetTall())
        label:SetFont(GetFont(9))
        label:SetTextColor(COLORS.white)
        label:SetText(data.self and (data.name .. "  (toi)") or data.name)

        y = y + 32
        if y > candidatePanel:GetTall() - 34 then break end
    end
end

local function SetMultiDeploy(state)
    multiDeploy = state == true

    if multiDeploy then
        RequestCandidates()
        if IsValid(candidatePanel) then
            candidatePanel:SetVisible(true)
        end
    else
        if IsValid(candidatePanel) then
            candidatePanel:SetVisible(false)
        end
    end
end

local function CreatePin(parent, id, data)
    local size = math.max(parent:GetWide() / 18, 34)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn:SetSize(size, size)
    pinButtons[id] = btn

    btn.Paint = function(_, w, h)
        local selected = pinSelected == id
        local col = COLORS.red

        if selected then
            col = COLORS.green
        elseif adminMode then
            col = COLORS.orange
        end

        surface.SetDrawColor(col)
        draw.NoTexture()
        surface.DrawPoly({
            {x = w / 2, y = h},
            {x = w * 0.18, y = h * 0.35},
            {x = w / 2, y = 0},
            {x = w * 0.82, y = h * 0.35}
        })
        draw.SimpleText(tostring(id), GetFont(10), w / 2, h * 0.36, COLORS.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btn.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end

        pinSelected = id

        if adminMode and adminAllowed and LocalPlayer():IsSuperAdmin() then
            draggingPin = self
            self.LBDH_PinID = id
            self:MouseCapture(true)
        else
            surface.PlaySound("buttons/button15.wav")
        end
    end

    btn.OnMouseReleased = function(self)
        if draggingPin == self then
            draggingPin = nil
            self:MouseCapture(false)
            surface.PlaySound("buttons/button15.wav")
        end
    end

    btn.Think = function(self)
        if draggingPin ~= self or not adminMode or not adminAllowed or not LocalPlayer():IsSuperAdmin() or not IsValid(parent) then return end

        local mx, my = gui.MousePos()
        if mx <= 0 and my <= 0 then return end

        -- Curseur (position de la pointe voulue) -> monde. RepositionPinButton
        -- replace ensuite la pointe pile sous le curseur (aller-retour exact).
        local sx, sy = parent:LocalToScreen(0, 0)
        local world = MapFrom2D(mx - sx, my - sy)
        local z = data.worldPos and data.worldPos.z or 0
        data.worldPos = Vector(LBDH_Parachute_ClampWorldX(world.x), LBDH_Parachute_ClampWorldY(world.y), z)
        RepositionPinButton(id)
    end

    btn:SetTooltip((data.name or "DZ") .. (adminAllowed and " - Mode admin: glisser pour déplacer" or " - Cliquer pour choisir"))
    RepositionPinButton(id)

    return btn
end

function OpenParachute(entIndex, canAdmin)
    if IsValid(mainFrame) then return end

    currentEntityIndex = tonumber(entIndex) or 0
    adminAllowed = canAdmin == true and LocalPlayer():IsSuperAdmin()
    pinSelected = nil
    adminMode = false
    multiDeploy = false
    candidatePlayers = {}
    pinButtons = {}
    nextCandidateRefresh = 0

    local sw, sh = ScrW(), ScrH()
    mainFrame = vgui.Create("DFrame")
    mainFrame:SetSize(sw, sh)
    mainFrame:Center()
    mainFrame:SetTitle("")
    mainFrame:ShowCloseButton(false)
    mainFrame:SetDraggable(false)
    mainFrame:MakePopup()
    mainFrame:SetAlpha(0)
    mainFrame:AlphaTo(255, 0.25)

    mainFrame.Think = function()
        if input.IsKeyDown(KEY_ESCAPE) then CloseMenu() end

        if multiDeploy and CurTime() >= nextCandidateRefresh then
            nextCandidateRefresh = CurTime() + (LBDH_PARACHUTE_CONFIG.CandidateRefreshDelay or 0.5)
            RequestCandidates()
        end
    end

    mainFrame.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, 0)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(0, 0, w, h)
        draw.SimpleText("CARTE DE PARACHUTAGE", GetFont(22), w / 2, 45, COLORS.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(adminMode and "Mode admin actif : déplace les points puis sauvegarde" or "Sélectionne une zone de largage adaptée à la map", GetFont(12), w / 2, 82, adminMode and COLORS.orange or COLORS.whiteDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local mapSize = math.min(sh - 230, sw - 180)
    mapFrame = vgui.Create("DPanel", mainFrame)
    mapFrame:SetSize(mapSize, mapSize)
    mapFrame:SetPos((sw - mapSize) / 2, (sh - mapSize) / 2 - 10)
    mapFrame.Paint = function(self, w, h)
        if not mapView then return end

        local sx, sy = self:LocalToScreen(0, 0)

        -- Masque toutes les entités (joueurs, props, véhicules) pendant le rendu :
        -- une carte d'état-major ne montre que le terrain. Même approche que la
        -- table stratégique / la minimap mg_ctf.
        local hidden = {}
        for _, e in ipairs(ents.GetAll()) do
            if IsValid(e) and not e:GetNoDraw() then
                hidden[#hidden + 1] = e
                e:SetNoDraw(true)
            end
        end

        render.SuppressEngineLighting(true)
        render.SetShadowsDisabled(true)
        render.PushFlashlightMode(false)
        render.SetColorModulation(1.45, 1.34, 1.12) -- éclaircit + réchauffe le terrain

        pcall(render.RenderView, {
            origin = mapView.center,
            angles = Angle(90, 0, 0),
            x = sx, y = sy, w = w, h = h,
            drawviewmodel = false,
            drawhud = false,
            drawmonitors = false,
            bloomtone = false,
            znear = mapView.znear,
            zfar = mapView.zfar,
            ortho = {
                left = -w * mapView.mult,
                right = w * mapView.mult,
                top = -h * mapView.mult,
                bottom = h * mapView.mult
            }
        })

        render.SetColorModulation(1, 1, 1)
        render.PopFlashlightMode()
        render.SetShadowsDisabled(false)
        render.SuppressEngineLighting(false)

        -- Réaffiche tout (CreateShadow : contourne un bug d'ombres perdues)
        for _, e in ipairs(hidden) do
            if IsValid(e) then
                e:SetNoDraw(false)
                e:CreateShadow()
            end
        end

        -- Quadrillage type carte d'état-major : colonnes en lettres, lignes en chiffres.
        local n = GRID_DIVISIONS
        local cell = w / n

        surface.SetDrawColor(255, 255, 255, 45)
        for i = 1, n - 1 do
            surface.DrawLine(i * cell, 0, i * cell, h)
            surface.DrawLine(0, i * cell, w, i * cell)
        end

        for i = 0, n - 1 do
            local cx = i * cell + cell / 2
            draw.SimpleTextOutlined(string.char(65 + i), GetFont(11), cx, 4, COLORS.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 220))
            draw.SimpleTextOutlined(tostring(i + 1), GetFont(11), 4, i * cell + cell / 2, COLORS.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 220))
        end

        surface.SetDrawColor(adminMode and COLORS.orange or Color(0, 0, 0, 160))
        surface.DrawOutlinedRect(0, 0, w, h, adminMode and 3 or 2)
    end

    ComputeMapView()

    for id, data in SortedPairs(LBDH_PARACHUTE_POINTS or {}) do
        CreatePin(mapFrame, id, data)
    end

    local btnW = 225
    local btnH = 44
    local gap = 14
    local startX = sw / 2 - ((btnW * 3 + gap * 2) / 2)
    local btnY = sh - 74

    local confirmBtn = mainFrame:Add("DButton")
    confirmBtn:SetSize(btnW, btnH)
    confirmBtn:SetPos(startX, btnY)
    confirmBtn:SetText("")
    confirmBtn.Paint = function(self, w, h)
        local active = pinSelected ~= nil
        DrawBorderButton(0, 0, w, h, active and (self:IsHovered() and COLORS.green or COLORS.white) or COLORS.whiteDim, multiDeploy and "PARACHUTER GROUPE" or "SE PARACHUTER", COLORS.panel, active and COLORS.white or COLORS.whiteDim, GetFont(9))
    end
    confirmBtn.DoClick = function()
        if not pinSelected then return end

        net.Start("LBDH_Parachute_Select")
        net.WriteUInt(pinSelected, 4)
        net.WriteBool(multiDeploy)
        net.WriteUInt(currentEntityIndex or 0, 16)
        net.SendToServer()
        CloseMenu()
    end

    local multiBtn = mainFrame:Add("DButton")
    multiBtn:SetSize(btnW, btnH)
    multiBtn:SetPos(startX + btnW + gap, btnY)
    multiBtn:SetText("")
    multiBtn.Paint = function(self, w, h)
        local col = multiDeploy and COLORS.green or COLORS.white
        DrawBorderButtonTwoLines(0, 0, w, h, self:IsHovered() and COLORS.green or col, "DEPLOIEMENT", multiDeploy and "MULTIPLE ON" or "MULTIPLE OFF", COLORS.panel, COLORS.white)
    end
    multiBtn.DoClick = function()
        SetMultiDeploy(not multiDeploy)
        surface.PlaySound("buttons/button15.wav")
    end

    local closeBtn = mainFrame:Add("DButton")
    closeBtn:SetSize(btnW, btnH)
    closeBtn:SetPos(startX + (btnW + gap) * 2, btnY)
    closeBtn:SetText("")
    closeBtn.Paint = function(self, w, h)
        DrawBorderButton(0, 0, w, h, self:IsHovered() and COLORS.green or COLORS.white, "FERMER", COLORS.panel, COLORS.white, GetFont(9))
    end
    closeBtn.DoClick = CloseMenu

    candidatePanel = vgui.Create("DPanel", mainFrame)
    candidatePanel:SetSize(330, 295)
    candidatePanel:SetPos(math.min(mapFrame:GetX() + mapFrame:GetWide() + 20, sw - 350), mapFrame:GetY() + 10)
    candidatePanel:SetVisible(false)
    candidatePanel.Paint = function(_, w, h)
        surface.SetDrawColor(COLORS.panel)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(COLORS.green)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
    end

    RefreshCandidatePanel()
    RequestCandidates()

    if adminAllowed then
        local adminBtn = mainFrame:Add("DButton")
        adminBtn:SetSize(175, 34)
        adminBtn:SetPos(sw - 370, sh - 126)
        adminBtn:SetText("")
        adminBtn.Paint = function(self, w, h)
            DrawBorderButton(0, 0, w, h, adminMode and COLORS.orange or (self:IsHovered() and COLORS.green or COLORS.white), adminMode and "ADMIN : ON" or "ADMIN : OFF", COLORS.panel, COLORS.white, GetFont(9))
        end
        adminBtn.DoClick = function()
            adminMode = not adminMode
            draggingPin = nil
            surface.PlaySound("buttons/button15.wav")
        end

        local saveBtn = mainFrame:Add("DButton")
        saveBtn:SetSize(175, 34)
        saveBtn:SetPos(sw - 185, sh - 126)
        saveBtn:SetText("")
        saveBtn.Paint = function(self, w, h)
            DrawBorderButton(0, 0, w, h, self:IsHovered() and COLORS.green or COLORS.white, "SAUVEGARDER", COLORS.panel, COLORS.white, GetFont(9))
        end
        saveBtn.DoClick = SavePins
    end
end

net.Receive("LBDH_Parachute_PinsSync", function()
    ApplyPinsJSON(net.ReadString())
    RepositionAllPins()
end)

net.Receive("LBDH_Parachute_Candidates", function()
    candidatePlayers = {}

    local count = net.ReadUInt(6)
    for _ = 1, count do
        local ent = net.ReadEntity()
        local name = net.ReadString()
        local isSelf = net.ReadBool()

        candidatePlayers[#candidatePlayers + 1] = {
            ent = ent,
            name = name,
            self = isSelf
        }
    end

    RefreshCandidatePanel()
end)

net.Receive("LBDH_Parachute_FadeOut", function()
    LocalPlayer():ScreenFade(SCREENFADE.OUT, color_black, 0.2, 4)
    timer.Simple(0.5, function() surface.PlaySound(soundPassing) end)
    timer.Simple(2.5, function() surface.PlaySound(soundHatch) end)
    timer.Simple(4, function() LocalPlayer():ScreenFade(SCREENFADE.IN, color_black, 1, 0) end)
end)

net.Receive("LBDH_Parachute_Open", function()
    local entIndex = net.ReadUInt(16)
    local pins = net.ReadString()
    local canAdmin = net.ReadBool()

    -- Cadrage calibré de la table stratégique (même map, même vue).
    if net.ReadBool() then
        strategyFrame = {cx = net.ReadFloat(), cy = net.ReadFloat(), half = net.ReadFloat()}
    else
        strategyFrame = nil
    end

    ApplyPinsJSON(pins)
    OpenParachute(entIndex, canAdmin)
end)

