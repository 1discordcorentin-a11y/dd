-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/sh_sac.lua
--[[-------------------------------------------------------------------------
    lp_bar 2.3.0 : boissons dans le sac à dos (lp_inventaire)
    Une boisson du bar = un objet de sac « bar_<id> » (une par case), qui garde ses gorgées restantes (d.g).
    - Ranger : verre en main → touche R (Rechargement) ; le verre quitte les mains et entre dans le sac.
    - Ressortir : dans le sac, « Prendre en main » (ou simple clic) → le verre revient en main avec ses gorgées.
    Déclaré à Initialize + timer (lp_bar est chargé avant lp_inventaire : on ne lit pas LPInv au chargement).
    Sans lp_inventaire : rien n'est déclaré, la touche R répond « pas de sac ».
---------------------------------------------------------------------------]]
local B = LPBar

function B.IdSac(b) return "bar_" .. b.id end

local function declarer()
    if not (LPInv and LPInv.Objet) then return end
    if not (B.Config.Sac and B.Config.Sac.Active) then return end
    for _, b in ipairs(B.Config.Boissons) do
        LPInv.Objet(B.IdSac(b), {
            nom = b.nom, icone = "boite", pile = 1, illegal = false,
            modele = B.ModeleBoisson(b),
            description = "Boisson du bar. « Prendre en main » pour la boire.",
            libelleUtiliser = "Prendre en main",
            utiliser = function(ply, objet)
                if CLIENT then return false end
                return B.SortirDuSac(ply, b, objet)
            end,
        })
    end
    B.SacDeclare = true
end
B.DeclarerSac = declarer

hook.Add("Initialize", "LPBar.Sac", function()
    timer.Simple(0, declarer)
    timer.Simple(2, function() if not B.SacDeclare then declarer() end end)
end)

