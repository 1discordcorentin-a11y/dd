-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/sam/modules/ark_sam_reset_progression.lua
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

if SAM_LOADED then return end
if CLIENT then return end

-- ============================================================================
--  REMISE A ZERO DE LA PROGRESSION DE TOUS LES PERSONNAGES JOUEURS.
--
--  Les six arbres de techniques, les natures de chakra et la classe choisie.
--  Les points sont rendus au pool complet.
--
--    remis a zero    arbre nature, arbre clan, arbre classe, arbre kekkei
--                    genkai, taijutsu, kenjutsu, les natures de chakra, la
--                    classe choisie, les slots de combat correspondants
--    rendu           les points, au pool complet (niveau + bonus)
--    CONSERVE        sub-jutsus, Portes (tai_gate_*), sabres experts
--                    (ken_expert_*), inventaire kekkei genkai,
--                    APPARTENANCE DE CLAN, personnages d'animation
--
--  L'appartenance de clan n'est PAS retiree : c'est une affiliation RP, pas une
--  progression achetee avec des points. Seul son ARBRE DE TECHNIQUES est remis
--  a zero. Retirer le clan de tout le monde casserait les villages, et ca n'a
--  pas ete demande.
--
--  CE N'EST PAS L'ANCIEN `!resetalljutsus`, RETIRE DEPUIS.
--  Celui-la faisait `DELETE FROM <table>` sans aucun WHERE, d'une seule frappe
--  dans le chat : il emportait les sub-jutsus, les Portes, les sabres experts,
--  l'inventaire KG, le clan de tout le monde ET les personnages d'animation, et
--  il ecrasait les points par `= niveau + bonus`, ce qui faisait BAISSER toute
--  fiche dotee au-dessus du pool. Cette commande-ci est la seule remise a zero.
--
--  POURQUOI EN JEU ET PAS EN SQL DEPUIS UN SHELL.
--  Le serveur reecrit `ark_skill_points` depuis sa memoire toutes les 5
--  secondes et a chaque deconnexion (sv_levels.lua : timer ARK_LevelsBatchSave
--  et hook PlayerDisconnected). Une ecriture SQL faite de l'exterieur sur un
--  joueur connecte est donc ecrasee dans les secondes qui suivent : il perdrait
--  ses arbres SANS recuperer ses points. Ici la memoire est mise a jour en meme
--  temps que la base, et les caches clients sont resynchronises.
-- ============================================================================

local VERROU = false

local function Dire(ply, texte)
    print(texte)
    if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, texte) end
end

-- Ne vise que les personnages JOUEURS. Les persos d'animation sont equipes a la
-- main par le staff (shift+clic superadmin, sans cout ni verification de
-- nature) : leur progression n'a jamais ete achetee, il n'y a rien a rendre et
-- rien a reprendre.
--
-- LES ETAPES SONT AUSSI CELLES DE LA BASCULE DES NATURES V2 (06/12/2026).
-- ark_natures_v2/lua/ark_nv2/sv_bascule.lua les reprend par
-- ARK_RESET_PROGRESSION.Etapes(o), avec deux options :
--   o.exclure  ids des personnages EN LIGNE, deja remis a zero en memoire par
--              le chemin habituel : les etapes ne les touchent pas ;
--   o.gardes   nom d'une table (ark_char_id, points) : les points qui RESTENT
--              depenses dans ce qui est garde (techniques d'heritage achetees,
--              sabres experts). Le pool rendu en est diminue, sinon ces points
--              seraient rendus ET les techniques gardees ;
--   o.experts  vrai : les sabres experts (ken_expert_*) partent aussi, slots
--              compris, et leurs points sont rendus avec le reste (bascule V2,
--              Slayn 06/12 : « tout reset, sauf les subjutsu »).
-- Sans option (la commande ci-dessous), le SQL est exactement celui d'avant.
local function Etapes(o)
    o = o or {}
    local sauf = ""
    if istable(o.exclure) and #o.exclure > 0 then
        local ids = {}
        for _, cid in ipairs(o.exclure) do ids[#ids + 1] = string.format("%d", tonumber(cid) or 0) end
        sauf = " AND c.ark_char_id NOT IN (" .. table.concat(ids, ",") .. ")"
    end
    local gardes, moins = "", ""
    if isstring(o.gardes) and o.gardes ~= "" then
        gardes = "\nLEFT JOIN `" .. o.gardes .. "` g ON g.ark_char_id = c.ark_char_id"
        moins = " - COALESCE(g.points, 0)"
    end
    local JOUEURS = "JOIN ark_characters c ON c.ark_char_id = %s AND c.ark_is_animation_character = 0" .. sauf
    local experts = o.experts == true
    local slotsKen = experts and ")" or [[ AND s.ark_jutsu_key NOT LIKE 'ken\_expert\_%')]]
    local kenNom   = experts and "kenjutsu (experts compris)" or "kenjutsu (experts conserves)"
    local kenWhere = experts and ";" or [[ WHERE j.jutsu_key NOT LIKE 'ken\_expert\_%';]]

