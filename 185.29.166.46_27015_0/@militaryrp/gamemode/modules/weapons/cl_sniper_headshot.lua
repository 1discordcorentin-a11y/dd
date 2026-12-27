-- oink.industries
-- lua source: @militaryrp/gamemode/modules/weapons/cl_sniper_headshot.lua

local UI = Paradox.UI
local HS = ParadoxMRP.SniperHeadshot
local HUD = ParadoxMRP.HUD
local C = HS.Config
local hookID = "ParadoxMRP:SniperHeadshot"

local FONT_PHRASE = "ParadoxMRP.Headshot.Phrase"
local FONT_HINT = "ParadoxMRP.Headshot.Hint"
local SCALE_MANROPE = 1.366

local phrases = {
"Une seconde de trop à découvert.",
"On n’entend jamais la balle qui vous tue.",
"Tout s’arrête plus vite qu’on ne l’imagine.",
"La vie ne tient qu’à un battement de cil.",
"Un instant, vous respiriez encore.",
"Le silence est arrivé avant le bruit du tir.",
"Personne n’a le temps de dire au revoir.",
"Si fragile. Si rapide.",
"Il ne reste que le noir.",
"Vous ne l’avez même pas vu venir.",
"Quelque part, quelqu’un retenait son souffle.",
"Une pensée inachevée, puis plus rien.",
"Le monde a continué sans vous.",
"Il n’y a pas eu de dernier mot.",
"Tout tenait dans un seul battement de cœur.",
"Ce n’était qu’un pas de plus dans la lumière.",
}


local BASE_PHRASE = 4
local baseLines = {
france = "Un sniper de la base française vous a abattu.",
russie = "Un sniper de la base russe vous a abattu.",
}


local templePhrases = {
"Il ne reste que le noir.",
"Le monde a continué sans vous.",
"Il n’y a pas eu de dernier mot.",
"Une pensée inachevée, puis plus rien.",
"Tout s’arrête plus vite qu’on ne l’imagine.",
"Le silence, enfin.",
}

local fleshSounds = {
"physics/flesh/flesh_bloody_break.wav",
"physics/flesh/flesh_squishy_impact_hard1.wav",
"physics/flesh/flesh_squishy_impact_hard2.wav",
"physics/flesh/flesh_squishy_impact_hard3.wav",
"physics/flesh/flesh_squishy_impact_hard4.wav",
}

local hiddenElements = {
CHudDamageIndicator = true,
CHudHealth = true,
CHudBattery = true,
CHudCrosshair = true,
CHudDeathNotice = true,
}

local chunkGravity = Vector(0, 0, -640)
local headless = {}
local wounds = {}

local death = {
active = false, started = 0, startedCur = 0, seenDead = false, char = false,
phrase = 1, last = 0, textW = 0, textH = 0, measured = false, list = phrases,
lastRem = -1, hintText = "", hintW = 0, base = nil,
}

local function buildFonts()
local S = UI.Scale

surface.CreateFont(FONT_PHRASE, {
font = "Manrope Medium", size = math.Round(S(24) * SCALE_MANROPE), weight = 500,
extended = true, antialias = true,
})
surface.CreateFont(FONT_HINT, {
font = "Manrope Medium", size = math.Round(S(13) * SCALE_MANROPE), weight = 500,
extended = true, antialias = true,
})
death.measured = false
death.lastRem = -1
end

buildFonts()
hook.Add("OnScreenSizeChanged", hookID, buildFonts)



local function collapseHead(ragdoll)
local head = ragdoll:LookupBone(HS.HeadBone)
if not head then return end

local stack = {head}

while #stack > 0 do
local bone = table.remove(stack)
ragdoll:ManipulateBoneScale(bone, vector_origin)

