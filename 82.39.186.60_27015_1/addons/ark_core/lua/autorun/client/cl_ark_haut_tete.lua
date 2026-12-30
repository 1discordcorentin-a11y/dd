-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_haut_tete.lua
-- ═══════════════════════════════════════════════════════════════
--  LE HAUT DE LA TETE D'UN JOUEUR (20 octobre 2026)
-- ═══════════════════════════════════════════════════════════════
--
-- Report : « les messages au-dessus de la tete (/me...) doivent s'adapter a
-- notre taille : chez les grands, le texte apparait dans la tete ou dans le
-- corps ». La taille d'un personnage est une echelle de modele (taille choisie,
-- grade, /setsize), mais la hauteur des yeux reste a 64 u : un texte pose a
-- `EyePos() + 16` restait a 80 u du sol, alors qu'a l'echelle 1,25 le crane
-- monte a 90 u.
--
-- ARK_HautDeTete(ply, out) remplit `out` avec le sommet du crane : l'os de la
-- tete (il suit l'echelle ET l'animation : accroupi, couche, penche) plus la
-- hauteur du crane a cette echelle. Sans os lisible (modele sans squelette
-- humain, os pas encore calcule), repli sur les pieds + 72 u a l'echelle.
-- `out` est un Vector du demandeur : rien n'est alloue a chaque image.

if SERVER then return end

local OS_TETE = "ValveBiped.Bip01_Head1"
local CRANE = 10      -- de l'os de la tete au sommet du crane, a l'echelle 1
local DEBOUT = 72     -- hauteur d'un personnage debout, a l'echelle 1
local osParModele = {}

function ARK_HautDeTete(ply, out)
    local s = ply:GetModelScale() or 1
    local pieds = ply:GetPos()
    local mdl = ply:GetModel() or ""
    local idx = osParModele[mdl]
    if idx == nil then
        idx = ply:LookupBone(OS_TETE) or false
        osParModele[mdl] = idx
    end
    if idx then
        local p = ply:GetBonePosition(idx)
        -- Un os pas encore calcule rend l'origine du joueur : ce n'est pas une tete.
        if p and p:DistToSqr(pieds) > 4 then
            out.x, out.y, out.z = p.x, p.y, p.z + CRANE * s
            return out
        end
    end
    out.x, out.y, out.z = pieds.x, pieds.y, pieds.z + DEBOUT * s
    return out
end

