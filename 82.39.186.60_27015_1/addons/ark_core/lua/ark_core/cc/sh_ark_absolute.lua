-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cc/sh_ark_absolute.lua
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

--
-- IMMUNITÉ ABSOLUE — le cran au-dessus de l'anti-CC.
--
-- L'anti-CC existant (ARK_IsCCImmune) couvre déjà tout ce qui passe par
-- ARK_CC : étourdissement, racine, sommeil, projection aérienne, peur,
-- charme, silence. Il laisse pourtant passer trois choses :
--
--   · les RALENTISSEMENTS — ARK_ApplySlow ne consultait aucune immunité ;
--   · les PROJECTIONS BRUTES — une technique qui écrit directement dans la
--     vélocité (la ruée Bakuton, par exemple) ne demande la permission à
--     personne ;
--   · les techniques de PERCEPTION — genjutsu, intrusion mentale — qui
--     posent leur effet sans passer par le CC.
--
-- Ce palier ferme les trois. Il n'ajoute pas un système parallèle : il
-- s'accroche aux points de passage communs, pour que les ~130 techniques
-- existantes soient couvertes sans être touchées une à une.

ARK_ABS = ARK_ABS or {}

local NW_UNTIL = "Ark_AbsoluteImmuneUntil"
local NW_PUSH  = "Ark_AbsoluteNoPush"

-- Porteurs suivis pour le garde de vélocité. Table serveur : le hook de
-- mouvement ne balaie QUE ceux qui ont l'immunité, jamais tous les joueurs.
ARK_ABS.Holders = ARK_ABS.Holders or {}

--[[
    ARK_ABS.Grant(ply, duration, opts)

    duration : secondes. Prolonge, ne raccourcit jamais — deux sources qui se
               chevauchent ne doivent pas se voler l'immunité.
    opts.noPush   : absorbe aussi les projections brutes (défaut true)
    opts.reflect  : renvoie la projection à son auteur (défaut false)
]]
function ARK_ABS.Grant(ply, duration, opts)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    duration = tonumber(duration) or 0
    if duration <= 0 then return end

    opts = opts or {}
    local now = CurTime()
    local cur = ply:GetNWFloat(NW_UNTIL, 0)
    ply:SetNWFloat(NW_UNTIL, math.max(cur, now + duration))
    ply:SetNWBool(NW_PUSH, opts.noPush ~= false)

    ply.Ark_AbsReflect = opts.reflect and true or nil
    ARK_ABS.Holders[ply] = true
end

function ARK_ABS.Clear(ply)
    if not IsValid(ply) then return end
    ply:SetNWFloat(NW_UNTIL, 0)
    ply:SetNWBool(NW_PUSH, false)
    ply.Ark_AbsReflect = nil
    ARK_ABS.Holders[ply] = nil
end

-- ── LE MODE STAFF EST INTOUCHABLE ──────────────────────────────────────
--
-- Un staff en mode staff (noclip, invisible) ne doit être atteint par RIEN :
-- ni dégâts, ni contrôle, ni projection, ni prise. Les dégâts, ARK_CC et
-- l'étourdissement le refusaient déjà chacun de leur côté, et le mode staff le
-- retire d'ents.FindInSphere. Mais une technique qui cherche ses cibles avec
-- player.GetAll ou une trace (le Nuibari, le 01/10) le trouvait quand même, et
-- le figeait, le tirait, l'attachait. Il est donc branché ICI, sur l'immunité
-- absolue : tous les points de passage qui la consultent (anti-CC, projection,
-- ralentissement, perception, ~70 techniques) le refusent d'un coup.
--
-- Le noclip réel est exigé, comme pour les dégâts (ark_staff/sv_staffmode) :
-- le drapeau seul peut être en retard sur l'état du mouvement.
function ARK_EstModeStaff(ent)
    return IsValid(ent) and ent:IsPlayer() and ent:GetNWBool("ARK_InStaffMode", false)
        and ent:GetMoveType() == MOVETYPE_NOCLIP or false
end

