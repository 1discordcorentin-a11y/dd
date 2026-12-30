-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_lod.lua
-- Les LOD concernent uniquement les personnages du monde. Le modele proche,
-- le personnage local et les apercus gardent leur geometrie d'origine.
if SERVER then return end

if ARK_PERSONNAGES_LOD and ARK_PERSONNAGES_LOD.Restaurer then
    ARK_PERSONNAGES_LOD.Restaurer()
end

local L = {}
ARK_PERSONNAGES_LOD = L
local catalogue = include("ark_characters/cl_characters_lod_catalogue.lua") or {}
local catalogueActif = next(catalogue) ~= nil
local active = CreateClientConVar("ark_personnages_lod", "1", true, false,
    "Alleger les modeles de personnages a distance, sans changer les animations", 0, 1)
local premier = CreateClientConVar("ark_personnages_lod_distance", "700", true, false,
    "Distance du premier niveau de detail des personnages", 400, 2000)
local second = CreateClientConVar("ark_personnages_lod_distance2", "1400", true, false,
    "Distance du second niveau de detail des personnages", 800, 4000)
local geres = setmetatable({}, { __mode = "k" })
local niveaux = setmetatable({}, { __mode = "k" })
local disponibles = {}
local vue = { frame = -1 }
local actif, seuil1, seuil2
local function Reglages()
    actif = active:GetBool()
    seuil1 = premier:GetFloat()
    seuil2 = math.max(second:GetFloat(), seuil1 + 200)
end
Reglages()
for _, nom in ipairs({"ark_personnages_lod_distance", "ark_personnages_lod_distance2"}) do
    cvars.AddChangeCallback(nom, Reglages, "ARK_PersonnagesLOD_Reglages")
end

local function UInt(data, pos)
    local a, b, c, d = string.byte(data, pos, pos + 3)
    if not d then return nil end
    return a + b * 256 + c * 65536 + d * 16777216
end

local function Disponible(modele)
    if disponibles[modele] ~= nil then return disponibles[modele] end
    local attendu = catalogue[modele]
    if not attendu then return false end
    -- Verifier les trois fichiers : une ancienne copie locale peut masquer
    -- une partie du Workshop. Aucun niveau n'est force sur un lot incomplet.
    local function Entete(chemin, taille, longueur)
        local f = file.Open(chemin, "rb", "GAME")
        if not f then return nil end
        local header = f:Size() == taille and f:Read(longueur) or nil
        f:Close()
        if isstring(header) and #header == longueur then return header end
    end
    local base = string.sub(modele, 1, -5)
    local vtx = Entete(base .. ".dx90.vtx", attendu.vtxBytes, 36)
    local vvd = Entete(base .. ".vvd", attendu.vvdBytes, 28)
    local mdl = Entete(modele, attendu.mdlBytes, 12)
    local ok = vtx and vvd and mdl
        and UInt(vtx, 1) == 7 and UInt(vtx, 17) == attendu.checksum
        and UInt(vtx, 21) == attendu.niveaux
        and string.sub(vvd, 1, 4) == "IDSV" and UInt(vvd, 5) == 4
        and UInt(vvd, 9) == attendu.checksum and UInt(vvd, 13) == attendu.niveaux
        and string.sub(mdl, 1, 4) == "IDST" and UInt(mdl, 9) == attendu.checksum
    disponibles[modele] = ok or false
    return disponibles[modele]
end

local function Retablir(ent)
    if geres[ent] then
        if IsValid(ent) then ent:SetLOD(geres[ent].detailFixe and 0 or -1) end
        geres[ent] = nil
    end
end

function L.Restaurer()
    for ent in pairs(geres) do Retablir(ent) end
    niveaux = setmetatable({}, { __mode = "k" })
end

local function Poser(ent, niveau, detailFixe)
    if not IsValid(ent) then return end
    local modele = ent:GetModel() or ""
    local precedent = geres[ent]
    if precedent and precedent.modele == modele and precedent.niveau == niveau then return end
    if not detailFixe and not Disponible(string.lower(modele)) then Retablir(ent) return end
    if not precedent or precedent.modele ~= modele or precedent.niveau ~= niveau then
        ent:SetLOD(niveau)
        geres[ent] = { modele = modele, niveau = niveau, detailFixe = detailFixe }
    end
end

