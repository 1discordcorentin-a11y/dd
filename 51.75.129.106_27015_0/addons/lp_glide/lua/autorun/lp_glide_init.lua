-- oink.industries
-- lua source: addons/lp_glide/lua/autorun/lp_glide_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : intégration Glide (partagé)
    - catégorie « Liberty Paris » dans l'onglet Glide du menu Q ;
    - droit de faire apparaître un véhicule Glide depuis le menu Q réservé
      à la permission ULX « lp_glide_spawn » (superadmin par défaut).
      La concession remplacera ce mode d'obtention plus tard.
    v183 (07/11/2026) : Peugeot 5008 Police nationale retirée de nouveau (carrosserie invisible, abandonnée).
    v184 (09/11/2026) : Citroën Berlingo Police nationale (lp_gl_police_citroen_berlingo) et Renault Master 2020 CRS (lp_gl_crs_master_2020).
    v185 (09/11/2026) : Berlingo et Master 2020 : roues recentrées (mode « centre »), rampe du Berlingo retournée, conduite du Master 2020 = Master 2017.
    v186 (09/11/2026) : Berlingo police : caisse baissée de 4.
    v187 (09/11/2026) : Berlingo police : rampe à l'angle Photon d'origine, éclats recalculés en travers de la rampe.
    v188 (09/11/2026) : Peugeot 5008 Police nationale, version Workshop 2817399140 (skin 5) : carrosserie invisible, retirée en v189.
    v189 (09/11/2026) : 5008 retirée de la catégorie Police (modèle Azok30 abandonné).
    v190 (09/11/2026) : Master 2020 CRS : roues en mode « axe » (roues voilées en roulant).
    v191 (09/11/2026) : option ENT.LPWheelCentreBoite (centre de roue = milieu de sa boîte, pas la moyenne des sommets) ; activée sur le Master 2020 CRS.
    v192 (09/11/2026) : Master 2020 CRS en mode « pose » (rotation des roues par l'animation du modèle) ; message console si le paramètre manque.
    v193 (15/11/2026) : puissance de chaque véhicule de police / BAC / CRS / RAID calibrée sur les civils (lp_glide/sh_performances.lua,
                        boîte rapide) ; conduite 1.5.0 (sv_conduite.lua) : épure d'Ackermann, pneus plus rigides, plus de traces
                        de dérapage dans les virages ordinaires.
    v194 (15/11/2026) : conduite 1.5.1 (virage plus serré à vitesse modérée, pneus plus accrocheurs) ; accélération des
                        véhicules de police + 15 % (vitesses max inchangées).
    v195 (15/11/2026) : joueurs coincés contre un véhicule Glide (creux de la carrosserie, caisse posée sur eux) dégagés
                        automatiquement après 1 s (lp_glide/sv_deblocage.lua ; console : lp_glide_deblocage).
    v196 (15/11/2026) : aides en bas d'écran (portes du bus, véhicule DIR) placées au-dessus de la capsule lp_hud
                        (LPHud.BasY, lp_hud ≥ 2.3.12 ; sinon ancien emplacement).
    v198 (18/11/2026) : Skoda Octavia 2017 Police nationale (lp_gl_police_skoda_octavia), modèle converti par nos soins
    v199 (18/11/2026) : Skoda Octavia : tourne mieux à haute vitesse (sv_conduite : virage 2,1 → 2,7 g au-delà de 70 km/h)
    v197 (17/11/2026) : trottoirs : le dessous de la caisse physique (invisible) est relevé à LPGlide.GardeCaisse (13 u)
                        au-dessus du sol ; le bas des pare-chocs ne tape plus le bord du trottoir (sh_base_vehicule.lua).
    v200 (22/11/2026) : épaves des véhicules explosés (débris glide_gib) supprimées au bout de 10 min (sv_epaves.lua,
                        LPGlide.EpaveDuree) ; état : lp_glide_epaves.
    v201 (24/11/2026) : erreur client « base_glide/cl_lights.lua:138 ipairs nil » : véhicule sans LightSprites / Headlights
                        → tables vides et classe écrite une fois en console (cl_correctifs.lua).
    v202 (27/11/2026) : tous les véhicules : freins plus forts, virage plus serré à moyenne et haute vitesse, centre de
                        gravité plus bas (sv_conduite 1.6.0) ; supercars du pack natif (Aventador, Revuelto, R8) : catégorie
                        « hypercar » et boîte sur 5 rapports plus longs ; Urus : freins (sv_natifs.lua).
    v203 (06/12/2026) : sportives (Skyline R34, GT-R, 205 T16) et hypercars (Aventador, Revuelto, R8) : pneus moins raides
                        (sv_conduite 1.6.1, rigidité 0,25 / 0,26 → 0,17) : le véhicule ne vibre plus, ne crisse plus en
                        continu et ne glisse plus tout seul.
                        Même jour : même problème sur d'autres véhicules (Clio 4…) → rigidité plafonnée à 0,10 pour TOUS les
                        véhicules (sv_conduite 1.6.2, convar lp_glide_rigidite_max, réglable en direct).
    v204 (06/12/2026) : FPTL pompier (Renault Midlum Rytrak, Workshop 1996569349) : lp_gl_pompier_fptl, remplace le FA au garage.
    v205 (06/12/2026) : Audi RS6 Avant civile (JustMark, Workshop 2187445668 + DKAddons Base) : lp_gl_civil_audi_rs6, boîte
                        8 rapports, limiteur 250 km/h (sv_conduite 1.6.3, C.Limiteur), conduite calibrée au banc.
    v206 (06/12/2026) : Audi RS6 : roues « voilées » → centre de rotation pris sur la boîte de la jante (LPWheelCentreBoite).
    v207 (06/12/2026) : Lamborghini Urus (pack natif) refait : 8 rapports, couple plat de V8 biturbo, 40/60, freins carbone-céramique
                        réalistes, suspension raffermie, limiteur ~265 km/h, roues arrière directrices (sv_conduite 1.6.4,
                        C.RouesArriere) ; sv_natifs : options boite / reglages par véhicule.
    v208 (06/12/2026) : Peugeot 5008 Police : traction pure, sans patinage (2,2 s → 0,5 s), freins (22,2 → 19,4 m), sous-virage
                        progressif, plus de survirage au lever de pied, roulis réduit ; même 0-100 (5,4 s) et 220 km/h.
    v209 (08/12/2026) : épaves des véhicules explosés gardées 10 min (Glide les supprimait après glide_gib_lifetime = 8 s,
                        sv_epaves.lua coupe ce minuteur sur chaque débris).
    v210 (16/12/2026) : Renault Clio IV BAC (Tanmo, Workshop 2676192395) : lp_gl_bac_renault_clio_4 (banalisée, gyros
                        visibles allumés). Renault Trafic 2015 W4nou en livrées Police nationale de PaoloLeDonuts (Workshop
                        2732280418, requis pour les livrées) : lp_gl_police_trafic_ps, lp_gl_crs_trafic_mo, lp_gl_crs_trafic_crs.
                        Puissances estimées (sh_performances), à affiner en jeu.
                        Même jour (2) : Trafic MO réfléchissant (lp_gl_crs_trafic_mo_refl) ; Trafic PS : éclats de la rampe
                        MLX4 remis en travers du toit (ils étaient alignés dans la longueur) ; Trafic CRS : flèche lumineuse
                        de toit relevable et utilisable (lua/lp_glide/flu : J = mode suivant, B = rabattre).
                        Même jour (3) : seuls le Trafic MO réfléchissant, le Trafic CRS et la Clio BAC sont gardés (PS et MO
                        retirés) ; Trafic : caisse remontée de 6 et ressorts plus fermes ; Clio BAC : conduite identique à la
                        Clio civile (plus d'entrée dans sh_performances) ; aides FLU / DIR remontées au-dessus du HUD.
    v212 (17/12/2026) : explosion d'un véhicule : les joueurs à côté sont blessés (20 max) mais ne meurent plus
                        (garde 10 PV ; sv_explosions.lua, LPGlide.ExplosionDegatsMax / ExplosionPVMin).
                        Épaves supprimées au bout de 5 min au lieu de 10 (LPGlide.EpaveDuree = 300).
    v213 (21/12/2026) : ANTI-RETOURNEMENT de toutes les voitures (sv_conduite 1.7.0, C.AntiRoulis) : en virage, la caisse
                        ne peut plus basculer (roulis corrigé au-delà de 5°, bloqué au-delà de 14° ; tangage, lacet,
                        adhérence et conduite inchangés). Convar lp_glide_antiroulis 0 pour revenir à avant.
    v214 (24/12/2026) : Dodge Challenger SRT8 392 (Exidnost, Workshop 3806765260) : moteur, boîte, suspension et tenue de
                        route refaits (sv_natifs.lua, sans toucher à l'addon) ; son moteur de secours si le sien manque
                        (cl_correctifs.lua).
    v216 (28/12/2026) : REFONTE DE LA CONDUITE (sv_conduite 2.0) : une fiche par véhicule (lp_glide/sh_fiches.lua : moteur, boîte,
                        suspension, pneus, freins, tempérament, son) ; centre de gravité bas (plus de retournement en virage) ;
                        suspension qui avale les bordures de trottoir (8 u sur la carte) ; véhicule tenu sur place à l'arrêt et
                        endormi quand il est garé (plus de véhicule qui glisse, vibre ou « danse ») ; réglages convertis pour
                        la cadence du serveur (33 ou 66 ticks/s) ; son de moteur et de turbo par modèle (cl_sons.lua) ;
                        calibrage 0-100 / vitesse max au banc (sh_calibrage.lua) ; packs natifs : châssis par fiche, centre
                        de gravité abaissé quand il était trop haut (sv_natifs.lua). Détail : README.md, banc : tools/banc.
    v217 (28/12/2026) : CORRECTION de la v216 : sur tous les véhicules convertis (lp_gl_*), la physique des roues ne tournait
                        plus (caisse posée au sol, roues remontées dans les ailes, véhicule qui n'avance pas). La v216
                        gardait la fonction de simulation de Glide au chargement du fichier, avant que le jeu ne l'ait
                        rendue disponible ; elle est maintenant cherchée au premier pas de physique (sv_conduite 2.0.1).
                        Les véhicules natifs n'étaient pas touchés. Le banc charge désormais le module dans l'ordre du jeu.
    v218 (30/12/2026) : CORRECTION « stack overflow » à chaque appui sur E sur une moto (lp_glide_stationnement_motos.lua) :
                        l'enveloppe de Use appelait la fonction du jeu Entity:Use au lieu du Use de Glide, et tournait en rond.
    v211 (17/12/2026) : FLU : LED plus visibles (sorties du panneau, plus grosses, halo). Trafic (W4nou et Rytrak,
                        donc CRS, MO, civil, DIR) : caisse rebaissée (roues abaissées de 3,5 au lieu de 6).
---------------------------------------------------------------------------]]
AddCSLuaFile()

LPGlide = LPGlide or {}

-- Son de moteur électrique (réglage « electrique » du générateur) : sifflement
-- du turbo fourni par Glide, dont la hauteur suit le régime ; quasi muet au ralenti.
LPGlide.SON_ELECTRIQUE = util.TableToJSON({
    kv = { volume = 0.55 },
    layers = {
        moteur = {
            path = "glide/engines/turbo_spin.wav",
            controllers = {
                { "throttle", 0, 1, "volume", 0.25, 1 },
                { "rpmFraction", 0, 1, "pitch", 0.45, 1.35 },
                { "rpmFraction", 0, 0.12, "volume", 0.15, 1 },
            },
            redline = false,
        },
    },
})

-- Classe du MODÈLE (lp_gl_m_*) d'un véhicule lp_glide : on remonte les bases de la variante (serveur et client)
function LPGlide.ClasseModele(ent)
    local c, garde = ent:GetClass(), 0
    while c and garde < 8 do
        if string.StartWith(c, "lp_gl_m_") then return c end
        local t = scripted_ents.GetStored(c)
        c = t and t.t and t.t.Base or nil
        garde = garde + 1
    end
end

-- v193 : puissance calibrée par véhicule (prioritaire sur LPGlide.PUISSANCE ci-dessous, qui ne sert plus qu'aux
-- véhicules de ces catégories absents de la liste)
AddCSLuaFile("lp_glide/sh_performances.lua")
include("lp_glide/sh_performances.lua")

-- Puissance des véhicules de police (27/10/2026) : couple moteur × couple, rapport de pont × rapport
-- (rapport < 1 = vitesse max plus haute). Par catégorie Glide ; motos non concernées.
-- Au banc : 508 / Touran / 308 BAC 0-100 km/h −13 %, vitesse max +11 % (508 : 9,0 s → 7,8 s, 162 → 181 km/h).
LPGlide.PUISSANCE = {
    LP_POLICE = { couple = 1.25, rapport = 0.9 },
    LP_BAC = { couple = 1.25, rapport = 0.9 },
    LP_CRS = { couple = 1.25, rapport = 0.9 },
    LP_RAID = { couple = 1.25, rapport = 0.9 },
}

-- Klaxons (27/10/2026) : Glide met par défaut un klaxon de police (police_horn_1) à tout véhicule qui n'en
-- définit pas. Véhicules civils, dépanneuse et DIR : vrai klaxon (sons fournis avec Glide, glide/horns/).
-- Services d'urgence (police, BAC, CRS, RAID, pompiers) : inchangés.
LPGlide.KLAXON_CATEGORIES = { LP_CIVIL = true, LP_DEPANNAGE = true, LP_DIR = true }
LPGlide.KLAXON_DEFAUT = "glide/horns/car_horn_med_1.wav"
LPGlide.KLAXONS = {
    -- citadines
    lp_gl_m_tdmcars_citroen_c1 = "glide/horns/car_horn_light_1.wav",
    lp_gl_m_azok30_renault_zoe = "glide/horns/car_horn_light_1.wav",
    lp_gl_m_azok30_renault_clio_4 = "glide/horns/car_horn_med_2.wav",
    lp_gl_m_azok30_peugeot_308_2 = "glide/horns/car_horn_med_2.wav",
    lp_gl_m_peugeot_308gti_2011 = "glide/horns/car_horn_med_3.wav",
    lp_gl_m_tdmcars_vw_beetleconv = "glide/horns/car_horn_med_4.wav",
    lp_gl_m_azok30_mercedes_classe_a_2019 = "glide/horns/car_horn_med_5.wav",
    -- berlines / breaks / monospaces
    lp_gl_m_peugeot_508_2011 = "glide/horns/car_horn_med_6.wav",
    lp_gl_m_azok30_peugeot_508_gt_2019 = "glide/horns/car_horn_med_6.wav",
    lp_gl_m_metrohd_vw_passat_variant = "glide/horns/car_horn_med_7.wav",
    lp_gl_m_azok30_renault_megane_4_estate_gt = "glide/horns/car_horn_med_7.wav",
    lp_gl_m_tdmcars_mer_e63 = "glide/horns/car_horn_med_5.wav",
    lp_gl_m_metrohd_vw_touran = "glide/horns/car_horn_med_4.wav",
    -- sportives (comme les sportives de Glide)
    lp_gl_m_ritzucars_2018_bmw_m2 = "glide/horns/car_horn_med_9.wav",
    lp_gl_m_sentry_nismor35 = "glide/horns/car_horn_med_9.wav",
    lp_gl_m_tdmcars_skyline_r34 = "glide/horns/car_horn_med_9.wav",
    lp_gl_m_peugeot_205_t16_1984 = "glide/horns/car_horn_med_3.wav",
    lp_gl_m_rs6_rs6 = "glide/horns/car_horn_med_7.wav",   -- v205 : Audi RS6 (comme les breaks allemands)
    -- SUV / 4x4
    lp_gl_m_dannio_duster18 = "glide/horns/car_horn_med_8.wav",
    lp_gl_m_dannio_ds7 = "glide/horns/car_horn_med_8.wav",
    lp_gl_m_rangerover_rover_evoq = "glide/horns/car_horn_med_10.wav",
    lp_gl_m_mercedes_benz_g63_amg_2019 = "glide/horns/car_horn_med_10.wav",
    lp_gl_m_toyota_landcruiser_200_2013_black = "glide/horns/car_horn_med_10.wav",
    lp_gl_m_tdmcars_cad_escalade = "glide/horns/car_horn_med_10.wav",
    -- utilitaires (comme le Speedo de Glide)
    lp_gl_m_azok30_peugeot_expert_2017 = "glide/horns/car_horn_med_1.wav",
    lp_gl_m_rytrak_renault_trafic = "glide/horns/car_horn_med_1.wav",
    lp_gl_m_metrohd_vw_multivan = "glide/horns/car_horn_med_1.wav",
    lp_gl_m_lucifer_brinks = "glide/horns/car_horn_med_1.wav",
    lp_gl_m_lonewolfie_merc_sprinter_swb = "glide/horns/car_horn_med_1.wav",
    lp_gl_m_lonewolfie_merc_sprinter_openchassis = "glide/horns/car_horn_med_1.wav",
    lp_gl_m_rytrak_renaultmaster = "glide/horns/car_horn_med_1.wav",
    -- bus
    lp_gl_m_rytrak_ib_citelis = "glide/horns/large_truck_horn_1.wav",
}

function LPGlide.Klaxon(ent)
    if not LPGlide.KLAXON_CATEGORIES[ent.GlideCategory or ""] then return nil end
    return LPGlide.KLAXONS[ent:GetClass()] or LPGlide.KLAXONS[LPGlide.ClasseModele(ent) or ""] or LPGlide.KLAXON_DEFAUT
end

-- Échelle pivotante + nacelle (EPAN pompiers)
AddCSLuaFile("lp_glide/echelle/sh_echelle.lua")
AddCSLuaFile("lp_glide/echelle/cl_echelle.lua")
include("lp_glide/echelle/sh_echelle.lua")
if SERVER then include("lp_glide/echelle/sv_echelle.lua") else include("lp_glide/echelle/cl_echelle.lua") end
AddCSLuaFile("lp_glide/dir/sh_dir.lua")
AddCSLuaFile("lp_glide/dir/cl_dir.lua")
include("lp_glide/dir/sh_dir.lua")
if SERVER then include("lp_glide/dir/sv_dir.lua") else include("lp_glide/dir/cl_dir.lua") end
AddCSLuaFile("lp_glide/flu/sh_flu.lua")                    -- v210 : flèche lumineuse de toit (Trafic CRS)
AddCSLuaFile("lp_glide/flu/cl_flu.lua")
include("lp_glide/flu/sh_flu.lua")
if SERVER then include("lp_glide/flu/sv_flu.lua") else include("lp_glide/flu/cl_flu.lua") end
AddCSLuaFile("lp_glide/cl_contenu.lua")
if CLIENT then include("lp_glide/cl_contenu.lua") end
AddCSLuaFile("lp_glide/cl_etiquettes.lua")                 -- pas de pseudo / barre de vie Glide au-dessus des joueurs
if CLIENT then include("lp_glide/cl_etiquettes.lua") end
AddCSLuaFile("lp_glide/sh_challenger.lua")
include("lp_glide/sh_challenger.lua")
AddCSLuaFile("lp_glide/cl_correctifs.lua")                 -- v181 : erreurs d'addons Glide tiers (BMX GTA V)
if CLIENT then include("lp_glide/cl_correctifs.lua") end
if SERVER then include("lp_glide/sv_pieces.lua") end
-- Tenue de route (doit être chargée avant les entités : lp_gl_base s'y branche)
-- v216 : fiches de conduite et de son (partagé), calibrage du banc, sons par modèle (joueur)
AddCSLuaFile("lp_glide/sh_fiches.lua")
include("lp_glide/sh_fiches.lua")
if SERVER then include("lp_glide/sh_calibrage.lua") end
AddCSLuaFile("lp_glide/cl_sons.lua")
if CLIENT then include("lp_glide/cl_sons.lua") end
if SERVER then include("lp_glide/sv_conduite.lua") end
if SERVER then include("lp_glide/sv_natifs.lua") end     -- v179 : packs Glide natifs (Audi, BMW, Lamborghini) alignés
if SERVER then include("lp_glide/sv_deblocage.lua") end  -- v195 : joueurs coincés contre un véhicule dégagés
if SERVER then include("lp_glide/sv_epaves.lua") end    -- v200 : épaves supprimées 5 min après l'explosion (v212)
if SERVER then include("lp_glide/sv_explosions.lua") end -- v212 : explosion de véhicule non mortelle
AddCSLuaFile("lp_glide/portes/sh_portes.lua")
AddCSLuaFile("lp_glide/portes/cl_portes.lua")
include("lp_glide/portes/sh_portes.lua")
if SERVER then include("lp_glide/portes/sv_portes.lua") else include("lp_glide/portes/cl_portes.lua") end

list.Set("GlideCategories", "LibertyParis", {
    name = "Liberty Paris",
    icon = "glide/icons/car.png"
})

-- Une catégorie par famille de véhicules convertis
list.Set("GlideCategories", "LP_RAID", {
    name = "LP - RAID",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_BAC", {
    name = "LP - BAC",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_CRS", {
    name = "LP - CRS",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_DIR", {
    name = "LP - DIR",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_POLICE", {
    name = "LP - Police",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_POMPIER", {
    name = "LP - Pompier",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_DEPANNAGE", {
    name = "LP - Dépannage",
    icon = "glide/icons/car.png"
})

list.Set("GlideCategories", "LP_CIVIL", {
    name = "LP - Véhicules civils",
    icon = "glide/icons/car.png"
})

-- Véhicules Glide d'origine (non convertis) rangés dans les civils
local GLIDE_CIVILS = { "aleutian_glide", "gtav_ped_cycles_bmx", "gtav_bati801", "gtav_blazer", "gtav_sanchez", "gtav_speedo", "gtav_wolfsbane",
    -- v179 : GLIDE PACK Voitures (Audi, BMW, Lamborghini)
    "q7", "r8spyder20", "rs2", "ttrs", "507", "m330", "m4", "m510", "x5", "lamaventador12", "lamreuvelto23", "lamurus18" }
local function RangerCivils()
    for _, classe in ipairs(GLIDE_CIVILS) do
        local st = scripted_ents.GetStored(classe)
        if st and st.t then st.t.GlideCategory = "LP_CIVIL" end
        -- v180 : le menu Glide lit la liste « GlideVehicles », remplie à l'enregistrement de l'entité (PreRegisterSENT) :
        -- changer ENT.GlideCategory après coup ne suffit pas, on corrige aussi l'entrée de la liste
        local d = list.GetForEdit("GlideVehicles")[classe]
        if d then d.Category = "LP_CIVIL" end
    end
end
hook.Add("Initialize", "LP_Glide_Civils", RangerCivils)
hook.Add("OnReloaded", "LP_Glide_Civils", RangerCivils)

if CLIENT then
    -- Caméra (28/10/2026) : lp_glide_camera, au volant, à l'endroit du bug. Affiche le pivot de la caméra
    -- et dit si l'ancien pivot (origine du modèle) est DANS le sol : c'est ce qui envoyait la caméra sous la route.
    concommand.Add("lp_glide_camera", function(ply)
        local v = IsValid(ply) and ply.GlideGetVehicle and ply:GlideGetVehicle()
        if not IsValid(v) then print("[lp_glide_camera] monte dans un véhicule Glide d'abord.") return end
        local function dansSol(local_)
            local p = v:LocalToWorld(local_)
            local tr = util.TraceLine({ start = p, endpos = p + Vector(0, 0, 1), mask = MASK_SOLID_BRUSHONLY })
            return tr.StartSolid
        end
        local function hauteurSol(local_)
            local p = v:LocalToWorld(local_)
            local tr = util.TraceLine({ start = p + Vector(0, 0, 100), endpos = p - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
            return tr.Hit and (p.z - tr.HitPos.z) or nil
        end
        local c, o = v.CameraCenterOffset or Vector(), v.CameraOffset or Vector()
        print(string.format("[lp_glide_camera] %s\n  pivot : %s (lp_glide : %s)\n  décalage : %s",
            v:GetClass(), tostring(c), v.LPCameraPivot and ("monté de " .. v.LPCameraPivot) or "non modifié", tostring(o)))
        local h0, hc = hauteurSol(Vector()), hauteurSol(c)
        print(string.format("  origine du modèle : %s au-dessus du sol%s", h0 and string.format("%.1f", h0) or "?",
            dansSol(Vector()) and "  ← DANS LE SOL (ancien bug)" or ""))
        print(string.format("  pivot actuel      : %s au-dessus du sol%s", hc and string.format("%.1f", hc) or "?",
            dansSol(c) and "  ← DANS LE SOL" or ""))
    end)

    -- Test des os d'un véhicule (n'affecte que ton écran), pour la conception de l'échelle EPAN :
    --   lp_glide_os                         -> liste les os du véhicule visé (console)
    --   lp_glide_os Ladder_base 0 45 0      -> tourne l'os (pitch yaw roll, degrés)
    --   lp_glide_os Ladder_2 0 0 0 0 60 0   -> + déplace l'os (x y z, repère de l'os)
    --   lp_glide_os reset                   -> remet tous les os
    --   lp_glide_os poids                   -> sommets du modèle rattachés à chaque os (console)
    concommand.Add("lp_glide_os", function(ply, _, args)
        local ent = ply:GetEyeTrace().Entity
        local csm = IsValid(ent) and ent.lpVisual
        if not IsValid(csm) then
            chat.AddText("[LP Glide] Vise un véhicule Liberty Paris.")
            return
        end
        if not args[1] then
            for i = 0, csm:GetBoneCount() - 1 do print(i, csm:GetBoneName(i)) end
            chat.AddText("[LP Glide] Os listés dans la console.")
            return
        end
        if args[1] == "poids" then
            -- nombre de sommets rattachés à chaque os + boîte englobante (repère du modèle)
            local meshes = util.GetModelMeshes(csm:GetModel(), 0, 0) or {}
            local st = {}
            for _, mesh in ipairs(meshes) do
                for _, v in ipairs(mesh.verticies or {}) do
                    local best, bw = nil, 0
                    for _, w in ipairs(v.weights or {}) do if w.weight > bw then best, bw = w.bone, w.weight end end
                    if best then
                        local s2 = st[best] or { n = 0, mn = Vector(1e9, 1e9, 1e9), mx = Vector(-1e9, -1e9, -1e9) }
                        st[best] = s2
                        s2.n = s2.n + 1
                        local p = v.pos
                        s2.mn = Vector(math.min(s2.mn.x, p.x), math.min(s2.mn.y, p.y), math.min(s2.mn.z, p.z))
                        s2.mx = Vector(math.max(s2.mx.x, p.x), math.max(s2.mx.y, p.y), math.max(s2.mx.z, p.z))
                    end
                end
            end
            for id, s2 in SortedPairs(st) do
                print(string.format("[LP] os %2d %-20s sommets %6d  de %s  à %s", id, tostring(csm:GetBoneName(id)), s2.n, tostring(s2.mn), tostring(s2.mx)))
            end
            chat.AddText("[LP Glide] Répartition des sommets par os dans la console.")
            return
        end
        if args[1] == "reset" then
            for i = 0, csm:GetBoneCount() - 1 do
                csm:ManipulateBoneAngles(i, Angle(0, 0, 0))
                csm:ManipulateBonePosition(i, Vector(0, 0, 0))
            end
            chat.AddText("[LP Glide] Os remis à zéro.")
            return
        end
        local id = csm:LookupBone(args[1])
        if not id then chat.AddText("[LP Glide] Os introuvable : " .. args[1]) return end
        local n = function(i) return tonumber(args[i] or "") or 0 end
        csm:ManipulateBoneAngles(id, Angle(n(2), n(3), n(4)))
        csm:ManipulateBonePosition(id, Vector(n(5), n(6), n(7)))
        chat.AddText(string.format("[LP Glide] %s : angle (%s %s %s), position (%s %s %s)",
            args[1], n(2), n(3), n(4), n(5), n(6), n(7)))
    end)

    -- Position réelle des os à l'affichage (lecture seule), pour comparer un véhicule
    -- lp_glide et le véhicule d'origine (n'importe quelle entité visée) :
    --   lp_glide_osinfo [motif]   (motif par défaut : « Felge », sinon tous les os)
    -- Résultat : console + data/lp_glide_osinfo.txt (ajouté à la suite).
    concommand.Add("lp_glide_osinfo", function(ply, _, args)
        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) then chat.AddText("[LP Glide] Vise un véhicule.") return end
        local m = IsValid(ent.lpVisual) and ent.lpVisual or ent
        local motif = args[1] or "Felge"
        m:SetupBones()
        local out = { string.format("===== %s (%s) modèle %s  séquence %s  LOD ? =====", ent:GetClass(),
            m == ent and "entité" or "modèle affiché lp_glide", m:GetModel(), tostring(m:GetSequenceName(m:GetSequence()))) }
        for i = 0, m:GetBoneCount() - 1 do
            local nom = m:GetBoneName(i)
            if motif == "*" or string.find(nom, motif, 1, true) then
                local mat = m:GetBoneMatrix(i)
                if mat then
                    local p, a = WorldToLocal(mat:GetTranslation(), mat:GetAngles(), m:GetPos(), m:GetAngles())
                    local sc = mat:GetScale()
                    out[#out + 1] = string.format("os %2d %-20s pos %7.1f %7.1f %7.1f  ang %6.1f %6.1f %6.1f  échelle %.2f %.2f %.2f  parent %d",
                        i, nom, p.x, p.y, p.z, a.p, a.y, a.r, sc.x, sc.y, sc.z, m:GetBoneParent(i))
                else
                    out[#out + 1] = string.format("os %2d %-20s (pas de matrice)", i, nom)
                end
            end
        end
        for _, l in ipairs(out) do print("[LP] " .. l) end
        file.Append("lp_glide_osinfo.txt", table.concat(out, "\n") .. "\n\n")
        chat.AddText("[LP Glide] Os écrits dans la console et dans data/lp_glide_osinfo.txt")
    end)

    -- Test d'affichage : fait apparaître (sur ton écran seulement, 40 s) une copie du
    -- modèle du véhicule visé, affichée NORMALEMENT par le moteur, à droite du véhicule,
    -- et une 2e copie cachée puis dessinée à la main (méthode lp_glide) à gauche.
    -- Et liste les matériaux des pièces accrochées aux os « Felge » (avec leur shader).
    --   lp_glide_testmodele
    concommand.Add("lp_glide_testmodele", function(ply)
        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) then chat.AddText("[LP Glide] Vise un véhicule.") return end
        local mdl = ent:GetModel()
        local copie = ClientsideModel(mdl, RENDERGROUP_BOTH)
        if not IsValid(copie) then return end
        copie:SetPos(ent:GetPos() + ent:GetRight() * 160)
        copie:SetAngles(IsValid(ent.lpVisual) and ent.lpVisual:GetAngles() or ent:GetAngles())
        copie:SetSkin(ent:GetSkin())
        local seq = copie:LookupSequence("idle")
        if seq and seq >= 0 then copie:ResetSequence(seq) end
        copie:Spawn()

        -- 2e copie, à GAUCHE : cachée et dessinée « à la main » (comme le visuel lp_glide)
        local main = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if IsValid(main) then
            main:SetNoDraw(true)
            main:SetPos(ent:GetPos() - ent:GetRight() * 160)
            main:SetAngles(copie:GetAngles())
            main:SetSkin(ent:GetSkin())
            if seq and seq >= 0 then main:ResetSequence(seq) end
            hook.Add("PostDrawOpaqueRenderables", "LP_Glide_TestModele", function(_, sky)
                if sky or not IsValid(main) then return end
                main:DrawModel()
            end)
        end
        timer.Simple(40, function()
            if IsValid(copie) then copie:Remove() end
            if IsValid(main) then main:Remove() end
            hook.Remove("PostDrawOpaqueRenderables", "LP_Glide_TestModele")
        end)

        -- matériaux des sommets rattachés aux os « Felge »
        local meshes = util.GetModelMeshes(mdl, 0, 0) or {}
        local vus = {}
        for _, m in ipairs(meshes) do
            for _, v in ipairs(m.verticies or {}) do
                local w = v.weights and v.weights[1]
                local nom = w and copie:GetBoneName(w.bone) or ""
                if string.find(nom, "Felge", 1, true) then vus[m.material] = (vus[m.material] or 0) + 1 end
            end
        end
        for mat, n in pairs(vus) do
            local M = Material(mat)
            print(string.format("[LP] matériau %-40s sommets %5d  shader %-16s erreur %s  $translucent %s  $alphatest %s  $alpha %s",
                mat, n, M:GetShader() or "?", tostring(M:IsError()), tostring(M:GetInt("$translucent")),
                tostring(M:GetInt("$alphatest")), tostring(M:GetFloat("$alpha"))))
        end
        chat.AddText("[LP Glide] 2 copies (40 s) : à DROITE affichage normal, à GAUCHE dessin à la main ; matériaux dans la console.")
    end)

    -- Séquences d'animation du modèle affiché (n'affecte que ton écran) :
    --   lp_glide_seq            -> liste les séquences et celle en cours (console)
    --   lp_glide_seq <n|nom>    -> joue la séquence n (ou par son nom), image 0
    concommand.Add("lp_glide_seq", function(ply, _, args)
        local ent = ply:GetEyeTrace().Entity
        local csm = IsValid(ent) and ent.lpVisual
        if not IsValid(csm) then chat.AddText("[LP Glide] Vise un véhicule Liberty Paris.") return end
        if args[1] then
            local seq = tonumber(args[1]) or csm:LookupSequence(args[1])
            if not seq or seq < 0 then chat.AddText("[LP Glide] Séquence introuvable.") return end
            csm:ResetSequence(seq)
            csm:SetCycle(tonumber(args[2] or "") or 0)
            csm:SetPlaybackRate(0)
            csm:InvalidateBoneCache()
            chat.AddText("[LP Glide] Séquence " .. seq .. " « " .. tostring(csm:GetSequenceName(seq)) .. " »")
            return
        end
        for i = 0, csm:GetSequenceCount() - 1 do
            print(string.format("[LP] séquence %2d %-24s%s", i, tostring(csm:GetSequenceName(i)), i == csm:GetSequence() and "  <- en cours" or ""))
        end
        chat.AddText("[LP Glide] Séquences listées dans la console.")
    end)

    -- Paramètres de pose du modèle affiché (n'affecte que ton écran) :
    --   lp_glide_pose                 -> liste nom, plage et valeur actuelle (console)
    --   lp_glide_pose <nom> <valeur>  -> change la valeur (ex. vehicle_wheel_fl_height 0.5)
    --   lp_glide_pose hauteurs <f>    -> tous les « _height » à la fraction f (0 à 1) de leur plage
    concommand.Add("lp_glide_pose", function(ply, _, args)
        local ent = ply:GetEyeTrace().Entity
        local csm = IsValid(ent) and ent.lpVisual
        if not IsValid(csm) then chat.AddText("[LP Glide] Vise un véhicule Liberty Paris.") return end
        if args[1] == "hauteurs" then
            local f = tonumber(args[2] or "") or 0.5
            for i = 0, csm:GetNumPoseParameters() - 1 do
                local nom = csm:GetPoseParameterName(i)
                if string.find(nom, "_height", 1, true) then
                    local mn, mx = csm:GetPoseParameterRange(i)
                    csm:SetPoseParameter(nom, mn + (mx - mn) * f)
                end
            end
            csm:InvalidateBoneCache()
            chat.AddText("[LP Glide] Hauteurs de roue à " .. f .. " de leur plage.")
            return
        end
        if args[1] and args[2] then
            csm:SetPoseParameter(args[1], tonumber(args[2]) or 0)
            csm:InvalidateBoneCache()
            chat.AddText("[LP Glide] " .. args[1] .. " = " .. args[2])
            return
        end
        for i = 0, csm:GetNumPoseParameters() - 1 do
            local nom = csm:GetPoseParameterName(i)
            local mn, mx = csm:GetPoseParameterRange(i)
            print(string.format("[LP] pose %2d %-28s plage %7.2f à %7.2f  valeur %7.2f", i, nom, mn, mx, csm:GetPoseParameter(nom)))
        end
        chat.AddText("[LP Glide] Paramètres de pose listés dans la console.")
    end)

    -- Test visuel (n'affecte que ton écran) : change le mode d'animation des
    -- roues du véhicule visé pour comparer. « lp_glide_roues axe|pose|os|centre »,
    -- sans argument : revient au mode du fichier.
    concommand.Add("lp_glide_roues", function(ply, _, args)
        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) or not ent.LPWheels then
            chat.AddText("[LP Glide] Vise un véhicule Liberty Paris.")
            return
        end
        local mode = args[1]
        if mode ~= "axe" and mode ~= "pose" and mode ~= "os" and mode ~= "centre" then mode = nil end
        ent.LPWheelMode = mode -- nil : retour à la valeur de la classe
        ent.lpWheelMap = nil
        ent.lpRestRel = nil
        local csm = ent.lpVisual
        if IsValid(csm) then
            for i = 0, csm:GetNumPoseParameters() - 1 do
                local nom = csm:GetPoseParameterName(i)
                if string.find(nom, "_spin", 1, true) then csm:SetPoseParameter(nom, 0) end
            end
        end
        chat.AddText("[LP Glide] Roues de " .. ent:GetClass() .. " en mode « " .. (ent.LPWheelMode or "os") .. " ».")
    end)
end

if SERVER then
    local ACCES = "lp_glide_spawn"

    -- Vitesse maximale du moteur physique (unités/s). DarkRP la fixe à 2000, soit
    -- ~137 km/h au compteur Glide : tous les véhicules plafonnaient là.
    -- 4000 ≈ 274 km/h. Concerne aussi les objets physiques (props lancés).
    LPGlide.MaxVelocity = 4000

    local function AppliquerVitesseMax(source)
        local reglages = physenv.GetPerformanceSettings()
        if reglages.MaxVelocity < LPGlide.MaxVelocity then
            local avant = reglages.MaxVelocity
            reglages.MaxVelocity = LPGlide.MaxVelocity
            physenv.SetPerformanceSettings(reglages)
            print(string.format("[LP Glide] Vitesse max physique remise à %d (était %d, ~%d km/h) — %s",
                LPGlide.MaxVelocity, avant, math.floor(avant * 0.06858), source or "?"))
        end
    end
    -- DarkRP remet MaxVelocity à 2000 (≈ 137 km/h) dans GM:InitPostEntity, après les hooks des addons.
    -- 27/10 : la limite revenait encore : un addon du serveur bloque le hook InitPostEntity (déjà constaté
    -- avec lp_vol), donc notre correction ne s'exécutait pas toujours. On la réapplique à plusieurs moments,
    -- puis on vérifie toutes les 5 s (une lecture de réglage : coût négligeable) et à chaque véhicule Glide créé.
    hook.Add("InitPostEntity", "LP_Glide_VitesseMax", function()
        timer.Simple(1, function() AppliquerVitesseMax("InitPostEntity") end)
    end)
    hook.Add("Initialize", "LP_Glide_VitesseMax", function()
        for _, d in ipairs({ 2, 10, 30, 60 }) do
            timer.Simple(d, function() AppliquerVitesseMax("démarrage + " .. d .. " s") end)
        end
    end)
    timer.Create("LP_Glide_VitesseMax", 5, 0, function() AppliquerVitesseMax("vérification périodique") end)
    hook.Add("OnEntityCreated", "LP_Glide_VitesseMax", function(e)
        if e.IsGlideVehicle then timer.Simple(0, function() AppliquerVitesseMax("véhicule créé") end) end
    end)
    if GAMEMODE then AppliquerVitesseMax("rechargement") end -- rechargement à chaud
    -- Contrôle : « lp_glide_vitessemax » (console serveur ou superadmin) affiche la limite actuelle
    concommand.Add("lp_glide_vitessemax", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        AppliquerVitesseMax("commande")
        local v = physenv.GetPerformanceSettings().MaxVelocity
        local txt = string.format("[LP Glide] Vitesse max physique : %d u/s (~%d km/h)", v, math.floor(v * 0.06858))
        if IsValid(ply) then ply:PrintMessage(HUD_PRINTTALK, txt) else print(txt) end
    end)

    hook.Add("InitPostEntity", "LP_Glide_Acces", function()
        if ULib and ULib.ucl and ULib.ucl.registerAccess then
            ULib.ucl.registerAccess(ACCES, "superadmin",
                "Faire apparaître des véhicules Glide depuis le menu Q", "Liberty Paris")
        end
    end)

    -- Outil de réglage (superadmin) : viser un point du véhicule puis taper
    -- « lp_glide_pos [nom] » dans la console. Affiche la position du point
    -- dans le repère du véhicule, prête à copier (feux, sièges, sorties…).
    -- Relevé guidé des feux : une seule commande à répéter (à mettre sur une touche :
    -- « bind KP_ENTER lp_glide_releve »). Chaque appel enregistre le point visé et
    -- annonce le suivant ; à la fin, toutes les lignes s'affichent d'un bloc (console)
    -- prêtes à copier. « lp_glide_releve retour » refait le point précédent,
    -- « lp_glide_releve annuler » recommence à zéro.
    local RELEVE = {
        { "phare_avant", "le centre d'un phare avant" },
        { "clignotant_avant", "le clignotant avant (même côté)" },
        { "feu_arriere", "un feu arrière (feu stop)" },
        { "clignotant_arriere", "le clignotant arrière (même côté)" },
        { "feu_recul", "le feu de recul (même côté)" },
        { "echappement", "la sortie d'échappement" },
    }
    concommand.Add("lp_glide_releve", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local st = ply.lpReleve or { i = 1, lignes = {} }
        ply.lpReleve = st
        if args[1] == "annuler" then
            ply.lpReleve = nil
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Relevé annulé. Vise " .. RELEVE[1][2] .. " puis relance la commande.")
            return
        end
        if args[1] == "retour" then
            st.i = math.max(1, st.i - 1)
            st.lignes[st.i] = nil
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Retour : vise " .. RELEVE[st.i][2] .. ".")
            return
        end
        local tr = ply:GetEyeTrace()
        local ent = tr.Entity
        if not IsValid(ent) or not ent.IsGlideVehicle then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise " .. RELEVE[st.i][2] .. " sur un véhicule Glide.")
            return
        end
        if st.classe and st.classe ~= ent:GetClass() then
            st.i, st.lignes = 1, {}
        end
        st.classe = ent:GetClass()
        local p = ent:WorldToLocal(tr.HitPos)
        st.lignes[st.i] = string.format("%s  Vector( %.1f, %.1f, %.1f )  -- %s", RELEVE[st.i][1], p.x, p.y, p.z, st.classe)
        ply:EmitSound("buttons/button14.wav", 60, 110)
        st.i = st.i + 1
        if st.i <= #RELEVE then
            ply:PrintMessage(HUD_PRINTTALK, string.format("[LP Glide] %d/%d noté. Vise maintenant %s.", st.i - 1, #RELEVE, RELEVE[st.i][2]))
            return
        end
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Relevé terminé : les 6 lignes sont dans ta console, copie-les en un bloc.")
        for _, l in ipairs(st.lignes) do
            ply:PrintMessage(HUD_PRINTCONSOLE, l .. "\n")
            print("[LP Glide] " .. ply:Nick() .. " : " .. l)
        end
        ply.lpReleve = nil
    end)

    concommand.Add("lp_glide_pos", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local tr = ply:GetEyeTrace()
        local ent = tr.Entity
        if not IsValid(ent) or not ent.IsGlideVehicle then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise un véhicule Glide.")
            return
        end
        local p = ent:WorldToLocal(tr.HitPos)
        local ligne = string.format("%s  Vector( %.1f, %.1f, %.1f )  -- %s",
            args[1] or "point", p.x, p.y, p.z, ent:GetClass())
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] " .. ligne)
        ply:PrintMessage(HUD_PRINTCONSOLE, ligne .. "\n")
        print("[LP Glide] " .. ply:Nick() .. " : " .. ligne)
    end)

    -- Liste les matériaux du véhicule visé (pour masquer une pièce mal placée)
    concommand.Add("lp_glide_mats", function(ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) or not ent.IsGlideVehicle then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise un véhicule Glide.")
            return
        end
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Matériaux listés dans ta console.")
        for i, mat in ipairs(ent:GetMaterials() or {}) do
            ply:PrintMessage(HUD_PRINTCONSOLE, string.format("%2d  %s\n", i - 1, mat))
        end
    end)

    -- Test : rend invisible un matériau du véhicule visé pour repérer une pièce.
    -- « lp_glide_hidemat 7 » cache le matériau n°7, « lp_glide_hidemat reset » remet tout.
    concommand.Add("lp_glide_hidemat", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) or not ent.IsGlideVehicle then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise un véhicule Glide.")
            return
        end
        if args[1] == "poids" then
            -- nombre de sommets rattachés à chaque os + boîte englobante (repère du modèle)
            local meshes = util.GetModelMeshes(csm:GetModel(), 0, 0) or {}
            local st = {}
            for _, mesh in ipairs(meshes) do
                for _, v in ipairs(mesh.verticies or {}) do
                    local best, bw = nil, 0
                    for _, w in ipairs(v.weights or {}) do if w.weight > bw then best, bw = w.bone, w.weight end end
                    if best then
                        local s2 = st[best] or { n = 0, mn = Vector(1e9, 1e9, 1e9), mx = Vector(-1e9, -1e9, -1e9) }
                        st[best] = s2
                        s2.n = s2.n + 1
                        local p = v.pos
                        s2.mn = Vector(math.min(s2.mn.x, p.x), math.min(s2.mn.y, p.y), math.min(s2.mn.z, p.z))
                        s2.mx = Vector(math.max(s2.mx.x, p.x), math.max(s2.mx.y, p.y), math.max(s2.mx.z, p.z))
                    end
                end
            end
            for id, s2 in SortedPairs(st) do
                print(string.format("[LP] os %2d %-20s sommets %6d  de %s  à %s", id, tostring(csm:GetBoneName(id)), s2.n, tostring(s2.mn), tostring(s2.mx)))
            end
            chat.AddText("[LP Glide] Répartition des sommets par os dans la console.")
            return
        end
        if args[1] == "reset" then
            for i = 0, #(ent:GetMaterials() or {}) - 1 do ent:SetSubMaterial(i, "") end
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Matériaux remis à zéro.")
            return
        end
        local i = tonumber(args[1] or "")
        if not i then return end
        ent:SetSubMaterial(i, "!lp_glide_invisible")
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Matériau " .. i .. " caché : " .. tostring((ent:GetMaterials() or {})[i + 1]))
    end)

    -- Réglage en direct de la hauteur de caisse d'un véhicule lp_glide visé :
    -- « lp_glide_hauteur 8 » abaisse les roues de 8 (la caisse monte de 8) par
    -- rapport au fichier ; « lp_glide_hauteur -4 » fait l'inverse. Jusqu'à
    -- sa disparition : reporter la bonne valeur dans les réglages du modèle.
    concommand.Add("lp_glide_hauteur", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = ply:GetEyeTrace().Entity
        local v = tonumber(args[1] or "")
        if not IsValid(ent) or not ent.LPWheels or not ent.wheels or not v then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise un véhicule Liberty Paris : lp_glide_hauteur <valeur>")
            return
        end
        local demi = ent:GetSuspensionLength() * 0.5
        for i, w in ipairs(ent.wheels) do
            local def = ent.LPWheels[i]
            if IsValid(w) and def and w.params then
                w.params.basePos = def.pos + Vector(0, 0, demi - v)
                w:SetBaseZPos(w.params.basePos.z)
            end
        end
        ent:AwakePhysics()
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] " .. ent:GetClass() .. " : roues abaissées de " .. v .. " (à reporter dans les réglages).")
    end)

    -- Réglage en direct de la taille des roues du véhicule visé :
    -- « lp_glide_rayon 30 ». Les pneus doivent juste toucher le sol.
    concommand.Add("lp_glide_rayon", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = ply:GetEyeTrace().Entity
        local v = tonumber(args[1] or "")
        if not IsValid(ent) or not ent.LPWheels or not v or v < 5 or v > 80 then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise un véhicule Liberty Paris : lp_glide_rayon <5 à 80>")
            return
        end
        ent:ChangeWheelRadius(v)
        ent:AwakePhysics()
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] " .. ent:GetClass() .. " : rayon des roues = " .. v .. " (à reporter dans les réglages).")
    end)

    -- Essai des peintures du véhicule visé : « lp_glide_skin 3 » (sans argument : liste le nombre)
    concommand.Add("lp_glide_skin", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) or not ent.IsGlideVehicle then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Vise un véhicule Glide.")
            return
        end
        local n = tonumber(args[1] or "")
        local nb = ent:SkinCount()
        if not n then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] " .. nb .. " peintures (0 à " .. (nb - 1) .. "), actuelle : " .. ent:GetSkin())
            return
        end
        ent:SetSkin(math.Clamp(math.floor(n), 0, nb - 1))
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Peinture " .. ent:GetSkin() .. " / " .. (nb - 1))
    end)

    -- Réglage de conduite EN DIRECT du véhicule où l'on est assis (ou visé) :
    --   lp_glide_regle                 -> affiche les valeurs actuelles
    --   lp_glide_regle Masse 400       -> masse du châssis
    --   lp_glide_regle Inertie 2       -> multiplie l'inertie actuelle (résistance au basculement)
    --   lp_glide_regle TiltForce 400   -> champ de l'entité (motos : TiltForce,
    --                                     KeepUprightForce, KeepUprightDrag…)
    --   lp_glide_regle SpringStrength 300 -> réglage Glide (appelle SetSpringStrength)
    -- Effet jusqu'à la disparition du véhicule : reporter les bonnes valeurs.
    local CHAMPS_MOTO = { "TiltForce", "KeepUprightForce", "KeepUprightDrag" }
    local REGLAGES_GLIDE = { "SuspensionLength", "SpringStrength", "SpringDamper", "BrakePower",
        "ForwardTractionMax", "SideTractionMultiplier", "SideTractionMaxAng", "SideTractionMax",
        "SideTractionMin", "MinRPMTorque", "MaxRPMTorque", "DifferentialRatio", "MaxSteerAngle",
        "CounterSteer", "SteerConeMaxAngle", "PowerDistribution" }

    local function VehiculeDe(ply)
        local siege = ply:GetVehicle()
        if IsValid(siege) and IsValid(siege:GetParent()) and siege:GetParent().IsGlideVehicle then
            return siege:GetParent()
        end
        local ent = ply:GetEyeTrace().Entity
        if IsValid(ent) and ent.IsGlideVehicle then return ent end
    end

    concommand.Add("lp_glide_regle", function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = VehiculeDe(ply)
        if not IsValid(ent) then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Monte sur un véhicule Glide (ou vise-le).")
            return
        end
        local cle, v = args[1], tonumber(args[2] or "")
        local phys = ent:GetPhysicsObject()

        if not cle then
            local t = { ent:GetClass() .. " : Masse = " .. (IsValid(phys) and math.Round(phys:GetMass()) or "?"),
                "Inertie = " .. (IsValid(phys) and tostring(phys:GetInertia()) or "?"),
                "Centre de gravité = " .. (IsValid(phys) and tostring(phys:GetMassCenter()) or "?") }
            for _, k in ipairs(CHAMPS_MOTO) do
                if ent[k] ~= nil then t[#t + 1] = k .. " = " .. tostring(ent[k]) end
            end
            for _, k in ipairs(REGLAGES_GLIDE) do
                local get = ent["Get" .. k]
                if isfunction(get) then t[#t + 1] = k .. " = " .. tostring(math.Round(get(ent), 3)) end
            end
            for _, l in ipairs(t) do ply:PrintMessage(HUD_PRINTCONSOLE, l .. "\n") end
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Valeurs affichées dans ta console.")
            return
        end
        if not v then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] lp_glide_regle <réglage> <nombre>")
            return
        end

        if cle == "Masse" then
            if IsValid(phys) then phys:SetMass(math.Clamp(v, 50, 50000)) end
        elseif cle == "Inertie" then
            -- multiplie l'inertie actuelle (ex. 2 = deux fois plus difficile à faire basculer)
            if IsValid(phys) then phys:SetInertia(phys:GetInertia() * math.Clamp(v, 0.05, 20)) end
        elseif isfunction(ent["Set" .. cle]) and table.HasValue(REGLAGES_GLIDE, cle) then
            ent["Set" .. cle](ent, v)
        elseif table.HasValue(CHAMPS_MOTO, cle) then
            ent[cle] = v
        else
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Réglage inconnu : " .. cle)
            return
        end
        ent:AwakePhysics()
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] " .. ent:GetClass() .. " : " .. cle .. " = " .. v)
        print("[LP Glide] " .. ply:Nick() .. " : " .. ent:GetClass() .. " " .. cle .. " = " .. v)
    end)

    -- Mesure de comportement (n'importe quel véhicule Glide, nos motos comme la Xmax) :
    -- « lp_glide_diag » assis dessus, puis rouler 6 secondes (accélérer, tourner).
    -- Relève la géométrie (masse, inertie, centre de gravité, roues) puis, à
    -- chaque tick, le contact au sol et le patinage de chaque roue.
    -- Résultat : console serveur + garrysmod/data/lp_glide_diag.txt (ajouté à la suite).
    local DUREE_DIAG = 6

    concommand.Add("lp_glide_diag", function(ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local ent = VehiculeDe(ply)
        if not IsValid(ent) or not ent.wheels then
            ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Monte sur un véhicule Glide.")
            return
        end
        if ent.lpDiagEnCours then return end
        ent.lpDiagEnCours = true
        local phys = ent:GetPhysicsObject()
        local out = {}
        local function L(t) out[#out + 1] = t end
        L("===== " .. ent:GetClass() .. " (" .. os.date("%H:%M:%S") .. ") =====")
        if IsValid(phys) then
            L(string.format("Masse %.0f  Inertie %s  Centre de gravité %s", phys:GetMass(), tostring(phys:GetInertia()), tostring(phys:GetMassCenter())))
        end
        L(string.format("Boîte %s / %s  Rayon roues %.1f  Suspension %.1f  Ressort %.0f  Amort. %.0f",
            tostring(ent:OBBMins()), tostring(ent:OBBMaxs()), ent:GetWheelRadius(), ent:GetSuspensionLength(),
            ent:GetSpringStrength(), ent:GetSpringDamper()))
        L(string.format("TiltForce %s  KeepUprightForce %s  KeepUprightDrag %s  AngularDrag %s",
            tostring(ent.TiltForce), tostring(ent.KeepUprightForce), tostring(ent.KeepUprightDrag), tostring(ent.AngularDrag)))
        local stats = {}
        for i, w in ipairs(ent.wheels) do
            if IsValid(w) then
                L(string.format("Roue %d : base %s  avant=%s", i, tostring(w.params.basePos), tostring(w.state.isFrontWheel)))
                stats[i] = { n = 0, sol = 0, glisse = 0, glisseMax = 0, lat = 0 }
            end
        end

        local nom = "LP_Glide_Diag_" .. ent:EntIndex()
        local fin = CurTime() + DUREE_DIAG
        local vmax, roulisMax = 0, 0
        ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Mesure pendant " .. DUREE_DIAG .. " s : roule (accélère, tourne).")
        hook.Add("Tick", nom, function()
            if not IsValid(ent) or CurTime() > fin then
                hook.Remove("Tick", nom)
                if not IsValid(ent) then return end
                ent.lpDiagEnCours = nil
                L(string.format("Vitesse max %.0f km/h  Inclinaison max %.0f°", vmax * 0.06858, roulisMax))
                for i, s in pairs(stats) do
                    if s.n > 0 then
                        L(string.format("Roue %d : au sol %d %%  patinage moyen %.1f  max %.1f  glissement latéral moyen %.2f",
                            i, s.sol / s.n * 100, s.glisse / s.n, s.glisseMax, s.lat / s.n))
                    end
                end
                L("")
                for _, l in ipairs(out) do print("[LP Glide] " .. l) end
                file.Append("lp_glide_diag.txt", table.concat(out, "\n") .. "\n")
                if IsValid(ply) then ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Mesure terminée : garrysmod/data/lp_glide_diag.txt") end
                return
            end
            vmax = math.max(vmax, ent:GetVelocity():Length())
            roulisMax = math.max(roulisMax, math.abs(ent:GetAngles().r))
            for i, s in pairs(stats) do
                local w = ent.wheels[i]
                if IsValid(w) then
                    local st = w.state
                    s.n = s.n + 1
                    if st.isOnGround then s.sol = s.sol + 1 end
                    local g = math.abs(st.lastForwardSlip or 0)
                    s.glisse = s.glisse + g
                    s.glisseMax = math.max(s.glisseMax, g)
                    s.lat = s.lat + math.abs(st.lastSideSlip or 0)
                end
            end
        end)
    end)

    -- Diagnostic d'initialisation : relance l'étape « OnPostInitialize » du véhicule
    -- visé dans un appel protégé et affiche l'erreur exacte avec sa pile d'appels.
    -- (Sert quand un véhicule apparaît en fumée : son initialisation s'est arrêtée.)
    concommand.Add("lp_glide_init_test", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local ent = IsValid(ply) and VehiculeDe(ply)
        if not IsValid(ent) then
            for _, e in ipairs(ents.GetAll()) do
                if e.LPWheels then ent = e break end
            end
        end
        if not IsValid(ent) then print("[LP Glide] Aucun véhicule lp_glide trouvé.") return end
        local ok, err = xpcall(ent.OnPostInitialize, debug.traceback, ent)
        local msg = ok and "OnPostInitialize : aucune erreur." or ("OnPostInitialize ERREUR :\n" .. tostring(err))
        print("[LP Glide] " .. ent:GetClass() .. " -> " .. msg)
        file.Write("lp_glide_init_test.txt", ent:GetClass() .. "\n" .. msg)
        if IsValid(ply) then ply:PrintMessage(HUD_PRINTTALK, "[LP Glide] Résultat : garrysmod/data/lp_glide_init_test.txt") end
    end)

    -- S'applique à TOUS les véhicules Glide (les nôtres et ceux des packs).
    hook.Add("Glide_CanSpawnVehicle", "LP_Glide_Spawn", function(ply, _class)
        if not IsValid(ply) then return false end
        if ULib and ULib.ucl and ULib.ucl.query then
            if not ULib.ucl.query(ply, ACCES) then return false end
        elseif not ply:IsSuperAdmin() then
            return false
        end
    end)
end

