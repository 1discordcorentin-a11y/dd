-- oink.industries
-- lua source: addons/lp_dealer/lua/lp_dealer/sh_dealer.lua
--[[-------------------------------------------------------------------------
    lp_dealer : partagé — produits, objets d'inventaire, règles communes
---------------------------------------------------------------------------]]
local D = LPDealer
local cfg = D.Config

D.Phase = { ATTENTE = 0, PREPARER = 1, PESER = 2, SCELLER = 3 }
D.Qualite = { PARFAIT = 1, CORRECT = 2, RATE = 3 }

function D.Produit(i) return cfg.Produits[i] end
function D.IndexProduit(id)
    for i, p in ipairs(cfg.Produits) do if p.id == id then return i end end
end
function D.ObjetColis(p) return "dealer_colis_" .. p.id end
function D.ObjetPochon(p, rate) return "dealer_pochon_" .. p.id .. (rate and "_rate" or "") end

-- qualité d'une pesée
function D.QualitePesee(p, poids)
    local ecart = math.abs(poids - p.cible) / p.cible
    if ecart <= cfg.Parfait then return D.Qualite.PARFAIT end
    if ecart <= cfg.Correct then return D.Qualite.CORRECT end
    return D.Qualite.RATE
end
function D.TauxVerse(p) return p.cible / cfg.DureeVerse end      -- grammes par seconde

function D.PeutTravailler(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if ply:IsSuperAdmin() then return true end
    return cfg.Metiers[team.GetName(ply:Team())] == true
end

-- objets d'inventaire : déclarés une fois lp_inventaire chargé
local function declarer()
    if not (LPInv and LPInv.Objet) or D.ObjetsDeclares then return end
    D.ObjetsDeclares = true
    for _, p in ipairs(cfg.Produits) do
        LPInv.Objet(D.ObjetColis(p), { nom = "Colis (" .. p.nom .. ")", icone = "boite", pile = 2, illegal = true,
            modele = cfg.Modeles.Colis, description = "Marchandise brute. À poser sur la table de conditionnement." })
        LPInv.Objet(D.ObjetPochon(p), { nom = p.nomPochon, icone = "boite", pile = 30, illegal = true,
            modele = p.pochon, description = "Bien dosé. Se vend au prix fort." })
        LPInv.Objet(D.ObjetPochon(p, true), { nom = p.nomPochon .. " (mal dosé)", icone = "boite", pile = 30, illegal = true,
            modele = p.pochon, description = "Mal pesé. Se vend moins cher." })
    end
end
declarer()
hook.Add("Initialize", "LPDealer.Objets", function() declarer() timer.Simple(0, declarer) end)
hook.Add("LPCore_Pret", "LPDealer.Objets", function() declarer() end)

---------------------------------------------------------------- F4 : catégorie « Dealer » et table de conditionnement (0.3.0)
-- Visible et achetable par les métiers de Config.Metiers seulement. Une table par dealer.
hook.Add("loadCustomDarkRPItems", "LPDealer.F4", function()
    local f = cfg.F4
    if not f or not f.Actif then return end
    local equipes = {}
    for i, job in pairs(RPExtraTeams or {}) do
        if cfg.Metiers[job.name] then equipes[#equipes + 1] = i end
    end
    DarkRP.createCategory{
        name = f.Categorie, categorises = "entities", startExpanded = true,
        color = Color(120, 86, 160, 255), sortOrder = 96,
        canSee = function(ply) return D.PeutTravailler(ply) end,
    }
    DarkRP.createEntity(f.Nom, {
        ent = "lp_dealer_table",
        model = cfg.Modeles.Table,
        category = f.Categorie,
        price = f.Prix,
        max = 1,
        cmd = f.Commande,
        allowed = #equipes > 0 and equipes or nil,
        customCheck = function(ply) return D.PeutTravailler(ply) end,
        CustomCheckFailMsg = "Réservé au Dealer.",
    })
end)