-- Vrai tant que l'immunité absolue tient. Lisible des deux côtés : CurTime
-- est synchronisé, l'expiration n'a pas besoin d'un message dédié.
function ARK_IsAbsoluteImmune(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return false end
    if ARK_EstModeStaff(ent) then return true end
    return ent:GetNWFloat(NW_UNTIL, 0) > CurTime()
end

-- Les techniques de perception (genjutsu, intrusion mentale) demandent ici
-- l'autorisation. Elles ne passent pas par ARK_CC, donc l'anti-CC seul ne
-- les arrêtait pas.
function ARK_IsPerceptionImmune(ent)
    return ARK_IsAbsoluteImmune(ent)
end

-- Renvoi de la projection à son auteur, quand la technique le demande.
function ARK_ABS.ShouldReflect(ply)
    return IsValid(ply) and ply.Ark_AbsReflect and ARK_IsAbsoluteImmune(ply)
end

if not SERVER then return end

-- ── Garde de vélocité ──────────────────────────────────────────────────
--
-- C'est lui qui absorbe les projections brutes. Aucune technique n'est
-- modifiée : on laisse l'impulsion être écrite, et on la reprend avant que
-- le moteur ne déplace le joueur.
--
-- Le plafond est SA propre vitesse, avec de la marge : le porteur garde son
-- déplacement, son vol et ses sauts, mais rien d'extérieur ne peut plus le
-- lancer. La composante verticale a sa propre marge, plus large, pour ne pas
-- écraser un saut ou une montée en vol.

-- On ne PLAFONNE pas la vitesse — ça brimerait le porteur autant que ses
-- agresseurs. On REJETTE l'écart : la vélocité laissée à la fin du dernier
-- mouvement est mémorisée, et si elle a changé brutalement entre-temps,
-- c'est que quelqu'un a écrit dedans de l'extérieur. On la remet.
--
-- Le seuil sépare le légitime de l'agression. Le porteur lui-même ne change
-- sa vitesse que progressivement (accélération, gravité, portance : quelques
-- dizaines d'unités par tick) ; un saut monte à ~300 ; une projection de
-- technique part à 500 et souvent bien au-delà.
local PUSH_REJECT = 420

-- POSÉ EN SetupMove, ET PAS EN Move. C'est capital : SetupMove est l'endroit
-- où les techniques de déplacement du porteur (vol, dash, course) écrivent sa
-- commande. En plaçant le garde après elles, il prenait un demi-tour du
-- joueur pour une projection ennemie et le lui refusait — le jeu reprenait
-- littéralement les commandes au milieu d'un virage.
--
-- Ce fichier est chargé par ark_core, donc AVANT les addons de technique :
-- son hook SetupMove passe en premier et ne voit que ce qui a été écrit
-- ENTRE deux ticks, c'est-à-dire uniquement les poussées extérieures.
hook.Add("SetupMove", "ARK_Absolute_AbsorbPush", function(ply, mv)
    if not ARK_ABS.Holders[ply] then return end

    if not ARK_IsAbsoluteImmune(ply) then
        ARK_ABS.Holders[ply] = nil
        ply.ArkAbs_LastVel = nil
        return
    end
    if not ply:GetNWBool(NW_PUSH, false) and not ARK_EstModeStaff(ply) then return end

    local last = ply.ArkAbs_LastVel
    if not last then return end

    -- On ne rejette QUE les GAINS de vitesse.
    --
    -- Comparer l'écart brut était une erreur : un mur qui arrête net un
    -- porteur lancé produit exactement le même écart qu'une projection, et
    -- le garde lui rendait alors sa vitesse — il traversait, rebondissait,
    -- ou restait collé à se débattre. Une poussée AJOUTE de la vitesse ;
    -- une collision, un frottement, un arrêt en RETIRENT. Cette asymétrie
    -- suffit à les distinguer, et elle ne peut pas se tromper de sens.
    local cur = mv:GetVelocity()
    if cur:Length() > last:Length() + PUSH_REJECT then
        mv:SetVelocity(last)
    end
end)

-- Instantané pris APRÈS le mouvement : à ce moment la vélocité est celle que
-- le joueur s'est donnée. Tout ce qui la modifie ensuite vient d'ailleurs.
hook.Add("FinishMove", "ARK_Absolute_Snapshot", function(ply, mv)
    if not ARK_ABS.Holders[ply] then return end
    ply.ArkAbs_LastVel = mv:GetVelocity()
end)

-- ── Veilleur de contraintes ────────────────────────────────────────────
--
-- Beaucoup de techniques n'immobilisent pas par ARK_CC : elles posent un
-- drapeau à la main, lu ailleurs pour refuser le déplacement, l'attaque ou
-- le lancement. Les auteurs sont éparpillés dans ~170 fichiers, mais les
-- drapeaux, eux, se comptent. On les efface donc À LA SOURCE, chaque tick,
-- pour qui porte l'immunité absolue.
--
-- Liste volontairement RESTREINTE aux contraintes subies. Tout ce qu'un
-- joueur se pose à lui-même (Ark_AnimLocked, Ark_IsCasting, InKenjutsu,
-- NarutoRunning, les formes et liquéfactions...) reste intact : l'effacer
-- casserait ses propres techniques.
local NW_CONSTRAINTS = {
    "IsStunned", "Ark_Stunned", "Ark_TaijutsuLocked",
    "Ark_ChakraBlock", "Ark_Carried", "Nuibari_Stunned",
    "Ark_FutonBarriereVent", "Ark_HozukiPuddleBlocked",
    "Ark_Jutsu_Silenced", "ARK_Silenced",
    "ArkEA_Frozen", "Ark_Komyoton2_ActionLock",
    "Ark_MugenResonance",
}

local FIELD_CONSTRAINTS = {
    "Ark_CombatFrozen", "Ark_TaijutsuLocked", "Ark_Stunned", "Ark_StunEnd",
    "Ark_LotusLocked", "Ark_LotusVictim",
    "Hyuga128_Frozen", "Hyuga64_Frozen",
    "Ark_PrisonAqueuse", "Ark_DefenseurMurBlocked",
    "SakinTrap_FrozenEnd",
}

-- 06/12/2026 (mesure du serveur principal a 97-99 joueurs : ~5 s de coeur de jeu par minute). Les staffs en mode
-- staff sont porteurs EN PERMANENCE ; leur veilleur passe maintenant 10 fois par seconde au lieu de chaque tick (au
-- plus 0,1 s de contrainte sur un staff, que ARK_CC et les degats refusent deja a la source). Une immunite de
-- TECHNIQUE garde le passage a chaque tick. ARK_CC.ClearAll n'est appele que si le joueur porte un controle.
local PAS_MODE_STAFF = 0.1

-- ply._CC tient une table (vide) par type de controle : le joueur porte un controle si l'une d'elles a une source.
local function PorteUnControle(ply)
    local cc = ply._CC
    if not cc then return false end
    for _, sources in pairs(cc) do
        if next(sources) ~= nil then return true end
    end
    return false
end

hook.Add("Think", "ARK_Absolute_ClearConstraints", function()
    local now = CurTime()
    for ply in pairs(ARK_ABS.Holders) do
        if not IsValid(ply) then
            ARK_ABS.Holders[ply] = nil
        elseif (ply.ArkAbs_ProchainVeilleur or 0) > now then
            -- staff en mode staff, entre deux passages
        elseif not ARK_IsAbsoluteImmune(ply) then
            ARK_ABS.Holders[ply] = nil
            ply.ArkAbs_LastVel = nil
            ply.ArkAbs_ProchainVeilleur = nil
        else
            for i = 1, #FIELD_CONSTRAINTS do
                ply[FIELD_CONSTRAINTS[i]] = nil
            end
            for i = 1, #NW_CONSTRAINTS do
                local k = NW_CONSTRAINTS[i]
                if ply:GetNWBool(k, false) then ply:SetNWBool(k, false) end
            end

            -- Compteur de references : on passe par sa purge, pas par le
            -- NWBool, sinon les sources resteraient dans le set et le
            -- prochain Add/Remove rebloquerait le joueur.
            if ARK_BlockActions and ARK_BlockActions.Clear then
                ARK_BlockActions.Clear(ply)
            end
            if ARK_CC and ARK_CC.ClearAll and PorteUnControle(ply) then
                ARK_CC.ClearAll(ply)
            end

            -- Un staff en mode staff ne reste jamais figé : des techniques le
            -- font sans rien demander (Freeze direct). Réservé au mode staff —
            -- une immunité de technique ne change pas ce comportement.
            if ARK_EstModeStaff(ply) then
                if ply:IsFrozen() then ply:Freeze(false) end
                ply.ArkAbs_ProchainVeilleur = now + PAS_MODE_STAFF
            else
                ply.ArkAbs_ProchainVeilleur = nil
            end
        end
    end
end)

-- Les staffs en mode staff rejoignent les porteurs (garde de vélocité et
-- veilleur de contraintes ci-dessus) ; ils en sortent seuls, dès que
-- ARK_IsAbsoluteImmune redevient faux. Cinq passages par seconde, sur une
-- liste de joueurs : rien à côté du reste.
timer.Create("ARK_Absolute_ModeStaff", 0.2, 0, function()
    for _, p in ipairs(player.GetAll()) do
        if not ARK_ABS.Holders[p] and ARK_EstModeStaff(p) then ARK_ABS.Holders[p] = true end
    end
end)

hook.Add("PlayerDeath", "ARK_Absolute_ClearOnDeath", function(ply)
    ARK_ABS.Clear(ply)
end)

hook.Add("PlayerDisconnected", "ARK_Absolute_ClearOnDC", function(ply)
    if IsValid(ply) then ARK_ABS.Holders[ply] = nil end
end)

