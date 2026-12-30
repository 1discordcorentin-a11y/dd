-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/sh_ark_toshi_equilibrage.lua
-- ───────────────────────────────────────────────────────────────
-- Ark_Toshi : valeurs d'équilibrage publiées au panneau (ARK_EQ)
--
-- Les nombres du combat (dégâts, rythme du combo, endurance, garde,
-- parade, brise-garde, dash) restent écrits dans leurs tables de réglage
-- (sh_ark_toshi_config.lua, sh_ark_toshi_combat.lua) : c'est leur valeur
-- d'origine, celle que le bouton « réinitialiser » du site remet. Ce
-- fichier les déclare dans une catégorie du panneau, puis recopie dans
-- les tables ce que le panneau a réglé (serveur et clients : la jauge de
-- garde et l'endurance se lisent des deux côtés).
--
-- Les dégâts coup par coup des chorégraphies (sh_ark_toshi_donnees.lua)
-- sont des données d'animation : ils se règlent ici par style, en
-- multiplicateur (DEGATS_STYLE).
-- ───────────────────────────────────────────────────────────────

local C = Ark_Toshi.Config
local K = Ark_Toshi.Combat
local CAT = "ark_toshi"

C.DEGATS_STYLE = C.DEGATS_STYLE or {Katana = 1, Taijutsu = 1}
-- 12/12/2026 : M1 du Bukijutsu (style de l'addon ark_bukijutsu, charge apres ce fichier)
C.DEGATS_STYLE.Bukijutsu = C.DEGATS_STYLE.Bukijutsu or 1
-- 21/11 : Kenjutsu Expert dans le nouveau système (Ark_Toshi.KenExpertNouveau). Élan de chaque coup du M1 à deux lames :
-- celui des coups au sol de la une lame (Katana_1_Ground_1, 2, 3 et 5 : 1 600, 900, 900, 1 000 cm/s sur 0,15 s ; en
-- l'air Katana_1_Air_* : 700). nouveau = 0 : le Kenjutsu Expert d'avant (marche bridée, ni élan ni prédiction).
C.KEN_EXPERT = C.KEN_EXPERT or {nouveau = 1, coup1 = 1600, coup2 = 900, coup3 = 900, coup4 = 1000, air = 700, duree = 0.15}
-- 22/11 : Juken parfait (Hyuga) dans le nouveau système (Ark_Toshi.JukenNouveau). Élan de chaque coup de son combo :
-- celui des poings par défaut (C.ELAN_POINGS : 1 500 cm/s au sol, 700 en l'air, 0,2 s). nouveau = 0 : le Juken d'avant
-- (gelé pendant tout le combo, ni élan ni prédiction).
C.JUKEN = C.JUKEN or {nouveau = 1, force = 1500, air = 700, duree = 0.2}

-- {table, chemin, champ, libellé, mini, maxi, pas}
local CHAMPS = {
    {C, "", "DEGATS", "Dégâts de tous les coups (multiplicateur)", 0, 5, 0.05},
    {C.DEGATS_STYLE, "style", "Katana", "Dégâts du kenjutsu à une lame (multiplicateur)", 0, 5, 0.05},
    {C.DEGATS_STYLE, "style", "Taijutsu", "Dégâts du taijutsu expert (multiplicateur)", 0, 5, 0.05},
    {C.DEGATS_STYLE, "style", "Bukijutsu", "Dégâts du M1 du Bukijutsu (multiplicateur)", 0, 5, 0.05},
    {C, "", "FENETRE_COMBO", "Combo : temps sans frapper avant de repartir au coup 1 (s)", 0.3, 5, 0.1},
    {C, "", "DELAI_MIN", "Combo : délai minimal entre deux coups (s)", 0.05, 2, 0.01},
    {C, "", "RECHARGE_APRES_FINISHER", "Pause après un combo complet : une lame (s)", 0, 3, 0.05},
    {C.PAUSE_COMBO, "pause_combo", "taijutsu", "Pause après un combo complet : taijutsu expert (s)", 0, 3, 0.05},
    {C.PAUSE_COMBO, "pause_combo", "expert", "Pause après un combo complet : Kenjutsu Expert (s)", 0, 3, 0.05},
    {C.PAUSE_COMBO, "pause_combo", "poings", "Pause après un combo complet : poings, combo de classe (s)", 0, 3, 0.05},
    {C.ENDURANCE, "endurance", "max", "Endurance : réserve", 10, 500, 5},
    {C.ENDURANCE, "endurance", "cout", "Endurance : coût d'un coup", 0, 50, 1},
    {C.ENDURANCE, "endurance", "delai", "Endurance : attente avant la récupération (s)", 0, 10, 0.25},
    {C.ENDURANCE, "endurance", "regen", "Endurance : points rendus par palier", 0, 200, 5},
    {C.ENDURANCE, "endurance", "pas", "Endurance : durée d'un palier de récupération (s)", 0.1, 3, 0.05},
    {K.CFG.PARADE, "parade", "fenetre", "Parade : fenêtre après le clic (s)", 0.05, 1, 0.01},
    {K.CFG.PARADE, "parade", "recharge", "Parade : délai entre deux essais (s)", 0, 5, 0.05},
    {K.CFG.PARADE, "parade", "parfaite", "Garde parfaite : fenêtre après avoir levé la garde (s)", 0, 3, 0.05},
    {K.CFG.PARADE, "parade", "parfaite_repos", "Garde parfaite : garde baissée minimale avant une nouvelle fenêtre (s)", 0, 2, 0.05},
    {K.CFG.PARADE, "parade", "parfaite_immobile", "Garde parfaite : immobile pendant la fenêtre (1 = oui, 0 = libre)", 0, 1, 1},
    -- 22/11 : F = une parade parfaite ; fenêtre finie sans coup paré = étourdi (K.CFG.PARADE.malus). Jauge de garde retirée.
    {K.CFG.PARADE, "parade", "malus", "Parade ratée (F au mauvais moment) : étourdissement (s ; 0 = aucun malus)", 0, 5, 0.05},
    -- 22/11 : une parade parfaite réussie se ferme au premier coup paré, pour répliquer aussitôt
    {K.CFG.PARADE, "parade", "fin_au_contact", "Parade réussie : se ferme au premier coup paré (1 = oui, 0 = la fenêtre court jusqu'au bout)", 0, 1, 1},
    {K.CFG.PARADE, "parade", "tolerance", "Parade fermée au contact : coups simultanés encore parés après le premier (s ; 0 = aucun)", 0, 0.5, 0.01},
    {K.CFG.PARADE, "parade", "latence_max", "Parade fermée au contact : attente maximale de la latence du pareur (s ; 0 = aucune)", 0, 0.5, 0.01},
    {K.CFG.PARADE, "parade", "stun", "Parade : étourdissement de l'attaquant au sol (s)", 0, 5, 0.05},
    {K.CFG.PARADE, "parade", "air_stun", "Parade : étourdissement de l'attaquant en l'air (s)", 0, 5, 0.05},
    {K.CFG.BRISE_GARDE, "brise", "degats", "Brise-garde : dégâts sur une cible sans garde", 0, 500, 1},
    {K.CFG.BRISE_GARDE, "brise", "recharge", "Brise-garde : recharge (s)", 0, 60, 0.5},
    {K.CFG.BRISE_GARDE, "brise", "endurance", "Brise-garde : coût (en coups normaux)", 0, 10, 0.5},
    {K.CFG.BRISE_GARDE, "brise", "portee", "Brise-garde : portée devant soi (u)", 20, 300, 5},
    {K.CFG.BRISE_GARDE, "brise", "angle", "Brise-garde : demi-angle du cône (°)", 5, 180, 5},
    {K.CFG.BRISE_GARDE, "brise", "etourdissement", "Brise-garde : étourdissement de celui dont la garde casse (s)", 0, 3, 0.05},
    {C.DASH_TAIJUTSU, "dash_taijutsu", "portee", "Dash du taijutsu expert : portée (multiplicateur du dash du serveur)", 0.5, 4, 0.05},
    {K.CFG.DASH, "dash", "recharge", "Dash de la couche commune : recharge par direction (s)", 0, 60, 0.5},
    {K.CFG.DASH, "dash", "ecart", "Dash de la couche commune : délai entre deux dashs (s)", 0, 5, 0.05},
    -- ── marche en garde / course (21/11, C.MARCHE_GARDE) ──
    -- Taijutsu expert et poings : marche en garde du combat de base (pas de côté), Shift = course en garde, double Shift =
    -- course de chakra du serveur. La course en garde va à la vitesse de course du joueur : pas de clé de vitesse à part.
    {C.MARCHE_GARDE, "marche_garde", "actif", "Taijutsu expert et poings : marche et course en garde du combat de base (0 = ancienne marche et course rapide)", 0, 1, 1},
    -- ── déplacements en garde (22/11, C.DEPLACEMENTS_GARDE) ──
    -- Marche et Shift dans la garde de repos du style (haut du corps), jambes qui marchent ou courent, face à la visée ;
    -- double Shift = course de chakra du serveur. Chaque interrupteur à 0 rend le comportement du 21/11.
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "taijutsu", "Taijutsu expert : marche et Shift dans sa garde de repos (0 = marche du combat de base)", 0, 1, 1},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "ken_expert", "Kenjutsu Expert : marche et Shift dans sa garde à deux lames (0 = ses pas d'avant)", 0, 1, 1},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "vcourse", "Déplacements en garde : vitesse à partir de laquelle les jambes courent (u/s)", 100, 600, 5},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "cadence_marche", "Déplacements en garde : cadence maximale des jambes en marche (x vitesse du pas)", 1, 3, 0.05},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "cadence_course", "Déplacements en garde : cadence maximale des jambes en course (x vitesse du pas)", 1, 3, 0.05},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "miroir_gauche", "Déplacements en garde : à gauche, le miroir exact de la droite (jambes et garde ; 0 = sans miroir)", 0, 1, 1},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "torsion_max", "Déplacements en garde : torsion maximale jambes / garde, au-delà les jambes tournent (°, 0 = jamais)", 0, 180, 1},
    {C.DEPLACEMENTS_GARDE, "deplacements_garde", "jambes_max", "Déplacements en garde : rotation maximale des jambes pour borner la torsion (°)", 0, 90, 1},
    -- ── marche fluide (23/11, C.MARCHE_FLUIDE) ──
    -- Une seule animation par changement de direction ou d'allure, une seule transition à l'arrêt, un fondu à la fois.
    {C.MARCHE_FLUIDE, "marche_fluide", "actif", "Marche fluide : 1 = une animation par changement (0 = allure lue à chaque image, fondus du moteur)", 0, 1, 1},
    {C.MARCHE_FLUIDE, "marche_fluide", "angle", "Marche fluide : marge des 8 directions avant de changer de pas (°)", 0, 22, 1},
    {C.MARCHE_FLUIDE, "marche_fluide", "vitesse", "Marche fluide : marge des seuils arrêt / marche / course (u/s)", 0, 100, 1},
    {C.MARCHE_FLUIDE, "marche_fluide", "tenue", "Marche fluide : temps pendant lequel une nouvelle allure doit être voulue avant d'être jouée (s)", 0, 0.5, 0.01},
    {C.MARCHE_FLUIDE, "marche_fluide", "fondu", "Marche fluide : durée des fondus de la marche, de la course et de l'arrêt (s, 0 = ceux du style)", 0, 0.5, 0.01},
    {C.MARCHE_FLUIDE, "marche_fluide", "freinage", "Marche fluide : freinage au-delà duquel l'allure ne redescend pas avant l'arrêt (u/s²)", 100, 5000, 50},
    {C.MARCHE_FLUIDE, "marche_fluide", "tenue_arret", "Marche fluide : temps d'arrêt voulu avant la garde de repos (s ; jambes figées en plein pas sinon)", 0, 0.5, 0.01},
    -- 18/11 : gels du coup, retirés (0) ; chaque clé en remet un (sh_ark_toshi_config.lua, C.GEL)
    {C.GEL, "gel", "impact_attaquant", "Gel à l'impact : attaquant arrêté et figé (s, 0 = aucun)", 0, 0.5, 0.01},
    {C.GEL, "gel", "impact_victime", "Gel à l'impact : réaction de la victime figée (s, 0 = aucun)", 0, 0.5, 0.01},
    {C.GEL, "gel", "coup_poings", "Gel des poings d'avant (toshi_poings_nouveau = 0) : immobile pendant le coup (s, 0 = libre ; avant 0,48)", 0, 1, 0.01},
    -- 18/11 : prédiction du coup du joueur local (C.PREDICTION)
    {C.PREDICTION, "prediction", "actif", "Prédiction du coup local : 1 = le geste part au clic, 0 = attend le serveur", 0, 1, 1},
    {C.PREDICTION, "prediction", "recalage", "Prédiction : écart avec le serveur avant recalage du geste (s)", 0.02, 1, 0.01},
    {C.PREDICTION, "prediction", "attente", "Prédiction : marge après l'aller-retour avant de couper un coup refusé (s)", 0.05, 1, 0.01},
    -- 18/11 : le perso suit la caméra en frappant, plus de saccades en se déplaçant
    {C.PREDICTION, "prediction", "elan", "Prédiction : l'élan du coup part aussi au clic (1 = oui, 0 = attend le serveur)", 0, 1, 1},
    {C.PREDICTION, "prediction", "rattrapage", "Prédiction : recalage sans saut, écart de vitesse maximal du geste (0 = saut net)", 0, 0.9, 0.05},
    {C, "", "ROTATION_COUP", "Rotation du corps pendant un coup (°/s, 0 = suit la visée sans limite)", 0, 3600, 30},
    {C, "", "ROTATION_COUP_ELAN", "Rotation du corps pendant l'élan d'un coup : écart maximal à sa direction (°, 180 = libre)", 0, 180, 5},
    -- 21/11 : élan des poings du nouveau combat (C.ELAN_POINGS), celui du taijutsu expert par défaut
    {C.ELAN_POINGS, "elan_poings", "force", "Poings : élan au départ du coup, au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.ELAN_POINGS, "elan_poings", "air", "Poings : élan au départ du coup, en l'air (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.ELAN_POINGS, "elan_poings", "duree", "Poings : durée de l'élan (s)", 0.05, 1, 0.01},
    -- Kenjutsu Expert (21/11) : le nouveau système sur le M1 à deux lames (C.KEN_EXPERT, Ark_Toshi.KenExpertNouveau)
    {C.KEN_EXPERT, "ken_expert", "nouveau", "Kenjutsu Expert : nouveau système (élan, prédiction, rotation ; 0 = Kenjutsu Expert d'avant)", 0, 1, 1},
    {C.KEN_EXPERT, "ken_expert", "coup1", "Kenjutsu Expert : élan du coup 1, au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.KEN_EXPERT, "ken_expert", "coup2", "Kenjutsu Expert : élan du coup 2, au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.KEN_EXPERT, "ken_expert", "coup3", "Kenjutsu Expert : élan du coup 3, au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.KEN_EXPERT, "ken_expert", "coup4", "Kenjutsu Expert : élan du coup 4 (finisseur), au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.KEN_EXPERT, "ken_expert", "air", "Kenjutsu Expert : élan d'un coup en l'air (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.KEN_EXPERT, "ken_expert", "duree", "Kenjutsu Expert : durée de l'élan (s)", 0.05, 1, 0.01},
    -- Juken parfait (22/11) : le nouveau système sur le combo du Hyuga (C.JUKEN, Ark_Toshi.JukenNouveau)
    {C.JUKEN, "juken", "nouveau", "Juken parfait : nouveau système (plus de gel, élan à chaque coup, prédiction, rotation ; 0 = Juken d'avant)", 0, 1, 1},
    {C.JUKEN, "juken", "force", "Juken parfait : élan de chaque coup, au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.JUKEN, "juken", "air", "Juken parfait : élan de chaque coup, en l'air (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.JUKEN, "juken", "duree", "Juken parfait : durée de l'élan (s)", 0.05, 1, 0.01},
    -- objets de combat (flûte, éventail, bulle, gunbai, Fuma) : parade F et nouveau PvP sur leurs coups (C.OBJETS)
    {C.OBJETS, "objets", "nouveau", "Objets de combat : nouveau système (parade F, élan, prédiction, rotation ; 0 = objets d'avant)", 0, 1, 1},
    {C.OBJETS, "objets", "force", "Objets de combat : élan d'un coup, au sol (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.OBJETS, "objets", "air", "Objets de combat : élan d'un coup, en l'air (cm/s, 0 = aucun)", 0, 4000, 50},
    {C.OBJETS, "objets", "duree", "Objets de combat : durée de l'élan (s)", 0.05, 1, 0.01},
    {C, "", "ELAN_GARDE_MARCHE", "Élan d'un coup : la marche de côté continue, la fin d'élan ne freine pas la marche (1 = oui)", 0, 1, 1},
    {C, "", "FONDU_ATTACHE", "Fondus du corps du proxy attachés au perso (1 = oui, 0 = figés dans le monde)", 0, 1, 1},
    -- 18/11 : vitesse des coups par style (C.VITESSE_COUPS), geste et fenêtres ensemble
    {C.VITESSE_COUPS, "vitesse_coups", "lame", "Vitesse des coups : une lame (multiplicateur)", 0.5, 2, 0.05},
    {C.VITESSE_COUPS, "vitesse_coups", "expert", "Vitesse des coups : Kenjutsu Expert, M1 à deux lames (multiplicateur)", 0.5, 2, 0.05},
    {C.VITESSE_COUPS, "vitesse_coups", "taijutsu_expert", "Vitesse des coups : taijutsu expert (multiplicateur)", 0.5, 2, 0.05},
    {C.VITESSE_COUPS, "vitesse_coups", "poings", "Vitesse des coups : poings, combo de classe (multiplicateur)", 0.5, 2, 0.05},
    -- ── retours 22/11 ──
    -- parade parfaite contre les poings et le Kenjutsu Expert (K.CFG.PARADE.attaquant_complet) : l'attaquant est arrêté,
    -- repoussé et joue l'étourdissement, comme un coup de lame paré ; recul commun à tous les modes
    {K.CFG.PARADE, "parade", "attaquant_complet", "Parade : poings et Kenjutsu Expert parés comme une lame (élan coupé, recul, anim d'étourdissement ; 0 = étourdis seulement, comme avant)", 0, 1, 1},
    {K.CFG.PARADE, "parade", "recul", "Parade : recul de l'attaquant paré au sol (cm/s)", 0, 2000, 10},
    {K.CFG.PARADE, "parade", "recul_duree", "Parade : durée du recul de l'attaquant paré (s)", 0.05, 3, 0.05},
    -- combos aériens : recul de la victime aux coups intermédiaires (C.RECUL_AIR), le dernier coup garde sa projection
    {C.RECUL_AIR, "recul_air", "actif", "Combos aériens : recul réduit aux coups intermédiaires (1 = oui, 0 = reculs d'avant, 800 cm/s)", 0, 1, 1},
    {C.RECUL_AIR, "recul_air", "taijutsu", "Combos aériens du taijutsu expert : recul de la victime aux coups 1 à 3 (cm/s ; avant 800)", 0, 2000, 10},
    {C.RECUL_AIR, "recul_air", "lame", "Combos aériens à une lame : recul de la victime aux coups 1 et 2 (cm/s ; avant 800)", 0, 2000, 10},
}

local function Cle(chemin, champ)
    if chemin == "" then return CAT .. "_" .. string.lower(champ) end
    return CAT .. "_" .. chemin .. "_" .. string.lower(champ)
end

-- valeurs du code, relevées avant toute surcharge
local ORIGINE = Ark_Toshi.EquilibrageOrigine or {}
Ark_Toshi.EquilibrageOrigine = ORIGINE
for _, l in ipairs(CHAMPS) do
    local cle = Cle(l[2], l[3])
    if ORIGINE[cle] == nil then ORIGINE[cle] = tonumber(l[1][l[3]]) end
end

local declare = false
local function Declarer()
    if declare then return true end
    if not ARK_EQ or not ARK_EQ.Definitions or not ARK_EQ.Categories then return false end
    local trouve = false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == CAT then trouve = true break end
    end
    if not trouve then
        table.insert(ARK_EQ.Categories, {id = CAT, name = "Combat Kenjutsu / Taijutsu expert",
                                         icon = "icon16/sword.png", color = Color(120, 200, 255)})
    end
    for _, l in ipairs(CHAMPS) do
        local cle = Cle(l[2], l[3])
        if ORIGINE[cle] ~= nil and not ARK_EQ.Definitions[cle] then
            ARK_EQ.Definitions[cle] = {ORIGINE[cle], CAT, l[4], l[5], l[6], l[7]}
        end
    end
    if ARK_EQ.RegisterStaticGroup then ARK_EQ.RegisterStaticGroup(CAT, "Combat Kenjutsu / Taijutsu expert") end
    declare = true
    return true
end

-- recopie dans les tables les valeurs du panneau (l'origine si rien n'est réglé)
function Ark_Toshi.AppliquerEquilibrage()
    if not Declarer() then return 0 end
    local n = 0
    for _, l in ipairs(CHAMPS) do
        local cle = Cle(l[2], l[3])
        local v = ARK_E and tonumber(ARK_E(cle))
        if v == nil then v = ORIGINE[cle] end
        if v ~= nil and l[1][l[3]] ~= v then
            l[1][l[3]] = v
            n = n + 1
        end
    end
    return n
end

Ark_Toshi.AppliquerEquilibrage()

local function EstANous(cle) return isstring(cle) and cle:sub(1, #CAT + 1) == CAT .. "_" end

-- 18/11 (toshi_actif coupé puis remis sans redémarrer, le client restait coupé jusqu'au redémarrage) : un écouteur de
-- crochet ne rend JAMAIS de valeur. Ark_Toshi.AppliquerEquilibrage rend le nombre de clés recopiées (0 compris) :
-- branchée telle quelle sur ARK_BalanceReloaded, elle ARRÊTAIT hook.Run (le premier retour non nil gagne, l'ordre des
-- écouteurs est celui de pairs()). Les écouteurs passés après elle ne tournaient plus, dont ARK_EQ_SyncOnReload : les
-- nouvelles valeurs (toshi_actif = 1) ne partaient jamais aux clients, et le blob gardé pour les connexions restait
-- l'ancien (toshi_actif = 0), d'où une reconnexion sans effet. Même chose côté client sur ARK_EQ_ValuesSynced.
local function Recopier() Ark_Toshi.AppliquerEquilibrage() end

if SERVER then
    hook.Add("InitPostEntity", "Ark_Toshi_Equilibrage", function()
        Declarer()
        timer.Simple(4, Recopier)
    end)
    hook.Add("ARK_EQ_ServerValueChanged", "Ark_Toshi_Equilibrage", function(cle)
        if EstANous(cle) then Ark_Toshi.AppliquerEquilibrage() end
    end)
    hook.Add("ARK_BalanceReloaded", "Ark_Toshi_Equilibrage", Recopier)
    hook.Add("ARK_EQ_Refreshed", "Ark_Toshi_Equilibrage", Recopier)
else
    hook.Add("ARK_EQ_ValuesSynced", "Ark_Toshi_Equilibrage", Recopier)
end

