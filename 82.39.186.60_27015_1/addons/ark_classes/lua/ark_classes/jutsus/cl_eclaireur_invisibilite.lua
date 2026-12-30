-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_eclaireur_invisibilite.lua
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

if SERVER then return end

local function ARK_Eclaireur_ClientSilentSteps(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return ply:GetNWBool("Ark_EclaireurInvisible", false) or ply:GetNWBool("Ark_EclaireurSilentSteps", false)
end

hook.Add("PlayerFootstep", "ARK_Eclaireur_SilentFootsteps_CL", function(ply)
    if ARK_Eclaireur_ClientSilentSteps(ply) then return true end
end)

local function ARK_Eclaireur_IsFootstepSound(soundName)
    if not soundName or soundName == "" then return false end
    local s = string.lower(soundName)
    if string.find(s, "footstep", 1, true) then return true end
    if string.find(s, "player/foot", 1, true) then return true end
    if string.find(s, "player\\foot", 1, true) then return true end
    return false
end

hook.Add("EntityEmitSound", "ARK_Eclaireur_MuteFootsteps_CL", function(data)
    local ent = data.Entity
    if not ARK_Eclaireur_ClientSilentSteps(ent) then return end
    local snd = data.SoundName or data.OriginalSoundName or ""
    if ARK_Eclaireur_IsFootstepSound(snd) then return false end
end)

hook.Add("PrePlayerDraw", "ARK_Eclaireur_Invis_Render", function(ply)
    if ply:GetNWBool("Ark_EclaireurInvisible", false) then
        return true
    end
end)

-- CE QU'ON A CACHE, ET A QUI CA APPARTENAIT.
--
-- Le proprietaire est memorise avec l'etat : c'est lui qui dit quand rendre.
-- Sans lui, la restauration devait relire p:GetChildren() — et tout ce qui
-- quittait cette liste pendant l'invisibilite n'etait JAMAIS rendu. La mort
-- fait exactement ca : elle deparente et detruit les pieces du personnage
-- pendant que le drapeau est encore leve.
local hiddenAttachedByEnt = {}

-- Un etat releve « cache » ne se repose pas. Meme regle que cote serveur : au
-- pire on rend une piece une demi-seconde trop tot, au pire de l'autre cote
-- elle ne revient jamais. Ce qui pilote ces pieces par frame (la tete a son
-- propre calcul dans cl_characters_ui) reprend la main aussitot.
local function Rendre(ent, rec)
    if not IsValid(ent) then return end
    local cache = rec.noDraw == true or (rec.color and rec.color.a == 0)
    if cache then
        ent:SetNoDraw(false)
        ent:SetRenderMode(RENDERMODE_NORMAL)
        ent:SetColor(Color(255, 255, 255, 255))
        return
    end
    ent:SetNoDraw(rec.noDraw == true)
    if rec.renderMode ~= nil then ent:SetRenderMode(rec.renderMode) end
    if rec.color then ent:SetColor(rec.color) end
end

local function EncoreInvisible(p)
    return IsValid(p) and p:Alive() and p:GetNWBool("Ark_EclaireurInvisible", false)
end

timer.Create("ARK_Eclaireur_Invis_ClientAttachHide", 0.5, 0, function()
    -- CACHER : les pieces des joueurs actuellement invisibles.
    for _, p in ipairs(player.GetAll()) do
        if not EncoreInvisible(p) then continue end

        for _, ent in ipairs(p:GetChildren()) do
            if not IsValid(ent) or ent:IsPlayer() then continue end
            if not hiddenAttachedByEnt[ent] then
                hiddenAttachedByEnt[ent] = {
                    proprio    = p,
                    noDraw     = ent:GetNoDraw(),
                    renderMode = ent:GetRenderMode(),
                    color      = ent:GetColor(),
                }
            end
            ent:SetNoDraw(true)
            ent:SetRenderMode(RENDERMODE_TRANSALPHA)
            ent:SetColor(Color(255, 255, 255, 0))
        end
    end

    -- RENDRE : on parcourt CE QU'ON A CACHE. Une piece deparentee, ou dont le
    -- proprietaire est mort, se rend ici — la boucle du dessus ne la verrait
    -- plus, et c'est precisement le cas qui laissait un joueur reduit a une
    -- tete flottante apres un respawn.
    for ent, rec in pairs(hiddenAttachedByEnt) do
        if not IsValid(ent) then
            hiddenAttachedByEnt[ent] = nil
        elseif not EncoreInvisible(rec.proprio) then
            Rendre(ent, rec)
            hiddenAttachedByEnt[ent] = nil
        end
    end
end)

net.Receive("ARK_Class_InvisibiliteActivate", function()
    local ply = net.ReadEntity()
    local duration = net.ReadFloat()

    if not IsValid(ply) then return end

    local effectData = EffectData()
    effectData:SetOrigin(ply:GetPos() + Vector(0, 0, 40))
    effectData:SetScale(1.5)
    util.Effect("smoke_puff", effectData)

    ply:EmitSound("ambient/wind/wind_snippet1.wav", 60, 150)
end)

net.Receive("ARK_Class_InvisibiliteEnd", function()
    local ply = net.ReadEntity()

    if not IsValid(ply) then return end

    local effectData = EffectData()
    effectData:SetOrigin(ply:GetPos() + Vector(0, 0, 40))
    effectData:SetScale(1)
    util.Effect("smoke_puff", effectData)
end)

