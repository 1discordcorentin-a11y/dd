-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sub_pression_chakra.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local effectCenter = Vector(0, 0, 0)
local effectRadius = 0
local isEffectActive = false
local effectOwner = nil

net.Receive("Ark_SpiritualPressureUpdate", function()
    local active = net.ReadBool()

    if active then
        isEffectActive = true
        effectCenter = net.ReadVector()
        effectRadius = net.ReadFloat()
        effectOwner = net.ReadEntity()
    else
        isEffectActive = false

        net.ReadEntity()
        effectOwner = nil
        effectCenter = Vector(0,0,0)
        effectRadius = 0
    end
end)

hook.Add("Think", "Ark_Pression_ClientCleanup", function()
    if isEffectActive and not IsValid(effectOwner) then
        isEffectActive = false
        effectOwner = nil
    end
end)

net.Receive("Ark_SpiritualPressureShake", function()
    util.ScreenShake(LocalPlayer():GetPos(), 5, 5, 0.5, 0)
end)

net.Receive("Ark_SpiritualPressureDust", function()
    local pos = net.ReadVector()
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, 100 do
        local offset = VectorRand() * math.Rand(10, 400)
        local particle = emitter:Add("slayn/arkaia/arkaia_sprites/glow04_2", pos + offset)
        if particle then
            particle:SetVelocity(VectorRand() * 100)
            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(1, 4))
            particle:SetStartAlpha(200)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(5, 15))
            particle:SetEndSize(0)
            particle:SetColor(180, 180, 200)
            particle:SetGravity(Vector(0, 0, -150))
            particle:SetAirResistance(50)
            particle:SetCollide(true)
            particle:SetBounce(0.3)
        end
    end
    emitter:Finish()
end)

local function IsPlayerAffected()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if ply == effectOwner then return false end
    -- Vision degradee en continu tant qu'on est dans le rayon : une
    -- perception assez forte n'est pas atteinte. Lisible ici, l'immunite est
    -- portee par un NWFloat donc partagee.
    if ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(ply) then return false end

    local gradePower = 0
    local myGrade = ply:GetNWString("CharacterGrade", "genin")
    local grades = {"genin", "chunin", "kakunin", "tokubetsu_jonin", "jonin", "commandant_jonin", "kage", "sannin"}
    for i, g in ipairs(grades) do if g == myGrade then gradePower = i break end end
    if gradePower >= 7 then return false end

    return ply:GetPos():DistToSqr(effectCenter) <= effectRadius * effectRadius
end

-- table reutilisee (zero alloc par frame)
local pressionColorTab = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = -0.15,
    ["$pp_colour_contrast"] = 1.3,
    ["$pp_colour_colour"] = 0.3,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0
}

hook.Add("RenderScreenspaceEffects", "Ark_Pression_Visuals", function()
    if isEffectActive and IsPlayerAffected() then
        DrawColorModify(pressionColorTab)

        DrawToyTown(3, ScrH() / 2)
        DrawMotionBlur(0.1, 0.7, 0.01)
    end
end)

-- Active Set (scan 5Hz ARK_FxScan) : plus de scan player.GetAll + GetNWBool
-- par frame — early-out total quand personne n'a le halo (le cas courant).
local haloSet = {}
if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool("SpiritualPressureHaloEffect", haloSet)
end

local HALO_COL = Color(100, 100, 255)
local haloOne = { NULL }

hook.Add("PreDrawHalos", "Ark_Pression_Halo", function()
    if next(haloSet) == nil then return end
    -- un HaloAdd PAR joueur (comme avant) : le rendu batche d'une liste ne
    -- blend pas pareil et le cap interne du filtre droppe au-dela de 12.
    -- Table scratch a 1 element reutilisee (ARK.HaloAdd copie la liste).
    for p in pairs(haloSet) do
        if IsValid(p) and p:Alive() then
            haloOne[1] = p
            ARK.HaloAdd(haloOne, HALO_COL, 2, 2, 3, true, true)
        end
    end
end)

