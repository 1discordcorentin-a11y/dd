-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hp/sh_hp.lua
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

-- ─── Son de soin du serveur ────────────────────────────────────────────────
--
-- Point de passage unique pour TOUT bruit de soin. Trois variantes tirees au
-- hasard : un soin repete (aura, zone, regen d'un medecin) ne rejoue pas
-- indefiniment le meme echantillon.
--
-- Declare en shared : deux techniques de la classe Medecin jouent leur son
-- cote client (cl_medecin_shousen / cl_medecin_chikatsu).
--
-- Precache au top-level, comme le veut la regle du projet : sans lui, la
-- premiere lecture est silencieuse.
ARK_HEAL_SOUNDS = {
    "slayn/arkaia/arkaia_medical/heal_1.wav",
    "slayn/arkaia/arkaia_medical/heal_2.wav",
    "slayn/arkaia/arkaia_medical/heal_3.wav",
}
for _, snd in ipairs(ARK_HEAL_SOUNDS) do util.PrecacheSound(snd) end

local _healSoundNext = {}

--- Joue le son de soin sur une entite.
--  Anti-pilonnage : un meme beneficiaire n'en declenche qu'un toutes les 0.35 s
--  — les soins par tick (aura, zone, regen, HoT) appellent ce helper a cadence
--  rapide et empileraient sinon les echantillons (chaque son dure ~2 s).
--  level  : portee sonore (defaut 70)
--  pitch  : hauteur (defaut : legere variation aleatoire, 96-104)
--  volume : 0-1 (defaut 1)
--  Retourne le chemin joue, ou nil si l'appel a ete etouffe — a conserver si
--  l'appelant doit couper le son plus tard (StopSound veut le meme chemin).
function ARK_PlayHealSound(ent, level, pitch, volume)
    if not IsValid(ent) then return end

    local key = ent:EntIndex()
    local now = CurTime()
    if (_healSoundNext[key] or 0) > now then return end
    _healSoundNext[key] = now + 0.35

    local snd = ARK_HEAL_SOUNDS[math.random(#ARK_HEAL_SOUNDS)]
    ent:EmitSound(snd, level or 70, pitch or math.random(96, 104), volume or 1, CHAN_AUTO)
    return snd
end

hook.Add("PlayerDisconnected", "ArkHealSound_Purge", function(ply)
    if IsValid(ply) then _healSoundNext[ply:EntIndex()] = nil end
end)

if CLIENT then
    function ARK_SetHP(ply, value)
        if not IsValid(ply) then return end
        ply:SetNWInt("Ark_HP", math.max(0, value))
    end

    function ARK_GetHP(ply)
        if not IsValid(ply) then return 0 end
        return ply:GetNWInt("Ark_HP", 0)
    end

    function ARK_AddHP(ply, delta)
        if not IsValid(ply) then return end
        ARK_SetHP(ply, ARK_GetHP(ply) + delta)
    end

    net.Receive("ARK_SyncVitalStats", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local hp        = net.ReadInt(32)
        local maxHP     = net.ReadInt(32)
        local chakra    = net.ReadInt(32)
        local maxChakra = net.ReadInt(32)
        local grade     = net.ReadString()
        local level     = net.ReadUInt(16)
        local name      = net.ReadString()
        local nameReal  = net.ReadString()
        local faction   = net.ReadString()
        local xp        = net.ReadInt(32)
        local xpReq     = net.ReadInt(32)
        local skillPts  = net.ReadInt(32)
        local money     = net.ReadInt(32)
        local clan      = net.ReadString()

        ply:SetNWInt("Ark_HP", hp)
        ply:SetNWInt("Ark_MaxHP", maxHP)
        ply:SetNWInt("Ark_Chakra", chakra)
        ply:SetNWInt("Ark_MaxChakra", maxChakra)
        ply:SetNWString("CharacterGrade", grade)
        ply:SetNWInt("CharacterLevel", level)
        ply:SetNWString("CharacterName", name)
        ply:SetNWString("Ark_CharacterNameReal", nameReal)
        ply:SetNWString("CharacterFaction", faction)
        ply:SetNWInt("CharacterXP", xp)
        ply:SetNWInt("CharacterXPRequired", xpReq)
        ply:SetNWInt("CharacterSkillPoints", skillPts)
        ply:SetNWInt("CharacterMoney", money)
        ply:SetNWString("CharacterClan", clan)
    end)

    net.Receive("ARK_Chakra_Update", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local chakra = net.ReadUInt(16)
        ply:SetNWInt("Ark_Chakra", chakra)
    end)

    net.Receive("ARK_HP_Update", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local hp = net.ReadUInt(16)
        ply:SetNWInt("Ark_HP", hp)
    end)

    net.Receive("ARK_SyncVitalStatsPVS", function()
        local target = net.ReadEntity()
        if not IsValid(target) then return end

        if target == LocalPlayer() then return end

        target:SetNWInt("Ark_HP", net.ReadInt(32))
        target:SetNWInt("Ark_MaxHP", net.ReadInt(32))
    end)

    hook.Add("CreateMove", "ARK_BlockControlsKO", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        if not ply:GetNWBool("Ark_KO", false) then return end

        cmd:ClearMovement()

        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)

        cmd:RemoveKey(IN_JUMP)
        cmd:RemoveKey(IN_DUCK)
        cmd:RemoveKey(IN_USE)

        cmd:RemoveKey(IN_RELOAD)
        cmd:RemoveKey(IN_SPEED)
    end)
end

