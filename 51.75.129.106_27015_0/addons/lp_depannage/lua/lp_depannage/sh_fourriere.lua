-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/sh_fourriere.lua
--[[-------------------------------------------------------------------------
    lp_depannage : fourrière (partagé), lot 4
    - D.FourriereDe(pos) : zone de fourrière (entité lp_depannage_fourriere) qui contient ce point, ou nil.
    - Action contextuelle de lp_hud (touche G en visant un véhicule) pour les policiers en service :
      « Mettre en fourrière » / « Annuler la fourrière ». Le serveur revérifie tout (sv_fourriere.lua, D.Marquer).
    Véhicule marqué : NW2 « LPFourriere » (affiché au diagnostic de la caisse à outils).
---------------------------------------------------------------------------]]
local D = LPDep
local cfg = D.Config

function D.FourriereDe(pos)
    local F = cfg.Fourriere
    for _, z in ipairs(ents.FindByClass("lp_depannage_fourriere")) do
        local l = WorldToLocal(pos, angle_zero, z:GetPos(), z:GetAngles())
        if math.abs(l.x) <= F.Demi[1] and math.abs(l.y) <= F.Demi[2] and l.z > -60 and l.z < 200 then return z end
    end
    return nil
end

local function estAgent(ply) return LPPolice ~= nil and LPPolice.EstAgent ~= nil and LPPolice.EstAgent(ply) == true end
D.EstAgent = estAgent

local function vehicule(ent) return D.VehiculeDe(ent) end

local function installer()
    local A = LPHud and LPHud.Actions
    if not A or not A.Ajouter then return end
    if cfg.Fourriere.Police == false then          -- 2.0.1 : fourrière police désactivée
        return
    end
    A.Ajouter("lp_fourriere", {
        nom = function(_, ent)
            local v = vehicule(ent)
            return (IsValid(v) and v:GetNW2Bool("LPFourriere", false)) and "Annuler la fourrière" or "Mettre en fourrière"
        end,
        icone = "warning", ordre = 60, couleur = { 235, 160, 60 },
        cible = function(ent) return vehicule(ent) ~= nil end,
        disponible = function(ply, ent)
            local v = vehicule(ent)
            return estAgent(ply) and IsValid(v) and not (cfg.Plateau.Depanneuses[v:GetClass()]) and not IsValid(v:GetParent())
        end,
        executer = function(ply, ent) if D.Marquer then D.Marquer(ply, vehicule(ent)) end end,
    })
end
-- lp_hud se charge après lp_depannage (ordre alphabétique des fichiers autorun) : installation à Initialize
hook.Add("Initialize", "LPDep.Fourriere", function() installer() end)
if LPHud and LPHud.Actions then installer() end

