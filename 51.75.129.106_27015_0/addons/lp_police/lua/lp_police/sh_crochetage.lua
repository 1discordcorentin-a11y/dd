-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_crochetage.lua
--[[-------------------------------------------------------------------------
    lp_police : crochetage des menottes / portière forcée — partie partagée (1.17.0)
    - actions du menu G (LPHud.Actions) : affichées par le client, revérifiées par le serveur
    - pendant le mini-jeu, celui qui crochète reste sur place (StartCommand, identique client / serveur)
---------------------------------------------------------------------------]]
local CC = LPPolice.Config.Crochetage
if not CC then return end

local function vehiculeGlide(e) return IsValid(e) and e.IsGlideVehicle == true end
LPPolice.CrochetageVehicule = vehiculeGlide

-- passager attaché (menottes de la police ou serflex) dans ce véhicule
function LPPolice.PassagerAttache(veh)
    return LPPolice.PassagerMenotte(veh, false) or LPPolice.PassagerMenotte(veh, true)
end

-- qui peut crocheter / forcer : joueur libre de ses mains, pas un agent en service (réglable), pas déjà occupé
function LPPolice.PeutCrocheter(ply)
    if not CC.Actif or not LPPolice.MainsLibres(ply) then return false end
    if CC.InterdireAgents and LPPolice.EstAgent(ply) then return false end
    if ply:GetNW2Bool("LPPol_Crochete", false) then return false end
    return true
end

---------------------------------------------------------------- immobile pendant le mini-jeu
local BLOQUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_SPEED, IN_JUMP, IN_DUCK, IN_WALK)
hook.Add("StartCommand", "LPPolice.Crochetage", function(ply, cmd)
    if not ply:GetNW2Bool("LPPol_Crochete", false) then return end
    cmd:ClearMovement()
    cmd:RemoveKey(BLOQUES)
end)

---------------------------------------------------------------- actions G
local function enregistrer()
    local A = LPHud and LPHud.Actions
    if not A then return end
    local ambre = { 235, 196, 138 }
    A.Ajouter("pol_crocheter", {
        nom = CC.Menottes.Nom, icone = "unlock", ordre = 32, couleur = ambre, cible = "joueur",
        disponible = function(ply, ent)
            return LPPolice.PeutCrocheter(ply) and LPPolice.EstMenottePolice(ent) and not ent:InVehicle()
                and not IsValid(ent:GetNW2Entity("LPPol_Escorte"))
        end,
        executer = function(ply, ent) if LPPolice.Crochetage then LPPolice.Crochetage.Commencer(ply, "menottes", ent) end end,
    })
    A.Ajouter("pol_forcer_portiere", {
        nom = CC.Portiere.Nom, icone = "hand", ordre = 33, couleur = ambre, cible = vehiculeGlide,
        disponible = function(ply, ent)
            return LPPolice.PeutCrocheter(ply) and IsValid(LPPolice.PassagerAttache(ent))
                and ent:GetVelocity():Length() <= CC.VitesseVehicule
        end,
        executer = function(ply, ent) if LPPolice.Crochetage then LPPolice.Crochetage.Commencer(ply, "portiere", ent) end end,
    })
end
enregistrer()
hook.Add("Initialize", "LPPolice.CrochetageActions", enregistrer)   -- au cas où lp_hud se charge après

