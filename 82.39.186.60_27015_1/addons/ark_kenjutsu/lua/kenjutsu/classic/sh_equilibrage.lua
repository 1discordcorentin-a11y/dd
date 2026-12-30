-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_equilibrage.lua
-- ============================================================================
--  KENJUTSU CLASSIC — LES VALEURS EN DUR, EXPOSEES AU SITE D'EQUILIBRAGE
--
--  L'arbre `KENJUTSU_TREE` est deja sur le site, mais les cinq techniques du
--  katana n'y lisent que le cout, le cooldown et (Genin, Jonin) les degats.
--  Tout le reste — rayons, hauteurs, temps de visee, degats du Faucon, de la
--  Danse et du Tombeau, la jauge de garde — vivait dans des tables Lua que
--  personne ne pouvait regler sans redeploiement. Slayn, 16 septembre 2026 :
--  « met toutes les valeurs dans le site ».
--
--  COMMENT CA MARCHE. Chaque champ numerique des tables de configuration est
--  declare au panneau sous `ken_classic_<technique>_<champ>`, avec la valeur
--  du code comme defaut. A chaque changement de valeur (serveur) ou reception
--  des valeurs (client), on REECRIT le champ dans la table vivante : le code
--  des techniques ne change pas d'une ligne, il continue de lire
--  `K.FauconConfig.radius` — qui vaut desormais ce que le site dit.
--
--  CE QUI N'EST PAS EXPOSE, ET POURQUOI : `RueeConfig.damage` (la Double
--  Entaille prend ses degats dans l'arbre, ce champ est ecrase) et `range=0`
--  du Faucon et de Genin (jamais lu).
-- ============================================================================

local K = ARK_KEN_CLASSIC
if not K then return end

local CAT = "ken_classic"
-- Les valeurs par niveau vont dans la categorie des techniques, avec le cout
-- et le cooldown : « met bien les degats dans les tech », 17 septembre 2026.
local CAT_TECH = "ken_tech"
-- Le nom est celui de K.CLE_AU_SOL (sh_classic.lua), qui la lit.
local CLE_AU_SOL = "ken_techniques_au_sol"

