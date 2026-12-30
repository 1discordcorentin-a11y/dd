-- oink.industries
-- lua source: SF:main
--@name Custom A-10 Thunderbolt II Dual Airstrike [Low CPU + Jet-Attached BRRRRRT + Balanced Gun Damage]
--@shared

local STRIKE_COOLDOWN   = 6.0    --   ()
local JET_SPEED         = 3100   --    A-10
local JET_ALTITUDE      = 680    --    
local JET_SCALE         = 1.45   --   A-10
local TRACER_SPEED      = 640000   --   30- 
local GUN_BULLET_DMG    = 12     --    30-  ( !)
local BOMB_COUNT        = 10     --     ( 5   )
local BOMB_SPREAD_LEN   = 5200    --       
local BOMB_SPREAD_WIDTH = 190    --    
local SERVER_TICK       = 0.05   -- 20 Hz (< 8% CPU,  !)

if SERVER then
    local Owner = owner()
    local Chip = chip()

    local lastThink = 0
    local nextStrikeTime = 0
    local activeJets = {}
    local activeBombs = {}
    local activeTracers = {}
    local activeMarkers = {}

    local matWhite = "models/debug/debugwhite"

    local HQ_BASE = 12.0
    local function hq(x, y, z)
        return Vector((x * JET_SCALE) / HQ_BASE, (y * JET_SCALE) / HQ_BASE, (z * JET_SCALE) / HQ_BASE)
    end
    local function sc(x, y, z)
        return Vector(x * JET_SCALE, y * JET_SCALE, z * JET_SCALE)
    end

    -- Authentic USAF A-10 Warthog Palette
    local COL_A10_BODY   = Color(118, 124, 132, 255)
    local COL_A10_DARK   = Color(82, 88, 96, 255)
    local COL_A10_NOSE   = Color(58, 62, 68, 255)
    local COL_CANOPY     = Color(24, 34, 46, 245)
    local COL_STEEL_GUN  = Color(26, 28, 32, 255)
    local COL_ENGINE_IN  = Color(20, 20, 24, 255)
    local COL_AFTERBURN  = Color(255, 165, 45, 245)
    local COL_BOMB_OLIVE = Color(64, 74, 54, 255)
    local COL_TRACER_RED = Color(255, 24, 24, 255)

    local function playZoneSound(snd, pos, lvl, pitch, vol)
        net.start("a10_snd")
        net.writeString(snd)
        net.writeVector(pos)
        net.writeUInt(lvl or 110, 8)
        net.writeFloat(pitch or 100)
        net.writeFloat(vol or 1.0)
        net.send()
    end

    local function sendJetBrrrt(jetEnt, duration)
        if not isValid(jetEnt) then return end
        net.start("a10_jet_brrrt")
        net.writeEntity(jetEnt)
        net.writeFloat(duration or 0.65)
        net.send()
    end

    local function addJetPart(root, lpos, lang, scale, model, col, unlit)
        if not isValid(root) then return nil end
        local h = hologram.create(root:localToWorld(lpos), root:localToWorldAngles(lang), model, scale)
        if not isValid(h) then return nil end
        h:setParent(root)
        h:setMaterial(matWhite)
        if col then h:setColor(col) end
        if unlit then pcall(h.suppressEngineLighting, h, true) end
        pcall(h.setRenderBounds, h, Vector(-600, -600, -300), Vector(600, 600, 300))
        return h
    end

    -- Build Custom Detailed A-10 Thunderbolt II (Warthog)
    local function spawnCustomA10(startPos, jetAng)
        local root = hologram.create(startPos, jetAng, "models/holograms/hq_rcube.mdl", Vector(0.05, 0.05, 0.05))
        if not isValid(root) then return nil end
        root:setColor(Color(0, 0, 0, 0))
        pcall(root.setRenderBounds, root, Vector(-600, -600, -300), Vector(600, 600, 300))

        -- 1. Fuselage, Nose Cone, Bubble Canopy & Iconic GAU-8 30mm Rotary Cannon
        addJetPart(root, sc(0, 0, 0), Angle(90, 0, 0), hq(24, 22, 165), "models/holograms/hq_cylinder.mdl", COL_A10_BODY)
        addJetPart(root, sc(102, 0, -2), Angle(90, 0, 0), hq(22, 20, 44), "models/holograms/hq_cone.mdl", COL_A10_NOSE)
        addJetPart(root, sc(114, 0, -8), Angle(90, 0, 0), hq(6.5, 6.5, 26), "models/holograms/hq_cylinder.mdl", COL_STEEL_GUN)
        addJetPart(root, sc(52, 0, 12), Angle(12, 0, 0), hq(44, 15, 16), "models/holograms/hq_sphere.mdl", COL_CANOPY, true)

        -- 2. Straight Wide A-10 Main Wings + Angled Wingtips + Underwing Bomb Pylons
        addJetPart(root, sc(8, 0, -2), Angle(0, 0, 0), hq(36, 260, 3.2), "models/holograms/hq_rcube_thin.mdl", COL_A10_BODY)
        addJetPart(root, sc(6, 136, -5), Angle(0, 0, -14), hq(30, 18, 2.8), "models/holograms/hq_rcube_thin.mdl", COL_A10_DARK)
        addJetPart(root, sc(6, -136, -5), Angle(0, 0, 14), hq(30, 18, 2.8), "models/holograms/hq_rcube_thin.mdl", COL_A10_DARK)

        for side = -1, 1, 2 do
            addJetPart(root, sc(8, side * 68, -6), Angle(90, 0, 0), hq(6, 6, 28), "models/holograms/hq_cylinder.mdl", COL_BOMB_OLIVE)
            addJetPart(root, sc(8, side * 102, -6), Angle(90, 0, 0), hq(5.5, 5.5, 24), "models/holograms/hq_cylinder.mdl", COL_BOMB_OLIVE)
        end

        -- 3. Signature Twin Rear-Mounted Turbofan Engine Nacelles + Glowing Afterburners
        for side = -1, 1, 2 do
            local ey = side * 24
            addJetPart(root, sc(-48, ey, 11), Angle(90, 0, 0), hq(17, 17, 54), "models/holograms/hq_cylinder.mdl", COL_A10_DARK)
            addJetPart(root, sc(-20, ey, 11), Angle(90, 0, 0), hq(15, 15, 4), "models/holograms/hq_cylinder.mdl", COL_ENGINE_IN)
            addJetPart(root, sc(-88, ey, 11), Angle(-90, 0, 0), hq(12, 12, 34), "models/holograms/hq_cone.mdl", COL_AFTERBURN, true)
        end

        -- 4. Signature A-10 Twin-Tail H-Stabilizer
        addJetPart(root, sc(-82, 0, 2), Angle(0, 0, 0), hq(20, 88, 2.6), "models/holograms/hq_rcube_thin.mdl", COL_A10_BODY)
        addJetPart(root, sc(-82, 44, 15), Angle(-14, 0, 0), hq(18, 2.6, 32), "models/holograms/hq_rcube_thin.mdl", COL_A10_DARK)
        addJetPart(root, sc(-82, -44, 15), Angle(-14, 0, 0), hq(18, 2.6, 32), "models/holograms/hq_rcube_thin.mdl", COL_A10_DARK)

        return root
    end

    -- Heavy Explosive Bomb Detonation via cannonball_solid.mdl (Used ONLY for the 10 dropped bombs!)
    local function detonateBombAt(hitPos)
        if prop and prop.create then
            if not prop.canSpawn or prop.canSpawn() then
                local ok, shell = pcall(prop.create, hitPos + Vector(0, 0, 8), Angle(0, 0, 0), "models/props_phx/cannonball_solid.mdl", false)
                if ok and isValid(shell) then
                    pcall(shell.setNoDraw, shell, true)
                    pcall(shell.setCollisionGroup, shell, COLLISION_GROUP.DEBRIS)
                    if shell.breakEnt then
                        pcall(shell.breakEnt, shell)
                    elseif shell.applyDamage then
                        pcall(shell.applyDamage, shell, 99999, Owner, Chip, DMG and DMG.BLAST or 64)
                    else
                        pcall(shell.remove, shell)
                    end
                end
            end
        end

        local fireBall = hologram.create(hitPos + Vector(0, 0, 24), Angle(0, math.random(0, 360), 0), "models/holograms/hq_sphere.mdl", Vector(15, 15, 15))
        if isValid(fireBall) then
            fireBall:setMaterial(matWhite)
            fireBall:setColor(Color(255, 145, 35, 255))
            pcall(fireBall.suppressEngineLighting, fireBall, true)
            timer.simple(0.14, function()
                if isValid(fireBall) then
                    fireBall:setColor(Color(35, 35, 40, 230))
                    fireBall:setScale(Vector(24, 24, 19))
                    fireBall:setPos(hitPos + Vector(0, 0, 68))
                end
            end)
            timer.simple(0.65, function()
                if isValid(fireBall) then fireBall:remove() end
            end)
        end
        playZoneSound("ambient/explosions/explode_" .. math.random(1, 5) .. ".wav", hitPos, 115, math.random(88, 106), 1.0)
    end

    -- Balanced Non-Oneshot 30mm Bullet Impact Damage (12 HP per hit)
    local function applyBulletHitDamage(hitPos, hitEnt, dir)
        if isValid(hitEnt) and hitEnt ~= Owner and hitEnt ~= Chip and hitEnt.applyDamage then
            pcall(hitEnt.applyDamage, hitEnt, GUN_BULLET_DMG, Owner, Chip, DMG and DMG.BULLET or 2)
        end
        local targets = find.inSphere(hitPos, 95, function(e)
            return isValid(e) and e ~= Owner and e ~= Chip and (e:isPlayer() or e:isNPC())
        end)
        for i = 1, #targets do
            local tgt = targets[i]
            if tgt.applyDamage then
                pcall(tgt.applyDamage, tgt, GUN_BULLET_DMG, Owner, Chip, DMG and DMG.BULLET or 2)
            end
        end
    end

    local function spawnTargetBeacon(targetPos, yawAng)
        local ring = hologram.create(targetPos + Vector(0, 0, 4), Angle(0, yawAng, 0), "models/holograms/hq_torus_thin.mdl", Vector(22, 22, 2))
        local inner = hologram.create(targetPos + Vector(0, 0, 4), Angle(0, yawAng, 0), "models/holograms/hq_torus_thin.mdl", Vector(10, 10, 2))
        local beam = hologram.create(targetPos + Vector(0, 0, 400), Angle(0, yawAng, 0), "models/holograms/hq_cylinder.mdl", Vector(0.6, 0.6, 68))

        for _, h in ipairs({ ring, inner, beam }) do
            if isValid(h) then
                h:setMaterial(matWhite)
                h:setColor(Color(255, 45, 35, 220))
                pcall(h.suppressEngineLighting, h, true)
            end
        end

        activeMarkers[#activeMarkers + 1] = {
            ring = ring,
            inner = inner,
            beam = beam,
            dieTime = timer.curtime() + 4.2
        }
    end

    -- Fire physical-travel 30mm GAU-8 Red Tracer Round (Capped at 18 active tracers for ultra-low CPU)
    local function fireGAU8Tracer(j, doDamage)
        if not isValid(j.holo) or #activeTracers >= 18 then return end
        local muzzlePos = j.holo:localToWorld(sc(132, 0, -8))
        local aimPoint = j.targetPos + Vector(math.rand(-155, 155), math.rand(-155, 155), 4)
        local dir = (aimPoint - muzzlePos):getNormalized()

        local tHolo = hologram.create(muzzlePos, dir:getAngle() + Angle(90, 0, 0), "models/holograms/hq_cylinder.mdl", Vector(0.36, 0.36, 13.0))
        if isValid(tHolo) then
            tHolo:setMaterial(matWhite)
