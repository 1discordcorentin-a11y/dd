-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/cl_soins.lua
-- ============================================================
-- LBDH Réanimation - Client : accessoires du soin
--
-- Les gestes eux-mêmes sont de vraies séquences (anim_extension_mod15 :
-- lbdh_soin_piqure, _pansement, _sulfa, _ciseaux, faites dans Blender,
-- revive-fushaa/animations) jouées par CalcMainActivity (sh_core.lua) à
-- partir de l'heure de début du soin. Ici : l'accessoire de chaque phase
-- posé sur la main qui le tient, avec l'offset exact rendu dans Blender
-- (sh_soins_donnees.lua), la trousse du camp au sol, et les sons.
-- ============================================================

local A = LBDH_REA.Anims
local D = LBDH_REA.SoinsDonnees

LBDH_REA.Soins = LBDH_REA.Soins or {}
local S = LBDH_REA.Soins

local VB = "ValveBiped.Bip01_"

S.MODELES = {
    seringue      = LBDH_REA.ModeleSeringue,
    bande         = "models/lbdh/medical/bande.mdl",
    sulfa         = "models/lbdh/medical/sulfa.mdl",
    ciseaux       = "models/lbdh/medical/ciseaux.mdl",
    ciseaux_ferme = "models/lbdh/medical/ciseaux_ferme.mdl",
}

-- Début (s depuis le début du soin) de chaque phase
local DEBUT_PHASE = {}
do
    local t = 0
    for _, ph in ipairs(D.phases) do
        DEBUT_PHASE[ph.nom] = t
        t = t + ph.duree
    end
end

-- Trousse posée au sol, selon le camp du médecin (packs CoD WWII déjà sur le serveur)
S.TROUSSES = {
    us     = "models/codww2/auto/usa_health_large_01.mdl",
    german = "models/codww2/auto/ger_equipment_first_aid_kit_box_01.mdl",
}

-- Fenêtre (s depuis le début de la phase) pendant laquelle l'accessoire est en main
-- (ordre des phases : piqûre, sulfamide, pansement, ciseaux)
S.PROPS = {
    piqure    = { prop = "seringue", debut = 1.3, fin = 7.5 },
    sulfa     = { prop = "sulfa",    debut = 0.4, fin = 6.6 },
    pansement = { prop = "bande",    debut = 0.4, fin = 12.6 },
    ciseaux   = { prop = "ciseaux",  debut = 0.4, fin = 5.3 },
}

-- ------------------------------------------------------------
-- Matrices d'offset (une fois)
-- ------------------------------------------------------------

local OFFSETS = {}
for nom, acc in pairs(D.accessoires) do
    OFFSETS[nom] = { main = acc.main, matrice = Matrix(acc.matrice), echelle = acc.echelle or 1 }
end

-- ------------------------------------------------------------
-- Accessoire en main : modèle jamais dessiné par le moteur (NoDraw), posé
-- et dessiné à la main juste après le modèle du médecin (PostPlayerDraw :
-- ses os sont ceux de l'image en cours), aussi dans une RenderView.
-- ------------------------------------------------------------

-- SetPos/SetAngles, pas SetRenderOrigin : un modèle client posé par
-- SetRenderOrigin puis DrawModel ne s'affiche pas (vérifié en jeu le 19/09).
local function PoserRendu(prop, T)
    prop:SetPos(T:GetTranslation())
    prop:SetAngles(T:GetAngles())
    prop:InvalidateBoneCache()
    prop:SetupBones()
end

-- Joueur réel : depuis les variables réseau. Simulation (rendus) : ent.LBDH_SoinsSim = { debut }.
local function Temps(ent)
    if ent.LBDH_SoinsSim then return CurTime() - ent.LBDH_SoinsSim.debut end
    if ent:GetNW2String("LBDH_Rea_Anim", "") ~= A.reanimer then return nil end

    return CurTime() - ent:GetNW2Float("LBDH_Rea_AnimT", 0)
end

-- Ciseaux : ouverts ou fermés selon la cadence de coupe de la séquence
local function CiseauxFermes(ent)
    local c = D.ciseaux
    if not c then return false end

    local t = Temps(ent)
    if not t then return false end

    local tPhase = t - (DEBUT_PHASE.ciseaux or 0)
    if tPhase < c.coupe[1] or tPhase > c.coupe[2] then return false end

    return math.sin((tPhase - c.coupe[1]) * 2 * math.pi * c.hz) < 0
end

function S.DessinerAccessoires(ent)
    local prop = ent.LBDH_SoinsProp
    if not IsValid(prop) then return end

    local off = OFFSETS[prop.Genre]
    if not off then return end

    if prop.Genre == "ciseaux" and IsValid(ent.LBDH_SoinsPropFerme) and CiseauxFermes(ent) then
        prop = ent.LBDH_SoinsPropFerme
    end

    local os = ent:LookupBone(VB .. off.main .. "_Hand")
    if not os then return end

    local main = ent:GetBoneMatrix(os)
    if not main then return end

    local T = main * off.matrice
    -- le moteur dessine os = entité * anim ; on relit l'os et on retire l'anim
    -- (la seringue a un idle qui tourne son os de 90°)
    PoserRendu(prop, T)
    local os0 = prop:GetBoneMatrix(0)
    if os0 then PoserRendu(prop, T * os0:GetInverseTR() * T) end

    prop:DrawModel()
end

local function CreerProp(genre)
    local prop = ClientsideModel(S.MODELES[genre])
    if not IsValid(prop) then return end

    prop.Genre = genre
    prop:SetNoDraw(true)
    prop:SetModelScale(OFFSETS[genre] and OFFSETS[genre].echelle or 1)

    return prop
end

S.CreerProp = CreerProp

hook.Add("PostPlayerDraw", "LBDH_Rea_Soins", function(ply)
    if ply.LBDH_SoinsProp then S.DessinerAccessoires(ply) end
end)

-- Trousse au sol : devant le médecin, un peu à sa gauche, posée par une trace.
local function Camp(ent)
    if LBDH_ChatFactions and LBDH_ChatFactions.GetFaction and ent:IsPlayer() then
        local f = LBDH_ChatFactions.GetFaction(ent)
        if f then return f end
    end

    local job = LBDH_REA.JobDe and LBDH_REA.JobDe(ent)
    local side = job and string.upper(tostring(job.side or ""))
    if side == "ALL" then return "german" end

    return "us"
end

local function CreerTrousse(medecin)
    local modele = S.TROUSSES[Camp(medecin)] or S.TROUSSES.us
    local trousse = ClientsideModel(modele)
    if not IsValid(trousse) then return end

    local avant = Angle(0, medecin:EyeAngles().y, 0)
    local pos = medecin:GetPos() + avant:Forward() * 12 + avant:Right() * (-24)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 20), endpos = pos - Vector(0, 0, 40), mask = MASK_SOLID_BRUSHONLY })
    trousse:SetPos(tr.Hit and tr.HitPos or pos)
    trousse:SetAngles(Angle(0, avant.y + 90, 0))
    trousse:Spawn()

    return trousse
