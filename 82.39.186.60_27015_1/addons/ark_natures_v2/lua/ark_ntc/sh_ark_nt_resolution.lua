-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_resolution.lua
-- ───────────────────────────────────────────────────────────────
-- Résolution des assets d'origine (« arkaia-game::Nom ») vers GMod, par les
-- tables générées de sh_ark_nt_assets.lua (ANIMS, SONS, VFX, MAILLAGES,
-- DECALS). Un asset absent ne fait rien : une ligne de journal par nom,
-- jamais d'erreur Lua.
-- ───────────────────────────────────────────────────────────────

local C = ARK_NTC.Config
local A = ARK_NTC.Assets or {}
ARK_NTC.Assets = A
A.ANIMS = A.ANIMS or {}
A.SONS = A.SONS or {}
A.VFX = A.VFX or {}
A.MAILLAGES = A.MAILLAGES or {}
A.DECALS = A.DECALS or {}
A.SONS_BOUCLE = A.SONS_BOUCLE or {}
A.SONS_VARIANTES = A.SONS_VARIANTES or {}
A.SONS_VOIES = A.SONS_VOIES or {}
A.ANIMS_VITESSE = A.ANIMS_VITESSE or {}
A.DUREES = A.DUREES or {}

function ARK_NTC.NomAsset(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^[%w%-_]+::", ""))
end

local TABLES = {anim = "ANIMS", son = "SONS", vfx = "VFX", maillage = "MAILLAGES", decal = "DECALS"}
local NOMS = {anim = "anim", son = "son", vfx = "VFX", maillage = "maillage", decal = "décal"}

-- facteur de lecture d'une anim (wOS à 30 i/s contre 25 dans l'original, etc.)
function ARK_NTC.VitesseAnim(nom)
    -- séquence déjà jouée sur sa durée d'origine par ARK_AA (DureeNanos) : pas de double correction
    local seq = A.ANIMS[ARK_NTC.NomAsset(nom)]
    if seq and ARK_AA and ARK_AA.DureeNanos and ARK_AA.DureeNanos[seq] then return 1 end
    return A.ANIMS_VITESSE[ARK_NTC.NomAsset(nom)] or 1
end

-- PCF présents : ajoutés et leurs systèmes précachés au chargement
local pcfPresents = {}
local function PCF(fichier)
    if pcfPresents[fichier] == nil then
        pcfPresents[fichier] = file.Exists(fichier, "GAME") and true or false
        if pcfPresents[fichier] then game.AddParticles(fichier) end
    end
    return pcfPresents[fichier]
end

local precaches = {}
local function Precacher(s)
    if type(s) ~= "string" or precaches[s] then return end
    PrecacheParticleSystem(s)
    precaches[s] = true
end
-- (03/12, extrait) seuls les effets de la liste blanche sont précachés (sh_ark_nt_extrait.lua)
for k, v in pairs(A.VFX) do
    if (not ARK_NTC.VfxAutorise or ARK_NTC.VfxAutorise(k)) and type(v) == "table" and v.pcf and v.systeme and PCF(v.pcf) then
        Precacher(v.systeme)
        -- variantes cuites (même PCF que le système de base)
        for _, x in ipairs(type(v.variantes) == "table" and v.variantes or {}) do
            if type(x) == "table" then Precacher(x.systeme) end
        end
    end
end

local sonsPresents = {}
local function SonPresent(chemin)
    if sonsPresents[chemin] == nil then sonsPresents[chemin] = file.Exists("sound/" .. chemin, "GAME") and true or false end
    return sonsPresents[chemin]
end

ARK_NTC.Manquants = ARK_NTC.Manquants or {}

local function Manquant(genre, cle)
    local l = ARK_NTC.Manquants
    l[genre] = l[genre] or {}
    if l[genre][cle] then return end
    l[genre][cle] = true
    if C.JOURNAL_ASSETS then ARK_NTC.Log("asset absent (" .. NOMS[genre] .. ", sans effet) : " .. cle) end
end

-- nom d'origine -> valeur GMod (séquence, chemin de son, {pcf, systeme}, modèle, matériau) ou nil
function ARK_NTC.Resoudre(genre, nom)
    local cle = ARK_NTC.NomAsset(nom)
    local t = A[TABLES[genre] or ""]
    local v = t and t[cle]
    -- (03/12, extrait) effet hors liste blanche : absent (sh_ark_nt_extrait.lua)
    if genre == "vfx" and ARK_NTC.VfxAutorise and not ARK_NTC.VfxAutorise(cle) then v = nil end
    if genre == "vfx" and type(v) == "table" then
        if not (v.pcf and v.systeme and PCF(v.pcf)) then v = nil end
    elseif genre == "son" and v then
        if not SonPresent(v) then v = nil end
    end
    if v == nil or v == false then
        Manquant(genre, cle)
        return nil
    end
    return v
end

-- son joué en boucle : fichier à boucle native s'il existe (2e retour vrai), sinon le son normal
function ARK_NTC.ResoudreSonBoucle(nom)
    local b = A.SONS_BOUCLE[ARK_NTC.NomAsset(nom)]
    if b and SonPresent(b) then return b, true end
    return ARK_NTC.Resoudre("son", nom), false
end

-- inventaire des assets demandés par les jutsus (banc, diagnostic)
ARK_NTC.AssetsVus = ARK_NTC.AssetsVus or {}
function ARK_NTC.NoterAsset(genre, nom)
    if type(nom) ~= "string" then return end
    local cle = ARK_NTC.NomAsset(nom)
    ARK_NTC.AssetsVus[genre] = ARK_NTC.AssetsVus[genre] or {}
    ARK_NTC.AssetsVus[genre][cle] = true
    if ARK_NTC.OnAsset then ARK_NTC.OnAsset(genre, cle) end
end