for _, child in ipairs(ragdoll:GetChildBones(bone)) do stack[#stack + 1] = child end
end

local accessories = ParadoxMRP.Uniforms and ParadoxMRP.Uniforms.Accessories
if accessories and accessories.SetHeadless then accessories.SetHeadless(ragdoll) end
end

local function markHeadless(victim)
if not IsValid(victim) then return end

local ragdoll = victim:GetRagdollEntity()

if IsValid(ragdoll) then
collapseHead(ragdoll)
return
end

headless[victim] = CurTime() + C.HeadlessSeconds
end


local function woundHead(ragdoll, wound)
util.Decal("Blood", wound.pos - wound.dir * 8, wound.pos + wound.dir * 8, ragdoll)
local exit = wound.pos + wound.dir * 9
util.Decal("Blood", exit + wound.dir * 8, exit - wound.dir * 8, ragdoll)
end

local function markWound(victim, pos, dir)
if not IsValid(victim) then return end

local ragdoll = victim:GetRagdollEntity()
local wound = {pos = pos, dir = dir, deadline = CurTime() + C.HeadlessSeconds}

if IsValid(ragdoll) then
woundHead(ragdoll, wound)
return
end

wounds[victim] = wound
end

hook.Add("CreateClientsideRagdoll", hookID .. ":Temple", function(source, ragdoll)
local wound = wounds[source]
if not wound then return end

wounds[source] = nil
if CurTime() <= wound.deadline then

timer.Simple(0, function()
if IsValid(ragdoll) then woundHead(ragdoll, wound) end
end)
end
end)

hook.Add("CreateClientsideRagdoll", hookID, function(source, ragdoll)
local deadline = headless[source]
if not deadline then return end

headless[source] = nil
if CurTime() <= deadline then collapseHead(ragdoll) end
end)



local function onChunkCollide(particle, pos, normal)
util.Decal("Blood", pos + normal, pos - normal)
particle:SetDieTime(0)
end

local function sprayChunks(pos, dir)
local emitter = ParticleEmitter(pos, false)
if not emitter then return end

for _ = 1, C.ChunkCount do
local particle = emitter:Add("effects/blood_core", pos)

if particle then
local spread = dir + VectorRand() * 0.35
particle:SetVelocity(spread * math.Rand(160, 320))
particle:SetDieTime(math.Rand(1.5, 2.5))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(math.Rand(1.2, 2.6))
particle:SetEndSize(0.6)
particle:SetColor(92, 6, 6)
particle:SetGravity(chunkGravity)
particle:SetAirResistance(40)
particle:SetCollide(true)
particle:SetCollideCallback(onChunkCollide)
end
end

emitter:Finish()
end

local function splatter(pos, dir, victim)
for _ = 1, C.DecalCount do
local spread = dir + VectorRand() * C.DecalSpread
spread:Normalize()
util.Decal("Blood", pos, pos + spread * C.DecalReach, victim)
end
end

local function playGore(pos, dir, victim)
local fx = EffectData()
fx:SetOrigin(pos)
fx:SetNormal(-dir)
fx:SetScale(1)
util.Effect("BloodImpact", fx)

fx:SetNormal(dir)
fx:SetScale(8)
fx:SetColor(0)
fx:SetFlags(7)
util.Effect("bloodspray", fx)

splatter(pos, dir, IsValid(victim) and victim or nil)
sprayChunks(pos, dir)
end


local function playTemple(pos, dir, victim)
local weapon = IsValid(victim) and victim:GetActiveWeapon()

if IsValid(weapon) then
local flash = EffectData()
flash:SetEntity(weapon)
flash:SetAttachment(1)
flash:SetFlags(1)
util.Effect("MuzzleEffect", flash)
end

local light = DynamicLight(IsValid(victim) and victim:EntIndex() or 0)

if light then
light.pos = pos
light.r, light.g, light.b = 255, 190, 110
light.brightness = 2
light.size = 160
light.decay = 1600
light.dietime = CurTime() + 0.08
end

local fx = EffectData()
fx:SetOrigin(pos)
fx:SetNormal(-dir)
fx:SetScale(1)
util.Effect("BloodImpact", fx)

fx:SetOrigin(pos + dir * 9)
fx:SetNormal(dir)
fx:SetScale(3)
fx:SetColor(0)
fx:SetFlags(3)
util.Effect("bloodspray", fx)

splatter(pos + dir * 9, dir, nil)
end

local function playImpactSound(pos)
sound.Play(fleshSounds[math.random(#fleshSounds)], pos, 80, math.random(92, 104), 1)
end



local function pickPhrase()
local index = math.random(#death.list - 1)
if index >= death.last then index = index + 1 end

death.last = index
return index
end

local function resetDeath()
death.active = false
death.seenDead = false
death.char = false
end

local function beginDeath(ply, temple, base)
death.active = true
death.started = RealTime()
death.startedCur = CurTime()
death.seenDead = not ply:Alive()
death.char = ply:GetChar()
death.list = temple and templePhrases or phrases
death.phrase = base and BASE_PHRASE or pickPhrase()
death.base = base
death.measured = false
death.lastRem = -1
end

net.Receive("ParadoxMRP.SniperHeadshot", function()
local victim = Entity(net.ReadUInt(8))
local pos = net.ReadVector()
local dir = net.ReadNormal()
local temple = net.ReadBool()
local base = net.ReadBool() and (net.ReadBool() and "france" or "russie") or nil
local ply = LocalPlayer()

if victim == ply then
beginDeath(ply, temple, base)
else
playImpactSound(pos)
end

if temple then
playTemple(pos, dir, victim)
markWound(victim, pos, dir)
return
end

playGore(pos, dir, victim)
markHeadless(victim)
end)

local function drawPhrase(sw, sh, alpha)
local text = death.list[death.phrase] or phrases[1]
surface.SetFont(FONT_PHRASE)

if not death.measured then
death.textW, death.textH = surface.GetTextSize(text)
death.measured = true
end

surface.SetTextColor(230, 236, 239, 255 * alpha)
surface.SetTextPos(math.floor((sw - death.textW) * 0.5), math.floor(sh * 0.47 - death.textH * 0.5))
surface.DrawText(text)

if not death.base then return end

local line = baseLines[death.base]
surface.SetFont(FONT_HINT)
local w = surface.GetTextSize(line)
surface.SetTextColor(230, 236, 239, 150 * alpha)
surface.SetTextPos(math.floor((sw - w) * 0.5), math.floor(sh * 0.47 + death.textH * 0.75))
surface.DrawText(line)
end

local function updateHint(rem)
if rem == death.lastRem then return end

death.lastRem = rem
death.hintText = rem > 0 and string.format("Réapparition dans %02d:%02d", math.floor(rem / 60), rem % 60)
or "Cliquez pour réapparaître"
surface.SetFont(FONT_HINT)
death.hintW = surface.GetTextSize(death.hintText)
end

local function drawHint(sw, sh, S)
local respawnSec = (ParadoxMRP.Settings and ParadoxMRP.Settings.respawnTime) or 1
updateHint(math.max(0, math.ceil(death.startedCur + respawnSec - CurTime())))

surface.SetFont(FONT_HINT)
surface.SetTextColor(230, 236, 239, death.lastRem > 0 and 38 or 72)
surface.SetTextPos(math.floor((sw - death.hintW) * 0.5), sh - S(72))
surface.DrawText(death.hintText)
end


function HUD.DrawHeadshotDeath(sw, sh, S)
if not death.active then return false end

surface.SetDrawColor(0, 0, 0, 255)
surface.DrawRect(0, 0, sw, sh)

local elapsed = RealTime() - death.started - C.SilenceSeconds
if elapsed <= 0 then return true end

local alpha = math.ease.InOutSine(math.min(elapsed / C.FadeSeconds, 1))
drawPhrase(sw, sh, alpha)
if alpha >= 1 then drawHint(sw, sh, S) end

return true
end

function HS.IsDeathScreenActive()
return death.active
end

hook.Add("HUDShouldDraw", hookID, function(name)
if death.active and hiddenElements[name] then return false end
end)


hook.Add("DrawDeathNotice", hookID, function()
if death.active then return false end
end)


hook.Add("EntityEmitSound", hookID, function()
if death.active and RealTime() - death.started < C.MuteSeconds then return false end
end)

hook.Add("Think", hookID, function()
if not death.active then return end

local ply = LocalPlayer()
if ply:GetChar() ~= death.char then
resetDeath()
elseif not ply:Alive() then
death.seenDead = true
elseif death.seenDead or RealTime() - death.started > 1 then
resetDeath()
end
end)

