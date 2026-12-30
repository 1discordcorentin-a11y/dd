-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_fps_reglages.lua
-- Les reglages de FPS un par un (16/12/2026, Slayn : « laisser aux gens pouvoir modifier »).
--
-- Un joueur choisit un mode dans /fps, puis change ce qu'il veut. Ses changements sont gardes a part
-- (data/ark_fps_reglages.json), reposes a chaque connexion par-dessus son mode, et oublies quand il rechoisit un mode.
-- Ce fichier ne dessine rien : l'ecran lit ARK_FPS.REGLAGES et appelle Lire / Poser / EnAttente / ChoisirMode.
-- Les modes eux-memes sont dans cl_fpsboost.lua, le multicoeur dans cl_fps_multicoeur.lua.
--
-- Regle d'equite : aucun reglage n'efface ce derriere quoi on peut se cacher, ni un danger. D'ou l'absence des petits
-- decors, des permaprops et des techniques des autres. Absents aussi parce qu'ils ne changent rien : le detail des
-- personnages (catalogue des modeles alleges vide depuis le 08/09) et celui des decors (presque aucun modele n'en a).

if SERVER then return end

ARK_FPS = ARK_FPS or {}
local F = ARK_FPS
local FICHIER = "ark_fps_reglages.json"

F.MODES = {
    { id = "quality", nom = "Qualité" },
    { id = "boost",   nom = "Performance" },
    { id = "ultra",   nom = "Ultra" },
}

-- gain : 3 a 1 = mesure le 16/12/2026 sur la vraie map (multicoeur -45 % du temps d'une image, vue courte -6 a -44 %
-- selon l'endroit, montagnes -7 a -18 %), 0 = mesure et nul, nil = pas mesure.
-- cv : { convar, valeur du 1er choix, du 2e, du 3e } ; false = la valeur que le joueur avait avant nos modes.
F.REGLAGES = {
    { id = "multi", nom = "Multicœur", gain = 3, rejoindre = true,
      choix = { { 0, "Coupé" }, { 1, "Activé" } }, modes = { quality = 0, boost = 1, ultra = 1 },
      -- allume par le joueur lui-meme (autoexec) : on n'y touche pas
      dispo = function() return not F.FilsPerso end },

    { id = "vue", nom = "Distance de vue", gain = 2,
      choix = { { 0, "Normale" }, { 5000, "Moyenne" }, { 3500, "Courte" } }, modes = { quality = 0, boost = 0, ultra = 3500 },
      cv = { { "ark_ultra_vue", "0", "5000", "3500" } },
      dispo = function()
          local ok = GetConVar("ark_ultra_vue_ok")
          return not ok or ok:GetString() ~= "0"
      end },

    { id = "ciel", nom = "Montagnes au loin", gain = 2,
      choix = { { 0, "Affichées" }, { 1, "Cachées" } }, modes = { quality = 0, boost = 0, ultra = 1 },
      cv = { { "r_3dsky", "1", "0" } } },

    { id = "accessoires", nom = "Accessoires et auras",
      choix = { { 0, "Tous" }, { 1, "Proches" }, { 2, "Les miens" } }, modes = { quality = 0, boost = 0, ultra = 2 },
      cv = { { "ark_hide_cosmetics", "0", "0", "1" }, { "ark_cosmetic_cull_dist", "1732", "800", "800" } } },

    { id = "animaux", nom = "Animaux",
      choix = { { 0, "Tous" }, { 1, "Le mien" } }, modes = { quality = 0, boost = 0, ultra = 1 },
      cv = { { "ark_ultra_sans_compagnons", "0", "1" } } },

    { id = "visages", nom = "Visages",
      choix = { { 0, "Animés" }, { 1, "Figés" } }, modes = { quality = 0, boost = 0, ultra = 1 },
      cv = { { "ark_face_anim", false, "0" } } },

    { id = "impacts", nom = "Impacts et débris",
      choix = { { 0, "Tous" }, { 1, "Réduits" } }, modes = { quality = 0, boost = 1, ultra = 1 },
      cv = { { "r_decals", "2048", "32" }, { "r_drawmodeldecals", "1", "0" }, { "r_drawflecks", "1", "0" },
          { "cl_ejectbrass", "1", "0" }, { "cl_phys_props_enable", "1", "0" }, { "cl_phys_props_max", "300", "0" },
          { "props_break_max_pieces", "-1", "0" } } },

    { id = "ombres", nom = "Ombres", gain = 0,
      choix = { { 0, "Affichées" }, { 1, "Coupées" } }, modes = { quality = 0, boost = 1, ultra = 1 },
      cv = { { "r_shadows", "1", "0" }, { "r_shadowmaxrendered", "32", "0" }, { "nb_shadow_dist", "400", "0" } } },

    -- Pas un réglage de FPS : il ne suit aucun mode et ne fait pas passer en « Personnalisé » (convar à part).
    -- N'allège que des effets d'écran (cl_ark_vue_degagee.lua) : rien derrière quoi on se cache, aucun danger.
    { id = "degagee", nom = "Vue dégagée en bataille", choix = { { 0, "Non" }, { 1, "Oui" } }, modes = {},
      convar = "ark_vue_degagee", dispo = function() return ARK_VUE ~= nil end },
    -- Allumé par défaut : un seul total qui monte par cible au lieu d'une pile de chiffres (cl_damage.lua).
    { id = "degats", nom = "Chiffres de dégâts regroupés", choix = { { 0, "Non" }, { 1, "Oui" } }, modes = {},
      convar = "ark_degats_groupes", dispo = function() return GetConVar("ark_degats_groupes") ~= nil end },
    -- Allumé par défaut : le total blanc au-dessus de la cible en fin de combo (cl_degats_recap.lua).
    { id = "recap", nom = "Récap des dégâts du combo", choix = { { 0, "Non" }, { 1, "Oui" } }, modes = {},
      convar = "ark_degats_recap", dispo = function() return GetConVar("ark_degats_recap") ~= nil end },
}

local PAR_ID = {}
for _, r in ipairs(F.REGLAGES) do PAR_ID[r.id] = r end

local s = file.Read(FICHIER, "DATA")
local P = s and util.JSONToTable(s) or {}      -- [id] = choix du joueur, different de son mode

local function Rang(r, v)
    for i, c in ipairs(r.choix) do if c[1] == v then return i end end
end
-- une mise a jour peut retirer un reglage ou un choix
for id, v in pairs(P) do if not PAR_ID[id] or not PAR_ID[id].cv or not Rang(PAR_ID[id], v) then P[id] = nil end end

local function Ecrire()
    if next(P) then file.Write(FICHIER, util.TableToJSON(P)) else file.Delete(FICHIER) end
end

local function DuMode(r)
    if r.id == "multi" then return F.Fils.DuMode() and 1 or 0 end
    return r.modes[F.Base()]
end

function F.Base() return F.Choix and F.Choix() or "quality" end
function F.Mode()
    if next(P) or F.Fils.Choisi() ~= nil then return "perso" end
    return F.Choix and F.Choix() or nil     -- cl_fpsboost.lua pas recu par le joueur : le menu Echap s'ouvre quand meme
end

function F.Lire(id)
    if id == "multi" then return F.Fils.Voulu() and 1 or 0 end
    local r = PAR_ID[id]
    if not r then return end
    if r.convar then
        local c = GetConVar(r.convar)
        return c and c:GetInt() or 0
    end
    if P[id] ~= nil then return P[id] end
    return DuMode(r)
end

function F.Poser(id, v)
    local r = PAR_ID[id]
    local i = r and Rang(r, v)
    if not i then return end
    if r.convar then
        local c = GetConVar(r.convar)
        if c then c:SetInt(v) end
        hook.Run("ARK_FPS_Change")
        return
    end
    F.RetenirChoix()          -- un joueur qui n'avait rien choisi part de la qualite
    if id == "multi" then
        F.Fils.Rearmer()      -- un choix a la main efface une coupure passee
        if v == DuMode(r) then F.Fils.Choisir(nil) else F.Fils.Choisir(v == 1) end
        if v == 1 and F.Fils.Arrete() then
            chat.AddText(Color(255, 220, 120), "[Arkaïa FPS] ", color_white, "Le multicœur est coupé pour tous en ce moment. Ton choix est gardé.")
        end
    else
        P[id] = v ~= DuMode(r) and v or nil
        Ecrire()
        F.Appliquer(r.cv, i)
        if id == "ciel" then F.CielKiri(v == 1) end
    end
    hook.Run("ARK_FPS_Change")
end

-- Ce qui ne s'appliquera qu'a la prochaine connexion.
function F.EnAttente(id)
    local n = F.Fils.EnAttente() and 1 or 0
    if not id then return n end
    return id == "multi" and n == 1
end

-- ── Pour cl_fpsboost.lua ────────────────────────────────────────
-- Les changements du joueur, dans l'ordre de la liste : f(cv, rang du choix, id, valeur).
function F.ChaquePerso(f)
    for _, r in ipairs(F.REGLAGES) do
        if P[r.id] ~= nil then f(r.cv, Rang(r, P[r.id]), r.id, P[r.id]) end
    end
end
-- Un reglage « valeur d'avant » est-il change hors ultra ? Sa valeur d'origine doit alors rester gardee.
function F.AvantUtile() return P.visages ~= nil end
function F.OublierPerso()
    P = {}
    Ecrire()
    F.Fils.Choisir(nil)
end

