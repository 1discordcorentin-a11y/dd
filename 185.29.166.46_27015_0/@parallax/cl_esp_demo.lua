-- oink.industries
-- lua source: @parallax/cl_esp_demo.lua





if not CLIENT then return end

local state = {
active = false,
scenario = 0,
antiesp = false,
title = "",
desc1 = "",
desc2 = "",
botIds = {},
}

net.Receive("Parallax.DemoState", function()
state.active   = net.ReadBool()
state.scenario = net.ReadUInt(8)
state.antiesp  = net.ReadBool()
state.title    = net.ReadString()
state.desc1    = net.ReadString()
state.desc2    = net.ReadString()
local count    = net.ReadUInt(8)
state.botIds   = {}
for i = 1, count do
state.botIds[i] = net.ReadUInt(16)
end
end)

local COL_BG      = Color(12, 16, 22, 225)
local COL_BORDER  = Color(64, 156, 255, 190)
local COL_WHITE   = Color(240, 245, 250)
local COL_MUTED   = Color(175, 190, 205)
local COL_GREEN   = Color(64, 220, 128)
local COL_RED     = Color(255, 82, 82)
local COL_AMBER   = Color(255, 196, 64)
local COL_OUTLINE = Color(0, 0, 0, 220)
local ANG_ZERO    = Angle(0, 0, 0)
local scratchTop  = Vector(0, 0, 0)


hook.Add("PostDrawTranslucentRenderables", "Parallax.DemoWallhack3D", function()
if not state.active then return end
local lp = LocalPlayer()
if not IsValid(lp) then return end

cam.IgnoreZ(true)
for _, entIdx in ipairs(state.botIds) do
local bot = Entity(entIdx)
if IsValid(bot) and bot:IsPlayer() and not bot:IsDormant() then
local pos = bot:GetPos()
local mins, maxs = bot:OBBMins(), bot:OBBMaxs()
render.DrawWireframeBox(pos, ANG_ZERO, mins, maxs, COL_RED, false)
render.DrawWireframeSphere(bot:EyePos(), 6, 8, 8, COL_AMBER, false)
end
end
cam.IgnoreZ(false)
end)

hook.Add("HUDPaint", "Parallax.DemoHUD", function()
if not state.active then return end
local lp = LocalPlayer()
if not IsValid(lp) then return end


for idx, entIdx in ipairs(state.botIds) do
local bot = Entity(entIdx)
if IsValid(bot) and bot:IsPlayer() and not bot:IsDormant() then
local bPos = bot:GetPos()
scratchTop.x = bPos.x
scratchTop.y = bPos.y
scratchTop.z = bPos.z + 78
local top = scratchTop:ToScreen()
if top.visible then
local dist = math.Round(lp:GetPos():Distance(bPos))
draw.SimpleTextOutlined(
string.format("[WALLHACK] Bot #%d (%du) — TRANSMIS", idx, dist),
"DermaDefaultBold", top.x, top.y, COL_RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, COL_OUTLINE
)
end
end
end


local x, y, w = 24, 24, 590
local h = 152 + (#state.botIds * 22)
draw.RoundedBox(8, x, y, w, h, COL_BG)
surface.SetDrawColor(COL_BORDER)
surface.DrawOutlinedRect(x, y, w, h, 1)

draw.SimpleText("PARALLAX v2.0 — LABO DE TEST ANTI-ESP / ANTI-WALLHACK", "DermaDefaultBold", x + 14, y + 12, COL_BORDER)
draw.SimpleText(
state.antiesp and "Anti-ESP : ON (Protection active)" or "Anti-ESP : OFF (Wallhack voit tout)",
"DermaDefaultBold", x + w - 14, y + 12,
state.antiesp and COL_GREEN or COL_RED, TEXT_ALIGN_RIGHT
)

draw.SimpleText(state.title, "DermaDefaultBold", x + 14, y + 36, COL_WHITE)
draw.SimpleText(state.desc1, "DermaDefault", x + 14, y + 56, COL_MUTED)
draw.SimpleText(state.desc2, "DermaDefault", x + 14, y + 72, COL_MUTED)

local rowY = y + 98
for idx, entIdx in ipairs(state.botIds) do
local bot = Entity(entIdx)
local isTransmitted = IsValid(bot) and bot:IsPlayer() and not bot:IsDormant()
local statusTxt = isTransmitted
and string.format("Bot #%d : TRANSMIS (Wallhack VOIT le bot — %du)", idx, math.Round(lp:GetPos():Distance(bot:GetPos())))
or string.format("Bot #%d : OCCULTE / DORMANT (Wallhack AVEUGLE — 0 paquet reseau !)", idx)
draw.SimpleText(statusTxt, "DermaDefaultBold", x + 14, rowY, isTransmitted and COL_AMBER or COL_GREEN)
rowY = rowY + 22
end

draw.SimpleText(
"Chat : !esp 1..7 | !esp toggle | !parallax | !esp stop",
"DermaDefaultBold", x + 14, y + h - 24, COL_WHITE
)
end)

