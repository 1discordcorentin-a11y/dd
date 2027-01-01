-- oink.industries
-- lua source: addons/lp_artifice/lua/lp_artifice/sh_compat.lua
--[[-------------------------------------------------------------------------
    lp_artifice : compatibilité lp_inventaire (sac à dos, coffre de véhicule)
    lp_inventaire 1.7.0+ n'accepte que les classes de sa liste blanche (LPInv.Config.ListeBlanche.Classes).
    On y ajoute le mortier sans modifier le fichier de lp_inventaire : ajout dans la liste (tableau ou ensemble)
    et, par sécurité, la vérification LPInv.ClasseAutorisee répond « oui » pour le mortier.
    Fait au démarrage (hook Initialize : lp_inventaire est chargé après lp_artifice, ordre alphabétique).
    Plus propre à terme : ajouter "lp_chandelle" directement dans la liste blanche de lp_inventaire.
---------------------------------------------------------------------------]]
local CLASSE = "lp_chandelle"

local function autoriser()
    local I = LPInv
    if not I then return false end
    local LB = I.Config and I.Config.ListeBlanche
    local c = LB and LB.Classes
    if istable(c) then
        local deja = c[CLASSE] ~= nil
        for _, v in ipairs(c) do if v == CLASSE then deja = true break end end
        if not deja then
            if c[1] ~= nil then table.insert(c, CLASSE) else c[CLASSE] = true end
        end
    end
    if isfunction(I.ClasseAutorisee) and not I.LPArtificeEnveloppe then
        local origine = I.ClasseAutorisee
        I.ClasseAutorisee = function(classe, ...)
            if classe == CLASSE then return true end
            return origine(classe, ...)
        end
        I.LPArtificeEnveloppe = true
    end
    return true
end

hook.Add("Initialize", "LPArtifice.Inventaire", function()
    if not autoriser() then
        timer.Simple(5, autoriser)          -- au cas où lp_inventaire finirait de se charger plus tard
    end
end)

