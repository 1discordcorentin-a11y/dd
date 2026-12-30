-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cc/sh_ark_cc.lua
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

AddCSLuaFile()

if SERVER then
    util.AddNetworkString("ARK_CC_Sync")
end

ARK_CC = ARK_CC or {}

-- FORMES COLOSSALES. Dans ces formes, le joueur est une bete ou un colosse :
-- taureau, Susano et golems (Ark_IsGolem), golem Mokuton, Kurama, crapaud,
-- serpent et araignee geants, Demon Poisson, Myriade. Une PRISE au corps n'y a
-- pas de sens.
--
-- Depuis le 22/10/2026, elles ont AUSSI la protection du Susano Complet :
-- ARK_IsCCImmune les reconnait par cette liste (stun, racine, sommeil,
-- projection, prise...). Decision de Slayn, apres le report « en Crapaud Geant
-- je subis tous les stuns, et le dragon Inkuton m'embarque ». Ce n'est PAS la
-- protection du Susano Parfait (immunite absolue, ARK_ABS : ralentissements,
-- poussees, perception), qui reste a part.
ARK_FORMES_INSAISISSABLES = {
    "Ark_IsTaureauTransform", "Ark_IsGolem", "Ark_IsMokutonGolem", "Ark_IsKurama",
    "Ark_IsGiantToad", "Ark_IsGiantSnake", "Ark_IsGiantSlug", "Ark_IsSpider", "Ark_IsMiriade",
    "Ark_IsDemonPoisson", "Ark_IsEnmaForm",
}

--- `ply` est-il dans une forme qu'on ne peut pas saisir ?
function ARK_EstInsaisissable(ply)
    if not IsValid(ply) or not ply.GetNWBool then return false end
    for _, flag in ipairs(ARK_FORMES_INSAISISSABLES) do
        if ply:GetNWBool(flag, false) then return true end
    end
    return false
end

-- 19/12 : sources qui gardent le droit de prendre son camp (choix de jeu garde) ; tout autre controle donne par un
-- joueur est refuse sur son escouade, son lien telepathique et un joueur interdit (ARK_CC.Add, plus bas).
ARK_CC.SourcesAllies = ARK_CC.SourcesAllies or {}
ARK_CC.SourcesAllies.lames_ailees_chaine = true   -- la Chaine d'encre tire aussi un coequipier

ARK_CC.Types = {
    stun     = { blocks = {"move", "attack", "jutsu", "jump", "dash"}, anim = "arkaia_m_beaten_d29nj1_start" },
    root     = { blocks = {"move", "jump", "dash"} },
    silence  = { blocks = {"jutsu"} },
    sleep    = { blocks = {"move", "attack", "jutsu", "jump", "dash"}, anim = "arkaia_act_stunning", breaksOnDamage = true },
    blind    = { blocks = {} },
    slow     = { blocks = {} },
    -- VERTIGE : la cible perd ses reperes spatiaux mais garde TOUTES ses
    -- actions — elle court, frappe et lance ses techniques normalement, elle le
    -- fait juste mal. `blocks` est donc vide A DESSEIN, exactement comme blind
    -- et slow : l'effet vit ailleurs (rotation du deplacement en SetupMove,
    -- derive de visee et camera cote client).
    --
    -- Le type existe pour heriter de la plomberie et de rien d'autre :
    -- immunites absolues, CC_IMMUNITY par type venue de l'equipement,
    -- tenacite, expiration, NWBool replique, nettoyage a la mort et a la
    -- deconnexion. Ecrire l'effet a la main sans passer par ici, c'est le
    -- defaut de shinobu_regard_oni — un debuff que plus aucune immunite
    -- n'arrete.
    vertige  = { blocks = {} },
    airborne = { blocks = {"move", "dash"}, anim = "arkaia_act_stunning" },
    suppress = { blocks = {"attack", "jutsu"} },
    hitstun  = { blocks = {"attack", "jutsu", "dash"} },
    knockback = { blocks = {"move", "attack"} },
    pull     = { blocks = {"move", "attack"} },
    fear     = { blocks = {"attack", "jutsu"} },
    charm    = { blocks = {"attack", "jutsu"} },
    hmz      = { blocks = {"move", "attack", "jutsu", "dash"} },
    water    = { blocks = {"jump", "dash"} },
    stuck    = { blocks = {"move", "attack", "jutsu", "jump", "dash"} },
}

-- CHAQUE TYPE DOIT AVOIR SA VARIABLE ENREGISTRÉE DANS ARK_NV (registre de
-- sh_ark_netvar.lua, scope LOCAL). Un type ajouté ici sans sa ligne là-bas
-- retomberait en SetNWBool natif, répliqué à tous les clients à chaque
-- bascule, sans que rien ne le dise : on le dit.
if ARK_NV and ARK_NV._reg then
    for ccType in pairs(ARK_CC.Types) do
        if ARK_NV._reg["ARK_CC_" .. ccType] == nil then
            ErrorNoHalt(string.format(
                "[ARK_CC] type '%s' sans ARK_NV.Reg(\"ARK_CC_%s\") dans sh_ark_netvar.lua : bascules repliquees a tout le serveur\n",
                ccType, ccType))
        end
    end
