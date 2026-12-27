-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/badges/cl_badges.lua
-- Badges, client side: the badge list sent by the server, the icons and the chip style shared by
-- the TAB (scoreboard/) and the admin menu (admin/). Server: badges/sv_badges.lua
-- cl_badges.lua loads before sh_badges.lua (alphabetical order): the icons and lists are needed right now
if not JailBreak.BadgeIcons then include("sh_badges.lua") end
JailBreak.BadgeDefs = JailBreak.BadgeDefs or {}
JailBreak.UI = JailBreak.UI or {}

-- Icons + chip builder, added to the JS every HTML UI gets (JailBreak.UI:Document, !lib/cl_ui.lua)
do
    local parts = {}
    for k, v in SortedPairs(JailBreak.BadgeIcons) do
        parts[#parts + 1] = util.TableToJSON({ k }):sub(2, -2) .. ":" .. util.TableToJSON({ v }):sub(2, -2)
    end
    JailBreak.UI.BadgeJS = "window.JB_BADGE_ICONS={" .. table.concat(parts, ",") .. "};" .. [==[
window.jbBadgeSvg = function (k) {
  return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + (JB_BADGE_ICONS[k] || JB_BADGE_ICONS.star || '') + '</svg>';
};
// Chip of a badge: icon only (TAB), or icon + name (full). b = badge from the server list.
window.jbBadge = function (b, full) {
  if (!b) return '';
  var n = String(b.name || '').replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; });
  var c = /^#[0-9A-Fa-f]{6}$/.test(b.color || '') ? b.color : '#8F9CA9';
  return '<span class="bd ' + (b.style || 'outline') + (full ? ' full' : '') + '" style="--c:' + c + '" data-bk="' + String(b.id).replace(/[^\w]/g, '') + '">' + jbBadgeSvg(b.icon) + (full ? n : '') + '</span>';
};
]==]
end

-- Chip style. Size: --bs on a parent (default 22px).
JailBreak.UI.BadgeCSS = [==[
.bd{--c:var(--ink-muted);flex:none;display:inline-flex;align-items:center;justify-content:center;width:var(--bs,22px);height:var(--bs,22px);
  border:1.5px solid var(--c);border-radius:3px;color:var(--c);background:rgba(14,18,22,.4);box-sizing:border-box;cursor:help;vertical-align:middle}
.bd svg{width:65%;height:65%;flex:none}
.bd.filled{background:var(--c);color:var(--bg-900)}
.bd.shine{border-color:transparent;color:var(--bg-900);
  background:linear-gradient(100deg,var(--c) 0%,var(--c) 35%,rgba(255,255,255,.9) 47%,var(--c) 60%,var(--c) 100%) 0 0/250% 100%;animation:bdshine 3.5s linear infinite}
@keyframes bdshine{to{background-position:-250% 0}}
.bd.full{width:auto;gap:.35em;padding:0 .55em 0 .35em;font-family:var(--font-display);font-weight:700;font-size:calc(var(--bs,22px)*.5);
  letter-spacing:.06em;text-transform:uppercase;line-height:1}
.bd.full svg{width:calc(var(--bs,22px)*.6);height:calc(var(--bs,22px)*.6)}
]==]

net.Receive("JailBreak:Badges_Defs", function()
    local len = net.ReadUInt(32)
    local raw = util.Decompress(net.ReadData(len) or "")
    local list = raw and util.JSONToTable(raw)
    if not istable(list) then return end
    JailBreak.BadgeDefs = list
    hook.Run("JailBreak:BadgeDefsChanged", list)
end)

-- Asks the server for the list if it never came (sent once at join)
function JailBreak:RequestBadgeDefs()
    if #(self.BadgeDefs or {}) > 0 then return end
    net.Start("JailBreak:Badges_Defs")
    net.SendToServer()
end
JailBreak.AddHook("InitPostEntity", function() timer.Simple(5, function() JailBreak:RequestBadgeDefs() end) end, "Badges_AskDefs")
if IsValid(LocalPlayer()) then JailBreak:RequestBadgeDefs() end -- Lua refresh in game

-- My counted stats (profile progress bars)
function JailBreak:RequestMyBadgeStats()
    net.Start("JailBreak:Badges_Mine")
    net.SendToServer()
end

net.Receive("JailBreak:Badges_Mine", function()
    hook.Run("JailBreak:MyBadgeStats", util.JSONToTable(net.ReadString() or "") or {})
end)

-- My choice of shown badges (ids in order)
function JailBreak:SetShownBadges(list)
    net.Start("JailBreak:Badges_Show")
    net.WriteString(util.TableToJSON(list or {}) or "[]")
    net.SendToServer()
end

