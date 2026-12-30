-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sh_clan_jugo.lua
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

-- Le clan Jûgo utilise le système setclan natif (commande /setclan).
-- La NWVar "Ark_Clan" est settée automatiquement par sv_jutsu_clan.lua
-- lors du chargement du personnage.

ARK_CLAN_JUGO      = ARK_CLAN_JUGO or {}
local CLAN_NAME    = "Jugo"
local REGEN_TIMER  = "ARK_Jugo_Regen_"
local REGEN_PCT    = 0.04   -- défaut : 4% des HP max par tick (override ARK_EQ)
local REGEN_DELAY  = 15     -- défaut : secondes entre chaque tick (override ARK_EQ)

-- valeurs pilotables par le panel d'équilibrage (ARK_EQ)
local function GetRegenPct()
    local v = ARK_EQ and ARK_EQ.Values and ARK_EQ.Values["jugo_passif_regen_pct"]
    return tonumber(v) or REGEN_PCT
end
local function GetRegenDelay()
    local v = ARK_EQ and ARK_EQ.Values and ARK_EQ.Values["jugo_passif_regen_delay"]
    return math.max(1, tonumber(v) or REGEN_DELAY)
end

-- Membre du clan Jugo OU porteur de l'héritage Jûgo (19/11/2026 : les techniques du clan sont devenues l'héritage
-- « jugo » ; le clan garde ses droits, l'héritier — sans clan — les reçoit aussi). NW « Ark_Heritage » posée par
-- ark_heritages (PoserHeritage) sur le personnage joué.
function ARK_CLAN_JUGO.IsWhitelisted(ply)
    if not IsValid(ply) then return false end
    return ply:GetNWString("Ark_Clan", "") == CLAN_NAME or ply:GetNWString("Ark_Heritage", "") == "jugo"
end

if not SERVER then return end

-- ─── Passif Jûgo : régénération indépendante ─────────────────

local function StartJugoRegen(ply)
    if not IsValid(ply) then return end
    local sid = ply:SteamID64()
    timer.Remove(REGEN_TIMER .. sid)

    -- l'intervalle est lu au démarrage (et re-appliqué au reload d'équilibrage)
    timer.Create(REGEN_TIMER .. sid, GetRegenDelay(), 0, function()
        if not IsValid(ply) then
            timer.Remove(REGEN_TIMER .. sid)
            return
        end
        -- mort : on saute le tick, sans couper la regen (avant, mourir l'arretait jusqu'au prochain chargement)
        if not ply:Alive() then return end

        -- Vérifier que le joueur est toujours Jûgo (setclan peut changer)
        if not ARK_CLAN_JUGO.IsWhitelisted(ply) then
            timer.Remove(REGEN_TIMER .. sid)
            return
        end

        local maxHP    = ply.Ark_MaxHP or ply:GetNWInt("Ark_MaxHP", 100)
        local currentHP = (ARK_GetHP and ARK_GetHP(ply)) or ply:GetNWInt("Ark_HP", ply:Health())

        if currentHP < maxHP then
            local healAmt = math.floor(maxHP * GetRegenPct())   -- % lu en live
            local newHP   = math.min(maxHP, currentHP + healAmt)
            if ARK_SetHP then ARK_SetHP(ply, newHP) end
            if ARK_SendHealNumber then
                ARK_SendHealNumber(ply, healAmt, ply:GetPos() + Vector(0, 0, 40))
            end
        end
    end)
end

local function StopJugoRegen(ply)
    if not IsValid(ply) then return end
    timer.Remove(REGEN_TIMER .. ply:SteamID64())
end

-- Démarrer au chargement du personnage (délai court pour que Ark_Clan soit setté)
-- Second contrôle à 3 s : l'héritage est posé à la sélection du personnage (ARK_OnCharacterSelected), qui peut
-- arriver après ce premier contrôle.
local function VerifierRegen(ply)
    if not IsValid(ply) then return end
    if ARK_CLAN_JUGO.IsWhitelisted(ply) then
        StartJugoRegen(ply)
    else
        StopJugoRegen(ply)
    end
end
ARK_CLAN_JUGO.VerifierRegen = VerifierRegen
-- LE PASSIF NE DEMARRAIT JAMAIS (21/11/2026) : il ecoutait ARK_OnCharacterLoaded, que rien ne lance (hook fantome).
-- Il ne partait qu'apres un rechargement d'equilibrage. Vrais signaux : la selection du personnage (le clan et
-- l'heritage y sont poses), une technique d'heritage apprise, et un rattrapage leger (setclan, heritage donne en jeu).
hook.Add("ARK_OnCharacterSelected", "Jugo_Regen_Start", function(ply)
    timer.Simple(0.5, function() VerifierRegen(ply) end)
    timer.Simple(3, function() VerifierRegen(ply) end)
end)
hook.Add("ARK_HeritageJutsuLearned", "Jugo_Regen_Heritage", function(ply)
    timer.Simple(0.5, function() VerifierRegen(ply) end)
end)
timer.Create("ARK_Jugo_Regen_Rattrapage", 30, 0, function()
    for _, p in ipairs(player.GetHumans()) do
        if ARK_CLAN_JUGO.IsWhitelisted(p) ~= timer.Exists(REGEN_TIMER .. p:SteamID64()) then VerifierRegen(p) end
    end
end)

hook.Add("PlayerDisconnected", "Jugo_Regen_Stop", function(ply)
    StopJugoRegen(ply)
end)

-- nouvel intervalle d'équilibrage appliqué en live : on redémarre les
-- timers de régen des Jûgo connectés (le % est déjà lu à chaque tick)
hook.Add("ARK_BalanceReloaded", "Jugo_Regen_BalanceReload", function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:Alive() and ARK_CLAN_JUGO.IsWhitelisted(ply) then
            StartJugoRegen(ply)
        end
    end
end)