-- L'ORDRE EST UN CHOIX DE SURETE. Chaque etape n'est lancee que si la
-- precedente a repondu, et les POINTS SONT RENDUS AVANT que les arbres ne
-- partent : si la chaine casse en cours de route, l'etat intermediaire laisse
-- au pire quelqu'un avec ses points ET ses arbres. Jamais l'inverse.
return {
    {
        nom = "slots de combat",
        sql = [[
DELETE s FROM ark_combat_slots s
]] .. string.format(JOUEURS, "s.ark_char_id") .. [[

WHERE s.ark_jutsu_key IN (SELECT ark_jutsu_key      FROM ark_jutsu_progress       WHERE ark_char_id = s.ark_char_id)
   OR s.ark_jutsu_key IN (SELECT ark_clan_jutsu_key FROM ark_clan_jutsus          WHERE ark_char_id = s.ark_char_id)
   OR s.ark_jutsu_key IN (SELECT jutsu_id           FROM ark_class_jutsu_levels   WHERE ark_char_id = s.ark_char_id)
   OR s.ark_jutsu_key IN (SELECT jutsu_key          FROM ark_kekkei_genkai_jutsus WHERE ark_char_id = s.ark_char_id)
   OR (s.ark_jutsu_key IN (SELECT jutsu_key FROM ark_taijutsu WHERE ark_char_id = s.ark_char_id) AND s.ark_jutsu_key NOT LIKE 'tai\_gate\_%')
   OR (s.ark_jutsu_key IN (SELECT jutsu_key FROM ark_kenjutsu WHERE ark_char_id = s.ark_char_id)]] .. slotsKen .. [[;
]],
    },
    {
        -- GREATEST : une fiche dotee au-dessus du pool le reste. Un
        -- remboursement ne peut pas faire PERDRE des points.
        -- `ark_pool_credited` s'aligne, sinon le prochain chargement
        -- re-crediterait la difference par-dessus.
        nom = "points rendus",
        sql = [[
UPDATE ark_characters c
LEFT JOIN ark_players p ON p.ark_id = c.ark_player_id]] .. gardes .. [[

SET c.ark_skill_points  = GREATEST(c.ark_skill_points,
        CASE WHEN p.ark_progress_migrated = 1 THEN p.ark_level + p.ark_bonus_points
             ELSE c.ark_level + c.ark_bonus_points END]] .. moins .. [[),
    c.ark_pool_credited = CASE WHEN p.ark_progress_migrated = 1 THEN p.ark_level + p.ark_bonus_points
                               ELSE c.ark_level + c.ark_bonus_points END
WHERE c.ark_is_animation_character = 0]] .. sauf .. [[;
]],
    },
    { nom = "arbre nature",   sql = "DELETE j FROM ark_jutsu_progress       j " .. string.format(JOUEURS, "j.ark_char_id") .. ";" },
    { nom = "arbre clan",     sql = "DELETE j FROM ark_clan_jutsus          j " .. string.format(JOUEURS, "j.ark_char_id") .. ";" },
    { nom = "arbre classe",   sql = "DELETE j FROM ark_class_jutsu_levels   j " .. string.format(JOUEURS, "j.ark_char_id") .. ";" },
    { nom = "arbre kekkei genkai", sql = "DELETE j FROM ark_kekkei_genkai_jutsus j " .. string.format(JOUEURS, "j.ark_char_id") .. ";" },
    { nom = "taijutsu (Portes conservees)", sql = "DELETE j FROM ark_taijutsu j " .. string.format(JOUEURS, "j.ark_char_id") .. [[ WHERE j.jutsu_key NOT LIKE 'tai\_gate\_%';]] },
    { nom = kenNom, sql = "DELETE j FROM ark_kenjutsu j " .. string.format(JOUEURS, "j.ark_char_id") .. kenWhere },
    { nom = "natures de chakra", sql = "DELETE n FROM ark_chakra_natures n " .. string.format(JOUEURS, "n.ark_char_id") .. ";" },
    { nom = "classe choisie",    sql = "DELETE k FROM ark_player_classes k " .. string.format(JOUEURS, "k.ark_char_id") .. ";" },
    -- L'ART DE COMBAT SUIT SES DEUX ARBRES. Les deux etapes ci-dessus les
    -- vident ; sans cette ligne le personnage gardait sa voie verrouillee sur du
    -- vide, et il fallait un jeton de reset pour en sortir. Ce sont les Portes
    -- et les kenjutsu experts qui survivent, pas l'arbre lui-meme.
    { nom = "art de combat", sql = "UPDATE ark_characters c SET c.ark_combat_style = NULL WHERE c.ark_is_animation_character = 0" .. sauf .. ";" },
}
end

local ETAPES = Etapes()
ARK_RESET_PROGRESSION = { Etapes = Etapes }

-- Remet a jour ce que les joueurs connectes portent EN MEMOIRE. Sans ca, leur
-- sauvegarde suivante (5 s) reecrit l'ancien nombre de points par-dessus la
-- base : arbres perdus, remboursement perdu.
local function RafraichirEnLigne(ply)
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        local char = IsValid(p) and p.Ark_CharacterData or nil
        if char and char.ark_char_id and tonumber(char.ark_is_animation_character) ~= 1 then
            char.ark_jutsus             = {}
            char.ark_clan_jutsus        = {}
            char.ark_class_jutsu_levels = {}
            char.ark_taijutsu           = {}
            char.ark_kenjutsu           = {}
            char.ark_natures            = {}
            char.ark_class_id           = nil

            p.Ark_ClassJutsuLevels = {}
            -- LE KG PASSE PAR SON POINT D'ECRITURE UNIQUE.
            --
            -- Vider seulement p.Ark_KG_Jutsus laissait la fiche en memoire
            -- (char.ark_kg_jutsus) pointer sur l'ancienne table pleine : au
            -- respawn suivant, ARK_ApplyCharacterFull la reprenait et rendait
            -- tous les niveaux effaces en base. SetRuntimeKG ecrit les deux, et
            -- rend perimee toute relecture du KG encore en vol.
            if ARK_KG and ARK_KG.SetRuntimeKG then
                ARK_KG.SetRuntimeKG(p, p.Ark_Kekkeigenkai, {})
            else
                p.Ark_KG_Jutsus = {}
                char.ark_kg_jutsus = p.Ark_KG_Jutsus
            end
            p.Ark_KenJutsus        = {}
            if p.Ark_ClanJutsus then p.Ark_ClanJutsus = {} end
            p.Ark_PlayerClass = nil
            -- Aligne memoire et variable reseau sur le NULL qui vient d'etre
            -- ecrit en base : sinon l'ecran du joueur montre encore sa voie.
            if ARK_ART then ARK_ART.Clear(p) end

            p:SetNWString("CharacterChakraNature", "")
            p:SetNWString("Ark_PlayerClass", "")
            -- plus de classe : son passif (regen, bouclier, vitesse, resistance) s'arrete avec elle
            if ARK_CLASS_StopPassives then ARK_CLASS_StopPassives(p) end

            -- 19/12/2026 : LA BARRE SUIT LA BASE. L'etape « slots de combat » vient d'y retirer les techniques effacees
            -- (sub-jutsus, Portes et sabres experts gardes) : on relit la barre de ce perso. Avant, l'appel visait
            -- ARK_RemoveAllJutsusFromSlots, qui n'existe pas, et le repli recevait une liste vide : la barre gardait
            -- les techniques effacees jusqu'au prochain chargement du perso. Pendant un chargement ou une possession,
            -- la barre est relue par leur propre chemin.
            if ARK_RechargerSlotsDepuisBase and not p.Ark_IsLoadingCharacter
                and not (ARK_POSSESSION and ARK_POSSESSION.IsInvolved and ARK_POSSESSION.IsInvolved(p)) then
                ARK_RechargerSlotsDepuisBase(p)
            end

            -- Meme regle qu'en base : on ne descend jamais.
            local pool    = (tonumber(p.Ark_Level) or 0) + (tonumber(p.Ark_BonusPoints) or 0)
            local courant = tonumber(p.Ark_SkillPoints) or 0
            local vise    = math.max(courant, pool)

            p.Ark_SkillPoints            = vise
            char.ark_skill_points        = vise
            p.Ark_LastTotalPointsGranted = pool
            p:SetNWInt("CharacterSkillPoints", vise)

            if ArkaiaLevels and ArkaiaLevels.SyncPoints then ArkaiaLevels:SyncPoints(p) end
            if SyncChakraDataToClient then SyncChakraDataToClient(p) end
            if SendClanJutsuData then SendClanJutsuData(p) end
            if ARK_TaiJutsuSync then ARK_TaiJutsuSync(p) end
            if ARK_KG and ARK_KG.SyncToClient then ARK_KG.SyncToClient(p) end
            if ArkInventory and ArkInventory.SyncKenJutsuData then ArkInventory.SyncKenJutsuData(p) end

            if ARK_SendNotification then
                ARK_SendNotification(p, "Réinitialisation",
                    "Vos techniques, vos natures et votre classe ont été réinitialisées. Vos points vous ont été rendus.", "info")
            end

            n = n + 1
        end
    end
    Dire(ply, string.format("[ARK RESET] %d joueur(s) connecte(s) rafraichi(s).", n))
end

local function Controle(ply)
    ArkaiaDB:ArkaiaRunQuery([[
        SELECT
          (SELECT COUNT(*) FROM ark_jutsu_progress       j JOIN ark_characters c ON c.ark_char_id=j.ark_char_id AND c.ark_is_animation_character=0) AS nature,
          (SELECT COUNT(*) FROM ark_clan_jutsus          j JOIN ark_characters c ON c.ark_char_id=j.ark_char_id AND c.ark_is_animation_character=0) AS clan,
          (SELECT COUNT(*) FROM ark_class_jutsu_levels   j JOIN ark_characters c ON c.ark_char_id=j.ark_char_id AND c.ark_is_animation_character=0) AS classe,
          (SELECT COUNT(*) FROM ark_kekkei_genkai_jutsus j JOIN ark_characters c ON c.ark_char_id=j.ark_char_id AND c.ark_is_animation_character=0) AS kg,
          (SELECT COUNT(*) FROM ark_chakra_natures       n JOIN ark_characters c ON c.ark_char_id=n.ark_char_id AND c.ark_is_animation_character=0) AS natures,
          (SELECT COUNT(*) FROM ark_player_classes       k JOIN ark_characters c ON c.ark_char_id=k.ark_char_id AND c.ark_is_animation_character=0) AS classes,
          (SELECT COUNT(*) FROM ark_taijutsu             j JOIN ark_characters c ON c.ark_char_id=j.ark_char_id AND c.ark_is_animation_character=0) AS portes_gardees,
          (SELECT COUNT(*) FROM ark_kenjutsu             j JOIN ark_characters c ON c.ark_char_id=j.ark_char_id AND c.ark_is_animation_character=0) AS experts_gardes,
          (SELECT COUNT(*) FROM ark_sub_jutsu) AS sub_jutsus_intacts,
          (SELECT SUM(ark_skill_points) FROM ark_characters WHERE ark_is_animation_character=0) AS points_total;
    ]], function(rows, err)
        if err then
            Dire(ply, "[ARK RESET] controle : erreur SQL " .. tostring(err))
            return
        end
        local r = rows and rows[1]
        if not r then
            Dire(ply, "[ARK RESET] controle : aucune ligne rendue.")
            return
        end
        Dire(ply, "[ARK RESET] ---- CONTROLE ----")
        Dire(ply, string.format("[ARK RESET] doit etre a zero  : nature=%s clan=%s classe=%s kg=%s natures=%s classes=%s",
            tostring(r.nature), tostring(r.clan), tostring(r.classe), tostring(r.kg),
            tostring(r.natures), tostring(r.classes)))
        Dire(ply, string.format("[ARK RESET] doit rester debout : Portes=%s sabres_experts=%s sub_jutsus=%s",
            tostring(r.portes_gardees), tostring(r.experts_gardes), tostring(r.sub_jutsus_intacts)))
        Dire(ply, string.format("[ARK RESET] points totaux joueurs = %s", tostring(r.points_total)))
    end)
end

local function Executer(ply, i)
    local etape = ETAPES[i]
    if not etape then
        Dire(ply, "[ARK RESET] base a jour. Rafraichissement des joueurs connectes.")
        RafraichirEnLigne(ply)
        Controle(ply)
        VERROU = false
        return
    end

    ArkaiaDB:ArkaiaRunQuery(etape.sql, function(_, err)
        if err then
            VERROU = false
            Dire(ply, string.format("[ARK RESET] ARRET a l'etape « %s » : %s", etape.nom, tostring(err)))
            Dire(ply, "[ARK RESET] les etapes suivantes n'ont PAS ete lancees.")
            return
        end
        Dire(ply, string.format("[ARK RESET] %d/%d  %s", i, #ETAPES, etape.nom))
        Executer(ply, i + 1)
    end)
end

sam.command.new("resetprogression")
    :Aliases("arkresetprogression")
    :SetPermission("ark_reset_progression_globale", "superadmin")
    :Help("SERVEUR ENTIER. Remet a zero les six arbres, les natures de chakra et la classe choisie de TOUS les personnages joueurs, et rend les points. Conserve les sub-jutsus, les Portes, les sabres experts, le kekkei genkai, l'appartenance de clan et les personnages d'animation. Taper CONFIRMER en argument.")
    :AddArg("text", { hint = "taper CONFIRMER" })
    :OnExecute(function(ply, confirmation)
        local nom = IsValid(ply) and ply:Nick() or "Console"

        if string.upper(string.Trim(confirmation or "")) ~= "CONFIRMER" then
            sam.player.send_message(ply, "Refuse : taper {red}CONFIRMER{default} en argument. Cette commande touche TOUS les personnages joueurs.")
            return
        end
        if VERROU then
            sam.player.send_message(ply, "Une remise a zero est deja en cours.")
            return
        end
        if not (ArkaiaDB and ArkaiaDB.ArkaiaRunQuery and ArkaiaDB.connection) then
            sam.player.send_message(ply, "Base indisponible : rien n'a ete touche.")
            return
        end

        VERROU = true
        sam.player.send_message(ply, "Remise a zero lancee. Le detail s'affiche dans la console serveur.")
        Dire(ply, "[ARK RESET] ========================================")
        Dire(ply, "[ARK RESET] remise a zero de la progression — lancee par " .. nom)
        Executer(ply, 1)
    end)
:End()