-- { table, champ, libelle, min, max, pas }
local CHAMPS = {
    -- Triple Entaille (kenjutsu_01)
    { "GeninConfig",   "slashes",       "Triple Entaille — nombre de coupes",              1,    6,   1 },
    { "GeninConfig",   "speed",         "Triple Entaille — vitesse des coupes (HU/s)",     200,  3000, 50 },
    { "GeninConfig",   "width",         "Triple Entaille — largeur d'une coupe (HU)",      10,   300,  5 },
    { "GeninConfig",   "height",        "Triple Entaille — hauteur d'une coupe (HU)",      1,    100,  1 },
    -- Percee du Faucon (kenjutsu_02)
    { "FauconConfig",  "damage",        "Percée du Faucon — dégâts de l'impact",           0,    500,  5 },
    { "FauconConfig",  "range",         "Percée du Faucon — portée max, au-delà on tombe court (HU)", 200, 5000, 50 },
    { "FauconConfig",  "radius",        "Percée du Faucon — rayon de l'impact (HU)",       50,   1200, 10 },
    { "FauconConfig",  "height",        "Percée du Faucon — hauteur du bond (HU)",         100,  1200, 10 },
    { "FauconConfig",  "aimTime",       "Percée du Faucon — temps de visée (s)",           0.5,  10,   0.1 },
    { "FauconConfig",  "diveSpeed",     "Percée du Faucon — vitesse de plongée (HU/s)",    200,  4000, 50 },
    { "FauconConfig",  "rise",          "Percée du Faucon — durée de la montée (s)",       0.1,  3,    0.05 },
    { "FauconConfig",  "recovery",      "Percée du Faucon — récupération après impact (s)", 0,   2,    0.02 },
    -- Double Entaille (kenjutsu_03) : degats dans l'arbre
    { "RueeConfig",    "range",         "Double Entaille — portée du X (HU)",              200,  4000, 50 },
    { "RueeConfig",    "speed",         "Double Entaille — vitesse du X (HU/s)",           200,  4000, 50 },
    { "RueeConfig",    "width",         "Double Entaille — largeur du X (HU)",             10,   400,  5 },
    { "RueeConfig",    "height",        "Double Entaille — hauteur du X (HU)",             10,   400,  5 },
    { "RueeConfig",    "radius",        "Double Entaille — rayon de l'explosion (HU)",     50,   1200, 10 },
    { "RueeConfig",    "windup",        "Double Entaille — temps d'armement (s)",          0,    2,    0.02 },
    { "RueeConfig",    "castDuration",  "Double Entaille — durée du lancer (s)",           0.1,  3,    0.05 },
    -- Danse des Lames (kenjutsu_04)
    { "ZoneConfig",    "damage",        "Danse des Lames — dégâts d'un coup (chaque cible en prend `rounds`)", 0, 2000, 1 },
    { "ZoneConfig",    "radius",        "Danse des Lames — rayon de la zone (HU)",         50,   1200, 10 },
    { "ZoneConfig",    "maxTargets",    "Danse des Lames — cibles maximum",                1,    24,   1 },
    { "ZoneConfig",    "rounds",        "Danse des Lames — coups reçus par cible",         1,    12,   1 },
    { "ZoneConfig",    "windup",        "Danse des Lames — temps d'armement (s)",          0,    2,    0.02 },
    { "ZoneConfig",    "recovery",      "Danse des Lames — récupération (s)",              0,    2,    0.02 },
    { "ZoneConfig",    "maxHeight",     "Danse des Lames — écart de hauteur toléré (HU)",  0,    400,  5 },
    { "ZoneConfig",    "contactRange",  "Danse des Lames — portée de contact (HU)",        20,   400,  5 },
    { "ZoneConfig",    "maxDuration",   "Danse des Lames — durée maximum (s)",             1,    20,   0.5 },
    -- Tombeau du Sabre (kenjutsu_05)
    { "TombeauConfig", "launchDamage",  "Tombeau du Sabre — dégâts du lancement", 0,    2000, 5 },
    { "TombeauConfig", "slamDamage",  "Tombeau du Sabre — dégâts de la coupe", 0,    2000, 5 },
    { "TombeauConfig", "impactDamage",  "Tombeau du Sabre — dégâts de l'impact au sol", 0,    2000, 5 },
    { "TombeauConfig", "impactRadius",  "Tombeau du Sabre — rayon de l'impact (HU)",       20,   800,  10 },
    { "TombeauConfig", "range",         "Tombeau du Sabre — portée de saisie (HU)",        30,   400,  5 },
    { "TombeauConfig", "height",        "Tombeau du Sabre — hauteur du lancer (HU)",       100,  1500, 10 },
    { "TombeauConfig", "throwRange",    "Tombeau du Sabre — portée de projection (HU)",    100,  3000, 50 },
    { "TombeauConfig", "throwSpeed",    "Tombeau du Sabre — vitesse de projection (HU/s)", 200,  4000, 50 },
    { "TombeauConfig", "lift",          "Tombeau du Sabre — durée de la montée (s)",       0.1,  3,    0.05 },
    { "TombeauConfig", "fall",          "Tombeau du Sabre — durée de la chute (s)",        0.1,  3,    0.05 },
    { "TombeauConfig", "recovery",      "Tombeau du Sabre — récupération (s)",             0,    2,    0.02 },
    { "TombeauConfig", "maxDuration",   "Tombeau du Sabre — durée maximum (s)",            1,    20,   0.5 },
    -- La vitesse du style : deux crans, sans niveau (le style n'en a pas).
    { "StyleConfig",   "vitesse",       "Vitesse des gestes (1 = normal)",                 0.5,  3,    0.05 },
    { "StyleConfig",   "degainage",     "Vitesse du rangement (1 = normal ; le dégainage est instantané)", 0.5, 3,   0.05 },
    { "StyleConfig",   "finisherStun",  "Étourdissement du dernier coup du M1 (s, 0 = aucun)", 0, 1.5, 0.05 },
    { "StyleConfig",   "hitbox",        "Taille de la boîte de contact du M1 (rayon, HU)", 4,  96,   1 },
    -- La garde : 22/11/2026, celle du classique est retiree ; ces nombres ne
    -- reglent plus que la parade d'Enketsu (lames ailees, hors du nouveau combat).
    { "GuardConfig",   "maximum",       "Garde — jauge maximum",                            10,   500,  5 },
    { "GuardConfig",   "meleeCost",     "Garde — coût d'un coup de lame bloqué",            0,    200,  1 },
    { "GuardConfig",   "techCost",      "Garde — coût d'une Triple Entaille bloquée",       0,    200,  1 },
    { "GuardConfig",   "regen",         "Garde — régénération (points/s)",                  0,    100,  0.5 },
    { "GuardConfig",   "delay",         "Garde — délai avant régénération (s)",             0,    10,   0.1 },
    { "GuardConfig",   "breakTime",     "Garde — durée du brise-garde (s)",                 0,    10,   0.1 },
    { "GuardConfig",   "perfectWindow", "Garde — fenêtre de parade parfaite (s)",           0,    2,    0.05 },
    { "GuardConfig",   "perfectCooldown","Garde — délai entre deux parades parfaites (s)",  0,    5,    0.1 },
    { "GuardConfig",   "perfectStun",   "Garde — étourdissement infligé par la parade (s)", 0,    3,    0.1 },
    -- Le style a deux lames (Kenjutsu Expert) : ses tables naissent dans
    -- sh_expert_style.lua (voir K.DeclarerEquilibrageTardif).
    -- Le M1 a deux lames : un multiplicateur par contact, applique aux degats
    -- de la lame (palier T1-T4 compris), puis ce qui le fait bouger.
    { "ExpertM1Config", "coup1",   "M1 expert — coup 1 : multiplicateur de dégâts",             0, 5, 0.05 },
    { "ExpertM1Config", "coup2",   "M1 expert — coup 2 : multiplicateur de dégâts",             0, 5, 0.05 },
    { "ExpertM1Config", "coup3_1", "M1 expert — coup 3, contact 1 : multiplicateur de dégâts",  0, 5, 0.05 },
    { "ExpertM1Config", "coup3_2", "M1 expert — coup 3, contact 2 : multiplicateur de dégâts",  0, 5, 0.05 },
    { "ExpertM1Config", "coup3_3", "M1 expert — coup 3, contact 3 : multiplicateur de dégâts",  0, 5, 0.05 },
    { "ExpertM1Config", "coup3_4", "M1 expert — coup 3, contact 4 : multiplicateur de dégâts",  0, 5, 0.05 },
    { "ExpertM1Config", "coup3_5", "M1 expert — coup 3, contact 5 : multiplicateur de dégâts",  0, 5, 0.05 },
    { "ExpertM1Config", "coup3_6", "M1 expert — coup 3, contact 6 : multiplicateur de dégâts",  0, 5, 0.05 },
    { "ExpertM1Config", "coup4",   "M1 expert — coup 4 (finisseur) : multiplicateur de dégâts", 0, 5, 0.05 },
    { "ExpertM1Config", "etourdissement",      "M1 expert — étourdissement d'un contact (s)",           0, 1,   0.05 },
    { "ExpertM1Config", "etourdissementFinal", "M1 expert — étourdissement du finisseur (s)",           0, 1,   0.05 },
    { "ExpertM1Config", "elevation",    "M1 expert — hauteur de l'élévation au coup 3 (HU, 0 = aucune)",        0, 120, 1 },
    { "ExpertM1Config", "poussee",      "M1 expert — vitesse de la cible poussée au coup 3 (HU/s)",             0, 400, 5 },
    { "ExpertM1Config", "ruee",         "M1 expert — vitesse de la ruée du coup 3 (HU/s, 0 = sur place)",       0, 400, 5 },
    { "ExpertM1Config", "marche",       "M1 expert — vitesse de marche pendant l'enchaînement (HU/s, 0 = libre)", 0, 400, 5 },
    { "ExpertM1Config", "recuperation", "M1 expert — récupération après un finisseur qui touche (s)",          0, 1.5, 0.05 },
    { "ExpertM1Config", "reculFinal",   "M1 expert — recul de la cible au finisseur (HU/s)",                    0, 400, 5 },
}

-- ── CHAQUE VALEUR, NIVEAU PAR NIVEAU ───────────────────────────────────────
--
--  Les valeurs Classic etaient globales : un niveau 1 et un niveau 3
--  frappaient pareil, seuls le cout et le cooldown progressaient. Les
--  equilibreurs reglaient alors les champs de l'arbre (« Degats Final »,
--  « Degats/Tick »…), qui sont ceux de l'ANCIENNE version et n'agissent plus.
--
--  Desormais CHAQUE champ d'une technique existe aussi par niveau, sous
--  `ken_classic_<technique>_<champ>_lvN`. La valeur globale reste le defaut de
--  chaque niveau : tant qu'un niveau n'est pas regle, il prend la globale, et
--  tant que la globale n'est pas reglee, il prend celle du code. Rien ne bouge
--  sans qu'on le demande.
--
--  La garde n'a pas de niveau : elle appartient au style, pas a une technique.
local TECHNIQUE = {
    GeninConfig   = "kenjutsu_01",
    FauconConfig  = "kenjutsu_02",
    RueeConfig    = "kenjutsu_03",
    ZoneConfig    = "kenjutsu_04",
    TombeauConfig = "kenjutsu_05",
}