tHolo:setColor(COL_TRACER_RED)
pcall(tHolo.suppressEngineLighting, tHolo, true)
activeTracers[#activeTracers + 1] = {
holo = tHolo,
pos = muzzlePos,
vel = dir * TRACER_SPEED,
dir = dir,
doDmg = doDamage,
dieTime = timer.curtime() + 1.2
}
end
end
local function dropClusterBomb(dropPos, horizVel)
local bHolo = hologram.create(dropPos, Angle(180, 0, 0), "models/holograms/hq_cone.mdl", Vector(1.1, 1.1, 3.2))
if isValid(bHolo) then
bHolo:setMaterial(matWhite)
bHolo:setColor(Color(42, 48, 40, 255))
end
activeBombs[#activeBombs + 1] = {
holo = bHolo,
pos = dropPos,
vel = horizVel - Vector(0, 0, 320),
dieTime = timer.curtime() + 5.0
}
end
local function callA10Airstrike(targetPos, strikeYaw)
local now = timer.curtime()
nextStrikeTime = now + STRIKE_COOLDOWN
spawnTargetBeacon(targetPos, strikeYaw)
playZoneSound("npc/overwatch/radiovoice/on3.wav", Owner:getPos() + Vector(0, 0, 60), 90, 100, 0.9)
pcall(function()
Owner:printMessage(HUD.PRINTCENTER, "* A-10 WARTHOG FLIGHT INBOUND! DANGER CLOSE! *")
end)
local fwd = Angle(0, strikeYaw, 0):getForward()
local right = Angle(0, strikeYaw, 0):getRight()
local ceilTr = trace.line(targetPos + Vector(0, 0, 40), targetPos + Vector(0, 0, 3000), { Owner, Chip })
local flyAlt = JET_ALTITUDE
if ceilTr.Hit then
flyAlt = math.clamp(ceilTr.HitPos.z - targetPos.z - 140, 260, JET_ALTITUDE)
end
local dropHeight = math.max(120, flyAlt - 22)
local g = 980
local vz0 = 320
local fallTime = (-vz0 + math.sqrt(vz0 * vz0 + 2 * g * dropHeight)) / g
local bombHorizSpeed = JET_SPEED * 0.28
local ballisticLeadBack = bombHorizSpeed * fallTime
timer.simple(1.1, function()
local wingmen = {
{ sideOffset = -175, backOffset = 3800 },
{ sideOffset = 195,  backOffset = 4350 }
}
for wIdx, wm in ipairs(wingmen) do
local startPos = targetPos - fwd * wm.backOffset + right * wm.sideOffset + Vector(0, 0, flyAlt)
local jetAng = Angle(6, strikeYaw, (wIdx == 1) and -12 or 14)
local jetRoot = spawnCustomA10(startPos, jetAng)
if isValid(jetRoot) then
local bombsPerJet = math.floor(BOMB_COUNT / 2)
local dropDistances = {}
for b = 1, bombsPerJet do
local frac = ((b - 1) / math.max(1, bombsPerJet - 1)) - 0.5
dropDistances[b] = (frac * BOMB_SPREAD_LEN) - ballisticLeadBack
end
activeJets[#activeJets + 1] = {
holo = jetRoot,
pos = startPos,
vel = fwd * JET_SPEED,
bombHorizVel = fwd * bombHorizSpeed,
targetPos = targetPos,
fwd = fwd,
right = right,
dropDistances = dropDistances,
nextDropIdx = 1,
nextTracerTime = 0,
tracerShotCount = 0,
brrrtTriggered = false,
dieTime = timer.curtime() + 3.2
}
end
end
playZoneSound("ambient/levels/streetwar/heli_distant1.wav", targetPos + Vector(0, 0, 350), 118, 125, 1.0)
end)
end
-- Fixed 20 Hz Tick Loop (Prevents CPU usage exceeded spikes completely!)
hook.add("think", "a10_airstrike_think", function()
local now = timer.curtime()
local dt = now - lastThink
if dt < SERVER_TICK then return end
lastThink = now
-- 1. Update Target Beacons
for i = #activeMarkers, 1, -1 do
local m = activeMarkers[i]
if now >= m.dieTime then
if isValid(m.ring) then m.ring:remove() end
if isValid(m.inner) then m.inner:remove() end
if isValid(m.beam) then m.beam:remove() end
table.remove(activeMarkers, i)
else
local pulse = 1.0 + math.sin(now * 10) * 0.12
if isValid(m.ring) then m.ring:setScale(Vector(22 * pulse, 22 * pulse, 2)) end
end
end
-- 2. Update Traveling 30mm GAU-8 Red Tracers (Non-oneshot damage on impact)
for i = #activeTracers, 1, -1 do
local trData = activeTracers[i]
local nextPos = trData.pos + trData.vel * dt
local ray = trace.line(trData.pos, nextPos, { Owner, Chip })
if ray.Hit or now >= trData.dieTime then
if isValid(trData.holo) then trData.holo:remove() end
if ray.Hit then
local spark = hologram.create(ray.HitPos + Vector(0, 0, 6), Angle(0, 0, 0), "models/holograms/hq_sphere.mdl", Vector(3.2, 3.2, 3.2))
if isValid(spark) then
spark:setMaterial(matWhite)
spark:setColor(Color(255, 115, 45, 255))
pcall(spark.suppressEngineLighting, spark, true)
timer.simple(0.06, function()
if isValid(spark) then spark:remove() end
end)
end
if trData.doDmg then
applyBulletHitDamage(ray.HitPos, ray.Entity, trData.dir)
end
end
table.remove(activeTracers, i)
else
trData.pos = nextPos
if isValid(trData.holo) then trData.holo:setPos(nextPos) end
end
end
-- 3. Update Flying Custom A-10 Jets, Fire GAU-8 Tracers & Emit BRRRRRT Directly From Jets!
for i = #activeJets, 1, -1 do
local j = activeJets[i]
j.pos = j.pos + j.vel * dt
if isValid(j.holo) then
j.holo:setPos(j.pos)
end
local alongDist = (j.pos - j.targetPos):dot(j.fwd)
if alongDist >= -2200 and alongDist <= -480 then
if not j.brrrtTriggered and isValid(j.holo) then
j.brrrtTriggered = true
sendJetBrrrt(j.holo, 0.65)
end
if now >= j.nextTracerTime then
j.nextTracerTime = now + 0.055
j.tracerShotCount = j.tracerShotCount + 1
fireGAU8Tracer(j, (j.tracerShotCount % 2 == 0))
end
end
while j.nextDropIdx <= #j.dropDistances and alongDist >= j.dropDistances[j.nextDropIdx] do
local lateralJitter = math.rand(-BOMB_SPREAD_WIDTH, BOMB_SPREAD_WIDTH)
local releasePos = j.pos + j.right * lateralJitter - Vector(0, 0, 22)
dropClusterBomb(releasePos, j.bombHorizVel)
j.nextDropIdx = j.nextDropIdx + 1
end
if now >= j.dieTime then
if isValid(j.holo) then j.holo:remove() end
table.remove(activeJets, i)
end
end
-- 4. Update Falling Bombs & Detonate on Impact
for i = #activeBombs, 1, -1 do
local b = activeBombs[i]
b.vel = b.vel + Vector(0, 0, -980 * dt)
local nextPos = b.pos + b.vel * dt
local tr = trace.line(b.pos, nextPos, { Owner, Chip })
if tr.Hit or now >= b.dieTime then
local hitPos = tr.Hit and tr.HitPos or nextPos
if isValid(b.holo) then b.holo:remove() end
detonateBombAt(hitPos)
table.remove(activeBombs, i)
else
b.pos = nextPos
if isValid(b.holo) then b.holo:setPos(nextPos) end
end
end
end)
-- Trigger Airstrike when Owner presses [R] (Reload) with Crowbar in hand
local prevR = false
timer.create("a10_crowbar_r_check", 0.06, 0, function()
if not isValid(Owner) then return end
local wep = Owner:getActiveWeapon()
if not isValid(wep) or wep:getClass() ~= "weapon_crowbar" then
prevR = false
return
end
local rDown = Owner:keyDown(IN_KEY.RELOAD)
if rDown and not prevR then
local now = timer.curtime()
if now < nextStrikeTime then
local left = math.ceil(nextStrikeTime - now)
pcall(function()
Owner:printMessage(HUD.PRINTCENTER, "* A-10 FLIGHT REARMING: " .. left .. "s *")
end)
else
local tr = Owner:getEyeTrace()
if tr.Hit and not tr.HitSky then
callA10Airstrike(tr.HitPos, Owner:getEyeAngles().y)
end
end
end
prevR = rDown
end)
hook.add("Removed", "a10_cleanup", function()
for _, m in ipairs(activeMarkers) do
if isValid(m.ring) then m.ring:remove() end
if isValid(m.inner) then m.inner:remove() end
if isValid(m.beam) then m.beam:remove() end
end
for _, j in ipairs(activeJets) do
if isValid(j.holo) then j.holo:remove() end
end
for _, b in ipairs(activeBombs) do
if isValid(b.holo) then b.holo:remove() end
end
for _, trData in ipairs(activeTracers) do
if isValid(trData.holo) then trData.holo:remove() end
end
end)
else
-- CLIENT SIDE: Jet-Attached BRRRRRT & Flyby Sound Receiver
net.receive("a10_snd", function()
local snd = net.readString()
local pos = net.readVector()
local lvl = net.readUInt(8)
local pitch = net.readFloat()
local vol = net.readFloat()
pcall(function()
sound.play(snd, pos, lvl, pitch, vol)
end)
end)
-- Play authentic GAU-8 "BRRRRRT" + turbine roar directly from the flying A-10 entity!
net.receive("a10_jet_brrrt", function()
local jetEnt = net.readEntity()
local dur = net.readFloat()
if not isValid(jetEnt) then return end
pcall(jetEnt.emitSound, jetEnt, "ambient/levels/streetwar/heli_distant1.wav", 120, 138, 1.0)
local steps = math.max(10, math.floor(dur / 0.026))
local stepIdx = 0
local tName = "a10_jet_brrrt_" .. tostring(math.random(1000, 99999))
timer.create(tName, 0.026, steps, function()
if not isValid(jetEnt) then
timer.remove(tName)
return
end
stepIdx = stepIdx + 1
if stepIdx % 2 == 0 then
pcall(jetEnt.emitSound, jetEnt, "weapons/smg1/smg1_fire1.wav", 118, math.random(158, 174), 0.95)
else
pcall(jetEnt.emitSound, jetEnt, "weapons/ar2/fire1.wav", 122, math.random(44, 52), 1.0)
end
end)
end)
end
