-- oink.industries
-- lua source: addons/lp_secours/lua/lp_secours/sh_actions.lua
--[[-------------------------------------------------------------------------
    lp_secours : actions G sur les ambulances Glide (partagé)
    En visant un VSAV / AR et en maintenant G (pompier en service, à moins de ~3,5 m) :
      « Sortir le brancard » (brancard rangé) → il sort derrière le véhicule ;
      « Ranger le brancard » (brancard à moins de 2 m de l'arrière) → il rentre, avec le blessé.
    1.0.3 : la cible peut être une pièce du véhicule (roue Glide, brancard rangé…) : on remonte au
    véhicule ; un véhicule pas encore équipé propose « Sortir » (équipé à la demande).
    État partagé : NW2Bool « LPSec_Brancard » (absent = rangé). Le serveur revérifie tout (lp_hud).
    Diagnostic client : lp_secours_cible (ce que tu vises, actions proposées).
---------------------------------------------------------------------------]]
local cfg = LPSecours.Config

-- l'ambulance visée (ou dont la pièce visée fait partie), sinon nil
function LPSecours.Ambulance(ent)
    for _ = 1, 3 do
        if not IsValid(ent) then return nil end
        if cfg.Ambulances[ent:GetClass()] then return ent end
        ent = ent:GetParent()
    end
end
local function cible(ent) return LPSecours.Ambulance(ent) ~= nil end
local function range(ent) return LPSecours.Ambulance(ent):GetNW2Bool("LPSec_Brancard", true) end

local function enregistrer()
    local A = LPHud and LPHud.Actions
    if not A or not A.Ajouter then return end
    A.Ajouter("sec_brancard_sortir", {
        nom = "Sortir le brancard", icone = "health", ordre = 40, cible = cible,
        disponible = function(ply, ent) return LPSecours.EstSoignant(ply) and range(ent) end,
        executer = function(ply, ent)
            local v = LPSecours.Ambulance(ent)
            if v and not LPSecours.SortirBrancard(v) and DarkRP then DarkRP.notify(ply, 1, 4, "Pas de brancard dans ce véhicule.") end
        end,
    })
    A.Ajouter("sec_brancard_ranger", {
        nom = "Ranger le brancard", icone = "health", ordre = 41, cible = cible,
        disponible = function(ply, ent) return LPSecours.EstSoignant(ply) and not range(ent) end,
        executer = function(ply, ent)
            local v = LPSecours.Ambulance(ent)
            if v and not LPSecours.RangerBrancard(v) and DarkRP then DarkRP.notify(ply, 1, 4, "Approche le brancard de l'arrière du véhicule.") end
        end,
    })
end
enregistrer()
hook.Add("Initialize", "LPSecours.Actions", enregistrer)

if CLIENT then
    concommand.Add("lp_secours_cible", function()
        local ply = LocalPlayer()
        local tr = util.TraceLine({ start = ply:EyePos(), endpos = ply:EyePos() + ply:GetAimVector() * 300, filter = ply, mask = MASK_SHOT })
        local e = tr.Entity
        local d = math.Round(tr.HitPos:Distance(ply:EyePos()))
        print(string.format("[lp_secours] visé : %s (%s) à %d u · ambulance : %s · brancard rangé : %s · soignant : %s · actions G jusqu'à 140 u",
            tostring(e), IsValid(e) and e:GetClass() or "-", d, tostring(LPSecours.Ambulance(e)),
            LPSecours.Ambulance(e) and tostring(LPSecours.Ambulance(e):GetNW2Bool("LPSec_Brancard", true)) or "-", tostring(LPSecours.EstSoignant(ply))))
    end)
end