--  LE NOM DU CHAMP DANS L'ARBRE. Le panneau range une valeur dans la fiche
--  d'une technique parce qu'elle vit dans `KENJUTSU_TREE[id].levels[n]` : c'est
--  comme ca que « Degats » apparait sous Double Entaille. On donne donc a
--  chaque champ Classic un nom d'arbre, en evitant ceux que l'ancienne version
--  utilise deja (`range`, `damage` du Tombeau, `damage_final`…).
local NOM_ARBRE = {
    GeninConfig   = { slashes="slashes", speed="slash_speed", width="slash_width", height="slash_height" },
    FauconConfig  = { damage="damage", radius="impact_radius", height="jump_height", aimTime="aim_time", range="dive_range",
                      diveSpeed="dive_speed", rise="rise_time", recovery="recovery" },
    RueeConfig    = { range="x_range", speed="x_speed", width="x_width", height="x_height",
                      radius="blast_radius", windup="windup", castDuration="cast_duration" },
    ZoneConfig    = { damage="damage", radius="zone_radius", maxTargets="zone_targets", rounds="hits_per_target",
                      windup="windup", recovery="recovery", maxHeight="max_height",
                      contactRange="contact_range", maxDuration="max_duration" },
    TombeauConfig = { launchDamage="launch_damage", slamDamage="slam_damage", impactDamage="impact_damage",
                      impactRadius="impact_radius", range="grab_range", height="lift_height",
                      throwRange="throw_range", throwSpeed="throw_speed", lift="lift_time",
                      fall="fall_time", recovery="recovery", maxDuration="max_duration" },
}

