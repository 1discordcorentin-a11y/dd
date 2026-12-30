-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_ark_vue_degagee.lua
-- ───── Vue dégagée en bataille (option du joueur, éteinte par défaut, 20/12) ─────
-- Slayn, 19/12 devant le convoi : « on se perd sur ce qu'il y a à l'écran tellement il y a de choses ».
--
-- En grosse mêlée ou pendant le convoi (ArkHUD.Allege, la détection du HUD allégé), les effets d'ÉCRAN des techniques
-- qui ne me menacent pas sont réduits : teintes, monde grisé, flashs, flou, secousses.
-- Rien dans le monde n'est touché (modèles, murs, fumées, zones au sol, masques, armes) : aucun joueur caché ne devient
-- visible et aucun danger ne disparaît.
-- Restent entiers : mes techniques, la zone où je suis, une technique dont le lanceur me vise.

ARK_VUE = ARK_VUE or {}
local V = ARK_VUE

V.RESTE = 0.25                      -- part gardée d'un effet d'écran qui ne me concerne pas
local DEDANS = 900                  -- à moins de ça de son centre, je suis dedans
local VISE2, VISE_DOT = 3000 * 3000, 0.96
local NB_VISEES = 12                -- une toutes les 0,5 s : les 6 dernières secondes

local cv = CreateClientConVar("ark_vue_degagee", "0", true, false,
    "Moins d'effets d'écran pendant les grosses mêlées et le convoi", 0, 1)
local essai = CreateClientConVar("ark_vue_degagee_essai", "0", false, false, "Essai : agit aussi hors mêlée", 0, 1)

function V.Actif()
    if not cv:GetBool() then return false end
    if essai:GetBool() then return true end
    local h = ArkHUD
    return h ~= nil and h.Allege ~= nil and h.Allege() == true
end

-- Où j'ai visé depuis 6 s : un effet sans auteur connu qui tombe là vient de moi, ou me concerne.
local visees, rang = {}, 0

function V.Noter()
    if not cv:GetBool() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    rang = rang % NB_VISEES + 1
    visees[rang] = lp:GetEyeTrace().HitPos
end
timer.Create("ARK_VueDegagee_Visee", 0.5, 0, V.Noter)

local function ViseeProche(pos, r2)
    for i = 1, #visees do
        if visees[i]:DistToSqr(pos) <= r2 then return true end
    end
    return false
end

--- Part à garder (1 = tout) d'un effet d'écran. `lanceur` peut être nil (effet sans auteur connu) ; `centre` est le
--- point de l'effet ; `rayon` la distance sous laquelle je suis considéré dedans. Dans le doute : 1.
function V.Facteur(lanceur, centre, rayon)
    if not centre or not V.Actif() then return 1 end
    local lp = LocalPlayer()
    if not IsValid(lp) or lanceur == lp then return 1 end
    local r2 = (rayon or DEDANS) * (rayon or DEDANS)
    local moi = lp:GetPos()
    if moi:DistToSqr(centre) <= r2 then return 1 end
    if IsValid(lanceur) then
        if lanceur:IsPlayer() and lanceur:GetPos():DistToSqr(moi) <= VISE2 then
            local vers = lp:WorldSpaceCenter() - lanceur:EyePos()
            vers:Normalize()
            if lanceur:GetAimVector():Dot(vers) > VISE_DOT then return 1 end
        end
    elseif ViseeProche(centre, r2) then
        return 1
    end
    return V.RESTE
end

-- Secousses : util.ScreenShake n'a pas d'auteur, elles sont jugées à la place (près de moi ou de ce que j'ai visé :
-- intactes). Les secousses envoyées par le serveur passent par le moteur et ne sont pas concernées.
V.Secousse = V.Secousse or util.ScreenShake
function util.ScreenShake(pos, amp, ...)
    if pos and amp then amp = amp * V.Facteur(nil, pos) end
    return V.Secousse(pos, amp, ...)
end

