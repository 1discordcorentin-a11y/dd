-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/cl_notifications.lua
--[[ LimuleLib v2 — notifications (affichage client).
     File d'attente animée en haut à droite, alimentée par LimuleLib.Notify. ]]

LimuleLib = LimuleLib or {}

local Notifications = {}
local MIN_WIDTH = LimuleLib.UI.ScaleW(466)
local MAX_WIDTH = LimuleLib.UI.ScaleW(800)
local PANEL_HEIGHT = LimuleLib.UI.ScaleH(80)
local MARGIN = LimuleLib.UI.ScaleH(14)

-- Police des notifs : Montserrat poids 400 (comme Body) mais un cran plus grande.
local FONT_NOTIF  = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(28), 400)
local FONT_NOTIF2 = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(24), 400)
local FONT_NOTIF3 = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(20), 400)
local MAX_NOTIFICATIONS = 6

-- Décalage vertical facultatif de la file (px) : un menu plein écran qui a une barre en haut peut
-- demander que les notifs passent dessous. LimuleLib.NotificationOffsetY = nombre, ou fonction qui
-- renvoie un nombre (conseillé : elle vaut 0 dès que le menu n'existe plus, rien ne peut rester
-- décalé). nil = 0 = comportement d'origine. Lue sous pcall : une erreur chez l'addon qui la pose
-- ne casse pas les notifications du serveur.
function LimuleLib.GetNotificationOffsetY()
    local o = LimuleLib.NotificationOffsetY
    if isfunction(o) then
        local ok, v = pcall(o)
        o = ok and v or 0
    end
    return tonumber(o) or 0
end

local TypeColors = {
    [LIMULE_NOTIFY_SUCCESS] = LimuleLib.UI.Colors.Success,
    [LIMULE_NOTIFY_ERROR]   = LimuleLib.UI.Colors.Danger,
    [LIMULE_NOTIFY_INFO]    = LimuleLib.UI.Colors.Accent,
    [LIMULE_NOTIFY_WARNING] = LimuleLib.UI.Colors.Warning,
    [LIMULE_NOTIFY_LOADING] = LimuleLib.UI.Colors.NotifLoading,
    [LIMULE_NOTIFY_SAVED]   = LimuleLib.UI.Colors.NotifSaved,
    [LIMULE_NOTIFY_GENERIC] = LimuleLib.UI.Colors.NotifGeneric,
}

local TypeIcons = {
    [LIMULE_NOTIFY_SUCCESS] = utf8.char(0xf00c),
    [LIMULE_NOTIFY_ERROR]   = utf8.char(0xf00d),
    [LIMULE_NOTIFY_INFO]    = utf8.char(0xf05a),
    [LIMULE_NOTIFY_WARNING] = utf8.char(0xf071),
    [LIMULE_NOTIFY_LOADING] = utf8.char(0xf110),
    [LIMULE_NOTIFY_SAVED]   = utf8.char(0xf0c7),
    [LIMULE_NOTIFY_GENERIC] = utf8.char(0xf0f3),
}

local PANEL = {}

function PANEL:Init()
    self:SetSize(MIN_WIDTH, PANEL_HEIGHT)
    self:SetAlpha(0)
    self.TargetY = 0
    self.StartTime = CurTime()
    self.Duration = 5
    self.Message = ""
    self.Type = LIMULE_NOTIFY_INFO
    self.XOffset = MIN_WIDTH
    self:DockPadding(LimuleLib.UI.ScaleW(14), LimuleLib.UI.ScaleH(7), LimuleLib.UI.ScaleW(14), LimuleLib.UI.ScaleH(7))
end

