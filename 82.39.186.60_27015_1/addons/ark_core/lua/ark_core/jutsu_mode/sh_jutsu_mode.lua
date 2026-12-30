-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/jutsu_mode/sh_jutsu_mode.lua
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

-- LE MODE D'UNE TECHNIQUE — soin OU dégâts, jamais les deux.
--
-- Une technique à tiroir porte un réglage que le joueur bascule avec E sur son
-- slot, comme les Pétales de Rose. Ce module tient CE réglage : qui peut en
-- avoir un, ce qu'il vaut, comment il se bascule, et surtout comment il
-- SURVIT — au reboot, à la mort, au changement de personnage.
--
-- POURQUOI IL EST PORTÉ PAR LE PERSONNAGE ET PAS PAR LA SESSION : les Pétales
-- gardent leur mode dans une NWString qui meurt avec la connexion. À chaque
-- retour, le joueur repart en « auto » et doit tout re-régler. Ici le réglage
-- vit dans `ark_characters.ark_jutsu_modes`, une colonne JSON — une par fiche,
-- comme le grade ou la voie de combat. Un personnage garde ses réglages ; deux
-- personnages du même compte n'ont pas les mêmes.
--
-- LE DÉFAUT EST « DÉGÂTS ». Une technique jamais réglée frappe : c'est la
-- nature première d'une technique de combat, et c'est ce qu'un joueur attend
-- en appuyant sur sa touche sans avoir rien touché.
--
-- SEUL LE PORTEUR A BESOIN DE CONNAÎTRE SES RÉGLAGES : le badge est sur SON
-- HUD, le serveur décide de l'effet. Pas de variable réseau diffusée — un
-- message au joueur, à la sélection et à chaque bascule.

ARK_JUTSU_MODE = ARK_JUTSU_MODE or {}
local M = ARK_JUTSU_MODE

M.SOIN   = "heal"
M.DEGATS = "damage"
M.DEFAUT = M.DEGATS

M.COLONNE = "ark_jutsu_modes"

-- LES TECHNIQUES À TIROIR. Une entrée par identifiant ; la valeur porte ce que
-- l'écran affiche. Ce qui n'est pas ici n'a pas de mode, et E n'y fait rien.
M.Techniques = M.Techniques or {}

function M.Declarer(jutsuId, infos)
    if not isstring(jutsuId) or jutsuId == "" then return end
    M.Techniques[jutsuId] = istable(infos) and infos or {}
end

function M.EstATiroir(jutsuId)
    return jutsuId ~= nil and M.Techniques[jutsuId] ~= nil
end

local function Normaliser(mode)
    if mode == M.SOIN then return M.SOIN end
    return M.DEGATS
end

-- ── Le réglage en mémoire ───────────────────────────────────────────────
--
-- Une table {jutsuId = mode} par joueur. Côté serveur elle vient de la fiche ;
-- côté client elle vient du serveur. `ply.Ark_JutsuModes` des deux côtés,
-- lecture seule pour tout le monde sauf ce module.

local function Table(ply)
    if not IsValid(ply) then return {} end
    if not istable(ply.Ark_JutsuModes) then ply.Ark_JutsuModes = {} end
    return ply.Ark_JutsuModes
end

function M.Get(ply, jutsuId)
    if not M.EstATiroir(jutsuId) then return M.DEFAUT end
    return Normaliser(Table(ply)[jutsuId])
end

function M.EstSoin(ply, jutsuId)
    return M.Get(ply, jutsuId) == M.SOIN
end

-- Le mode se change A TOUT MOMENT, combat compris. Il y a eu un verrou
-- « pas sous les coups » (Ark_InCombat) ; Slayn l'a retire le 20/09/2026 :
-- le joueur choisit comment il se bat, sans restriction.

-- Sérialisation : compacte, stable, et tolérante. Une colonne vide ou
-- illisible vaut « rien de réglé » — jamais une erreur qui bloque la fiche.
function M.Decoder(texte)
    local out = {}
    if not isstring(texte) or texte == "" then return out end
    local ok, t = pcall(util.JSONToTable, texte)
    if not ok or not istable(t) then return out end
    for k, v in pairs(t) do
        if isstring(k) and v == M.SOIN then out[k] = M.SOIN end
    end
    return out