end

local _BlocksByAction = {}
for ccType, def in pairs(ARK_CC.Types) do
    _BlocksByAction[ccType] = def.blocks or {}
end

local function ARK_CC_RecalcBlocks(ply)
    if not IsValid(ply) then return end
    local blocks = ply._CC_Blocks or {}

    blocks.move, blocks.attack, blocks.jutsu, blocks.jump, blocks.dash = false, false, false, false, false

    if ply._CC then
        local now = CurTime()
        for ccType, sources in pairs(ply._CC) do
            local active = false
            for _, endTime in pairs(sources) do
                if endTime > now then active = true; break end
            end
            if active then
                local list = _BlocksByAction[ccType]
                if list then
                    for i = 1, #list do blocks[list[i]] = true end
                end
            end
        end
    end
    ply._CC_Blocks = blocks
end
_G.ARK_CC_RecalcBlocks = ARK_CC_RecalcBlocks

local function InitPlayerCC(ply)
    if ply._CC then return end
    ply._CC = {}
    for ccType, _ in pairs(ARK_CC.Types) do
        ply._CC[ccType] = {}
    end
end

-- MANNEQUINS D'ENTRAINEMENT (ark_mannequins, `ArkMannequinCible`) : les
-- controles VALENT sur eux, parce que le coureur bouge. Ils passent par le
-- meme chemin qu'un joueur (vetos, tenacite et resilience — nulles pour eux —,
-- meme duree, meme regle de prolongation, meme table `_CC`, donc meme
-- `ARK_CC.Has` / `IsBlocked`), et s'arretent avant ce qui n'existe que pour un
-- joueur : synchronisation NW, minuterie de retrait et effets d'application
-- (animation, gel du joueur). Leur fin se lit sur l'echeance, comme dans Has.
local function EstCibleCC(ent)
    return ent:IsPlayer() or (SERVER and ent.ArkMannequinCible == true)
end

