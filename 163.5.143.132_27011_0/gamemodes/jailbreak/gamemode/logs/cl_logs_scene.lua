-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/logs/cl_logs_scene.lua
-- "Voir la scène" of the Logs tab: both players of a fight come back as ghosts where they stood,
-- with the line of fire between them. Only the admin who asked sees it. Leaves by itself, or jb_scene_stop.
local scene

local function Stop()
    if not scene then return end
    for _, g in pairs(scene.ghosts) do if IsValid(g.ent) then g.ent:Remove() end end
    scene = nil
end
concommand.Add("jb_scene_stop", Stop)

local function Theme(key, alpha) return JailBreak:ThemeColor(key, alpha) end

surface.CreateFont("JB_LogScene", { font = "Barlow", size = 20, weight = 700, extended = true })
surface.CreateFont("JB_LogSceneSmall", { font = "Barlow", size = 16, weight = 500, extended = true })

local function Ghost(p, who, sequence, text)
    local color = Theme(who and who.t ~= "spectator" and who.t or "ink-muted")
    local model = util.IsValidModel(p.m or "") and p.m or "models/player/Group02/male_04.mdl"
    local ent = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
    if not IsValid(ent) then return end
    ent:SetPos(Vector(p.x, p.y, p.z))
    ent:SetAngles(Angle(0, p.yaw or 0, 0))
    local seq = ent:LookupSequence(p.low and "cidle_ar2" or sequence)
    if seq and seq > 0 then ent:ResetSequence(seq) end
    ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
    ent:SetColor(Color(color.r, color.g, color.b, 190))
    ent:DrawShadow(false)
    return { ent = ent, color = color, name = who and who.n or "?", text = text, eye = Vector(p.x, p.y, p.z + (p.low and 40 or 62)) }
end

net.Receive("JailBreak:LogScene", function()
    local raw = util.Decompress(net.ReadData(net.ReadUInt(16)) or "")
    local d = util.JSONToTable(raw or "")
    if not d then return end
    JailBreak:CloseAdminMenu()
    if d.close then return end
    Stop()
    scene = { ghosts = {}, till = CurTime() + (d.time or 40), dist = d.dist, weapon = d.w or "" }
    scene.ghosts[1] = Ghost(d.a, d.p[1], "idle_ar2", d.w or "")
    scene.ghosts[2] = Ghost(d.v, d.p[2], "idle_all_01", d.dead and "Mort ici" or "Touché ici")
    if not scene.ghosts[1] or not scene.ghosts[2] then Stop() end
end)

JailBreak.AddHook("PostDrawTranslucentRenderables", function(self, depth, sky)
    if not scene or depth or sky then return end
    if CurTime() > scene.till then return Stop() end
    render.SetColorMaterial()
    render.DrawBeam(scene.ghosts[1].eye, scene.ghosts[2].eye, 1.5, 0, 1, Theme("alert"))
end, "LogScene_Line")

local function Tag(pos, title, text, color)
    local at = pos:ToScreen()
    if not at.visible then return end
    surface.SetFont("JB_LogScene")
    local w1 = surface.GetTextSize(title)
    surface.SetFont("JB_LogSceneSmall")
    local w2 = text ~= "" and surface.GetTextSize(text) or 0
    local w, h = math.max(w1, w2) + 20, text ~= "" and 46 or 28
    draw.RoundedBox(4, at.x - w / 2, at.y - h, w, h, Theme("bg-900", 215))
    draw.SimpleText(title, "JB_LogScene", at.x, at.y - h + 4, color, TEXT_ALIGN_CENTER)
    if text ~= "" then draw.SimpleText(text, "JB_LogSceneSmall", at.x, at.y - 21, Theme("ink"), TEXT_ALIGN_CENTER) end
end

JailBreak.AddHook("HUDPaint", function()
    if not scene then return end
    for _, g in ipairs(scene.ghosts) do Tag(g.eye + Vector(0, 0, 22), g.name, g.text, g.color) end
    if scene.dist then Tag((scene.ghosts[1].eye + scene.ghosts[2].eye) / 2 + Vector(0, 0, 8), scene.dist .. " m", "", Theme("alert")) end
    local text = "Scène du log · encore " .. math.max(0, math.ceil(scene.till - CurTime())) .. " s"
    surface.SetFont("JB_LogSceneSmall")
    local w = surface.GetTextSize(text) + 24
    draw.RoundedBox(4, ScrW() / 2 - w / 2, 14, w, 26, Theme("bg-900", 215))
    draw.SimpleText(text, "JB_LogSceneSmall", ScrW() / 2, 27, Theme("ink"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end, "LogScene_Labels")

-- Lua refresh: the ghosts of the old file must not stay
if JailBreak.LogSceneStop then JailBreak.LogSceneStop() end
JailBreak.LogSceneStop = Stop