end

function M.Encoder(t)
    local out = {}
    for k, v in pairs(istable(t) and t or {}) do
        -- On n'écrit que ce qui s'écarte du défaut : la colonne reste petite
        -- et ne porte jamais un identifiant de technique disparue en « dégâts ».
        if isstring(k) and v == M.SOIN then out[k] = M.SOIN end
    end
    if next(out) == nil then return "" end
    return util.TableToJSON(out) or ""
end

if CLIENT then
    -- ── Côté client : recevoir, et demander ──────────────────────────────
    net.Receive("ARK_JutsuMode_Sync", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        lp.Ark_JutsuModes = M.Decoder(net.ReadString())
        hook.Run("ARK_JutsuModeChanged", lp)
    end)

    function M.Basculer(jutsuId)
        if not M.EstATiroir(jutsuId) then return false end
        net.Start("ARK_JutsuMode_Toggle")
        net.WriteString(jutsuId)
        net.SendToServer()
        return true
    end

    -- Ce que le HUD dessine sur le slot. Même vocabulaire que les Pétales pour
    -- que le joueur reconnaisse le geste d'une technique à l'autre.
    -- 06/12/2026 : une technique peut nommer ses deux tiroirs autrement (infos.modes = { heal = { badge, texte },
    -- damage = { badge, texte } }, statue Gedō : crachat / scellement) ; sans eux, soin / dégâts comme avant.
    function M.Badge(ply, jutsuId)
        local m = M.EstSoin(ply, jutsuId) and M.SOIN or M.DEGATS
        local perso = (M.Techniques[jutsuId] or {}).modes
        if perso and perso[m] and perso[m].badge then return perso[m].badge, m end
        if m == M.SOIN then return "♥", "heal" end
        return "☠", "damage"
    end

    return
end

-- ── Côté serveur ─────────────────────────────────────────────────────────

util.AddNetworkString("ARK_JutsuMode_Sync")
util.AddNetworkString("ARK_JutsuMode_Toggle")

local function Envoyer(ply)
    if not IsValid(ply) then return end
    net.Start("ARK_JutsuMode_Sync")
    net.WriteString(M.Encoder(Table(ply)))
    net.Send(ply)
end
M.Envoyer = Envoyer

-- La fiche vient d'être chargée : le SELECT * a déjà mis la colonne dans
-- Ark_CharacterData, on ne fait que la reporter en mémoire et l'envoyer.
local function Charger(ply, char)
    if not IsValid(ply) then return end
    local brut = istable(char) and char[M.COLONNE]
        or (istable(ply.Ark_CharacterData) and ply.Ark_CharacterData[M.COLONNE])
    ply.Ark_JutsuModes = M.Decoder(brut)
    Envoyer(ply)
end
M.Charger = Charger

hook.Add("ARK_OnCharacterSelected", "ARK_JutsuMode_Charger", function(ply, char)
    -- Léger différé : la fiche finit de se poser après le hook (voir la note
    -- sur ark_char_id qui arrive après lui).
    timer.Simple(0.5, function() Charger(ply, char) end)
end)

-- Filet du rechargement à chaud : un joueur déjà en jeu n'a pas rejoué la
-- sélection, sa table est vide et son HUD ne montre rien. On relit la fiche.
hook.Add("PlayerSpawn", "ARK_JutsuMode_ChargerAuSpawn", function(ply)
    timer.Simple(1, function()
        if IsValid(ply) and not istable(ply.Ark_JutsuModes) then Charger(ply) end
    end)
end)

-- TROIS ENDROITS À TENIR D'ACCORD, comme pour la voie de combat : la base
-- (vérité entre deux sessions), Ark_CharacterData (ce que relisent les autres
-- systèmes et ce que le SELECT * réinstallerait), et la table en mémoire.
local function Ecrire(ply)
    if not IsValid(ply) or not istable(ply.Ark_CharacterData) then return false end
    local charId = tonumber(ply.Ark_CharacterData.ark_char_id)
    if not charId or charId <= 0 then return false end

    local texte = M.Encoder(Table(ply))
    ply.Ark_CharacterData[M.COLONNE] = texte

    if ArkaiaDB and ArkaiaDB.ArkaiaRunQuery then
        ArkaiaDB:ArkaiaRunQuery(string.format(
            "UPDATE `ark_characters` SET `%s` = %s WHERE `ark_char_id` = %d;",
            M.COLONNE, (texte ~= "") and ARK_SQLQuote(texte) or "NULL", charId))
    end
    return true