-- Bande de stabilite : les joueurs qui longent un seuil ne changent pas de
-- maillage a chaque petit mouvement. Un zoom revient immediatement au detail.
function L.Niveau(distance, precedent, seuil1, seuil2)
    local marge = 0.08
    if precedent == 2 and distance >= seuil2 * (1 - marge) then return 2 end
    if distance > seuil2 * (1 + marge) then return 2 end
    if precedent and precedent >= 1 and distance >= seuil1 * (1 - marge) then return 1 end
    if distance > seuil1 * (1 + marge) then return 1 end
    return 0
end

hook.Add("RenderScene", "ARK_PersonnagesLOD_Vue", function(origin, angles, fov)
    if not actif or not catalogueActif then return end
    vue.frame = FrameNumber()
    vue.origin = origin
    vue.zoom = math.tan(math.rad(math.Clamp(fov or 90, 10, 150) * 0.5))
end)

-- Une fois par joueur et par image : SetLOD est persistant, et un joueur est
-- dessine ~8 fois par image en foule (scene, ombre, refraction de l'eau...).
local _faitCetteImage = setmetatable({}, {__mode = "k"})

hook.Add("PrePlayerDraw", "ARK_PersonnagesLOD_Distance", function(ply)
    if not IsValid(ply) then return end
    if ARK_OutlinePass then return end
    local image = FrameNumber()
    if _faitCetteImage[ply] == image then return end
    _faitCetteImage[ply] = image
    -- Les LOD distants des tetes/coiffures presentent une regression en jeu.
    -- Garder leur geometrie originale, meme si le pilote de distance est coupe.
    local tete = ply.ARKHead
    if IsValid(tete) then
        Poser(tete, 0, true)
        Poser(tete.ArkCheveux, 0, true)
    end
    if not actif or not catalogueActif then Retablir(ply) return end
    -- Un corps absent du lot (ou un ancien Workshop) ne peut recevoir aucun
    -- LOD : ne pas calculer sa distance, son zoom et son niveau pour rien.
    local modele = ply:GetModel() or ""
    local precedent = geres[ply]
    if not precedent or precedent.modele ~= modele then
        if not Disponible(string.lower(modele)) then
            Retablir(ply)
            niveaux[ply] = nil
            return
        end
    end
    local niveau = 0
    if ply ~= LocalPlayer() then
        local origine = vue.frame == FrameNumber() and vue.origin or EyePos()
        local zoom = vue.frame == FrameNumber() and vue.zoom or 1
        local taille = math.max(ply:GetModelScale(), 0.1) / 0.85
        local distance = math.sqrt(ply:GetPos():DistToSqr(origine)) * zoom / taille
        -- Guerre fluide (cl_guerre_fluide.lua) : sous charge, les niveaux allégés arrivent plus tôt, jamais plus tard
        local g1, g2 = ARK_GF_LOD1, ARK_GF_LOD2
        niveau = L.Niveau(distance, niveaux[ply], (g1 and g1 < seuil1) and g1 or seuil1,
            (g2 and g2 < seuil2) and g2 or seuil2)
    end
    niveaux[ply] = niveau
    Poser(ply, niveau)
end)

cvars.AddChangeCallback("ark_personnages_lod", function(_, _, valeur)
    Reglages()
    if tonumber(valeur) == 0 then L.Restaurer() end
end, "ARK_PersonnagesLOD_Activation")

concommand.Add("ark_personnages_lod_etat", function()
    local n, dispo = 0, 0
    for modele in pairs(catalogue) do
        n = n + 1
        if Disponible(modele) then dispo = dispo + 1 end
    end
    print(string.format("[ARK LOD] %s | %d/%d modeles installes | distances %.0f / %.0f",
        active:GetBool() and (catalogueActif and "actif" or "sans catalogue") or "desactive", dispo, n,
        premier:GetFloat(), math.max(second:GetFloat(), premier:GetFloat() + 200)))
    local compte = { [0] = 0, 0, 0 }
    for ent, choix in pairs(geres) do
        if IsValid(ent) then compte[choix.niveau] = compte[choix.niveau] + 1 end
    end
    print(string.format("[ARK LOD] Entites gerees : proche %d | intermediaire %d | lointain %d",
        compte[0], compte[1], compte[2]))
    print("[ARK LOD] Tetes, coiffures et apercus : detail maximal. Distance appliquee aux corps compatibles.")
end)