-- silent (facultatif) : ne joue pas le son de notification (l'appelant a déjà le sien).
function PANEL:Setup(text, notifType, duration, silent)
    self.Message = text
    self.Type = notifType or LIMULE_NOTIFY_INFO
    self.Duration = duration or 5
    self.StartTime = CurTime()

    surface.SetFont(FONT_NOTIF)
    local tw = surface.GetTextSize(text)
    local targetWidth = LimuleLib.UI.ScaleW(80) + tw + LimuleLib.UI.ScaleW(20)

    local finalWidth = math.Clamp(targetWidth, MIN_WIDTH, MAX_WIDTH)
    self:SetSize(finalWidth, PANEL_HEIGHT)
    self.XOffset = finalWidth
    if not silent then surface.PlaySound(LimuleLib.UI.Sounds.Notif) end
end

function PANEL:Paint(w, h)
    local col = TypeColors[self.Type] or LimuleLib.UI.Colors.Accent
    local icon = TypeIcons[self.Type] or "i"

    LimuleLib.UI.DrawBlur(self, 4)
    draw.RoundedBox(LimuleLib.UI.ScaleH(5), 0, 0, w, h, LimuleLib.UI.Colors.Background)

    surface.SetDrawColor(col)
    surface.DrawRect(0, 0, LimuleLib.UI.ScaleW(8), h)

    draw.SimpleText(icon, "LimuleLib_Font_Icons", LimuleLib.UI.ScaleW(20), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local textX = LimuleLib.UI.ScaleW(80)
    local availableW = w - textX - LimuleLib.UI.ScaleW(14)

    local usedFont = FONT_NOTIF
    surface.SetFont(usedFont)
    local tw = surface.GetTextSize(self.Message)
    if tw > availableW then
        usedFont = FONT_NOTIF2
        surface.SetFont(usedFont)
        tw = surface.GetTextSize(self.Message)
        if tw > availableW then usedFont = FONT_NOTIF3 end
    end

    draw.SimpleText(self.Message, usedFont, textX, h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local progress = 1 - math.Clamp((CurTime() - self.StartTime) / self.Duration, 0, 1)
    if progress > 0 then
        surface.SetDrawColor(col.r, col.g, col.b, 100)
        surface.DrawRect(0, h - LimuleLib.UI.ScaleH(4), w * progress, LimuleLib.UI.ScaleH(4))
    end
end

function PANEL:Think()
    local elapsed = CurTime() - self.StartTime
    local width = self:GetWide()

    if elapsed < 0.5 then
        local t = elapsed / 0.5
        local bounce = 1 - math.pow(2, -10 * t) * math.cos((t - 0.1) * (2 * math.pi) / 0.3)
        self.XOffset = width * (1 - bounce)
        self:SetAlpha(t * 255)
    end

    if elapsed > self.Duration - 0.5 then
        local t = (elapsed - (self.Duration - 0.5)) / 0.5
        self.XOffset = width * t
        self:SetAlpha(255 * (1 - t))
    end

    if self.Duration ~= -1 and elapsed >= self.Duration then
        self:Remove()
    end

    self.CurrentY = LimuleLib.UI.Lerp(self.CurrentY or self.TargetY, self.TargetY, 10)
    self:SetPos(ScrW() - width - MARGIN + self.XOffset, MARGIN + self.CurrentY + LimuleLib.GetNotificationOffsetY())
end

function PANEL:OnRemove()
    table.RemoveByValue(Notifications, self)
    LimuleLib.UpdateNotificationPositions()
end

vgui.Register("LimuleLib_Notification", PANEL, "EditablePanel")

function LimuleLib.UpdateNotificationPositions()
    local currentY = 0
    for _, pnl in ipairs(Notifications) do
        if IsValid(pnl) then
            pnl.TargetY = currentY
            pnl.CurrentY = pnl.CurrentY or currentY
            currentY = currentY + PANEL_HEIGHT + MARGIN
        end
    end
end

function LimuleLib.AddNotification(text, notifType, duration, silent)
    if #Notifications >= MAX_NOTIFICATIONS then
        local oldest = table.remove(Notifications, 1)
        if IsValid(oldest) then oldest:Remove() end
    end

    local pnl = vgui.Create("LimuleLib_Notification")
    pnl:Setup(text, notifType, duration, silent)
    table.insert(Notifications, pnl)
    LimuleLib.UpdateNotificationPositions()
    return pnl
end

net.Receive("LimuleLib_Notify", function()
    local text = net.ReadString()
    local notifType = net.ReadUInt(3)
    local duration = net.ReadUInt(8)
    LimuleLib.AddNotification(text, notifType, duration)
end)

