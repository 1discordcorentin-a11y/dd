-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/uzumaki_sceau.lua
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

if CLIENT then
    net.Receive("Ark_UzumakiMorsureSoinFX", function()
        local target = net.ReadEntity()
        if not IsValid(target) then return end

        local fx = CreateParticleSystem(target, "arkaia_heal_player_add_1", PATTACH_ABSORIGIN_FOLLOW, 0)
        if IsValid(fx) then
            fx:StartEmission()
            timer.Simple(2, function()
                if IsValid(fx) then fx:StopEmission() end
            end)
        end
    end)
    return
end

AddCSLuaFile()

util.PrecacheSound("ark_sound/bite_uzumaki.wav")

local JID = "uzumaki_sceau"

local function StopMorsureSoin(ply)
    if not IsValid(ply) then return end

    ply.MorsureSoin_Active = false
    ply.MorsureSoin_Speed  = nil

    timer.Remove("MorsureSoin_AnimLoop_" .. ply:EntIndex())
    timer.Remove("MorsureSoin_Collision_" .. ply:EntIndex())
    timer.Remove("MorsureSoin_Timeout_" .. ply:EntIndex())
end

local function OnHit(ply, target, cfg)
    if not IsValid(ply) or not IsValid(target) then return end

    StopMorsureSoin(ply)

    if ARK_ANIM then
        ARK_ANIM:Play(ply, "ark_morsure_soin_hit")
    end

    ply:EmitSound("slayn/arkaia/arkaia_sfx/bite_uzumaki.wav", 75, 100)
    local heal = cfg.heal_amount or 100
    local currentHP = ARK_GetHP and ARK_GetHP(target) or target:Health()
    local maxHP = target:GetNWInt("Ark_MaxHP", target:GetMaxHealth())
    local newHP = math.min(currentHP + heal, maxHP)

    if ARK_AddHP then
        -- ARK_AddHP et non ARK_SetHP : c'est le seul chemin qui honore
        -- l'amplification de soin d'allie de l'equipement (et qui affiche le
        -- chiffre de soin). Le clamp au max est fait a l'interieur.
        ARK_AddHP(target, heal, ply)
    elseif ARK_SetHP then
        ARK_SetHP(target, newHP)
    else
        target:SetHealth(newHP)
    end

    -- Chiffre de soin : envoye par ARK_AddHP, avec la valeur REELLEMENT
    -- rendue (amplification d'equipement comprise). L'envoi manuel qui vivait
    -- ici en affichait un second, avec le montant brut.
    if not ARK_AddHP then
        net.Start("ARK_ShowDamageNumber")
            net.WriteFloat(heal)
            net.WriteString("heal")
            net.WriteVector(target:GetPos() + Vector(0, 0, 40))
            net.WriteBool(false)
            net.WriteBool(false)
        net.Send(ply)
    end

    net.Start("Ark_UzumakiMorsureSoinFX")
        net.WriteEntity(target)
    net.SendPVS(target:GetPos())
end

-- Qui la morsure soigne (20/12, report #1225 : « ne marche pas sur les allies ») : l'escouade ou le lien, ET le village.
-- Limitee la veille a la seule escouade, elle traversait un camarade de village sans le soigner. Meme regle que les
-- autres soins qui choisissent leur cible (Katsuyu, clone medecin, essaim guerisseur). Jamais un autre village.
local function EstAllie(ply, ent)
    if ARK_InteractionInterdite and ARK_InteractionInterdite(ply, ent) then return false end
    if ARK_AlliesProteges and ARK_AlliesProteges(ply, ent) then return true end
    local village = ply:GetNWString("CharacterFaction", "")
    return village ~= "" and village == ent:GetNWString("CharacterFaction", "")
end

local function CheckCollision(ply, cfg)
    if not IsValid(ply) or not ply.MorsureSoin_Active then return false end

    local nearPlayers = ents.FindInSphere(ply:GetPos(), 80)
    for _, ent in ipairs(nearPlayers) do
        -- 19/12 : un joueur invisible n'est pas soigne (la lueur de soin le montrait), la ruee continue
        -- 19/12 : seul son camp est soigne (EstAllie), jamais un ennemi ni un joueur qu'une regle interdit de toucher ;
        -- la ruee passe a travers les autres
        if IsValid(ent) and ent:IsPlayer() and ent ~= ply and ent:Alive()
            and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent))
            and EstAllie(ply, ent) then
            OnHit(ply, ent, cfg)
            return true
        end
    end

    return false
end

local function StartRush(ply, cfg)
    if not IsValid(ply) then return end

    ply.MorsureSoin_Active = true
    ply.MorsureSoin_Speed  = cfg.speed or 800

    -- 19/12 : nom pris tant que le joueur est valide ; apres un depart, le rappel ne touche plus a l'entite NULL.
    local nomBoucle = "MorsureSoin_AnimLoop_" .. ply:EntIndex()
    local function PlayLoop()
        if not IsValid(ply) or not ply.MorsureSoin_Active then
            timer.Remove(nomBoucle)
            return
        end

        local dur = 0
        if ARK_ANIM then
            dur = ARK_ANIM:Play(ply, "ark_morsure_soin_run") or 1.0
        end

        timer.Create(nomBoucle, dur * 0.95, 1, function()
            PlayLoop()
        end)
    end

    PlayLoop()

    -- 19/12 : nom garde : la minuterie se retire aussi quand le joueur part pendant la ruee
    local nomCollision = "MorsureSoin_Collision_" .. ply:EntIndex()
    timer.Create(nomCollision, 0.05, 0, function()
        if not IsValid(ply) or CheckCollision(ply, cfg) then
            timer.Remove(nomCollision)
        end
    end)

    local timeout = cfg.duration_no_hit or 4
    timer.Create("MorsureSoin_Timeout_" .. ply:EntIndex(), timeout, 1, function()
        if IsValid(ply) and ply.MorsureSoin_Active then
            StopMorsureSoin(ply)
        end
    end)
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) then return end
    if ply.MorsureSoin_Active then return end

    local lvl = ARK_GetClanJutsuLevel(ply, JID) or 1
    local cfg = ARK_CLANS_SV.GetJutsuConfig("Uzumaki", JID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown(ply, JID) then return end
    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, JID, cfg.cooldown)

    StartRush(ply, cfg)
end

hook.Add("SetupMove", "MorsureSoin_Direction", function(ply, mv)
    if not ply.MorsureSoin_Active then return end

    local forward = ply:GetAimVector()
    forward.z = 0
    forward:Normalize()

    local speed = ply.MorsureSoin_Speed or 800
    -- On NE force PAS la vélocité verticale à 0 : sinon la gravité est annulée à
    -- chaque tick et le joueur plane horizontalement à travers la map (bug "fly").
    -- On garde le z courant (gravité/chute) et on ne pilote que l'horizontale.
    local vz = mv:GetVelocity().z
    mv:SetVelocity(Vector(forward.x * speed, forward.y * speed, vz))

    local buttons = mv:GetButtons()
    buttons = bit.band(buttons, bit.bnot(IN_JUMP))
    buttons = bit.band(buttons, bit.bnot(IN_DUCK))
    mv:SetButtons(buttons)
end)

hook.Add("PlayerDeath", "MorsureSoin_Cleanup", function(ply)
    StopMorsureSoin(ply)
end)

