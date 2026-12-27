-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/warehouse/cl_warehouse.lua
-- Warehouse crates, client side: HUD state (hint, card, toast), dock markers, the crate drawn in hands.
local docks = {}          -- dock positions sent by the server when a crate is taken
local lastJSON, lastGen, nextPush = nil, nil, 0
local UNIT_TO_M = 0.01905

local function Fonts()
    surface.CreateFont("JB.Crate.Marker", { font = "Barlow Condensed", size = math.Round(ScrH() * 0.021), weight = 700, extended = true, antialias = true })
    surface.CreateFont("JB.Crate.Dist", { font = "Barlow Condensed", size = math.Round(ScrH() * 0.017), weight = 600, extended = true, antialias = true })
end
Fonts()
JailBreak.AddHook("OnScreenSizeChanged", Fonts, "Warehouse_Fonts")

net.Receive("JailBreak:Crate", function()
    local kind = net.ReadString()
    if kind == "carry" then
        docks = {}
        for i = 1, net.ReadUInt(6) do docks[i] = net.ReadVector() end
    elseif kind == "done" then
        local value, sealed = net.ReadUInt(16), net.ReadBool()
        if JailBreak.HUDEmit then JailBreak:HUDEmit("crate_done", { v = value, seal = sealed }) end
        if not sealed then surface.PlaySound("garrysmod/content_downloaded.wav") end
    end
end)

local function NearestDock(pos)
    local best, bestD
    for _, d in ipairs(docks) do
        local dist = pos:Distance(d)
        if not bestD or dist < bestD then best, bestD = d, dist end
    end
    return best, bestD
end

local function AtDock(pos)
    local r = JailBreak.Warehouse.dockRadius
    for _, d in ipairs(docks) do
        local dx, dy = d.x - pos.x, d.y - pos.y
        if dx * dx + dy * dy <= r * r and math.abs(d.z - pos.z) < 100 then return true end
    end
    return false
end

local function AimedCrate(ply)
    local tr = ply:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) or ent:GetClass() ~= "jb_crate" then return end
    if tr.StartPos:Distance(tr.HitPos) > JailBreak.Warehouse.useRange then return end
    return ent
end

local function State(ply)
    local s = { carry = false }
    if not IsValid(ply) or not ply:Alive() or ply:GetNW2Bool("jb_editing") then return s end
    if JailBreak:CarriesCrate(ply) then
        local sealed = ply:GetNW2Bool("jb_crate_sealed", false)
        local value = JailBreak:CrateValue(sealed, LocalPlayer())
        local pos = ply:GetPos()
        s.carry, s.seal, s.v = true, sealed, value
        s.here = AtDock(pos)
        local dock, dist = NearestDock(pos)
        if dock then
            s.dist = math.max(1, math.Round(dist * UNIT_TO_M))
            local dir = (dock - pos):Angle().y
            s.ang = math.Round(math.NormalizeAngle(ply:EyeAngles().y - dir) / 5) * 5
        end
        if s.here then s.hint = { t = "Livrer", n = sealed and "Caisse scellée" or "Caisse", v = "+" .. value .. " $", seal = sealed } end
    elseif ply:Team() == TEAM_ESCAPED then
        local crate = AimedCrate(ply)
        if crate then
            local sealed = crate:GetSealed()
            s.hint = { t = "Prendre", n = sealed and "Caisse scellée" or "Caisse", v = JailBreak:CrateValue(sealed, LocalPlayer()) .. " $", seal = sealed }
        end
    end
    return s
end

JailBreak.AddHook("Think", function(self)
    if RealTime() < nextPush or not self.HUDEmit or not self.Warehouse then return end
    nextPush = RealTime() + 0.1
    local s = State(LocalPlayer())
    local json = util.TableToJSON(s)
    if json == lastJSON and lastGen == self.HUDGeneration then return end
    lastJSON, lastGen = json, self.HUDGeneration
    self:HUDEmit("crate", s)
end, "Warehouse_HUD")

-- Dock markers while carrying (drawn in Lua: they follow the 3D every frame, like the squad markers)
JailBreak.AddHook("HUDPaint", function(self)
    local ply = LocalPlayer()
    if not self.Warehouse or not self:CarriesCrate(ply) or #docks == 0 then return end
    local green = self:ThemeColor("success")
    local font, small = "JB.Crate.Marker", "JB.Crate.Dist"
    local pos = ply:GetPos()
    for _, d in ipairs(docks) do
        local scr = (d + Vector(0, 0, 70)):ToScreen()
        if scr.visible then
            local x, y, r = math.Round(scr.x), math.Round(scr.y), math.Round(self:RespY(9))
            draw.NoTexture()
            surface.SetDrawColor(0, 0, 0, 160)
            surface.DrawPoly({ { x = x, y = y - r - 2 }, { x = x + r + 2, y = y }, { x = x, y = y + r + 2 }, { x = x - r - 2, y = y } })
            surface.SetDrawColor(green)
            surface.DrawPoly({ { x = x, y = y - r }, { x = x + r, y = y }, { x = x, y = y + r }, { x = x - r, y = y } })
            draw.SimpleTextOutlined("QUAI", font, x, y - r - self:RespY(4), green, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color(0, 0, 0, 200))
            local m = math.max(1, math.Round(pos:Distance(d) * UNIT_TO_M))
            draw.SimpleTextOutlined(m .. " m", small, x, y + r + self:RespY(3), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
        end
    end
end, "Warehouse_DockMarkers")

-- The crate in hands: in front of the camera for the carrier, at the chest for the others
local held
local function HeldModel(sealed)
    if not IsValid(held) then
        held = ClientsideModel(JailBreak.Warehouse.model, RENDERGROUP_OPAQUE)
        if not IsValid(held) then return end
        held:SetNoDraw(true)
        held:SetModelScale(0.7, 0)
    end
    local c = sealed and JailBreak.Warehouse.sealedColor or color_white
    render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
    return held
end

JailBreak.AddHook("PostDrawOpaqueRenderables", function(self, depth, sky)
    if depth or sky or not self.Warehouse then return end
    local ply = LocalPlayer()
    if not self:CarriesCrate(ply) or ply:ShouldDrawLocalPlayer() then return end
    local m = HeldModel(ply:GetNW2Bool("jb_crate_sealed", false))
    if not m then return end
    local ang = Angle(0, EyeAngles().y, 0)
    m:SetPos(EyePos() + ang:Forward() * 30 - Vector(0, 0, 30))
    m:SetAngles(ang)
    render.DepthRange(0, 0.1) -- never cut by walls, like a view model
    m:DrawModel()
    render.DepthRange(0, 1)
    render.SetColorModulation(1, 1, 1)
end, "Warehouse_HeldFirstPerson")

JailBreak.AddHook("PostPlayerDraw", function(self, ply)
    if not self.Warehouse or not self:CarriesCrate(ply) then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local m = HeldModel(ply:GetNW2Bool("jb_crate_sealed", false))
    if not m then return end
    local bone = ply:LookupBone("ValveBiped.Bip01_Spine4")
    local base = bone and ply:GetBonePosition(bone) or (ply:GetPos() + Vector(0, 0, 50))
    local ang = Angle(0, ply:EyeAngles().y, 0)
    m:SetPos(base + ang:Forward() * 18 - Vector(0, 0, 14))
    m:SetAngles(ang)
    m:DrawModel()
    render.SetColorModulation(1, 1, 1)
end, "Warehouse_HeldThirdPerson")

