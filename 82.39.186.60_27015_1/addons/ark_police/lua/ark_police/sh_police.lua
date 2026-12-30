-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/sh_police.lua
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

-- Wrapper Keisatsu (pattern ARK_CLAN_JUGO) : tout check "est-ce un policier ?"
-- passe par ici. Le rang vit dans la NWString Ark_PoliceRank (posée au
-- chargement du personnage par sv_police_force.lua), le service dans la
-- NWBool Ark_PoliceDuty. Mises à jour rares -> NW natives OK.

ARK_POLICE = ARK_POLICE or {}

function ARK_POLICE.GetRank(ply)
    if not IsValid(ply) then return "" end
    return ply:GetNWString("Ark_PoliceRank", "")
end

function ARK_POLICE.IsOfficer(ply)
    return ARK_POLICE.GetRank(ply) ~= ""
end

function ARK_POLICE.IsChief(ply)
    return ARK_POLICE.GetRank(ply) == "chef"
end

function ARK_POLICE.OnDuty(ply)
    if not IsValid(ply) then return false end
    return ply:GetNWBool("Ark_PoliceDuty", false)
end

-- L'AGENT LUI-MÊME DOIT ÊTRE EN ÉTAT D'AGIR.
-- Amende, relance et garde à vue vérifiaient le rang, le service et la portée,
-- jamais l'agent. Or le service survit à la mort : un agent mort (depuis
-- l'endroit de sa mort), menotté ou en cellule verbalisait encore.
function ARK_POLICE.AgentEnEtat(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if ply:GetNWBool("Ark_Cuffed", false) or ply:GetNWBool("Ark_InCustody", false) then return false end
    return true
end

-- Le rang du joueur atteint-il l'autorité `rankKey` ?
function ARK_POLICE.RankAtLeast(ply, rankKey)
    local order = ARK_POLICE_CONFIG.RankOrder
    local mine = order[ARK_POLICE.GetRank(ply)] or 0
    return mine >= (order[rankKey] or 99)
end

-- Grille des pouvoirs par village, réglée par le Chef Keisatsu.
-- Serveur : remplie depuis la base (autoritaire). Client : reçue par net pour
-- SON village, et sert uniquement à masquer les boutons — chaque action est
-- revalidée serveur.
ARK_POLICE.Perms = ARK_POLICE.Perms or {}

-- Grille effective d'un village (celle du chef, sinon les défauts).
function ARK_POLICE.GetPerms(faction)
    return ARK_POLICE.Perms[faction] or ARK_POLICE_CONFIG.DefaultPerms
end

-- Un rang donné a-t-il ce pouvoir dans ce village ?
function ARK_POLICE.RankHasPerm(faction, rank, cap)
    if rank == "" or not rank then return false end
    -- Les pouvoirs verrouillés restent acquis quoi qu'il arrive (anti-lockout).
    local locked = ARK_POLICE_CONFIG.LockedPerms[rank]
    if locked and locked[cap] then return true end

    local grid = ARK_POLICE.GetPerms(faction)
    local row = grid[rank]
    -- Absent de la grille du village (nil) != decoche (false). Un pouvoir
    -- ajoute apres coup n'a aucune ligne en base : il doit prendre sa valeur
    -- par defaut, sinon il naitrait REFUSE pour tous les villages qui ont deja
    -- enregistre une grille — y compris pour le chef.
    if row ~= nil and row[cap] ~= nil then return row[cap] == true end

    local def = ARK_POLICE_CONFIG.DefaultPerms[rank]
    return (def and def[cap]) == true
end

-- Le joueur peut-il exercer ce pouvoir ?
function ARK_POLICE.Can(ply, power)
    if not IsValid(ply) then return false end
    local rank = ARK_POLICE.GetRank(ply)
    if rank == "" then return false end
    return ARK_POLICE.RankHasPerm(ply:GetNWString("CharacterFaction", ""), rank, power)
end

-- ── Prime sur amende ────────────────────────────────────────────────────────
-- Taux par village. Serveur : chargé depuis la base (autoritaire). Client :
-- reçu avec la grille des pouvoirs, sert à afficher la part de l'agent.
ARK_POLICE.Commission = ARK_POLICE.Commission or {}

-- Taux effectif d'un village, toujours dans les bornes de la config même si la
-- base contient une vieille valeur au-dessus du plafond actuel.
function ARK_POLICE.CommissionCap()
    -- Borne dure a 100 : un pourcentage n'a pas de sens au-dela, et le taux
    -- voyage en UInt 7 bits (0-127) — une config farfelue tronquerait la valeur
    -- en silence au lieu d'etre refusee.
    return math.Clamp(math.floor(tonumber(ARK_POLICE_CONFIG.CommissionMax) or 0), 0, 100)
end

function ARK_POLICE.GetCommission(faction)
    local pct = tonumber(ARK_POLICE.Commission[faction])
    if not pct then pct = tonumber(ARK_POLICE_CONFIG.CommissionDefault) or 0 end
    return math.Clamp(math.floor(pct), 0, ARK_POLICE.CommissionCap())
end

-- Découpe une amende : ce que touche l'agent, ce qui part au coffre. La somme
-- des deux est TOUJOURS le montant exact — l'arrondi va au coffre, jamais un
-- ryo créé ni perdu.
function ARK_POLICE.SplitFine(amount, faction)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return 0, 0 end
    local cut = math.floor(amount * ARK_POLICE.GetCommission(faction) / 100)
    if cut < 0 then cut = 0 end
    if cut > amount then cut = amount end
    return cut, amount - cut
end

-- ── Délais et limites par village ───────────────────────────────────────────
-- Serveur : chargés depuis la base. Client : reçus avec la grille des pouvoirs.
ARK_POLICE.Settings = ARK_POLICE.Settings or {}

-- Valeur effective d'un réglage, toujours ramenée dans les bornes de la config
-- (une valeur en base devenue hors-bornes après un changement de config ne doit
-- pas s'appliquer telle quelle).
function ARK_POLICE.GetTunable(faction, key)
    local def = ARK_POLICE_CONFIG.TunableByKey[key]
    if not def then return 0 end

    local set = ARK_POLICE.Settings[faction]
    local v = set and tonumber(set[key]) or nil
    if not v then
        -- Repli console : une valeur posée en server.cfg reste le défaut du
        -- serveur tant qu'aucun village n'a tranché.
        local cv = SERVER and GetConVar("ark_police_" .. key) or nil
        v = cv and cv:GetFloat() or def.default
    end
    return math.Clamp(math.floor(v), def.min, def.max)
end

-- ── Barème d'amendes par village ────────────────────────────────────────────
-- Serveur : chargé depuis la base au démarrage et à chaque modification.
-- Client : reçu par le canal ArkPolice_FineScale.
--
-- Tant qu'un village n'a rien décidé, sa case reste VIDE et c'est le barème par
-- défaut de la config qui s'applique. C'est ce qui permet de distinguer « ce
-- village n'a jamais touché à son barème » de « ce village a effacé tous ses
-- motifs » — la seconde situation doit rester possible et rester vide.
ARK_POLICE.FineScale = ARK_POLICE.FineScale or {}

-- Liste ordonnée des motifs applicables dans ce village.
function ARK_POLICE.GetMotifs(faction)
    local own = ARK_POLICE.FineScale[faction]
    if own then return own end
    return ARK_POLICE_CONFIG.FineMotifs
end

-- Un motif précis, ou nil s'il n'existe pas / plus dans ce village.
function ARK_POLICE.GetMotif(faction, key)
    for _, m in ipairs(ARK_POLICE.GetMotifs(faction)) do
        if m.key == key then return m end
    end
    return nil
end

-- Libellé lisible d'un motif, y compris pour une AMENDE ANCIENNE dont le motif
-- a depuis été retiré du barème. Une amende impayée de l'an dernier doit rester
-- lisible même si le chef a nettoyé sa grille : on retombe sur le barème par
-- défaut, puis en dernier recours sur la clé brute.
function ARK_POLICE.MotifLabel(faction, key)
    local m = ARK_POLICE.GetMotif(faction, key)
    if m then return m.label end

    local def = ARK_POLICE_CONFIG.FineMotifByKey[key]
    if def then return def.label end

    return tostring(key or "")
end

-- Config du poste de la faction sur la map courante (nil si pas de poste).
function ARK_POLICE.GetPost(faction)
    local posts = ARK_POLICE_CONFIG.Posts
    local byMap = posts[game.GetMap()] or posts[ARK_MAP or ""]
    return byMap and byMap[faction] or nil
end

-- Classes des entités Keisatsu, dérivées de la faction. Jamais de joker : un
-- `ents.FindByClass("ark_police_desk_*")` interdit le lookup indexé par
-- classname et force le balayage de TOUTE la liste d'entités de la map.
local function DeskClass(faction)
    return "ark_police_desk_" .. string.lower(tostring(faction or ""))
end

local function CellClass(faction)
    return "ark_police_cell_" .. string.lower(tostring(faction or ""))
end

-- « Être au poste » = se tenir près d'un bureau d'enquête posé pour ce village.
-- Les entités étant déplaçables par le staff, elles font autorité ; la zone de
-- la config ne sert que de repli tant qu'aucun bureau n'est posé.
function ARK_POLICE.InPostZone(faction, pos)
    local radius = ARK_POLICE_CONFIG.PostRadius or 900
    local sqr = radius * radius
    local found = false
    for _, e in ipairs(ents.FindByClass(DeskClass(faction))) do
        if IsValid(e) and e.GetPoliceFaction and e:GetPoliceFaction() == faction then
            found = true
            if e:GetPos():DistToSqr(pos) <= sqr then return true end
        end
    end
    if found then return false end

    local post = ARK_POLICE.GetPost(faction)
    if not post or not post.zone then return false end
    return pos:WithinAABox(post.zone.min, post.zone.max)
end

-- Emplacements de cellule : entités posées en priorité, config en repli.
-- Retourne une liste de { pos = Vector, ang = Angle }.
function ARK_POLICE.GetCells(faction)
    local out, vues = {}, {}
    local classe = CellClass(faction)
    for _, e in ipairs(ents.FindByClass(classe)) do
        if IsValid(e) and e.GetPoliceFaction and e:GetPoliceFaction() == faction then
            out[#out + 1] = { pos = e:GetPos(), ang = e:GetAngles() }
            vues[e] = true
        end
    end
    -- 20/12/2026 : une cellule rendue permanente n'existe en entité que si un joueur est à
    -- moins de 3500 u (flux des permaprops). Depuis le poste, celles du sous-sol de Konoha
    -- manquaient : on retombait sur la cellule de la config, et le rang des cellules changeait
    -- d'un appel à l'autre. Les lignes du flux comptent donc aussi.
    local flux = SERVER and PermaProps and PermaProps.StreamData
    if flux then
        for _, info in pairs(flux) do
            local d = info.data
            if d and d.Class == classe and isvector(info.pos) and not info.retiree
                and not (IsValid(info.ent) and vues[info.ent]) then
                out[#out + 1] = { pos = info.pos, ang = isangle(d.Angle) and d.Angle or angle_zero }
            end
        end
    end
    if #out > 0 then
        -- Ordre stable entre deux appels (les cellules sont indexées par
        -- position dans la table des occupations).
        table.sort(out, function(a, b)
            if a.pos.x ~= b.pos.x then return a.pos.x < b.pos.x end
            if a.pos.y ~= b.pos.y then return a.pos.y < b.pos.y end
            return a.pos.z < b.pos.z
        end)
        return out
    end

    local post = ARK_POLICE.GetPost(faction)
    return (post and post.cells) or {}
end

-- Point de relâche : bureau le plus proche du détenu, sinon config.
function ARK_POLICE.GetReleasePoint(faction, fromPos)
    local best, bestDist = nil, math.huge
    for _, e in ipairs(ents.FindByClass(DeskClass(faction))) do
        if IsValid(e) and e.GetPoliceFaction and e:GetPoliceFaction() == faction then
            local d = fromPos and e:GetPos():DistToSqr(fromPos) or 0
            if d < bestDist then best, bestDist = e, d end
        end
    end
    if IsValid(best) then
        local ang = best:GetAngles()
        return { pos = best:GetPos() + best:GetForward() * 90, ang = Angle(0, ang.y, 0) }
    end
    local post = ARK_POLICE.GetPost(faction)
    return post and post.release or nil
end

