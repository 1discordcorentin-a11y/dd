-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/mining/sh_mine_exterieure.lua
-- Outside mine of jb_busted (the old mine building, south-west): ore rocks that drop ingots, and a weapon dealer
-- next to the entrance. Same pickaxe as the prison rocks. Server file: gamemode/mining/.
if game.GetMap() ~= "jb_busted" then return end

-- Settings: gamemode/!config/sh_mine_exterieure.lua (loaded before). A missing line keeps the usual value.
local C = JailBreak.Config.MineExterieure or {}
local CFG = {
    ingots = C.lingots_par_rocher or 3,
    ingotValue = C.argent_par_lingot or 60,
    ingotLife = C.secondes_vie_lingot or 120,
    respawn = C.secondes_retour_rocher or 90,
    rockModel = "models/haute_roche/hr_ore_rock.mdl",   -- Blender models of the map, fallback below if absent
    ingotModel = "models/haute_roche/hr_ore_ingot.mdl",
    rocks = C.rochers or {
        { Vector(-4480, -5335, 136.5), 20 }, { Vector(-4262, -5325, 136.5), 130 },
        { Vector(-4430, -5035, 136.5), 250 }, { Vector(-4255, -5030, 136.5), 310 },
        { Vector(-4060, -5110, 133.3), 60 }, { Vector(-4060, -5330, 133.3), 200 },
    },
    hasDealer = C.marchand ~= false,
    dealer = C.marchand_position or Vector(-4100, -4985, 133),
    dealerAng = Angle(0, C.marchand_direction or 0, 0),
    offer = C.marchand_articles, -- nil = default catalogue of the dealers
}
local GOLD = Color(255, 200, 70)

-- Ingot entity -----------------------------------------------------------------------------
local ENT = { Type = "anim", Base = "base_anim", PrintName = "Lingot", Spawnable = false, RenderGroup = RENDERGROUP_BOTH }

if SERVER then
    function ENT:Initialize()
        if util.IsValidModel(CFG.ingotModel) then
            self:SetModel(CFG.ingotModel)
        else
            self:SetModel("models/hunter/blocks/cube025x05x025.mdl")
            self:SetModelScale(0.6)
            self:SetMaterial("models/shiny")
            self:SetColor(GOLD)
        end
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE) -- walked through, picked up by distance like the craft resources
        self.DieAt = CurTime() + CFG.ingotLife
    end

    function ENT:Think()
        if CurTime() >= self.DieAt then self:Remove() return end
        local pos = self:WorldSpaceCenter()
        for _, ply in ipairs(player.GetAll()) do
            local feet = ply:GetPos()
            local dz, dx, dy = pos.z - feet.z, pos.x - feet.x, pos.y - feet.y
            if not self.Taken and ply:Alive() and not ply.JBDuty and dz > -24 and dz < 72 and dx * dx + dy * dy <= 32 * 32
                and CurTime() >= (self.ReadyAt or 0) and (not JailBreak.CanPickupNow or JailBreak:CanPickupNow(ply)) then
                self.Taken = true
                JailBreak:AddMoney(ply, self.Value or CFG.ingotValue)
                ply:EmitSound("ambient/levels/labs/coinslot1.wav", 65, 110)
                JailBreak:Notify(ply, "Lingot ramassé : +$" .. (self.Value or CFG.ingotValue))
                self:Remove()
                break
            end
        end
        self:NextThink(CurTime() + 0.1)
        return true
    end
