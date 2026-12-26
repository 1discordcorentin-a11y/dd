-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_map.lua
--[[ LimuleLib v2 — panel : carte interactive (LimuleMapPanel, hérite DPanel).
     Mapping monde<->écran + marqueur cible (clic gauche pose, clic droit efface).
     Le visuel et le calibrage sont fournis par le jeu :
       SetMapMaterial(path) · SetWorldBounds(min, max) · SetUVBounds(u1, v1, u2, v2)
     Callbacks : OnTargetSet(pos) · OnTargetCleared(). ]]

local PANEL = {}

function PANEL:Init()
    self.MapMaterial = nil
    self.TargetPos = nil

    -- Valeurs neutres : à calibrer par le jeu.
    self.WorldMin = Vector(-1, -1, 0)
    self.WorldMax = Vector(1, 1, 0)
    self.UVMinX, self.UVMinY = 0, 0
    self.UVMaxX, self.UVMaxY = 1, 1

    self:SetMouseInputEnabled(true)
    self:SetCursor("crosshair")
end

function PANEL:SetMapMaterial(matPath)
    self.MapMaterial = Material(matPath)
end

function PANEL:SetWorldBounds(min, max)
    self.WorldMin = min
    self.WorldMax = max
end

function PANEL:SetUVBounds(u1, v1, u2, v2)
    self.UVMinX, self.UVMinY = u1, v1
    self.UVMaxX, self.UVMaxY = u2, v2
end

function PANEL:SetTargetPos(vec) self.TargetPos = vec end
function PANEL:GetTargetPos() return self.TargetPos end

function PANEL:OnTargetSet(pos) end
function PANEL:OnTargetCleared() end

-- Carré centré (la carte est carrée), retourne x, y, taille, taille.
function PANEL:GetMapRect()
    local w, h = self:GetWide(), self:GetTall()
    local size = math.min(w, h)
    return (w - size) / 2, (h - size) / 2, size, size
end

function PANEL:ScreenToWorld(sx, sy)
    local mx, my, mw, mh = self:GetMapRect()
    if sx < mx or sx > mx + mw or sy < my or sy > my + mh then return nil end

    local nx = (sx - mx) / mw
    local ny = (sy - my) / mh
    if nx < self.UVMinX or nx > self.UVMaxX or ny < self.UVMinY or ny > self.UVMaxY then return nil end

    local pctX = (nx - self.UVMinX) / (self.UVMaxX - self.UVMinX)
    local pctY = (ny - self.UVMinY) / (self.UVMaxY - self.UVMinY)

    return Vector(
        Lerp(pctX, self.WorldMin.x, self.WorldMax.x),
        Lerp(pctY, self.WorldMax.y, self.WorldMin.y),
        0
    )
end

function PANEL:WorldToScreen(pos)
    local mx, my, mw, mh = self:GetMapRect()
    local pctX = math.Remap(pos.x, self.WorldMin.x, self.WorldMax.x, 0, 1)
    local pctY = math.Remap(pos.y, self.WorldMax.y, self.WorldMin.y, 0, 1)
    local u = self.UVMinX + (pctX * (self.UVMaxX - self.UVMinX))
    local v = self.UVMinY + (pctY * (self.UVMaxY - self.UVMinY))
    return mx + (u * mw), my + (v * mh)
end

function PANEL:OnMousePressed(code)
    if code == MOUSE_LEFT then
        local worldPos = self:ScreenToWorld(self:CursorPos())
        if worldPos then
            self:SetTargetPos(worldPos)
            self:OnTargetSet(worldPos)
            surface.PlaySound(LimuleLib.UI.Sounds.Click)
        end
    elseif code == MOUSE_RIGHT then
        self:SetTargetPos(nil)
        self:OnTargetCleared()
        surface.PlaySound(LimuleLib.UI.Sounds.Error)
    end
end

function PANEL:Paint(w, h)
    local mx, my, mw, mh = self:GetMapRect()

    if self.MapMaterial then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(self.MapMaterial)
        surface.DrawTexturedRect(mx, my, mw, mh)
    end

    if self.TargetPos then
        local sx, sy = self:WorldToScreen(self.TargetPos)
        local size = LimuleLib.UI.ScaleW(10)

        surface.SetDrawColor(0, 0, 0, 255)
        for i = -1, 1 do
            for j = -1, 1 do
                surface.DrawLine(sx - size + i, sy - size + j, sx + size + i, sy + size + j)
                surface.DrawLine(sx + size + i, sy - size + j, sx - size + i, sy + size + j)
            end
        end

        surface.SetDrawColor(LimuleLib.UI.Colors.Danger)
        surface.DrawLine(sx - size, sy - size, sx + size, sy + size)
        surface.DrawLine(sx + size, sy - size, sx - size, sy + size)
    end
end

vgui.Register("LimuleMapPanel", PANEL, "DPanel")