local function Niveaux(id)
    local row = KENJUTSU_TREE and KENJUTSU_TREE[id]
    return (row and tonumber(row.max_level)) or 3
end

-- Ce que le Classic lit VRAIMENT dans l'arbre. Tout le reste y est un reste de
-- l'ancienne version (elle ne sert plus qu'a une technique copiee au Sharingan,
-- sans lame en main) : on ne le retire pas, on le DIT dans le libelle, pour que
-- personne ne perde une soiree a regler un champ mort.
local CHAMPS_ARBRE_LUS = {
    kenjutsu_01 = { stamina_cost = true, cooldown = true, damage = true },
    kenjutsu_02 = { stamina_cost = true, cooldown = true },
    kenjutsu_03 = { stamina_cost = true, cooldown = true, damage = true },
    kenjutsu_04 = { stamina_cost = true, cooldown = true },
    kenjutsu_05 = { stamina_cost = true, cooldown = true },
}
local MENTION_MORTE = " [ancienne version — sans effet sur le kenjutsu actuel]"

local function Cle(tbl, champ)
    local tech = string.lower((string.gsub(tbl, "Config$", "")))
    return CAT .. "_" .. tech .. "_" .. champ
end

--- Les valeurs du code, relevees avant toute surcharge : c'est ce que le
--- bouton « réinitialiser » du site remet.
local ORIGINE = {}