else
    function ENT:Draw()
        self:DrawModel()
        local d = DynamicLight(self:EntIndex())
        if d then
            d.pos, d.r, d.g, d.b = self:GetPos() + Vector(0, 0, 12), GOLD.r, GOLD.g, GOLD.b
            d.brightness, d.Size, d.Decay, d.DieTime = 1.5, 70, 300, CurTime() + 0.1
        end
    end

    hook.Add("PreDrawHalos", "JailBreak:OreIngots", function()
        local list, eye = {}, LocalPlayer():EyePos()
        for _, e in ipairs(ents.FindByClass("jb_ore_ingot")) do
            if e:GetPos():DistToSqr(eye) < 900 * 900 then list[#list + 1] = e end
        end
        if #list > 0 then halo.Add(list, GOLD, 2, 2, 1, true, false) end
    end)
end
scripted_ents.Register(ENT, "jb_ore_ingot")

if not SERVER then return end

-- Rocks, dealer ----------------------------------------------------------------------------
-- Kept through a Lua refresh. gen: changed at each full reset, older respawn timers are ignored
JailBreak.OutsideMine = JailBreak.OutsideMine or { gen = 0, ents = {} }
local S = JailBreak.OutsideMine

local function SpawnOre(spot)
    local pos = spot[1]
    local rock = ents.Create("jb_rock")
    if not IsValid(rock) then return end
    local custom = util.IsValidModel(CFG.rockModel)
    rock:SetModel(custom and CFG.rockModel or table.Random(JailBreak.Config.Mining.models))
    rock:SetPos(pos)
    rock:SetAngles(Angle(0, spot[2], 0))
    rock.JBOre = true
    rock:Spawn()
    if not custom then rock:SetColor(Color(255, 214, 130)) end -- tells it apart from a prison rock
    rock.JBHome = spot -- the entity sinks itself into the floor at spawn
    S.ents[#S.ents + 1] = rock
end

local function Reset()
    if S.off then return end
    S.gen = S.gen + 1
    for _, e in ipairs(S.ents) do if IsValid(e) then e:Remove() end end
    for _, e in ipairs(ents.FindByClass("jb_ore_ingot")) do e:Remove() end
    S.ents = {}
    for _, spot in ipairs(CFG.rocks) do SpawnOre(spot) end
    local npc = CFG.hasDealer and ents.Create("jb_dealer") -- sells to escaped prisoners only
    if IsValid(npc) then
        npc.JBOffer = CFG.offer
        npc:SetPos(CFG.dealer)
        npc:SetAngles(CFG.dealerAng)
        npc:Spawn()
        S.ents[#S.ents + 1] = npc
    end
end

-- A broken rock comes back, but never on a player: tries again a little later
local function Respawn(spot, gen)
    if S.off or gen ~= S.gen then return end
    for _, ply in ipairs(player.GetAll()) do
        if ply:Alive() and ply:GetPos():DistToSqr(spot[1]) < 60 * 60 then
            timer.Simple(5, function() Respawn(spot, gen) end)
            return
        end
    end
    SpawnOre(spot)
end

local function DropIngots(center, total)
    local n = CFG.ingots
    for i = 1, n do
        local value = math.floor(total / n) + (i <= total % n and 1 or 0)
        local at = center + Angle(0, i * 360 / n + math.random(-30, 30), 0):Forward() * math.random(30, 46)
        local tr = util.TraceLine({ start = Vector(at.x, at.y, center.z + 8), endpos = Vector(at.x, at.y, center.z - 200), mask = MASK_SOLID_BRUSHONLY })
        local ing = ents.Create("jb_ore_ingot")
        if IsValid(ing) then
            ing.Value = value
            ing.ReadyAt = CurTime() + 0.6 -- seen on the floor before being picked up
            ing:SetAngles(Angle(0, math.random(0, 359), 0))
            ing:SetPos(tr.Hit and tr.HitPos or at)
            ing:Spawn()
            ing:SetPos(ing:GetPos() + Vector(0, 0, 0.5 - ing:OBBMins().z))
        end
    end
end

-- Particles and gibs of the normal mining, with no miner so that no "+$0" floats
local function Effects(rock, hitPos, hitNormal, broken)
    net.Start("JailBreak:MineHit")
    net.WriteEntity(rock)
    net.WriteVector(hitPos)
    net.WriteNormal(hitNormal)
    net.WriteVector(rock:WorldSpaceCenter())
    net.WriteFloat(rock:BoundingRadius() * rock:GetModelScale())
    net.WriteBool(broken)
    net.WriteEntity(NULL)
    net.WriteUInt(0, 16)
    net.WriteUInt(0, 16)
    net.SendPVS(rock:WorldSpaceCenter())
end

local function HitOre(rock, ply, hitPos, hitNormal)
    if rock.Broken then return end
    local max = rock.MaxHits or JailBreak.Config.Mining.hits
    rock.HitsLeft = (rock.HitsLeft or max) - 1
    rock:SetNW2Int("jb_hits_left", math.max(rock.HitsLeft, 0))
    hitPos = hitPos or rock:WorldSpaceCenter()
    hitNormal = hitNormal or Vector(0, 0, 1)
    ply:ViewPunch(Angle(-2.5, math.Rand(-1.5, 1.5), 0))
    if rock.HitsLeft > 0 then
        rock:EmitSound("physics/concrete/rock_impact_hard" .. math.random(1, 6) .. ".wav", 75, 95 + 35 * (1 - rock.HitsLeft / max))
        Effects(rock, hitPos, hitNormal, false)
        hook.Run("JailBreak:RockMined", ply, false) -- quests
        rock:SetModelScale(0.6 + 0.4 * rock.HitsLeft / max, 0.15)
        return
    end
    rock.Broken = true
    local center = rock:WorldSpaceCenter()
    sound.Play("physics/concrete/boulder_impact_hard" .. math.random(1, 4) .. ".wav", center, 85, math.random(90, 105))
    Effects(rock, hitPos, hitNormal, true)
    hook.Run("JailBreak:RockMined", ply, false)
    hook.Run("JailBreak:RockBroken", ply) -- miner class progress
    local total = CFG.ingots * CFG.ingotValue
    DropIngots(center, JailBreak.MineMoney and JailBreak:MineMoney(ply, total, total) or total)
    local home, gen = rock.JBHome, S.gen
    rock:Remove()
    timer.Simple(CFG.respawn, function() if home then Respawn(home, gen) end end)
end

-- The map edit mode removes EVERY jb_rock and jb_dealer before it spawns its own points (round start, map clean-up,
-- save in !jbedit). So the mine is put back right after it, not on the round start itself.
local function Install()
    if S.off then return end
    if JailBreak.MineRock then
        JailBreak.MineRockBase = JailBreak.MineRockBase or JailBreak.MineRock
        function JailBreak:MineRock(rock, ply, hitPos, hitNormal)
            if IsValid(rock) and rock.JBOre then return HitOre(rock, ply, hitPos, hitNormal) end
            return self:MineRockBase(rock, ply, hitPos, hitNormal)
        end
    end
    local ME = JailBreak.MapEdit
    if ME and ME.SpawnAll then
        JailBreak.MineSpawnAllBase = JailBreak.MineSpawnAllBase or ME.SpawnAll
        function ME:SpawnAll(...)
            JailBreak.MineSpawnAllBase(self, ...)
            Reset()
        end
    end
end

timer.Simple(0, Install)
JailBreak.AddHook("InitPostEntity", function() Install() timer.Simple(1, Reset) end, "OreMine_Init")

