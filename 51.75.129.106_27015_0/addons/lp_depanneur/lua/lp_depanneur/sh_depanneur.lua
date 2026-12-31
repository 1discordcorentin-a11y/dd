-- oink.industries
-- lua source: addons/lp_depanneur/lua/lp_depanneur/sh_depanneur.lua
local D = LPDepanneur
local cfg = D.Config

function D.EstDepanneur(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return cfg.Metiers[team.GetName(ply:Team())] == true
end

function D.Equipement(classe)
    for _, e in ipairs(cfg.F4.Equipements) do
        if e.classe == classe then return e end
    end
end

---------------------------------------------------------------- réglages « Metiers » du développeur
-- Ses deux tables de config valent « Metiers = nil » (tout le monde). On y pose notre liste, sans toucher à ses fichiers.
-- FVA.Config existe côté serveur et client ; FeuVert.Config côté serveur seulement.
-- Rejoué au chargement, à Initialize et après un rechargement Lua : l'ordre de chargement des addons n'a pas d'importance.
function D.AppliquerMetiers()
    local fait = 0
    if istable(FVA) and istable(FVA.Config) then
        FVA.Config.Metiers = cfg.Metiers
        fait = fait + 1
    end
    if istable(FeuVert) and istable(FeuVert.Config) then
        FeuVert.Config.Metiers = cfg.Metiers
        fait = fait + 1
    end
    return fait
end

D.AppliquerMetiers()
hook.Add("Initialize", "LPDepanneur.Metiers", function()
    D.AppliquerMetiers()
    timer.Simple(1, function()
        local n = D.AppliquerMetiers()
        if SERVER and n < 2 then
            ErrorNoHalt("[lp_depanneur] Addon Feu Vert introuvable ou incomplet (" .. n .. "/2 réglages) : le matériel n'est PAS réservé au métier.\n")
        end
    end)
end)
hook.Add("OnReloaded", "LPDepanneur.Metiers", function()
    timer.Simple(0, D.AppliquerMetiers)
end)

---------------------------------------------------------------- F4 : catégorie et équipements d'atelier
hook.Add("loadCustomDarkRPItems", "LPDepanneur.F4", function()
    local f = cfg.F4
    if not f or not f.Actif then return end
    local equipes = {}
    for i, job in pairs(RPExtraTeams or {}) do
        if cfg.Metiers[job.name] then equipes[#equipes + 1] = i end
    end
    DarkRP.createCategory{
        name = f.Categorie, categorises = "entities", startExpanded = true,
        color = Color(235, 160, 60, 255), sortOrder = 97,
        canSee = function(ply) return D.EstDepanneur(ply) end,
    }
    for _, e in ipairs(f.Equipements) do
        DarkRP.createEntity(e.nom, {
            ent = e.classe,
            model = e.modele,
            category = f.Categorie,
            price = e.prix,
            max = f.Max,
            cmd = e.cmd,
            allowed = #equipes > 0 and equipes or nil,
            customCheck = function(ply) return D.EstDepanneur(ply) end,
            CustomCheckFailMsg = "Réservé au Dépanneur.",
            spawn = SERVER and function(ply, tr, tblEnt) return D.Poser(ply, tblEnt.ent) end or nil,
        })
    end
    DarkRP.declareChatCommand{
        command = cfg.Ranger.Commande,
        description = "Reprendre l'équipement d'atelier que tu vises (il doit être à toi et vide).",
        delay = 1.5,
    }
    if SERVER then DarkRP.defineChatCommand(cfg.Ranger.Commande, D.Ranger) end
end)