--- Declare au registre chaque valeur de style dont la table existe et qui
--- n'est pas encore connue. Rend le nombre de valeurs nouvellement declarees.
local function DeclarerLignes()
    local n = 0
    for _, row in ipairs(CHAMPS) do
        local tbl, champ, libelle, mini, maxi, pas = unpack(row)
        local t = K[tbl]
        local defaut = t and tonumber(t[champ])
        if defaut and not TECHNIQUE[tbl] then
            local cle = Cle(tbl, champ)
            if ORIGINE[cle] == nil then
                ORIGINE[cle] = defaut
                n = n + 1
                if not ARK_EQ.Definitions[cle] then
                    ARK_EQ.Definitions[cle] = { defaut, CAT, libelle, mini, maxi, pas }
                end
            end
        end
    end
    return n
end

function K.DeclarerEquilibrage()
    if not ARK_EQ or not ARK_EQ.Definitions or not ARK_EQ.Categories then return false end
    if K.__equilibrageDeclare then return true end

    local trouve = false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == CAT then trouve = true break end
    end
    if not trouve then
        table.insert(ARK_EQ.Categories, {
            id = CAT, name = "Kenjutsu Classic",
            icon = "icon16/sword.png", color = Color(220, 120, 80),
        })
    end

    -- UNE VALEUR, UN SEUL ENDROIT. Les valeurs des cinq techniques vivent
    -- desormais dans la fiche de LEUR technique, niveau par niveau (semees
    -- dans l'arbre, voir K.SemerDansArbre). Elles ne sont donc plus declarees
    -- ici : une carte « kenjutsu_05 » a cote de « Tombeau du Sabre », avec les
    -- memes reglages en double, ne servait qu'a perdre l'equilibreur.
    -- Ne reste ici que la garde : elle appartient au style, pas a une
    -- technique, et n'a pas de niveau.
    DeclarerLignes()
    -- UNE CLE POUR TOUTES LES TECHNIQUES : faut-il etre au sol pour les lancer ?
    -- 0 (defaut) = non, elles partent aussi en sautant ou en tombant ; 1 = la
    -- regle d'avant le 18 novembre 2026. Lue a chaque lancement
    -- (K.AuSolExige, sh_classic.lua) : rien a recopier. Elle vit avec les
    -- techniques (Kenjutsu Tech), pas avec la garde et le style.
    if not ARK_EQ.Definitions[CLE_AU_SOL] then
        ARK_EQ.Definitions[CLE_AU_SOL] = { 0, CAT_TECH,
            "Toutes les techniques — au sol seulement (1 = il faut être au sol, 0 = aussi en l'air)", 0, 1, 1 }
    end
    if ARK_EQ.RegisterStaticGroup then ARK_EQ.RegisterStaticGroup(CAT_TECH, "Kenjutsu (Tech)") end
    -- Les valeurs par niveau ne sont pas declarees ici : elles sont SEMEES
    -- dans les niveaux de l'arbre (voir K.SemerDansArbre), et c'est le
    -- systeme d'equilibrage qui les publie comme celles du cout ou du
    -- cooldown — dans la fiche de la technique, au bon niveau.
    if ARK_EQ.RegisterStaticGroup then ARK_EQ.RegisterStaticGroup(CAT, "Kenjutsu Classic") end
    K.__equilibrageDeclare = true
    return true
end

--- LE STYLE A DEUX LAMES SE DECLARE APRES COUP. Ses tables (garde experte, M1
--- expert) naissent dans sh_expert_style.lua, charge apres ce fichier : la
--- premiere declaration ne les voyait pas. Rappelee par lui, cette fonction
--- declare les valeurs encore absentes sans toucher aux autres, et les
--- rattache au groupe du site.
function K.DeclarerEquilibrageTardif()
    if not K.DeclarerEquilibrage() then return 0 end
    local n = DeclarerLignes()
    if n > 0 and ARK_EQ.RegisterStaticGroup then ARK_EQ.RegisterStaticGroup(CAT, "Kenjutsu Classic") end
    return n
end

--- Les champs de l'arbre que le Classic ne lit plus portent la mention dans
--- leur libelle. On ne touche ni a leur valeur, ni a l'ancienne version.
function K.MarquerChampsMorts()
    if not ARK_EQ or not ARK_EQ.Definitions or not KENJUTSU_TREE then return 0 end
    local n = 0
    for id, lus in pairs(CHAMPS_ARBRE_LUS) do
        local row = KENJUTSU_TREE[id]
        local niveaux = row and row.max_level or 0
        for champ in pairs((row and row.levels and row.levels[1]) or {}) do
            if not lus[champ] and champ ~= "description" then
                for lvl = 1, niveaux do
                    local def = ARK_EQ.Definitions[id .. "_" .. champ .. "_lv" .. lvl]
                    if def and isstring(def[3]) and not def[3]:find(MENTION_MORTE, 1, true) then
                        def[3] = def[3] .. MENTION_MORTE
                        n = n + 1
                    end
                end
            end
        end
    end
    return n
end

--- SEME LES VALEURS CLASSIC DANS LES NIVEAUX DE L'ARBRE.
---
--- Chaque champ prend, dans l'ordre : ce qu'un niveau avait deja, la valeur
--- reglee sur l'ancienne cle `ken_classic_..._lvN` (pour ne rien perdre de ce
--- qui a ete equilibre avant), la valeur de reference du site, puis celle du
--- code. Rien n'est ecrase : un niveau deja rempli garde sa valeur.
function K.SemerDansArbre()
    if not KENJUTSU_TREE then return 0 end
    local n = 0
    for _, row in ipairs(CHAMPS) do
        local tbl, champ = row[1], row[2]
        local id = TECHNIQUE[tbl]
        local nom = id and NOM_ARBRE[tbl] and NOM_ARBRE[tbl][champ]
        local techData = id and KENJUTSU_TREE[id]
        local base = K[tbl] and tonumber(K[tbl][champ])
        if nom and techData and techData.levels and base then
            for lvl = 1, Niveaux(id) do
                local niveau = techData.levels[lvl]
                if niveau and niveau[nom] == nil then
                    local ancienne = ARK_E and (tonumber(ARK_E(Cle(tbl, champ) .. "_lv" .. lvl))
                                             or tonumber(ARK_E(Cle(tbl, champ))))
                    niveau[nom] = ancienne or base
                    n = n + 1
                end
            end
        end
    end
    return n
