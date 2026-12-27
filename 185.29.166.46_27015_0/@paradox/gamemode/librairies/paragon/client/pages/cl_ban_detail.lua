-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/pages/cl_ban_detail.lua
local UI, Controls = Paradox.UI, Paragon.Controls
local C, S = UI.Theme.colors, UI.Scale
local G = Controls.Palette or {
text = C.text,
muted = C.muted,
tones = {success = {fg = C.success}},
}

local function formatDate(timestamp)
return timestamp > 0 and os.date("%Y-%m-%d %H:%M", timestamp) or Paradox.L("unknown")
end

local function createAvatar(parent, id, size, resolution)
local panel = vgui.Create("AvatarImage", parent)
panel:SetSize(S(size), S(size))
panel:SetSteamID(id, resolution)
panel:SetMouseInputEnabled(false)

return panel
end

local function infoPair(parent, key, value)
local row = vgui.Create("DPanel", parent)
row:SetPaintBackground(false)
row:SetTall(S(22))
row:Dock(TOP)
local title = Controls.Label(row, key, "meta12")
title:Dock(LEFT)
title:SetWide(S(88))
title:SetTextColor(G.muted)
local label = Controls.Label(row, value, "label14")
label:SetWrap(false)
label:SetTextColor(G.text)
label:Dock(FILL)
label:SetTooltip(value)

return label
end

local function staffPair(parent, title, id)
local name = id == "console" and Paradox.L("server_console") or (id ~= "" and id or Paradox.L("unknown"))
local label = infoPair(parent, title, name)
if #id == 17 and id:match("^%d+$") then
steamworks.RequestPlayerInfo(id, function(steamName)
if not IsValid(label) or not isstring(steamName) or steamName == "" then return end

label:SetText(steamName)
label:SetTooltip(id)
end)
end
end

local function fieldCaption(parent, text)
local label = Controls.Label(parent, text, "metaStrong12")
label:Dock(TOP)
label:DockMargin(0, S(6), 0, S(2))
label:SetTall(S(18))
label:SetTextColor(G.muted)

return label
end

function Paragon.RenderBanDetail(view, row)
view.detail:Clear()
if not row then
Controls.EmptyList(view.detail, Paradox.L("bans_select"))
view:RefreshControls()

return
end

local parent = view.detail:GetCanvas()
local identity = vgui.Create("DPanel", parent)
identity:SetPaintBackground(false)
identity:Dock(TOP)
identity:SetTall(S(60))
identity:DockMargin(0, 0, 0, S(6))

local portrait = createAvatar(identity, row.id, 48, 64)
portrait:Dock(LEFT)
portrait:DockMargin(0, S(6), S(10), S(6))
view.profileAvatar = portrait

local profile = Controls.IconButton(identity, Paradox.L("open_steam_profile"), "external_link", function()
gui.OpenURL("https://steamcommunity.com/profiles/" .. row.id)
end)
profile:Dock(RIGHT)
profile:SetWide(S(34))
profile:DockMargin(S(5), S(13), 0, S(13))
view.profileButton = profile

local displayName = row.playerName ~= "" and row.playerName or Paradox.L("unknown_player")
local heading = Controls.Label(identity, displayName, "title")
heading:SetTooltip(heading:GetText())
heading:Dock(TOP)
heading:SetTall(S(28))
heading:SetWrap(false)

local steamName = Controls.Label(identity, Paradox.L("steam_name_unavailable"), "meta12")
steamName:SetTextColor(G.muted)
steamName:Dock(TOP)
steamName:SetTall(S(16))
steamName:SetWrap(false)
view.profileName = steamName
steamworks.RequestPlayerInfo(row.id, function(name)
if IsValid(steamName) and isstring(name) and name ~= "" then
steamName:SetText("Steam · " .. name)
end
end)

local steamID = Controls.Label(identity, row.id, "meta12")
steamID:SetTextColor(G.muted)
steamID:Dock(TOP)
steamID:SetTall(S(16))

staffPair(parent, Paradox.L("bans_banned_by"), row.issuer)
infoPair(parent, Paradox.L("bans_banned_on"), formatDate(row.created))

if row.endedAt then
local liftedBy = row.liftedBy
local outcomeLabel = liftedBy ~= "" and Paradox.L("bans_lifted_on") or Paradox.L("bans_expired_on")
local outcome = infoPair(parent, outcomeLabel, formatDate(row.endedAt))
local successColor = (G.tones.success and G.tones.success.fg) or C.success
outcome:SetTextColor(liftedBy ~= "" and successColor or G.text)
if liftedBy ~= "" then staffPair(parent, Paradox.L("bans_lifted_by"), liftedBy) end
else
local expiryText = row.expiry == 0 and Paradox.L("bans_permanent") or formatDate(row.expiry)
infoPair(parent, Paradox.L("bans_expires"), expiryText)
end

fieldCaption(parent, Paradox.L("reason"))
if row.endedAt or not view.canBan then
local reason = Controls.Label(parent, row.reason)
reason:Dock(TOP)
reason:DockMargin(0, 0, 0, S(8))
reason:SetAutoStretchVertical(true)
view:RefreshControls()

return
end

view.reason = Controls.Entry(parent, Paradox.L("bans_reason_placeholder"))
local reasonBox = view.reason:GetParent()
reasonBox.paradoxEntryPadding = 9
reasonBox:SetTall(S(44))
view.reason:SetMultiline(true)
view.reason:SetValue(row.reason)
view.reason.OnValueChange = function() view:RefreshControls() end

view.durationLabel = fieldCaption(parent, Paradox.L("bans_new_duration"))
local hint = view.banLimit > 0
and Paradox.L("bans_duration_hint_cap", view.banLimit)
or Paradox.L("bans_duration_hint_perm")
view.duration = Controls.Entry(parent, hint)
view.duration:GetParent():SetTall(S(36))
view.duration.OnValueChange = function() view:RefreshControls() end
view:RefreshControls()
end

