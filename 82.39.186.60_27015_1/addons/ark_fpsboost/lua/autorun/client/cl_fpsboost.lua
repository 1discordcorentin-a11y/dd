-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_fpsboost.lua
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

-- Choix PERFORMANCE / QUALITÉ — opt-in par joueur.
--
-- Le boost n'est JAMAIS force : cl_fps_choix.lua pose la question a l'arrivee,
-- une fois par refonte des modes ; le choix est persiste dans
-- data/ark_fps_choice.txt et re-applique a chaque session. Re-ouvrable a
-- tout moment via /fps (chat) ou ark_fps_menu (console).
--
-- Contenu du boost (guides GMod 2025-2026) :
--  - Multicoeur : le vrai gain. Pose a la connexion, jamais en pleine partie
--    (cl_fps_multicoeur.lua).
--  - Ombres/lumieres dynamiques coupees, decals reduits, particules en
--    fallback, reflets d'eau conserves. Le niveau de detail des modeles
--    n'est plus force : le moteur le choisit seul selon la distance.
--  - AUCUNE commande bloquee par GMod (l'ancien boost spammait des erreurs
--    avec r_shadowrendertotexture/mp_decals/etc). Le sang reste actif (RP).
--
-- Mode ULTRA (3e carte) : PERFORMANCE + modeles et decors au detail minimum,
-- horizon coupe, visages figes, cosmetiques, catalyseurs et animaux masques. Pour les PC tres faibles, rendu volontairement sacrifie,
-- confirmation explicite avant activation.
--
-- 12/12/2026 (pilote FPS ; Slayn : « quand on l'active, il ne change rien ») :
-- releve sur le vrai moteur (banc gm_construct, GMod x86-64, avant/apres le clic) :
-- 11 convars de ces listes N'EXISTENT PAS dans ce moteur (« Unknown command ») :
-- cl_particle_fallback_base/multiplier (les « particules reduites » annoncees),
-- lod_TransitionDist, r_propsmaxdist, r_decal_cullsize, mat_shadowstate,
-- r_maxdlights, cl_threaded_client_leaf_system, r_threaded_client_shadow_manager,
-- r_threaded_renderables ; r_cheapwaterstart/end sont des commandes, pas des convars (retirees le 16/12 : jamais
-- lancees, une ligne rouge a chaque application du mode) ; et r_drawrain est FCVAR_CHEAT
-- (refusee sur le serveur, sv_cheats 0). Tout passe desormais par Poser(), qui ne
-- lance que ce qui existe (plus de commande morte ni de ligne d'erreur), et
-- l'ultra gagne des leviers A NOUS qui marchent (ULTRA_PERSO).
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

local CHOICE_FILE = "ark_fps_choice.txt"
ARK_FPS = ARK_FPS or {}   -- .Fils : cl_fps_multicoeur.lua ; reglages un par un : cl_fps_reglages.lua

-- Marqueur lu par le serveur (ply:GetInfoNum, FCVAR_USERINFO) pour compter les joueurs
-- en ULTRA sans aucun envoi reseau ; aucun effet de rendu. Pose et retire par ULTRA_ARK.
CreateClientConVar("ark_ultra_extreme", "0", true, true,
    "Marqueur lu par le serveur : 1 = mode ULTRA actif (aucun effet de rendu)")

-- ── Listes de commandes ─────────────────────────────────────────
-- { cvar, valeur_boost, valeur_defaut }
local OPTS = {
    -- Ombres & lumieres dynamiques
    -- NOTE: muzzleflash_light est RETIRE -> GMod le bloque depuis Lua
    -- ("Command is blocked!", non rattrapable par pcall car la commande est bufferisee).
    { "r_shadows",           "0",  "1"   },
    { "mat_shadowstate",     "0",  "1"   },
    { "r_shadowmaxrendered", "0",  "32"  },
    { "nb_shadow_dist",      "0",  "400" },
    { "r_dynamic",           "0",  "1"   },
    { "r_maxdlights",        "0",  "32"  },

    -- Decals & petits objets
    -- NOTE: r_teeth RETIRE -> commande bloquee par GMod.
    -- NOTE: r_drawdetailprops RETIRE -> ca supprimait TOUTES les herbes/
    -- fleurs de rp_arkaia (detail sprites de la map), interdit map.
    { "r_decals",            "32", "2048" },
    { "r_drawmodeldecals",   "0",  "1"   },
    { "r_drawflecks",        "0",  "1"   },
    { "cl_ejectbrass",       "0",  "1"   },
    { "cl_phys_props_enable","0",  "1"   },
    { "cl_phys_props_max",   "0",  "300" },
    { "props_break_max_pieces", "0", "-1" },

    -- Particules (fallback = versions simplifiees des PCF)
    { "cl_particle_fallback_base",       "3", "0" },
    { "cl_particle_fallback_multiplier", "2", "1" },
    { "cl_show_splashes",                "0", "1" },

    -- LOD : plus force. r_lod 2 n'allegeait pas « un peu » : il imposait le
    -- niveau 2 A TOUTE DISTANCE, a bout portant compris, a chaque modele qui
    -- en a un. Les accessoires ont desormais des niveaux calcules pour
    -- basculer sans se voir ; le moteur les choisit seul selon la taille a
    -- l'ecran. La valeur moteur est reposee chez ceux qui avaient recu 2.
    { "r_lod",             "-1",  "-1"  },
    { "lod_TransitionDist","600", "800" },
}

-- ── ULTRA : PC tres faibles uniquement ──────────────────────────
-- S'ajoute PAR-DESSUS le mode PERFORMANCE. Le rendu est volontairement
-- sacrifie (modeles et decors au detail minimum, visages figes).
-- EXCLUS apres tri de la liste d'origine :
--  - bloquees par GMod (erreur Lua) : mp_decals, net_graph, r_teeth,
--    r_waterforceexpensive/reflectentities
--  - cheat-flagged / cassent le gameplay : fog_enable, r_farz,
--    r_drawothermodels, r_drawentities (et r_occlusion 0 REDUIT les FPS)
--  - reseau (hit-reg combat) : rate, cl_interp*, cl_updaterate/cmdrate
--  - destructif : host_writeconfig, menu_cleanupgmas
--  - reglages video PERSO du joueur (pas a nous d'y toucher) :
--    mat_antialias, mat_trilinear, mat_forceaniso, fps_max
--  - serveur (le client ne peut pas les poser) : sv_threaded*, sv_parallel_*
-- NOTE cvars RETIREES car BLOQUEES par GMod depuis Lua (erreur "Command is
-- blocked!", non rattrapable par pcall) : mat_picmip, mat_reducefillrate,
-- r_ambientboost.
-- NOTE cvars RETIREES car INTERDITES par le look de la map rp_arkaia :
-- mat_disable_bloom (tue le glow lanternes/soleil, BloomScale 2.25 natif),
-- r_drawdetailprops / cl_detaildist / cl_detailfade (suppriment les herbes
-- et fleurs du sol — detail sprites de la map). fog_* jamais touche.
-- NOTE r_drawrain RETIREE (12/12/2026) : FCVAR_CHEAT, refusee sur le serveur ; la
-- pluie d'Arkaia est en Lua (ark_meteo), deja reduite en ultra (ark_ultra_pluie_reduite).
local ULTRA_OPTS = {
    -- Monde / decors (skybox et eau communes a tous les modes)
    { "r_dopixelvisibility",          "0", "1"    },
    { "r_renderoverlayfragment",      "0", "1"    },
    { "r_staticprop_lod",             "3", "-1"   },
    { "r_propsmaxdist",               "800", "1200" },
    { "lod_TransitionDist",           "200", "800" },
    { "cl_drawmonitors",              "0", "1"    },
    { "r_ropetranslucent",            "0", "1"    },
    { "r_decal_cullsize",             "15", "5"   },

    -- Lampe torche (rendu, pas de rechargement)
    { "r_flashlightmodels",           "0", "1" },

    -- Horizon (ciel 3D), 16/12/2026 (Slayn : « que le jeu soit différent, même visuellement […] quitte à
    -- ce qu'il perde de la qualité »). Bancs du 22/11 : 13 a 27 % de l'image a Konoha, 14 a 53 % dans le
    -- pays neutre. Posee APRES WATER_OPTS, qui la met a 1. Ni triche ni archivee.
    { "r_3dsky",                      "0", "1" },
}

-- ── ULTRA : nos PROPRES leviers, et c'est l'essentiel du gain ────
--
-- Ce sont des convars A NOUS, lues par notre code de rendu. Elles ne touchent
-- ni au moteur ni aux materiaux : application instantanee, aucun rechargement,
-- aucun risque de gel ou de crash. Et elles tapent la ou ca coute vraiment sur
-- CE serveur — le bloc PostPlayerDraw, mesure a 25 % de la fenetre en guerre,
-- que les reglages moteur generiques ne touchent pas du tout.
--
-- 100 % LOCAL : le joueur en ULTRA ne voit plus ces elements, personne d'autre
-- n'est affecte.
local ULTRA_ARK = {
    -- Decorations des autres joueurs : accessoires, sacs. Masques, chapeaux sur
    -- la tete et armes restent toujours (ARK_PorteCulled, ark_accessories).
    { "ark_hide_cosmetics",      "1",    "0"    },

    -- Cosmetiques restants coupes au plus pres (borne basse du convar).
    { "ark_cosmetic_cull_dist",  "800",  "1732" },

    -- Animaux et familiers de compagnie des autres (09/12/2026, Slayn :
    -- « carrement desactiver tout ce qui est catalyseur, aura, accessoires,
    -- animaux »). Chacun garde les siens (16/12/2026). Le chien d'un Inuzuka reste : il sert dans ses techniques.
    -- Catalyseurs, empreintes et auras des autres : deja coupes par ark_hide_cosmetics
    -- (ark_catalyseurs/cl_budget.lua) ; un porteur d'aura qui recharge garde la
    -- lueur commune (ark_catalyseurs/cl_rendu.lua, info de combat).
    { "ark_ultra_sans_compagnons", "1", "0" },

    -- Vue rapprochee : rien n'est dessine plus loin, une brume pleine cache la coupure (cl_ultra_vue.lua).
    { "ark_ultra_vue", "3500", "0" },

    -- Marqueur pour le serveur (compte des joueurs en ULTRA), sans effet de rendu.
    { "ark_ultra_extreme", "1", "0" },

    -- Particules : repli le plus agressif du moteur, sans toucher au reste.
    -- ABSENTES du moteur x86-64 (12/12/2026) : Poser() ne les lance que la ou elles existent.
    { "cl_particle_fallback_base",       "4", "0" },
    { "cl_particle_fallback_multiplier", "3", "1" },
}

-- ── ULTRA : nos reglages que le joueur peut aussi regler lui-meme ──
-- (12/12/2026) Leviers qui marchent sur tous les moteurs, lus par notre code de rendu.
-- Leur valeur d'AVANT l'ultra est gardee (data/ark_fps_ultra_avant.txt) et rendue
-- en sortant de l'ultra : on ne remet jamais un defaut par-dessus un choix du
-- joueur. Hors ultra, ce bloc ne touche a rien.
local ULTRA_PERSO = {
    -- Personnages du monde : niveaux de detail plus tot (bornes basses de ces
    -- convars ; ark_characters/cl_characters_lod.lua). Le joueur local, le modele
    -- proche et les apercus gardent leur geometrie d'origine.
    { "ark_personnages_lod_distance",  "400" },
    { "ark_personnages_lod_distance2", "800" },
    -- Visages figes : ni clignement ni bouche qui suit la voix
    -- (ark_characters/cl_characters_ui.lua, ark_face_anim).
    { "ark_face_anim", "0" },
}
local AVANT_FILE = "ark_fps_ultra_avant.txt"

-- Le raccord eau/skybox doit rester identique en QUALITE et en PERFORMANCE. L'ULTRA garde l'eau (elle ne
-- coute presque plus rien sur la map actuelle) et coupe seulement l'horizon.
-- Ne pas utiliser r_waterforceexpensive : commande bloquee depuis Lua.
local WATER_OPTS = {
    { "r_WaterDrawReflection", "1", "1" },
    { "r_WaterDrawRefraction", "1", "1" },
    { "r_3dsky", "1", "1" },
}

-- Ne lance une commande que si la convar existe dans CE moteur : une convar absente
-- (x86-64) ne fait rien d'autre qu'une ligne « Unknown command » dans la console.
local function Poser(nom, valeur)
    if ConVarExists(nom) then pcall(RunConsoleCommand, nom, valeur) end
end

local function RestoreWater()
    for _, o in ipairs(WATER_OPTS) do
        Poser(o[1], o[2])
    end
end

-- Garde la valeur du joueur avant l'ultra. Une valeur deja gardee n'est jamais remplacee (l'ultra est en
-- cours) ; un reglage ajoute a ULTRA_PERSO par une mise a jour est complete chez un joueur deja en ultra.
local function GarderAvant()
    local s = file.Read(AVANT_FILE, "DATA")
    local t = s and util.JSONToTable(s) or {}
    local ajout = s == nil
    for _, o in ipairs(ULTRA_PERSO) do
        local cv = GetConVar(o[1])
        if cv and t[o[1]] == nil then
            t[o[1]] = cv:GetString()
            ajout = true
        end
    end
    if ajout then file.Write(AVANT_FILE, util.TableToJSON(t)) end
end

-- Rend la valeur d'avant l'ultra (defaut de la convar si elle n'avait pas ete gardee).
local function RendreAvant()
    local s = file.Read(AVANT_FILE, "DATA")
    if not s then return end
    local t = util.JSONToTable(s) or {}
    for _, o in ipairs(ULTRA_PERSO) do
        local cv = GetConVar(o[1])
        if cv then Poser(o[1], t[o[1]] or cv:GetDefault()) end
    end
    file.Delete(AVANT_FILE)
end

-- A Kiri, l'horizon n'est pas le ciel 3D du moteur : ark_cycle_map.lua redessine une deuxieme scene a
-- chaque image. Son interrupteur existe deja (KIRI_SANS.ciel3d) ; sans elle il reste le ciel 2D et son voile.
local function CielKiri(coupe)
    KIRI_SANS = KIRI_SANS or {}
    KIRI_SANS.ciel3d = coupe or nil
end

-- Valeur d'un reglage (cl_fps_reglages.lua) au choix numero i ; false = celle que le joueur avait avant nos modes.
local function ValeurReglage(o, i)
    if o[i + 1] then return o[i + 1] end
    local s = file.Read(AVANT_FILE, "DATA")
    local cv = GetConVar(o[1])
    return s and (util.JSONToTable(s) or {})[o[1]] or cv and cv:GetDefault() or "0"
end
function ARK_FPS.Appliquer(liste, i)
    for _, o in ipairs(liste) do
        if o[2] == false then GarderAvant() end
        Poser(o[1], ValeurReglage(o, i))
    end
end
ARK_FPS.CielKiri = CielKiri

-- Restaure aussi les anciens choix lors du chargement ou d'un refresh Lua.
timer.Simple(0, RestoreWater)

local function ApplyBoost()
    RestoreWater()
    for _, o in ipairs(OPTS) do
        Poser(o[1], o[2])
    end
end

local function RestoreUltraExtras()
    CielKiri(false)
    for _, o in ipairs(ULTRA_OPTS) do
        Poser(o[1], o[3])
    end
    for _, o in ipairs(ULTRA_ARK) do
        Poser(o[1], o[3])
    end
    RendreAvant()
end

local function ApplyQuality()
    RestoreWater()
    for _, o in ipairs(OPTS) do
        Poser(o[1], o[3])
    end
    -- restaure aussi tout ce que l'ultra a pu toucher
    RestoreUltraExtras()
end

local function ApplyUltra()
    ApplyBoost()
    CielKiri(true)
    for _, o in ipairs(ULTRA_OPTS) do
        Poser(o[1], o[2])
    end
    for _, o in ipairs(ULTRA_ARK) do
        Poser(o[1], o[2])
    end
    GarderAvant()
    for _, o in ipairs(ULTRA_PERSO) do
        Poser(o[1], o[2])
    end
end

-- ── Persistance du choix ────────────────────────────────────────
local function GetChoice()
    local v = file.Read(CHOICE_FILE, "DATA")
    if v == "boost" or v == "quality" or v == "ultra" then return v end
    return nil
end

local function SetChoice(choice)
    file.Write(CHOICE_FILE, choice)
end

-- ── UI de choix ─────────────────────────────────────────────────
surface.CreateFont("ArkFPS_Title",  { font = "Chinese Rocks Rg", size = 34, weight = 500, antialias = true })
surface.CreateFont("ArkFPS_Card",   { font = "Chinese Rocks Rg", size = 26, weight = 500, antialias = true })
surface.CreateFont("ArkFPS_Text",   { font = "Acme", size = 17, weight = 400, antialias = true })
surface.CreateFont("ArkFPS_Small",  { font = "Acme", size = 15, weight = 400, antialias = true })

local COL_BG     = Color(18, 20, 30, 250)
local COL_PANEL  = Color(28, 31, 45, 255)
local COL_EDGE   = Color(50, 55, 75)
local COL_ORANGE = Color(255, 120, 40)
local COL_GREEN  = Color(90, 200, 120)
local COL_RED    = Color(235, 75, 75)
local COL_TXT    = Color(225, 228, 235)
local COL_MUTED  = Color(150, 155, 170)
-- Fluo du bandeau « RECOMMANDÉ » et du halo de la carte mise en avant.
local COL_NEON   = Color(255, 225, 70)
local COL_INK    = Color(20, 20, 25)

local _frame

local function CloseMenu()
    if IsValid(_frame) then _frame:Remove() end
    _frame = nil
end

ARK_FPS.Choix = GetChoice
function ARK_FPS.RetenirChoix()
    if not GetChoice() then SetChoice("quality") end
end

-- Repart du mode entier : les reglages changes un par un sont oublies.
function ARK_FPS.ChoisirMode(choice)
    SetChoice(choice)
    ARK_FPS.OublierPerso()
    ARK_FPS.Fils.Rearmer()
    if choice == "boost" then
        -- si on vient de l'ultra : remettre d'abord ses extras par defaut
        RestoreUltraExtras()
        ApplyBoost()
    elseif choice == "ultra" then
        ApplyUltra()
    else
        ApplyQuality()
    end
    hook.Run("ARK_FPS_Change")
end

local function Choose(choice)
    ARK_FPS.ChoisirMode(choice)
    if choice == "boost" then
        chat.AddText(COL_ORANGE, "[Arkaïa FPS] ", color_white,
            "Mode PERFORMANCE actif. Tape ", Color(255, 220, 120), "/fps", color_white, " pour changer d'avis.")
    elseif choice == "ultra" then
        chat.AddText(COL_RED, "[Arkaïa FPS] ", color_white,
            "Mode ULTRA actif : catalyseurs, auras, accessoires et animaux des autres masqués, brouillard rapproché, visages figés. ",
            Color(255, 220, 120), "/fps", color_white, " pour revenir.")
    else
        chat.AddText(COL_GREEN, "[Arkaïa FPS] ", color_white,
            "Mode QUALITÉ actif. Tape ", Color(255, 220, 120), "/fps", color_white, " pour changer d'avis.")
    end
    CloseMenu()
    ARK_FPS.Fils.Proposer()
end

-- Confirmation avant l'ultra : le rendu est volontairement appauvri.
-- Plus aucun rechargement de materiaux ici — c'est ce qui gelait puis faisait
-- crasher : l'ultra ne touche plus qu'a des reglages legers et a NOS propres
-- options d'affichage, appliquees instantanement.
local function ConfirmUltra()
    Derma_Query(
        "Le mode ULTRA allège le rendu pour les PC très faibles :\n\n"
        .. "• les accessoires et les sacs des autres joueurs ne sont\n"
        .. "  plus affichés (masques, chapeaux et armes restent)\n"
        .. "• catalyseurs, empreintes, auras, animaux et familiers\n"
        .. "  des autres masqués (une recharge reste visible)\n"
        .. "• brouillard rapproché : plus rien au-delà de 65 mètres\n"
        .. "  (95 en combat), joueurs compris. Seules les grosses\n"
        .. "  techniques restent visibles. Horizon retiré\n"
        .. "• visages figés\n"
        .. "• pluie forte réduite, effets visuels simplifiés\n\n"
        .. "Ça ne change RIEN pour les autres : eux te voient normalement.\n"
        .. "Tu peux revenir à tout moment avec /fps.",
        "Activer le mode ULTRA ?",
        "Activer", function() Choose("ultra") end,
        "Annuler", function() end
    )
end

-- Hauteur du bandeau « RECOMMANDÉ » et surelevation de la carte mise en avant.
-- La carte recommandee monte de RECO_LIFT et grandit d'autant : son bas reste
-- aligne sur les deux autres, seul son haut depasse, juste sous le sous-titre.
local RECO_STRIP, RECO_LIFT = 22, 12

-- `recommended` : la carte est mise en avant sans rien imposer. Bandeau fluo en
-- tete, halo qui respire sur le bord, bouton deja en plein (les deux autres ne
-- se remplissent qu'au survol). Le joueur garde les trois choix sous la main.
local function BuildCard(parent, x, w, h, titleTxt, titleCol, lines, btnTxt, onClick, current, recommended)
    local top = recommended and RECO_STRIP or 0
    if recommended then h = h + RECO_LIFT end

    local card = vgui.Create("DPanel", parent)
    card:SetPos(x, recommended and (84 - RECO_LIFT) or 84)
    card:SetSize(w, h)
    card.Paint = function(_, cw, ch)
        draw.RoundedBox(8, 0, 0, cw, ch, COL_PANEL)
        if recommended then
            -- Halo : trois anneaux vers l'interieur, alpha qui respire. Le
            -- panel clippe son dessin, on ne peut pas deborder vers l'exterieur.
            local pulse = 0.55 + 0.45 * math.sin(RealTime() * 2.5)
            for i = 1, 3 do
                surface.SetDrawColor(COL_NEON.r, COL_NEON.g, COL_NEON.b, (130 - i * 35) * pulse)
                surface.DrawOutlinedRect(i - 1, i - 1, cw - (i - 1) * 2, ch - (i - 1) * 2, 1)
            end
            draw.RoundedBoxEx(8, 0, 0, cw, RECO_STRIP, COL_NEON, true, true, false, false)
            draw.SimpleText("★  RECOMMANDÉ  ★", "ArkFPS_Small", cw / 2, RECO_STRIP / 2, COL_INK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            surface.SetDrawColor(current and titleCol or COL_EDGE)
            surface.DrawOutlinedRect(0, 0, cw, ch, current and 2 or 1)
        end
        draw.SimpleText(titleTxt, "ArkFPS_Card", cw / 2, top + 18, titleCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if current then
            draw.SimpleText("— votre choix actuel —", "ArkFPS_Small", cw / 2, top + 38, COL_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local y = top + 56
        for _, line in ipairs(lines) do
            draw.SimpleText(line[1], "ArkFPS_Text", 14, y, line[2] or COL_TXT)
            y = y + 20
        end
    end

    -- Couleurs du bouton posees UNE fois ici, jamais dans le Paint.
    local dim = Color(titleCol.r, titleCol.g, titleCol.b, 60)

    local btn = vgui.Create("DButton", card)
    btn:SetText("")
    btn:SetSize(w - 28, 38)
    btn:SetPos(14, h - 52)
    btn.Paint = function(self, bw, bh)
        local hovered = self:IsHovered()
        local filled = hovered or recommended
        draw.RoundedBox(6, 0, 0, bw, bh,
            (recommended and hovered) and COL_NEON or (filled and titleCol or dim))
        draw.SimpleText(btnTxt, "ArkFPS_Card", bw / 2, bh / 2,
            filled and COL_INK or titleCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btn.DoClick = onClick
    return card
end

function ARK_FPS_OpenMenu()
    if ARK_FPS.Menu and ARK_UI then ARK_FPS.Menu() return end   -- ecran des reglages (cl_ark_fps_ecran.lua)
    CloseMenu()

    local sw, sh = ScrW(), ScrH()
    local W, H = math.min(1080, sw - 80), 470

    _frame = vgui.Create("DFrame")
    _frame:SetSize(W, H)
    _frame:Center()
    _frame:SetTitle("")
    _frame:ShowCloseButton(false)
    _frame:SetDraggable(false)
    _frame:MakePopup()
    _frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, COL_BG)
        surface.SetDrawColor(COL_EDGE)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("PERFORMANCE OU QUALITÉ ?", "ArkFPS_Title", w / 2, 28, COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Choisis ton rendu — modifiable à tout moment avec /fps", "ArkFPS_Text", w / 2, 54, COL_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Ce choix n'est demandé qu'une seule fois.", "ArkFPS_Small", w / 2, h - 16, COL_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local current = GetChoice()
    local cardW = (W - 80) / 3
    local cardH = H - 130

    BuildCard(_frame, 20, cardW, cardH,
        "QUALITÉ", COL_GREEN, {
            { "Le jeu tel qu'il est pensé :" },
            { "" },
            { "+ Ombres et lumières dynamiques", COL_GREEN },
            { "+ Particules et effets complets", COL_GREEN },
            { "+ Reflets d'eau, décals, détails", COL_GREEN },
            { ARK_FPS.Fils.Actif() and "+ Rendu multicoeur (threading)" or "", COL_GREEN },
            { "Pour un PC solide qui tient", COL_MUTED },
            { "60 FPS sans forcer.", COL_MUTED },
        },
        "GARDER LA QUALITÉ", function() Choose("quality") end,
        current == "quality")

    BuildCard(_frame, 40 + cardW, cardW, cardH,
        "PERFORMANCE", COL_ORANGE, {
            { "Le meilleur rapport qualité / FPS", COL_NEON },
            { "+30 à 100 FPS selon ton PC :" },
            { "" },
            { "+ Rendu multicoeur (threading)", COL_ORANGE },
            { "+ Reflets d'eau conservés", COL_ORANGE },
            { "- Ombres désactivées", COL_MUTED },
            { "- Moins de décals et de débris", COL_MUTED },
            { "" },
            { "Rare : si ça crash, tape /fpsreset.", COL_MUTED },
        },
        "ACTIVER LE BOOST", function() Choose("boost") end,
        current == "boost", true)

    BuildCard(_frame, 60 + cardW * 2, cardW, cardH,
        "ULTRA", COL_RED, {
            { "PC très faibles uniquement :" },
            { "" },
            { "+ Tout le mode PERFORMANCE", COL_RED },
            { "+ Chez les autres : accessoires, sacs,", COL_RED },
            { "  catalyseurs, auras, animaux CACHÉS", COL_RED },
            { "  (masques et armes restent)", COL_RED },
            { "+ Brouillard à 65 m, horizon coupé", COL_RED },
            { "+ Pluie réduite, visages figés", COL_RED },
            { "- Le rendu sera MOCHE, assumé", COL_MUTED },
            { "" },
            { "Les autres te voient normalement.", COL_MUTED },
            { "Effet immédiat.", COL_MUTED },
        },
        "ACTIVER L'ULTRA", ConfirmUltra,
        current == "ultra")
end

-- La question posee a l'arrivee est dans cl_fps_choix.lua.

-- ── Re-application silencieuse a chaque session (cvars non archivees) ──
-- Les cvars LOURDES (reload materiaux) ne bougent QU'ICI : appliquees si
-- ultra, restaurees sinon (no-op quand deja aux valeurs par defaut).
-- Re-application ETALEE, une commande par frame.
--
-- C'est ce bloc qui faisait crasher et geler les joueurs a la connexion : il
-- envoyait une quarantaine de RunConsoleCommand dans la MEME frame, a
-- InitPostEntity + 6 s — c'est-a-dire en plein chargement du client — dont des
-- mat_* qui forcent un rechargement COMPLET des materiaux. Ces mat_* ont ete
-- retirees ; l'etalement traite le reste, parce qu'un paquet de commandes d'un
-- coup reste un pic meme quand chacune est benigne.
--
-- Le delai passe de 6 a 15 s : a 6 s le client charge encore ses materiaux et
-- ses modeles, c'est le pire moment pour lui demander quoi que ce soit.
local FileCommandes, TeteCmd, QueueCmd = {}, 1, 0

local function EnfilerCommandes(liste, colonne)
    for _, o in ipairs(liste) do
        QueueCmd = QueueCmd + 1
        FileCommandes[QueueCmd] = { o[1], o[colonne] }
    end
end

hook.Add("Think", "ARK_FPS_DrainCommandes", function()
    if TeteCmd > QueueCmd then
        if QueueCmd > 0 then FileCommandes, TeteCmd, QueueCmd = {}, 1, 0 end
        return
    end
    local cmd = FileCommandes[TeteCmd]
    FileCommandes[TeteCmd] = nil
    TeteCmd = TeteCmd + 1
    if cmd then Poser(cmd[1], cmd[2]) end
end)

hook.Add("InitPostEntity", "ARK_FPS_Reapply", function()
    timer.Simple(15, function()
        EnfilerCommandes(WATER_OPTS, 2)
        local c = GetChoice()
        if c == "boost" then
            -- meme ordre que le clic (Choose) : extras de l'ultra remis d'abord, puis
            -- OPTS. Dans l'autre sens, les cvars communes aux deux listes (repli des
            -- particules, lod_TransitionDist) repartaient a leur valeur par defaut.
            EnfilerCommandes(ULTRA_OPTS, 3)
            EnfilerCommandes(ULTRA_ARK, 3)
            EnfilerCommandes(OPTS, 2)
            if not ARK_FPS.AvantUtile() then RendreAvant() end   -- ne fait rien si le joueur n'etait pas en ultra
        elseif c == "ultra" then
            CielKiri(true)
            EnfilerCommandes(OPTS, 2)
            EnfilerCommandes(ULTRA_OPTS, 2)
            EnfilerCommandes(ULTRA_ARK, 2)
            -- valeurs du joueur gardees AVANT que la file ne pose celles de l'ultra
            -- (joueur passe en ultra avec une version d'avant le 12/12 : rien de garde encore)
            GarderAvant()
            EnfilerCommandes(ULTRA_PERSO, 2)
        else
            EnfilerCommandes(OPTS, 3)
            EnfilerCommandes(ULTRA_OPTS, 3)
            EnfilerCommandes(ULTRA_ARK, 3)
            if not ARK_FPS.AvantUtile() then RendreAvant() end   -- ne fait rien si le joueur n'etait pas en ultra
        end
        ARK_FPS.ChaquePerso(function(liste, i, id, v)
            local l = {}
            for k, o in ipairs(liste) do l[k] = { o[1], ValeurReglage(o, i) } end
            EnfilerCommandes(l, 2)
            if id == "ciel" then CielKiri(v == 1) end
        end)
    end)
end)

-- ── Commandes ───────────────────────────────────────────────────
-- Secours : remet TOUT aux valeurs par defaut (anciens boosts inclus), multicoeur coupe a la prochaine connexion.
local function Reinitialiser()
    ARK_FPS.ChoisirMode("quality")
    ARK_FPS.Fils.Couper("reset")
    hook.Run("ARK_FPS_Change")
    chat.AddText(COL_GREEN, "[Arkaïa FPS] ", color_white, "Paramètres remis aux valeurs par défaut.")
    ARK_FPS.Fils.Proposer()
end

hook.Add("OnPlayerChat", "ARK_FPS_Chat", function(ply, text)
    if ply ~= LocalPlayer() then return end
    local cmd = string.lower(string.Trim(text or ""))
    if cmd == "/fps" or cmd == "!fps" or cmd == "/fpsboost" then
        ARK_FPS_OpenMenu()
        return true
    elseif cmd == "/fpsreset" then
        Reinitialiser()
        return true
    end
end)

concommand.Add("ark_fps_menu", ARK_FPS_OpenMenu)

-- Chemin FIABLE : le serveur attrape /fps dans PlayerSay (le chatbox SCB court-circuite
-- le OnPlayerChat client) et nous demande d'ouvrir le menu ici.
net.Receive("ARK_FPS_OpenMenu", function()
    ARK_FPS_OpenMenu()
end)

net.Receive("ARK_FPS_Reset", Reinitialiser)

print("[ARK FPS] Choix performance/qualité chargé — /fps pour ouvrir le menu")