end

--- Les libelles du panneau. Sans ca, l'equilibreur lit « slam_damage ».
function K.LibellerChamps()
    if not ARK_EQ or not ARK_EQ.Definitions or not KENJUTSU_TREE then return 0 end
    local n = 0
    for _, row in ipairs(CHAMPS) do
        local tbl, champ, libelle, mini, maxi, pas = unpack(row)
        local id = TECHNIQUE[tbl]
        local nom = id and NOM_ARBRE[tbl] and NOM_ARBRE[tbl][champ]
        if nom then
            local techName = (KENJUTSU_TREE[id] and KENJUTSU_TREE[id].name) or id
            local court = libelle:match("—%s*(.+)$") or libelle
            for lvl = 1, Niveaux(id) do
                local def = ARK_EQ.Definitions[id .. "_" .. nom .. "_lv" .. lvl]
                if def then
                    def[3] = string.format("%s Niv.%d — %s", techName, lvl, court)
                    def[4], def[5], def[6] = mini, maxi, pas
                    n = n + 1
                end
            end
        end
    end
    return n
end

--- La valeur du niveau pour ce champ : celle de l'arbre si elle y est, sinon
--- la valeur vivante (reglee globalement sur le site, ou celle du code).
function K.ValeurNiveau(tbl, champ, niveau)
    local base = K[tbl] and tonumber(K[tbl][champ])
    local id = TECHNIQUE[tbl]
    local nom = id and NOM_ARBRE[tbl] and NOM_ARBRE[tbl][champ]
    local row = nom and KENJUTSU_TREE and KENJUTSU_TREE[id]
    local lvlData = row and row.levels and row.levels[tonumber(niveau) or 1]
    local v = lvlData and tonumber(lvlData[nom])
    return v or base
end