end

-- ------------------------------------------------------------
-- Suivi par joueur : accessoire de la phase, trousse, sons
-- ------------------------------------------------------------

local function Nettoyer(ent, son)
    if IsValid(ent.LBDH_SoinsProp) then ent.LBDH_SoinsProp:Remove() end
    if IsValid(ent.LBDH_SoinsPropFerme) then ent.LBDH_SoinsPropFerme:Remove() end
    if IsValid(ent.LBDH_SoinsTrousse) then ent.LBDH_SoinsTrousse:Remove() end
    ent.LBDH_SoinsProp, ent.LBDH_SoinsPropFerme, ent.LBDH_SoinsTrousse = nil, nil, nil

    if son and ent.LBDH_SoinsEtat and ent.LBDH_SoinsEtat.prop == "seringue" and IsValid(ent) then
        ent:EmitSound(LBDH_REA.SonRangee, 70)
    end

    ent.LBDH_SoinsEtat = nil
end

function S.MettreAJour(ent)
    local t = Temps(ent)

    if not t then
        if ent.LBDH_SoinsEtat then Nettoyer(ent, true) end

        return
    end

    local phase, tPhase, index = LBDH_REA.PhaseSoin(t)
    local regle = S.PROPS[phase.nom]
    local voulu = (regle and tPhase >= regle.debut and tPhase <= regle.fin) and regle.prop or nil
    local etat = ent.LBDH_SoinsEtat or {}
    ent.LBDH_SoinsEtat = etat

    if etat.prop ~= voulu then
        if IsValid(ent.LBDH_SoinsProp) then ent.LBDH_SoinsProp:Remove() end
        if IsValid(ent.LBDH_SoinsPropFerme) then ent.LBDH_SoinsPropFerme:Remove() end
        ent.LBDH_SoinsProp = voulu and CreerProp(voulu) or nil
        ent.LBDH_SoinsPropFerme = nil

        if voulu == "ciseaux" then
            -- deuxième modèle (ciseaux fermés), même échelle et même pose que les ouverts
            local ferme = ClientsideModel(S.MODELES.ciseaux_ferme)
            if IsValid(ferme) then
                ferme.Genre = "ciseaux"
                ferme:SetNoDraw(true)
                ferme:SetModelScale(OFFSETS.ciseaux and OFFSETS.ciseaux.echelle or 1)
                ent.LBDH_SoinsPropFerme = ferme
            end
        end

        if voulu == "seringue" then ent:EmitSound(LBDH_REA.SonSeringue, 70) end
        if etat.prop == "seringue" then ent:EmitSound(LBDH_REA.SonRangee, 70) end

        etat.prop = voulu
    end

    if index >= 2 and not IsValid(ent.LBDH_SoinsTrousse) then
        ent.LBDH_SoinsTrousse = CreerTrousse(ent)
    end
end

-- Simulation pour les rendus : `ent` (ClientsideModel) soigne depuis `debut`.
function S.Simuler(ent, debut)
    ent.LBDH_SoinsSim = { debut = debut }
    S.MettreAJour(ent)
end

function S.ArreterSimulation(ent)
    if not IsValid(ent) then return end

    ent.LBDH_SoinsSim = nil
    Nettoyer(ent, false)
end

local INTERVALLE = 0.1
local prochain = 0

hook.Add("Think", "LBDH_Rea_Soins", function()
    if CurTime() < prochain then return end
    prochain = CurTime() + INTERVALLE

    for _, ply in player.Iterator() do
        S.MettreAJour(ply)
    end
end)

