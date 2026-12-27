-- oink.industries
-- lua source: lua/autorun/client/mrp_manche_gign.lua
-- Manche du GIGN à la première personne.
-- Le haut de cette manche est accroché aux clavicules. Beaucoup de modèles de vue n'ont pas ces os, et celui du
-- bandage les a posés à l'œil du joueur : la manche s'étire alors devant l'écran. D'autres ont de vraies clavicules, mais
-- leurs animations déplacent le bras sans elles (Milkor : 69 à 94 unités au lieu de 6) : c'est jugé sur la distance.
-- Ici, clavicules et haut du dos sont replacés d'après le bras, pour les six mains du GIGN seulement.
-- Aucun hook : un contrôle dix fois par seconde, et un calcul posé sur les mains du joueur local si elles sont du GIGN.
local CLE = "MRPMancheGIGN"
local ancien = _G[CLE]
if ancien and ancien.Arrete then ancien.Arrete() end
local M = {
    epaule = 0.5, -- taille du haut de l'épaule, qui passe sinon devant la vue pendant le bandage. 1 : taille du modèle
    limite = 20,  -- distance clavicule-bras au-delà de laquelle la manche est replacée. Repos : 6 ; objets sains : 18,4 au plus
    poses = 0,    -- nombre de calculs posés depuis le chargement, pour le contrôle
}
_G[CLE] = M

local MAINS = {}
for _, visage in ipairs({"white_01", "white_02", "african", "asian", "greek", "persian"}) do
    MAINS["models/marnal/gign/hands/gign_" .. visage .. ".mdl"] = true
end

local OS = "ValveBiped.Bip01_"
local function repere(position, angles)
    local m = Matrix()
    m:SetTranslation(position)
    m:SetAngles(angles)
    return m
end
-- Pose de repos des mains du GIGN, la même sur les six modèles : clavicule vue du bras, haut du dos vu de la clavicule droite.
local COTES = {
    {bras = OS .. "L_UpperArm", clavicule = OS .. "L_Clavicle", ecart = repere(Vector(-5.0194, 0.2695, -3.3273), Angle(-33.501, -3.075, 90.606))},
    {bras = OS .. "R_UpperArm", clavicule = OS .. "R_Clavicle", ecart = repere(Vector(-5.0194, 0.2695, 3.3274), Angle(33.501, -3.076, -94.722))},
}
local DOS = repere(Vector(-1.3561, -2.3913, 1.1546), Angle(6.006, 106.051, -91.578))

-- Modèle porteur (modèle de vue, ou intermédiaire des armes INS2) : vrai s'il n'a pas de vraies clavicules.
local porteurs = {}
local function aReplacer(porteur)
    local modele = porteur:GetModel()
    if not modele then return false end
    local connu = porteurs[modele]
    if connu ~= nil then return connu end
    -- Os pas encore prêts, ou mains non portées par ce modèle : ne rien retenir, ne rien toucher.
    if not porteur:LookupBone(COTES[1].bras) or not porteur:LookupBone(COTES[2].bras) then return false end
    connu = false
    for _, cote in ipairs(COTES) do
        local id = porteur:LookupBone(cote.clavicule)
        if not id or porteur:GetBoneParent(id) < 0 then connu = true end
    end
    porteurs[modele] = connu
    return connu
end

-- Vraies clavicules, mais trop loin du bras. Corrigé dès l'image concernée ; après dix calculs, le modèle est retenu :
-- la manche ne change pas d'aspect au milieu d'un rechargement, et une seule image ratée ne classe pas une arme saine.
local loin = {}
local function tropLoin(ent, porteur, cotes)
    local pire = 0
    for _, cote in ipairs(cotes) do
        local bras, clavicule = ent:GetBoneMatrix(cote.bras), ent:GetBoneMatrix(cote.clavicule)
        if bras and clavicule then pire = math.max(pire, bras:GetTranslation():Distance(clavicule:GetTranslation())) end
    end
    if pire <= M.limite then return false end
    local modele = porteur:GetModel()
    if modele and porteurs[modele] == false then
        loin[modele] = (loin[modele] or 0) + 1
        if loin[modele] >= 10 then porteurs[modele] = true end
    end
    return true
end

local suivi -- mains suivies : {mains, modele, retour, cotes, dos}

local function detache()
    local s = suivi
    suivi = nil
    if s and IsValid(s.mains) then
        s.mains:RemoveCallback("BuildBonePositions", s.retour)
        s.mains:InvalidateBoneCache()
    end
end

local function attache(mains, modele)
    local s = {mains = mains, modele = modele, cotes = {}, dos = mains:LookupBone(OS .. "Spine4")}
    for i, cote in ipairs(COTES) do
        local bras, clavicule = mains:LookupBone(cote.bras), mains:LookupBone(cote.clavicule)
        if not bras or not clavicule then return end -- os pas encore prêts : nouvel essai au prochain contrôle
        s.cotes[i] = {bras = bras, clavicule = clavicule, ecart = cote.ecart}
    end
    s.retour = mains:AddCallback("BuildBonePositions", function(ent)
        -- Tenue changée depuis le dernier contrôle : les numéros d'os ne valent plus rien.
        if suivi ~= s or ent:GetModel() ~= s.modele then return end
        local porteur = ent:GetParent()
        if not IsValid(porteur) or not aReplacer(porteur) and not tropLoin(ent, porteur, s.cotes) then return end
        -- Position toujours calculée depuis le bras, que rien ici ne déplace : plusieurs dessins par image donnent le même résultat.
        local taille = Vector(M.epaule, M.epaule, M.epaule)
        for i, cote in ipairs(s.cotes) do
            local bras = ent:GetBoneMatrix(cote.bras)
            if bras then
                local clavicule = bras * cote.ecart
                if i == 2 and s.dos then
                    local dos = clavicule * DOS
                    dos:Scale(taille)
                    ent:SetBoneMatrix(s.dos, dos)
                end
                clavicule:Scale(taille)
                ent:SetBoneMatrix(cote.clavicule, clavicule)
            end
        end
    end)
    suivi = s
    M.poses = M.poses + 1
    mains:InvalidateBoneCache()
end

function M.Controle()
    local joueur = LocalPlayer()
    local mains = IsValid(joueur) and joueur:GetHands() or nil
    local modele = IsValid(mains) and mains:GetModel() or nil
    if not modele or not joueur:Alive() or not MAINS[string.lower(modele)] then
        if suivi then detache() end
        return
    end
    if suivi and suivi.mains == mains and suivi.modele == modele then return end
    detache()
    attache(mains, modele)
end

function M.Suivi() return suivi and suivi.mains or nil end

function M.Arrete()
    timer.Remove(CLE)
    detache()
end

timer.Create(CLE, 0.1, 0, M.Controle)