end

function M.Set(ply, jutsuId, mode)
    if not IsValid(ply) or not M.EstATiroir(jutsuId) then return false end
    mode = Normaliser(mode)
    local t = Table(ply)
    if mode == M.DEGATS then t[jutsuId] = nil else t[jutsuId] = mode end
    Ecrire(ply)
    Envoyer(ply)
    return true
end

function M.Toggle(ply, jutsuId)
    if not M.EstATiroir(jutsuId) then return false end
    local nouveau = M.EstSoin(ply, jutsuId) and M.DEGATS or M.SOIN
    return M.Set(ply, jutsuId, nouveau), nouveau
end

-- LE CLIENT DEMANDE, LE SERVEUR TRANCHE. Il vérifie que la technique a bien un
-- tiroir, et que le joueur la possède : régler une technique qu'on n'a pas ne
-- coûte rien, mais n'a aucun sens, et c'est une porte de moins.
ARK_NET_ANTISPAM.Receive("ARK_JutsuMode_Toggle", function(_, ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
    if not istable(ply.Ark_CharacterData) then return end
    -- Chaque bascule ecrit en base : une par demi-seconde suffit a un humain,
    -- une rafale ne doit pas empiler les UPDATE.
    if (ply.Ark_JutsuModeProchain or 0) > CurTime() then return end
    ply.Ark_JutsuModeProchain = CurTime() + 0.5
    local jutsuId = net.ReadString()
    if not M.EstATiroir(jutsuId) then return end

    local infos = M.Techniques[jutsuId]
    if isfunction(infos.possede) and not infos.possede(ply) then return end

    local ok, nouveau = M.Toggle(ply, jutsuId)
    if not ok then return end

    -- Le retour vient d'ici, pas du clic : lui seul sait si ça a pris.
    ply:EmitSound("ui/buttonclick.wav", 0, 100, 0.6, CHAN_STATIC)
    if infos.nom and ARK_SendNotification then
        local perso = istable(infos.modes) and infos.modes[nouveau]
        ARK_SendNotification(ply, infos.nom,
            (perso and perso.texte)
                or ((nouveau == M.SOIN) and "Mode SOIN : la technique soigne les alliés, ne blesse plus."
                                         or "Mode DÉGÂTS : la technique frappe, ne soigne plus."),
            "info", 3)
    end
end)

-- La colonne. Même remède que la voie de combat et l'expert taijutsu :
-- information_schema d'abord, sinon « Duplicate column name » à chaque boot.
local function PoserColonne()
    if not ArkaiaDB or not ArkaiaDB.ArkaiaRunQuery then return end
    ArkaiaDB:ArkaiaRunQuery(string.format(
        "SELECT COUNT(*) AS n FROM information_schema.COLUMNS "
        .. "WHERE table_schema = DATABASE() AND table_name = 'ark_characters' AND column_name = '%s';",
        M.COLONNE),
    function(rows)
        local n = tonumber(rows and rows[1] and rows[1].n) or 0
        if n > 0 then return end
        ArkaiaDB:ArkaiaRunQuery(string.format(
            "ALTER TABLE `ark_characters` ADD COLUMN `%s` TEXT DEFAULT NULL;", M.COLONNE),
        function(_, err)
            if err then
                print("[Jutsu mode] colonne non posee : " .. tostring(err))
                return
            end
            print("[Jutsu mode] colonne " .. M.COLONNE .. " ajoutee.")
        end)
    end)
end

hook.Add("ArkaiaDBConnected", "ARK_JutsuMode_Colonne", function()
    timer.Simple(12, PoserColonne)
end)
timer.Simple(30, PoserColonne)

print("[ARKAIA] Modes de techniques (soin / dégâts) chargés.")