function ARK_CC.Add(ply, ccType, source, duration, attacker)
    if not IsValid(ply) or not EstCibleCC(ply) then return false end
    if not ARK_CC.Types[ccType] then return false end

    duration = tonumber(duration) or 1

    if SERVER then

        if ply:GetNWBool("ARK_InStaffMode", false) then return false end

        -- 19/12 : aucun controle sur son camp (escouade de qui decide, lien telepathique, joueur interdit) : la regle du
        -- tir ami de CombatDamage:Apply, deja tenue par les ralentis (sv_speed.lua). Un mannequin n'a pas de camp.
        if attacker ~= nil and not ARK_CC.SourcesAllies[source]
            and ARK_AlliesProteges and ARK_AlliesProteges(attacker, ply) then return false end

        -- Une technique peut refuser le controle sans que ce fichier la
        -- connaisse (ex. un Rempart de terre entre l'auteur et sa cible) :
        -- `true` = refuse.
        if hook.Run("ARK_CC_Refuser", ply, ccType, source, duration, attacker) == true then return false end

        if ccType == "stun" and IsValid(attacker) and attacker:IsPlayer() and attacker ~= ply then
            local untilT = ply.Ark_StunBlockUntil
            if untilT and CurTime() <= untilT and ply.Ark_StunBlockAttacker == attacker then
                return false
            end
        end

        -- Immunite CC absolue : rien ne perce (le boost Jikuton ne bypass plus).
        if ARK_IsCCImmune and ARK_IsCCImmune(ply) then
            return false
        end

        if ArkStats and ArkStats[ply] then
            local imm = ArkStats[ply].CC_IMMUNITY
            if imm and imm[ccType] then return false end
        end

        if ply:GetNWBool("Shukaku:Active", false) then return false end
        if ply:GetNWBool("Isobu:Active", false)   then return false end

        if ccType == "stun" or ccType == "sleep" or ccType == "airborne" then
            -- Note: les golems (Ark_IsGolem) sont geres par ARK_IsCCImmune plus
            -- haut (immunite a TOUS les CC, avec bypass Jikuton Boost coherent).
            if ply.Ark_GunbaiActive or ply.KamuiActive then
                return false
            end
            if IsValid(ply.Ark_InkutonGardien) then

                if IsValid(attacker) and attacker:IsPlayer() and attacker ~= ply then
                    ARK_CC.Add(attacker, ccType, source .. "_repost", duration)
                end
                return false
            end
        end

        -- Renvoi CC : Éveil Marque Maudite de la Terre (tous types, sans bloquer)
        if ply.Ark_EveilTerre_Active and IsValid(attacker) and attacker:IsPlayer() and attacker ~= ply then
            ARK_CC.Add(attacker, ccType, source .. "_repost_eveil", duration)
        end

        local tenacity = 0
        if ArkStats and ArkStats[ply] then
            tenacity = ArkStats[ply].TENACITY or 0
        end
        -- 08/12 : plafond lu au panel (cc_tenacity_cap), 70 sans reglage ; decision de Slayn « suivre le panel »
        tenacity = math.Clamp(tenacity, 0, math.Clamp(tonumber(ARK_E and ARK_E("cc_tenacity_cap")) or 70, 0, 95))
        -- UNE PRISE NE SE RACCOURCIT PAS NON PLUS. La victime est portee par le
        -- lanceur pendant une figure de duree fixe : a 44 % de tenacite, la
        -- prise de l'Enchainement Aerien lachait avant la fin de la figure.
        if not (ARK_STUN_RES and ARK_STUN_RES.EstPrise and ARK_STUN_RES.EstPrise(source)) then
            duration = duration * (1 - tenacity / 100)
        end
        -- 08/12 : plancher lu au panel (cc_stun_min_duration, 0,1 par defaut ; la cle n'etait lue nulle part)
        duration = math.max(duration, tonumber(ARK_E and ARK_E("cc_stun_min_duration")) or 0.1)

        -- RÉSILIENCE AUX ÉTOURDISSEMENTS.
        --
        -- Après la ténacité, et c'est voulu : le budget compte ce que la cible
        -- SUBIT vraiment, pas ce que l'attaquant a demandé. Un joueur très tenace
        -- encaisse donc plus d'étourdissements avant d'être immunisé — sa ténacité
        -- lui sert deux fois, ce qui est bien le but d'une statistique de ténacité.
        --
        -- Seuls les types qui retirent le contrôle en entier y passent (cf.
        -- ARK_STUN_RES.TypesBloquants) : un ralentissement ou un silence ne remplit
        -- pas ce budget-là et n'ouvre pas cette immunité-là.
        --
        -- ET PAS LES PRISES (ARK_STUN_RES.PrisesExemptes) : une technique qui
        -- tient physiquement sa victime n'est pas un maillon de chaîne, elle
        -- tient toute sa durée même sur une cible à budget épuisé ou immunisée.
        if ARK_STUN_RES and ARK_STUN_RES.TypesBloquants[ccType]
           and not (ARK_STUN_RES.EstPrise and ARK_STUN_RES.EstPrise(source)) then
            duration = ARK_STUN_RES.Filtrer(ply, duration)
            if duration <= 0 then return false end
        end
    end

    InitPlayerCC(ply)

    local endTime = CurTime() + duration
    local existing = ply._CC[ccType][source]

    if existing and existing > endTime then return true end

    local wasActive = ARK_CC.Has(ply, ccType)
    ply._CC[ccType][source] = endTime
    -- Qui a pose ce controle (nil = inconnu). Une forme qui se rend muette
    -- elle-meme ne doit pas couper ses propres incantations (ARK_MudrasCoupees).
    ply._CC_Par = ply._CC_Par or {}
    ply._CC_Par[ccType .. "|" .. source] = (IsValid(attacker) and attacker) or nil
    ARK_CC_RecalcBlocks(ply)

    if not ply:IsPlayer() then return true end

    if SERVER then

        ARK_CC._SyncNW(ply, ccType)
        -- 08/12 (B9) : un stun qui prolonge (deja actif) repousse aussi la fin vue par le client (sh_stun.lua)
        if ccType == "stun" and ARK_StunCalerFin then ARK_StunCalerFin(ply) end

        local timerName = "ARK_CC_" .. ply:EntIndex() .. "_" .. ccType .. "_" .. source
        timer.Create(timerName, duration + 0.05, 1, function()
            if IsValid(ply) then
                ARK_CC.Remove(ply, ccType, source)
            end
        end)

        if not wasActive then
            ARK_CC._OnApply(ply, ccType, duration, attacker)
        end

        -- signes en cours coupes des la pose (ARK_SignesInterrompus, plus bas)
        if ARK_SignesVerifier then ARK_SignesVerifier(ply) end
    end

    return true
end

function ARK_CC.Remove(ply, ccType, source)
    if not IsValid(ply) or not EstCibleCC(ply) then return end
    if not ply._CC or not ply._CC[ccType] then return end

    ply._CC[ccType][source] = nil
    if ply._CC_Par then ply._CC_Par[ccType .. "|" .. source] = nil end
    ARK_CC_RecalcBlocks(ply)
    if not ply:IsPlayer() then return end

    if SERVER then

        timer.Remove("ARK_CC_" .. ply:EntIndex() .. "_" .. ccType .. "_" .. source)

        ARK_CC._SyncNW(ply, ccType)
        -- 08/12 (B9) : la fin vue par le client suit le retrait (la plus lointaine qui reste, sh_stun.lua)
        if ccType == "stun" and ARK_StunCalerFin then ARK_StunCalerFin(ply) end

        if not ARK_CC.Has(ply, ccType) then
            ARK_CC._OnRemove(ply, ccType)
        end
    end
end

function ARK_CC.Has(ply, ccType)
    if not IsValid(ply) then return false end

    if CLIENT then
        return ply:GetNWBool("ARK_CC_" .. ccType, false)
    end

    if not ply._CC or not ply._CC[ccType] then return false end

    local now = CurTime()
    for source, endTime in pairs(ply._CC[ccType]) do
        if endTime > now then return true end
    end
    return false
end

function ARK_CC.GetCount(ply, ccType)
    if not IsValid(ply) or not ply._CC or not ply._CC[ccType] then return 0 end
    local count = 0
    local now = CurTime()
    for _, endTime in pairs(ply._CC[ccType]) do
        if endTime > now then count = count + 1 end
    end
    return count
end

function ARK_CC.Clear(ply, ccType)
    if not IsValid(ply) or not ply._CC or not ply._CC[ccType] then return end

    for source, _ in pairs(ply._CC[ccType]) do
        ARK_CC.Remove(ply, ccType, source)
    end
end

function ARK_CC.ClearAll(ply)
    if not IsValid(ply) then return end
    for ccType, _ in pairs(ARK_CC.Types) do
        ARK_CC.Clear(ply, ccType)
    end
end

function ARK_CC.IsBlocked(ply, action)
    if not IsValid(ply) then return false end

    -- PRISON AQUEUSE (19/12/2026, Slayn : « lorsque quelqu'un est dans la bulle d'eau, il peut taper. Ça n'est pas
    -- normal ») : la prison pose un etourdissement, mais la tenacite le raccourcit (jusqu'a -70 %) et le budget de
    -- resilience peut le refuser, alors que la bulle tient toute sa duree. Le prisonnier ne frappe pas tant qu'il y est
    -- (poings, sabre, kunai, taijutsu : tous lisent cette porte). Ark_PrisonAqueuse n'existe que sur le serveur.
    if action == "attack" and ply.Ark_PrisonAqueuse then return true, "prison_aqueuse" end

    local blocks = ply._CC_Blocks
    if not blocks or not blocks[action] then return false end

    for ccType, def in pairs(ARK_CC.Types) do
        if ARK_CC.Has(ply, ccType) then
            for _, blocked in ipairs(def.blocks) do
                if blocked == action then return true, ccType end
            end
        end
    end

    ARK_CC_RecalcBlocks(ply)
    blocks = ply._CC_Blocks
    return blocks and blocks[action] or false
end

-- LES CONTROLES QUI COUPENT UNE INCANTATION (14/10/2026).
-- Ceux qui interdisent vraiment de lancer. PAS le hitstun ni la suppression :
-- un coup recu pendant les mudras n'annule pas la technique (equilibrage du
-- combat inchange).
ARK_CC.COUPE_INCANTATION = { silence = true, stun = true, sleep = true, fear = true,
    charm = true, hmz = true, stuck = true }
-- Ceux qui gelent le combat a l'application (_OnApply). Une fin de mudras remet
-- Ark_CombatFrozen a faux : elle ne doit pas degeler un joueur ainsi tenu.
local CC_QUI_GELENT = { "stun", "sleep", "airborne", "hmz", "root", "stuck" }

--- Le joueur est-il tenu par un controle qui gele le combat ?
function ARK_CC.Gele(ply)
    for _, t in ipairs(CC_QUI_GELENT) do
        if ARK_CC.Has(ply, t) then return true end
    end
    return false
end

-- Etourdi, endormi, encastre ou K.O. (17/12/2026) : le coup qu'un mode garde pret (touche E, clic en vol...) ne part pas,
-- la recharge de chakra ne rend rien. PAS le hitstun, la racine ni la projection : l'echange de coups garde son rythme.
local CC_QUI_ASSOMMENT = { "stun", "sleep", "hmz", "stuck" }
function ARK_CC.Assomme(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Ark_KO", false)
        or ply:GetNWBool("Nuibari_Stunned", false) then return true end
    for i = 1, #CC_QUI_ASSOMMENT do
        if ARK_CC.Has(ply, CC_QUI_ASSOMMENT[i]) then return true end
    end
    return false
end

-- Le lanceur est-il tenu (19/12/2026) : assomme (ci-dessus) ou pris dans les Poings du Hakke. Une technique qui part
-- d'une touche (elan, enchainement, coup garde pret) ne part pas. La racine n'en fait pas partie : les elans du
-- Combattant la testent en plus (ARK_CC.IsBlocked(ply, "move")). ARK_HakkeTient vient d'ark_jutsu_clans, lu a l'appel.
function ARK_CC.LanceurTenu(ply)
    return ARK_CC.Assomme(ply) or (ARK_HakkeTient and ARK_HakkeTient(ply)) or false
end

--- Un controle pose par QUELQU'UN D'AUTRE coupe-t-il l'incantation ? Rend le
--- type en second. Un controle que le joueur s'est pose lui-meme (forme qui se
--- rend muette) ne compte pas.
function ARK_CC.CoupeIncantation(ply)
    if not IsValid(ply) or not ply._CC then return false end
    local now, par = CurTime(), ply._CC_Par
    for ccType in pairs(ARK_CC.COUPE_INCANTATION) do
        local sources = ply._CC[ccType]
        if sources then
            for source, fin in pairs(sources) do
                if fin > now and not (par and par[ccType .. "|" .. source] == ply) then
                    return true, ccType
                end
            end
        end
    end
    return false
end

--- FIN DE MUDRAS : la technique part-elle ?
---
--- Environ 165 jutsus finissent leurs mudras dans leur propre minuterie et
--- lancaient l'effet sans rien relire : un silence (Entrave d'Izuna), un
--- etourdissement ou les Poings du Hakke tombes PENDANT les mudras n'empechaient
--- rien. Chacun appelle desormais ceci juste apres avoir remis IsMudrasActive (et
--- son gel) a faux, juste avant l'effet. Vrai = l'effet ne part pas ; chakra et
--- recharge restent pris, comme a la fin d'une incantation du dispatcher.
function ARK_MudrasCoupees(ply)
    if not IsValid(ply) then return false end
    -- 18/12 : mort pendant ses signes, le lanceur ne lance plus rien (la boule de Deiton partait de son cadavre)
    if ply.IsPlayer and ply:IsPlayer() and not ply:Alive() then return true end
    if SERVER and (ARK_CC.Gele(ply) or ply.Ark_Stunned) then ply.Ark_CombatFrozen = true end
    -- signes deja coupes PENDANT leur cours (ARK_SignesCouper) : le controle a pu finir avant eux, ils ne partent pas
    if (ply.Ark_SignesCoupesJusqua or 0) >= CurTime() then return true end
    if not ARK_SignesInterrompus(ply) then return false end
    if SERVER and ARK_SendNotification then
        ARK_SendNotification(ply, "Jutsu", "Incantation interrompue.", "error", 3)
    end
    return true
end

-- SIGNES INTERROMPUS (08/12/2026). Report : « certains stuns ne stoppent pas les mudras ». Seuls les controles d'ARK_CC
-- coupaient : l'ancien etourdissement (PLAYER:Ark_Stun), la vingtaine de techniques qui posent IsStunned a la main, le K.O.,
-- le Nuibari, les prises des kits V2 ne coupaient rien. Et tout ne se lisait qu'A LA FIN des signes : un etourdissement court,
-- tombe et fini pendant les signes, laissait partir la technique.
-- Regle commune a tous les systemes de signes (repartiteur, mudras des techniques V1, signes des natures V2 et de leurs kits) :
--  * ARK_SignesInterrompus : un controle subi coupe-t-il les signes ? Ceux que le joueur s'est poses ne comptent pas ; le
--    hitstun et la suppression non plus (regle du 14/10, COUPE_INCANTATION), ni l'immobilisation (root), ni la projection ;
--  * pendant : veille a 10 Hz des joueurs en signes (ARK_SignesSurveiller) et coupure des la pose d'un controle ARK_CC ou d'un
--    Ark_Stun (ARK_SignesVerifier). ARK_SignesCouper coupe l'anim et IsMudrasActive, et previent chaque systeme par le crochet
--    « ARK_SignesInterrompus » (ply, motif, enSignes) ;
--  * a la fin : ARK_MudrasCoupees refuse le depart.
local SIGNES_NW_SUBIS = { "Ark_KO", "Ark_Stunned", "Stunned", "Nuibari_Stunned", "Ark_CapturedByPuppet", "Ark_Carried",
    "Ark_ChakraBlock", "Ark_Jutsu_Silenced", "Samehada_Devoured" }

--- Le joueur est-il tenu par un controle subi qui coupe ses signes ? Rend le motif en second.
function ARK_SignesInterrompus(ply)
    if not IsValid(ply) then return false end
    local c, typ = ARK_CC.CoupeIncantation(ply)
    if c then return true, typ end
    -- IsStunned : Ark_Stun et les techniques qui le posent a la main. Celui d'un etourdissement ARK_CC seul vient d'etre juge
    -- (sans ceux que le joueur s'est poses). _CC_nw_stun : IsStunned encore pose par la synchro ARK_CC, dans les 0,05 s entre la fin
    -- du stun et son retrait (ARK_CC.Remove) : un stun que le joueur s'etait pose coupait ses signes a sa toute fin (08/12).
    if ply:GetNWBool("IsStunned", false)
        and not ((ARK_CC.Has(ply, "stun") or ply._CC_nw_stun) and not timer.Exists("ARK_StunAutoClear_" .. ply:EntIndex())) then
        return true, "IsStunned"
    end
    for _, nw in ipairs(SIGNES_NW_SUBIS) do
        if ply:GetNWBool(nw, false) then return true, nw end
    end
    if ply.Ark_PrisonAqueuse then return true, "Ark_PrisonAqueuse" end
    local t = CurTime()
    if (ply.SakinTrap_FrozenEnd or 0) > t then return true, "SakinTrap" end
    if (ply.Ark_SignesBloqueJusqua or 0) > t then return true, ply.Ark_SignesBloqueMotif or "etourdi" end   -- ARK_SignesBloquer
    if ARK_HakkeTient and ARK_HakkeTient(ply) then return true, "hakke" end
    local MN = ARK_MUDRAS_NV2                                                -- prison et levitations des kits V2
    if MN and MN.ETATS_BLOQUANTS then
        for _, nw in ipairs(MN.ETATS_BLOQUANTS) do
            if ply:GetNWFloat(nw, 0) > t then return true, nw end
        end
    end
    return false
end

if SERVER then
    local SIGNES_SUIVIS = {}
    -- motifs qui ne gelent pas : le gel des signes tombe tout de suite. Les autres tiennent leur propre gel (et le levent) :
    -- celui des signes tombe a leur fin prevue, une fois le controle fini.
    local LEVE_GEL_AUSSITOT = { silence = true, fear = true, charm = true, Ark_ChakraBlock = true, Ark_Jutsu_Silenced = true }
    local function GelTenu(ply)
        return ARK_CC.Gele(ply) or ply.Ark_Stunned or ply:GetNWBool("IsStunned", false)
    end

    --- Debut de signes de `duree` s : veilles jusqu'a leur fin. Un geste rejoue pendant les signes ne raccourcit pas la veille.
    function ARK_SignesSurveiller(ply, duree)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        ply.Ark_SignesFin = math.max(CurTime() + math.max(tonumber(duree) or 0, 0.1), ply.Ark_SignesFin or 0)
        ply.Ark_SignesGeste = ply.Ark_GesteNo
        ply.Ark_SignesGelDu = nil
        SIGNES_SUIVIS[ply] = true
    end

    --- Coupe les signes en cours de `ply` : la technique ne partira pas.
    function ARK_SignesCouper(ply, motif)
        if not IsValid(ply) then return end
        local t, fin = CurTime(), ply.Ark_SignesFin
        local enSignes = fin ~= nil and fin >= t
        local gel = ply:GetNWBool("IsMudrasActive", false) or ply.Ark_IsCasting == true
        if not (enSignes or gel) then
            hook.Run("ARK_SignesInterrompus", ply, motif, false)             -- signes propres d'un systeme : il regarde les siens
            return
        end
        ply.Ark_SignesFin = nil
        ply.Ark_SignesCoupesJusqua = (enSignes and fin or t) + 0.1
        ply.Ark_MudrasMobilesJusqua = nil
        if ply:GetNWBool("IsMudrasActive", false) then ply:SetNWBool("IsMudrasActive", false) end
        -- geste des signes encore joue : arrete, et son numero perime (les gestes rejoues a sa suite ne repartent pas)
        if ARK_ANIM and ARK_ANIM.StopSi and ply.Ark_SignesGeste and ARK_ANIM:StopSi(ply, ply.Ark_SignesGeste) then
            ply.Ark_GesteNo = ply.Ark_GesteNo + 1
        end
        hook.Run("ARK_SignesInterrompus", ply, motif, true)
        SIGNES_SUIVIS[ply] = nil
        if gel then
            if LEVE_GEL_AUSSITOT[motif] and not GelTenu(ply) then
                ply.Ark_CombatFrozen = false
            else
                ply.Ark_SignesGelDu = enSignes and fin or t
                SIGNES_SUIVIS[ply] = true
            end
        end
        if ARK_SendNotification then ARK_SendNotification(ply, "Jutsu", "Incantation interrompue.", "error", 3) end
    end

    --- Etourdissement pose A LA MAIN, hors ARK_CC (victime figee par MOVETYPE_NONE ou Ark_CombatFrozen) : il coupe les signes de
    --- `ply` pendant `duree` s comme un stun, sans rien changer d'autre au jeu (08/12 : Chute foudroyante, Crocs dores).
    function ARK_SignesBloquer(ply, duree, motif)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        ply.Ark_SignesBloqueJusqua = math.max(ply.Ark_SignesBloqueJusqua or 0, CurTime() + math.max(tonumber(duree) or 0, 0))
        ply.Ark_SignesBloqueMotif = motif or "etourdi"
        ARK_SignesVerifier(ply)
    end

    --- Crochet de pose d'un controle : signes coupes tout de suite s'il les coupe.
    function ARK_SignesVerifier(ply)
        local c, motif = ARK_SignesInterrompus(ply)
        if c then ARK_SignesCouper(ply, motif) end
    end

    timer.Create("ARK_Signes_Veille", 0.1, 0, function()
        if not next(SIGNES_SUIVIS) then return end
        local t = CurTime()
        for ply in pairs(SIGNES_SUIVIS) do
            if not IsValid(ply) then
                SIGNES_SUIVIS[ply] = nil
            elseif ply.Ark_SignesGelDu then
                if t >= ply.Ark_SignesGelDu and not ARK_SignesInterrompus(ply) then
                    ply.Ark_SignesGelDu = nil
                    SIGNES_SUIVIS[ply] = nil
                    if not GelTenu(ply) then ply.Ark_CombatFrozen = false end
                end
            elseif (ply.Ark_SignesFin or 0) < t then
                SIGNES_SUIVIS[ply] = nil
            else
                local c, motif = ARK_SignesInterrompus(ply)
                if c then ARK_SignesCouper(ply, motif) end
            end
        end
    end)
end

function ARK_CC.GetRemaining(ply, ccType)
    if not IsValid(ply) or not ply._CC or not ply._CC[ccType] then return 0 end
    local maxEnd = 0
    local now = CurTime()
    for _, endTime in pairs(ply._CC[ccType]) do
        if endTime > now and endTime > maxEnd then
            maxEnd = endTime
        end
    end
    return math.max(0, maxEnd - now)
end

if SERVER then
    function ARK_CC._SyncNW(ply, ccType)
        local active = ARK_CC.Has(ply, ccType)

        local cacheKey = "_CC_nw_" .. ccType
        if ply[cacheKey] == active then return end
        ply[cacheKey] = active

        ply:SetNWBool("ARK_CC_" .. ccType, active)

        if ccType == "stun" then
            -- un Ark_Stun encore en cours garde le drapeau : la fin d'un stun ARK_CC
            -- plus court ne doit pas liberer la victime (report #30)
            if active or not timer.Exists("ARK_StunAutoClear_" .. ply:EntIndex()) then
                ply:SetNWBool("IsStunned", active)
            end
            if active then
                ply:SetNWFloat("Ark_StunEnd", CurTime() + ARK_CC.GetRemaining(ply, "stun"))
            end
        end

        net.Start("ARK_CC_Sync")
            net.WriteString(ccType)
            net.WriteBool(active)
        net.Send(ply)
    end

    function ARK_CC._OnApply(ply, ccType, duration, attacker)
        local def = ARK_CC.Types[ccType]
        if not def then return end

        if ARK_ANIM and ARK_ANIM.Play then
            if ccType == "stun" and ply.Ark_M3_StunAnim then
                ARK_ANIM:Play(ply, "ark_m3_victim_fall_start")
                timer.Simple(0.4, function()
                    if IsValid(ply) and ARK_CC.Has(ply, "stun") then
                        ARK_ANIM:Play(ply, "ark_m3_victim_fall_loop")
                    end
                end)
                timer.Simple(duration - 0.3, function()
                    if IsValid(ply) then
                        ARK_ANIM:Play(ply, "ark_m3_victim_standup")
                    end
                end)
            else
                local animDur = ARK_ANIM:Play(ply, def.anim) or 1.0

                if ccType == "stun" or ccType == "sleep" or ccType == "airborne" then
                    local loopInterval = animDur * 0.95
                    local timerName = "ARK_CC_AnimLoop_" .. ply:EntIndex() .. "_" .. ccType
                    timer.Create(timerName, loopInterval, 0, function()
                        if not IsValid(ply) or not ARK_CC.Has(ply, ccType) then
                            timer.Remove(timerName)
                            return
                        end
                        ARK_ANIM:Play(ply, def.anim)
                    end)
                end
            end
        end

        if ccType == "stun" or ccType == "sleep" or ccType == "airborne" or ccType == "hmz" then
            ply.Ark_Stunned = true
            ply.Ark_StunEnd = CurTime() + duration
            ply.Ark_AnimLocked = CurTime() + duration
            ply.Ark_CombatFrozen = true
            ply.Ark_TaijutsuLocked = true
            if not ply:GetNWBool("Ark_TaijutsuLocked", false) then
                ply:SetNWBool("Ark_TaijutsuLocked", true)
            end
        end

        if ccType == "root" or ccType == "stuck" then
            ply.Ark_CombatFrozen = true
            ply.Ark_TaijutsuLocked = true
            ply:SetNWBool("Ark_TaijutsuLocked", true)
        end

        if ccType == "silence" then
            ply:SetNWBool("ARK_Silenced", true)
            -- CE QUI EST DEJA EN MAIN TOMBE AUSSI. La barre refuse tout lancer
            -- sous silence, mais une technique chargee AVANT (Rasengan, Chidori,
            -- fleche en main...) frappait ensuite par son propre chemin, que le
            -- silence ne voyait pas (report Entrave d'Izuna, 12/10/2026). Chaque
            -- technique tenue s'abonne et rend la main comme a la mort.
            hook.Run("ARK_InterrompreTechniques", ply, "silence")
        end

        if ccType == "slow" then

            if ARK_ApplySpeed then
                ply.Ark_Runtime = ply.Ark_Runtime or {}
                ply.Ark_Runtime.CCSlowActive = true
                ARK_ApplySpeed(ply)
            end
        end
    end

    function ARK_CC._OnRemove(ply, ccType)

        if ccType == "stun" or ccType == "sleep" or ccType == "airborne" or ccType == "hmz" then

            local otherHard = false
            for _, t in ipairs({"stun", "sleep", "airborne", "hmz"}) do
                if t ~= ccType and ARK_CC.Has(ply, t) then
                    otherHard = true
                    break
                end
            end
            -- un Ark_Stun encore en cours garde ses verrous (report #30)
            if timer.Exists("ARK_StunAutoClear_" .. ply:EntIndex()) then otherHard = true end
            if not otherHard then
                ply.Ark_Stunned = false
                ply.Ark_CombatFrozen = false
                ply.Ark_TaijutsuLocked = false
                if ply:GetNWBool("Ark_TaijutsuLocked", false) then
                    ply:SetNWBool("Ark_TaijutsuLocked", false)
                end
            end
            timer.Remove("ARK_CC_AnimLoop_" .. ply:EntIndex() .. "_" .. ccType)
        end

        if ccType == "root" or ccType == "stuck" then
            local otherHard = false
            for _, t in ipairs({"stun", "sleep", "airborne", "hmz", "root", "stuck"}) do
                if t ~= ccType and ARK_CC.Has(ply, t) then
                    otherHard = true
                    break
                end
            end
            if timer.Exists("ARK_StunAutoClear_" .. ply:EntIndex()) then otherHard = true end
            if not otherHard then
                ply.Ark_CombatFrozen = false
                ply.Ark_TaijutsuLocked = false
                if ply:GetNWBool("Ark_TaijutsuLocked", false) then
                    ply:SetNWBool("Ark_TaijutsuLocked", false)
                end
            end
        end

        if ccType == "silence" then
            ply:SetNWBool("ARK_Silenced", false)
        end

        if ccType == "slow" then
            if ARK_ApplySpeed then
                ply.Ark_Runtime = ply.Ark_Runtime or {}
                ply.Ark_Runtime.CCSlowActive = nil
                ARK_ApplySpeed(ply)
            end
        end
    end
end

-- Cote client : noms des variables des seuls types qui bloquent le mouvement, faits une fois (19/12/2026). Avant, chaque
-- commande parcourait les 17 types, concatenait leur nom et lisait leur variable, pour n'en garder que ceux qui bloquent
-- le mouvement (8). Meme reponse : « un type actif bloque-t-il le mouvement ? ». La liste se refait si la table des types
-- est remplacee.
local _ccMoveTypes, _ccMoveNoms = nil, {}
local function CCNomsMouvement()
    local types = ARK_CC.Types
    if _ccMoveTypes ~= types then
        _ccMoveTypes = types
        _ccMoveNoms = {}
        for type, def in pairs(types) do
            for _, b in ipairs(def.blocks) do
                if b == "move" then _ccMoveNoms[#_ccMoveNoms + 1] = "ARK_CC_" .. type break end
            end
        end
    end
    return _ccMoveNoms
end

hook.Add("SetupMove", "ARK_CC_EnforceMovement", function(ply, mv, cmd)
    if not IsValid(ply) then return end
    if SERVER and ply.KamuiIntangActive then return end
    if CLIENT and ply:GetNWBool("Ark_KamuiIntangActive", false) then return end

    local blocked = false

    if CLIENT then

        local noms = CCNomsMouvement()
        for i = 1, #noms do
            if ply:GetNWBool(noms[i], false) then
                blocked = true
                break
            end
        end
    else

        local blocks = ply._CC_Blocks
        if not blocks or not blocks.move then return end
        blocked = true

        if ply:GetNWBool("IsMudrasActive", false) then
            blocked = false
        end
    end

    if blocked then
        mv:SetMaxSpeed(0)
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)

        mv:SetUpSpeed(0)
        if not ply:GetNWBool("IsChargingChakra", false) then
            mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP + IN_DUCK)))
        end
    end

    -- 06/12/2026 (mesure du serveur principal a 97-99 joueurs : SetupMove = 7,2 s de coeur de jeu par minute). Les deux
    -- drapeaux sont lus D'ABORD : ARK_IsCCImmune fait une trentaine de lectures (formes, golems, Susano...) et etait
    -- calculee deux fois pour chaque joueur a chaque commande, alors que ralenti et eau sont rares. Lectures pures,
    -- meme ordre d'application, meme resultat.
    local isSlowed = not blocked and ply:GetNWBool("ARK_CC_slow", false)
    local isWater  = not blocked and ply:GetNWBool("ARK_CC_water", false)
    local immunise = (isSlowed or isWater) and ARK_IsCCImmune and ARK_IsCCImmune(ply)

    if isSlowed and not immunise then
        do

            local resist = 0
            if SERVER and IsValid(ply) and ply.Ark_EquipSlowResistPct then
                resist = math.Clamp(ply.Ark_EquipSlowResistPct, 0, 90)
            elseif CLIENT then
                resist = math.Clamp(ply:GetNWFloat("Ark_EquipSlowResistPct", 0), 0, 90)
            end
            local basePenalty = 1 - 0.6
            local mult = 1 - basePenalty * (1 - resist / 100)
            mv:SetMaxSpeed(mv:GetMaxSpeed() * mult)
            mv:SetMaxClientSpeed(mv:GetMaxSpeed())
        end
    end

    if isWater and not immunise then
        do
            if not ply:IsOnGround() then
                mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
            end
            mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_SPEED)))
            if mv:GetMaxSpeed() > ply:GetWalkSpeed() then
                mv:SetMaxSpeed(ply:GetWalkSpeed())
                mv:SetMaxClientSpeed(ply:GetWalkSpeed())
            end
        end
    end
end)

if SERVER then
    hook.Add("ARK_PreDamageAbsorb", "ARK_CC_BreakSleep", function(target, amount, attacker)
        if not IsValid(target) then return end
        if ARK_CC.Has(target, "sleep") then
            ARK_CC.Clear(target, "sleep")
        end
    end)
end

if SERVER then
    hook.Add("PlayerDeath", "ARK_CC_CleanupDeath", function(ply)
        ARK_CC.ClearAll(ply)
    end)

    hook.Add("PlayerDisconnected", "ARK_CC_CleanupDisconnect", function(ply)
        ARK_CC.ClearAll(ply)
    end)
end

if CLIENT then
    net.Receive("ARK_CC_Sync", function()
        local ccType = net.ReadString()
        local active = net.ReadBool()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        ply:SetNWBool("ARK_CC_" .. ccType, active)

        if ccType == "stun" then
            ply:SetNWBool("IsStunned", active)
        end
    end)
end

print("[ARKAIA CC] Systeme CC Reference-Counted charge")

