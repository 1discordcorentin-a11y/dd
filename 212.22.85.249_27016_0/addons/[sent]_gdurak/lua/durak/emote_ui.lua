-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/emote_ui.lua
durak = durak or {}

local SIZE = 32
local SHRINK = 4
local MARGIN = 10
local TOP = 80
local COLS = 4
local CELL = 60
local PAD = 5

durak.EmoteIconSize = SIZE
durak.EmoteIconShrink = SHRINK

local icon = Material("icon16/emoticon_tongue.png", "smooth")
local mats = {}

local function mat(name)
    mats[name] = mats[name] or Material(durak.EmotePath(name), "noclamp smooth")
    return mats[name]
end

local btn, panel
local lastSend = 0

local function closePanel()
    if IsValid(panel) then panel:Remove() end
    panel = nil
end

local function sendEmote(id)
    if CurTime() - lastSend < durak.EmoteCooldown then return end

    local tbl = durak.MyTable()
    if not IsValid(tbl) then return end

    lastSend = CurTime()

    net.Start("durak_emote")
    net.WriteEntity(tbl)
    net.WriteUInt(id, 8)
    net.SendToServer()
end

local function reposition()
    if not IsValid(panel) then return end

    local x, y = btn:LocalToScreen(0, 0)
    panel:SetPos(x + SIZE - panel:GetWide(), y + SIZE + 6)
end

local function buildPanel()
    local rows = math.ceil(#durak.Emotes / COLS)

    panel = vgui.Create("DPanel")
    panel:SetSize(COLS * CELL + PAD, rows * CELL + PAD)
    panel:SetZPos(999)

    panel.Paint = function(self, w, h)
        surface.SetDrawColor(20, 20, 20, 220)
        surface.DrawRect(0, 0, w, h)
    end

    for i, name in ipairs(durak.Emotes) do
        local col = (i - 1) % COLS
        local row = math.floor((i - 1) / COLS)

        local item = vgui.Create("DButton", panel)
        item:SetText("")
        item:SetSize(CELL - 8, CELL - 8)
        item:SetPos(PAD + col * CELL, PAD + row * CELL)

        local icoMat = mat(name)

        item.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(icoMat)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        item.DoClick = function()
            sendEmote(i)
            closePanel()
        end
    end

    reposition()
end

local function togglePanel()
    if IsValid(panel) then
        closePanel()
    else
        buildPanel()
    end
end

local function ensure()
    if IsValid(btn) then return end

    btn = vgui.Create("DButton")
    btn:SetText("")
    btn:SetSize(SIZE, SIZE)

    btn.Paint = function(self, w, h)
        local s = self:IsHovered() and (SIZE - SHRINK) or SIZE
        local off = (w - s) / 2

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(icon)
        surface.DrawTexturedRect(off, off, s, s)
    end

    btn.DoClick = togglePanel
end

hook.Add("Think", "durak_emote_ui", function()
    local tbl = durak.MyTable()

    if not IsValid(tbl) then
        if IsValid(btn) then btn:SetVisible(false) end
        closePanel()
        return
    end

    ensure()
    btn:SetVisible(true)
    btn:SetPos(ScrW() - SIZE - MARGIN, TOP)
    reposition()
end)

function durak.EmoteIconScreen()
    if not IsValid(btn) or not btn:IsVisible() then return nil end
    local x, y = btn:LocalToScreen(SIZE / 2, SIZE / 2)
    return x, y, btn:IsHovered()
end

function durak.EmotePanelOpen()
    return IsValid(panel)
end

