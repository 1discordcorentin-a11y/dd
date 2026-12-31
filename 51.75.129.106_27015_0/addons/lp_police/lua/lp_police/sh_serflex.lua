-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_serflex.lua
--[[-------------------------------------------------------------------------
    lp_police : serflex — partie partagée (v1.5)
    - le nombre de serflex portés est une munition (« lp_serflex ») : affiché par le HUD,
      cumulé à chaque achat (sv_serflex.lua)
    - action G pour tout joueur libre : « Retirer le bâillon » (couper les serflex : E, sv_serflex.lua)
---------------------------------------------------------------------------]]
local CS = LPPolice.Config.Serflex

game.AddAmmoType({ name = CS.Munition, dmgtype = DMG_GENERIC, tracer = TRACER_NONE, maxcarry = CS.Max })
-- précache des modèles maison : sans ça, util.IsValidModel répond « non » côté client pour le bâillon
-- (aucune entité du serveur ne l'utilise) et il ne s'affichait pas
util.PrecacheModel(CS.Modele)
util.PrecacheModel(CS.ModeleBaillon)
if CLIENT then language.Add(CS.Munition .. "_ammo", "Serflex") end

-- joueur libre de ses mains (peut couper, retirer un bâillon, attacher)
function LPPolice.MainsLibres(ply)
    return IsValid(ply) and ply:Alive() and not LPPolice.EstMenotte(ply) and not ply:InVehicle() and not LPPolice.EnCellule(ply)
end

local function enregistrer()
    local A = LPHud and LPHud.Actions
    if not A then return end
    -- 1.14.13 : « Couper les serflex » n'est plus dans le menu G (demande du 15/11) : E en visant la personne (sv_serflex.lua)
    A.Ajouter("serflex_baillon", {
        nom = "Retirer le bâillon", icone = "chat", ordre = 31, cible = "joueur",
        disponible = function(ply, ent) return LPPolice.MainsLibres(ply) and ent:GetNW2Bool("LP_Baillon", false) end,
        executer = function(ply, ent) if LPPolice.Serflex then LPPolice.Serflex.Baillon(ply, ent, false) end end,
    })
end
enregistrer()
hook.Add("Initialize", "LPPolice.SerflexActions", enregistrer)

