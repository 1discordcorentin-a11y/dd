-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_recrues.lua
--[[ LBDH Accueil — étiquette « Recrue » au-dessus des recrues de son camp. CLIENT.

     Un gradé repère d'un coup d'œil, à la base, le soldat qui attend sa
     formation, sans devoir viser chaque homme :
       - recrues (A.EstRecrue) de MON camp, vivantes, pas à terre, pas en
         véhicule, à moins de 25 m et visibles (trace jusqu'à la tête) ;
       - « Recrue » dans la couleur d'accent, « en formation » dessous, ombre
         portée, pas de boîte ; taille fixe à l'écran, fondu avec la distance ;
       - toujours AU-DESSUS du nom et du poste que faction_playername dessine
         quand on vise un allié : jamais par-dessus.

     Dessin refait le 10/11 avec les primitives de LimuleLib v3 : UI.TextMid
     avec UI.Font aux tailles sûres (20 et 14), couleur d'accent lue dans
     UI.Colors, tailles en UI.S. Avant : polices Windows en double et capitales
     espacées lettre par lettre. L'étiquette est du texte d'écran (projeté
     depuis la tête), pas du 3D2D : elle est nette à sa taille, sans échelle.
     Rien avec cl_drawhud 0 (HUDPaint). Sans la lib v3 : le mot seul, police du jeu.

     Tri des joueurs et traces : 4 fois par seconde (timer). HUDPaint ne fait
     que projeter les quelques recrues retenues. ]]

local A = LBDH_Accueil

local METRE = 52.49
local DIST_MAX = 25 * METRE        -- au-delà, plus d'étiquette
local DIST_PLEINE = 15 * METRE     -- opacité pleine jusque-là, puis fondu jusqu'à DIST_MAX
local AU_DESSUS_TETE = 14          -- unités entre l'os de la tête et le bas de l'étiquette
local CADENCE = 0.25               -- tri + traces, en secondes
local VITESSE_FONDU = 4            -- apparition / disparition en 0,25 s

local OS_TETE = "ValveBiped.Bip01_Head1"
local TEXTE_GRADE = "Recrue"
local TEXTE_ETAT = "en formation"
-- Posé sur le jeu, pas sur une surface du thème : blanc cassé fixe.
local COULEUR_ETAT = Color(225, 225, 225)

-- [joueur] = { a = opacité affichée (0-1), vu = visible au dernier tri,
-- tour = dernier tri où il était candidat à portée,
-- os / modele = os de la tête mis en cache pour ce modèle }
local suivis = {}
local tour = 0

--[[---------------------------------------------------------------------------
    Où poser l'étiquette
-----------------------------------------------------------------------------]]

-- faction_playername centre le nom (police de 42 px) à Height u au-dessus des
-- PIEDS, en 3D2D à l'échelle Scale, et met le poste dessous : le haut de son
-- texte est à Height + 21 × Scale (≈ 77,6 u), qu'on soit debout ou accroupi.
-- Le bas de l'étiquette reste 1,5 u au-dessus. Sans l'addon : pas de contrainte.
local function HautNomFaction()
    local cfg = FriendlyNamesConfig
    if not istable(cfg) then return nil end
    return (tonumber(cfg.Height) or 76) + 21 * (tonumber(cfg.Scale) or 0.075) + 1.5
end

local function PositionTete(ply, s)
    local modele = ply:GetModel()
    if s.modele ~= modele then
        s.modele = modele
        s.os = ply:LookupBone(OS_TETE)
    end
    if s.os then
        local pos = ply:GetBonePosition(s.os)
        -- os pas encore calculé (joueur pas dessiné) : position aberrante, loin du corps
        if pos and pos:DistToSqr(ply:GetPos()) < 100 * 100 then return pos end
    end
    return ply:EyePos()
end

--[[---------------------------------------------------------------------------
    Tri (4 Hz) : qui porte une étiquette
-----------------------------------------------------------------------------]]

-- Les joueurs ne coupent pas la vue (une recrue derrière un camarade garde son
-- étiquette) ; murs, décor, caisses et chars la cachent. CONTENTS_MONSTER est
-- dans le masque exprès : sans lui, le moteur saute TOUTES les entités à
-- modèle (props, véhicules), pas seulement les joueurs.
local function PasUnJoueur(ent) return not ent:IsPlayer() end
local trace = { mask = MASK_VISIBLE_AND_NPCS, filter = PasUnJoueur }

local function Candidat(ply, moi, camp)
    if ply == moi or not IsValid(ply) or not ply:Alive() then return false end
    -- dormant = hors de vue du serveur, position périmée ; NoDraw = staff invisible
    if ply:IsDormant() or ply:GetNoDraw() or ply:InVehicle() then return false end
    -- à terre : lbdh_reanimation masque déjà le nom, l'étiquette suit
    if LBDH_REA and LBDH_REA.EstAuSol and LBDH_REA.EstAuSol(ply) then return false end
    local job = A.Job(ply)
    return A.CampDeJob(job) == camp and A.EstJobRecrue(job)
end

local function Trier()
    local moi = LocalPlayer()
    local camp, oeil
    if IsValid(moi) and moi:Alive() and not moi:InVehicle() and A.Actif() and A.Cfg().EtiquetteRecrue then
        camp = A.Camp(moi)
        oeil = moi:EyePos()
    end

    tour = tour + 1
    for _, s in pairs(suivis) do s.vu = false end

    if camp then
        local loin = (DIST_MAX + 100) * (DIST_MAX + 100)
        for _, ply in player.Iterator() do
            if Candidat(ply, moi, camp) and oeil:DistToSqr(ply:GetPos()) <= loin then
                local s = suivis[ply]
                if not s then
                    s = { a = 0, vu = false }
                    suivis[ply] = s
                end
                s.tour = tour
                local tete = PositionTete(ply, s)
                if oeil:DistToSqr(tete) <= DIST_MAX * DIST_MAX then
                    trace.start, trace.endpos = oeil, tete
                    s.vu = not util.TraceLine(trace).Hit
                end
            end
        end
    end

    -- Une recrue cachée (mur, juste hors de portée) garde son entrée et son os
    -- en cache ; celle qui n'est plus candidate s'efface (HUDPaint) puis sort.
    for ply, s in pairs(suivis) do
        if not IsValid(ply) or (s.tour ~= tour and s.a <= 0.01) then suivis[ply] = nil end
    end
end

-- Une erreur (addon voisin qui change) dirait son nom une fois en console,
-- au lieu de quatre fois par seconde. (Nom distinct du timer serveur
-- « LBDH_Accueil_Recrues » de sv_recrues, pour ne pas les confondre.)
local erreurTri = false
timer.Create("LBDH_Accueil_Etiquettes", CADENCE, 0, function()
    local ok, err = pcall(Trier)
    if not ok and not erreurTri then
        erreurTri = true
        ErrorNoHalt("[LBDH Accueil] étiquettes des recrues (tri) : " .. tostring(err) .. "\n")
    end
end)

--[[---------------------------------------------------------------------------
    Dessin
-----------------------------------------------------------------------------]]

-- Dessine l'étiquette, bas centré sur (x, yBas), à l'opacité mul (0-1).
-- Publique pour la vérifier sans recrue sous la main (lua_run_cl dans un HUDPaint).
function A.DessinerEtiquetteRecrue(x, yBas, mul)
    -- Le multiplicateur s'applique aussi aux ombres : tout s'efface ensemble.
    local avant = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(avant * math.Clamp(mul or 1, 0, 1))
    local UI = A.UIv3()
    if UI then
        local S = UI.S
        -- deux lignes : « en formation » (S(18) de haut) en bas, « Recrue » (S(26)) dessus
        A.TexteOmbre(UI, TEXTE_GRADE, UI.Font(20, 700), x, yBas - S(18) - S(12), UI.Colors.Accent, TEXT_ALIGN_CENTER)
        A.TexteOmbre(UI, TEXTE_ETAT, UI.Font(14, 500), x, yBas - S(9), COULEUR_ETAT, TEXT_ALIGN_CENTER)
    else
        draw.SimpleTextOutlined(A.T(TEXTE_GRADE), "Trebuchet18", x, yBas, COULEUR_ETAT,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
    end
    surface.SetAlphaMultiplier(avant)
end

local ancre = Vector(0, 0, 0)

local function Dessiner()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    local dt = RealFrameTime()
    local oeil = moi:EyePos()
    local hautNom = HautNomFaction()

    for ply, s in pairs(suivis) do
        s.a = math.Approach(s.a, s.vu and 1 or 0, dt * VITESSE_FONDU)
        -- 1 % : en fin de fondu, l'arrondi laisse traîner un alpha de 1e-16
        if s.a > 0.01 and IsValid(ply) then
            -- l'os de la tête relu à chaque image : l'étiquette suit le soldat sans saccade
            local tete = PositionTete(ply, s)
            local z = tete.z + AU_DESSUS_TETE
            if hautNom then z = math.max(z, ply:GetPos().z + hautNom) end
            ancre:SetUnpacked(tete.x, tete.y, z)

            local fondu = 1 - math.Clamp((oeil:Distance(ancre) - DIST_PLEINE) / (DIST_MAX - DIST_PLEINE), 0, 1)
            local mul = s.a * fondu
            if mul > 0.01 then
                local ecran = ancre:ToScreen()
                if ecran.visible then
                    A.DessinerEtiquetteRecrue(math.Round(ecran.x), math.Round(ecran.y), mul)
                end
            end
        end
    end
end

local erreurDessin = false
hook.Add("HUDPaint", "LBDH_Accueil_Etiquettes", function()
    if next(suivis) == nil or A.HudCoupe() then return end
    local avant = surface.GetAlphaMultiplier()
    local ok, err = pcall(Dessiner)
    if not ok then
        surface.SetAlphaMultiplier(avant)
        if not erreurDessin then
            erreurDessin = true
            ErrorNoHalt("[LBDH Accueil] étiquettes des recrues (dessin) : " .. tostring(err) .. "\n")
        end
    end
end)