--- Applique a la configuration d'un lancer toutes les valeurs du niveau du
--- joueur. Appele sur la copie, jamais sur la table vivante.
function K.AppliquerNiveau(id, config, niveau)
    if not config or not id then return config end
    for _, row in ipairs(CHAMPS) do
        local tbl, champ = row[1], row[2]
        if TECHNIQUE[tbl] == id then
            local v = K.ValeurNiveau(tbl, champ, niveau)
            if v ~= nil then config[champ] = v end
        end
    end
    return config
end

--- Reecrit chaque champ dans sa table vivante : la valeur du site si elle
--- existe, celle du code sinon.
--- Les gestes sont montes une fois pour toutes avec leur cadence : changer la
--- vitesse demande de les remonter, sinon le reglage ne se voit qu'au prochain
--- redemarrage.
function K.RemonterGestes()
    if K.RegisterTechniqueClips then K.RegisterTechniqueClips() end
    if K.RegisterCombos then K.RegisterCombos() end
end

function K.AppliquerEquilibrage()
    if not K.DeclarerEquilibrage() then return 0 end
    local n = 0
    local vitesseChangee = false
    for _, row in ipairs(CHAMPS) do
        local tbl, champ = row[1], row[2]
        local t = K[tbl]
        local cle = Cle(tbl, champ)
        if t and ORIGINE[cle] ~= nil then
            local v = ARK_E and tonumber(ARK_E(cle))
            if v == nil then v = ORIGINE[cle] end
            if t[champ] ~= v then
                t[champ] = v n = n + 1
                if tbl == "StyleConfig" then vitesseChangee = true end
            end
        end
    end
    if vitesseChangee then K.RemonterGestes() end
    return n
end

K.AppliquerEquilibrage()
K.SemerDansArbre()

if SERVER then
    -- LE PANNEAU REECRIT LES LIBELLES APRES NOUS. `ARK_EQ.EnsureRegistered`
    -- repasse sur chaque champ d'arbre et refait sa description a partir de sa
    -- propre table de noms : nos champs y sortaient en brut, « slam_damage »,
    -- « slashes » (17 septembre 2026). On se replace donc juste apres lui,
    -- chaque fois qu'il tourne — y compris pendant l'export du panneau.
    function K.EnroberEnsure()
        if not ARK_EQ or not ARK_EQ.EnsureRegistered or K.__enrobeEnsure then return false end
        local origine = ARK_EQ.EnsureRegistered
        ARK_EQ.EnsureRegistered = function(...)
            local a, b, c = origine(...)
            K.SemerDansArbre();K.MarquerChampsMorts();K.LibellerChamps()
            return a, b, c
        end
        K.__enrobeEnsure = true
        return true
    end
    K.EnroberEnsure()

    hook.Add("InitPostEntity", "ArkaiaKenClassicEquilibrage", function()
        K.EnroberEnsure()
        K.SemerDansArbre()
        timer.Simple(4, function()
            K.AppliquerEquilibrage();K.SemerDansArbre();K.MarquerChampsMorts();K.LibellerChamps()
        end)
    end)
    hook.Add("ARK_EQ_ServerValueChanged", "ArkaiaKenClassicEquilibrage", function(cle)
        if isstring(cle) and cle:sub(1, #CAT + 1) == CAT .. "_" then K.AppliquerEquilibrage() end
    end)
    -- 18/11 : un ecouteur de crochet ne rend rien. K.AppliquerEquilibrage rend
    -- un nombre : branchee telle quelle, elle arretait hook.Run, et les
    -- ecouteurs passes apres elle (dont la synchro des reglages vers les
    -- clients, ARK_EQ_SyncOnReload) ne tournaient plus.
    hook.Add("ARK_BalanceReloaded", "ArkaiaKenClassicEquilibrage", function() K.AppliquerEquilibrage() end)
    hook.Add("ARK_EQ_Refreshed", "ArkaiaKenClassicEquilibrage", function()
        K.AppliquerEquilibrage();K.MarquerChampsMorts();K.LibellerChamps()
    end)
else
    -- Le client a besoin des memes nombres : la previsualisation de l'anneau
    -- du Faucon (rayon) et la jauge de garde se dessinent chez lui.
    hook.Add("ARK_EQ_ValuesSynced", "ArkaiaKenClassicEquilibrage", function() K.AppliquerEquilibrage() end)
end

