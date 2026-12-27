-- oink.industries
-- lua source: @militaryrp/gamemode/modules/vehicles/cl_resale.lua
local UI, M = Paradox.UI, ParadoxMRP.UI
local R, C = UI.Renderer, UI.Theme.colors
local prefix = "ParadoxMRP:Resale"
local window
local background, stripe = M.ThemeSwatch("input", 247), M.ThemeSwatch("surface", 255, 0, 0, 1)

local ESCAPE_HOOK = "ParadoxMRP:ResaleEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.30
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0

local function currentSysTime()
return isfunction(SysTime) and SysTime() or RealTime()
end

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function handleEscape(root)
if not IsValid(root) or root.mrpClosing then return end

local frame = isfunction(FrameNumber) and FrameNumber() or nil

if frame ~= nil and root.lastEscFrame == frame then
if gui and gui.HideGameUI then gui.HideGameUI() end

return
end

if frame ~= nil then root.lastEscFrame = frame end

escWasDown = true
wasGameUIOpen = false
escSuppressUntil = currentSysTime() + ESCAPE_SUPPRESS_SECONDS

if gui and gui.HideGameUI then gui.HideGameUI() end

if IsValid(root.confirm) then
local modal = root.confirm
root.confirm = nil

if modal.Close then
modal:Close()
else
modal:Remove()
end

return
end

M.CloseOverlay(root)
end

local function attachEscapeHook()
escWasDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = currentSysTime()
local escDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(window) or window.mrpClosing then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscape(window)
end
end)
end

local function open(ply, character, token, offers)
if IsValid(window) then window:Remove() end
local profile, teamID = ply:GetChar(), ply:Team()
local faction = profile:GetFaction()
local expires = RealTime() + 120
local function active()
return IsValid(ply) and ply:Alive() and ply:GetChar() == profile and ply:GetCharID() == character
and ply:Team() == teamID and RealTime() < expires
end
local scale = math.min(ScrW() / 1920, ScrH() / 1080)
local function u(n) return math.floor(n * scale + 0.5) end
local root = M.CreateOverlay("ParadoxMRPResale")
window = root
root.Think = function(self) if not active() then self:Remove() end end
root.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
handleEscape(self)
end
end
root.OnRemove = function(self)
if IsValid(self.confirm) then self.confirm:Remove() end
if window == self then window = nil end
if currentSysTime() >= escSuppressUntil then
detachEscapeHook()
end
if self.submitted then return end
net.Start(prefix .. "Close")
net.WriteUInt(token, 32)
net.SendToServer()
end
attachEscapeHook()
local sheet = vgui.Create("EditablePanel", root)
sheet:SetSize(u(936), u(240 + math.Clamp(#offers, 1, 5) * 84))
sheet:Center()
sheet.Paint = function(_, w, h)
R.Rect(0, 0, w, h, u(2), background)
M.DrawText("RECELEUR", "headline", u(32), u(58), C.text, 0, 1)
M.DrawText("La somme sera versée à votre régiment.", "text18", u(32), u(108), C.muted, 0, 1)
R.Rect(u(32), u(148), u(872), u(40), 0, C.selected)
M.DrawText("VÉHICULE", "meta", u(48), u(168), C.text, 0, 1)
M.DrawText("OFFRE", "meta", u(648), u(168), C.text, 2, 1)
end
local close = M.LayoutButton(sheet)
UI.Place(close, u(856), u(34), u(48), u(48))
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = function() M.CloseOverlay(root) end
local scroll = UI.Scroll(sheet)
scroll:DockMargin(u(32), u(188), u(32), u(52))
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)
if #offers == 0 then return UI.EmptyNotice(scroll, "Aucun véhicule adverse à proximité.") end
for i, offer in ipairs(offers) do
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:SetTall(u(84))
local amount = ParadoxMRP.FormatMoney(offer.amount, faction)
local title = M.FitText(offer.name, M.Font("action"), u(398))
if title ~= offer.name then row:SetTooltip(offer.name) end
local alternate = i % 2 == 0
local number = "N° " .. offer.id
row.Paint = function(_, w, h)
if alternate then R.Rect(0, 0, w, h, 0, stripe) end
M.DrawText(title, "action", u(16), u(29), C.text, 0, 1)
M.DrawText(number, "meta", u(16), u(58), C.muted, 0, 1)
M.DrawText(amount, "data", u(616), h / 2, C.gold, 2, 1)
end
local button = M.LayoutButton(row)
UI.Place(button, u(646), u(18), u(194), u(48))
button:SetText("CÉDER")
button.paradoxVariant = "secondary"
button.DoClick = function()
if not active() or IsValid(root.confirm) then return end
root.confirm = M.Confirm("Cession définitive", offer.name .. " · " .. number ..
"\nCéder ce véhicule pour " .. amount .. " au profit du régiment ?", function()
if not IsValid(root) or window ~= root or root.submitted or not active() then return end
root.submitted = true
net.Start(prefix .. "Submit")
net.WriteUInt(character, 32)
net.WriteUInt(token, 32)
net.WriteUInt(offer.id, 32)
net.SendToServer()
root:Remove()
end)
end
end
end

net.Receive(prefix .. "Sync", function(bits)
if bits < 70 or bits > 45000 then return end
local ply = LocalPlayer()
local character, token, count = net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(6)
if count > 32 or token == 0 or not IsValid(ply) or not ply:Alive() or not ply:GetChar() or ply:GetCharID() ~= character then return end
local offers, used = {}, 70
for i = 1, count do
if used + 70 > bits then return end
local id, amount, name = net.ReadUInt(32), net.ReadUInt(30), net.ReadString()
if id == 0 or not name or #name > 160 or name == "" then return end
used = used + 70 + #name * 8
offers[i] = {id = id, amount = amount, name = name}
end
if used == bits then open(ply, character, token, offers) end
end)

