-- oink.industries
-- lua source: addons/lp_imprimantes/lua/lp_imprimantes/sh_imprimantes.lua
--[[-------------------------------------------------------------------------
    lp_imprimantes : partagé — réglages imposés à l'addon, F4, noms français, action G de la police
    L'addon charge sa config et crée ses objets F4 dans son hook Initialize ; on passe juste après (timer 0) :
      - elegant_printers.config : montants, encre, surchauffe, 3 modèles (Tiers) ;
      - ses objets F4 sont retirés et remplacés par les nôtres (catégorie « Imprimantes ») ; sa catégorie est masquée.
---------------------------------------------------------------------------]]
local I = LPImp
local cfg = I.Config
I.CLASSE = "sent_elegant_printer"

function I.NiveauVIP(ply)
    if not IsValid(ply) then return 0 end
    local n = ply:GetNW2Int("LP_VIP_Niveau", 0)
    if n == 0 and ply:GetNW2Bool("LP_VIP", false) then n = 1 end      -- lp_personnages < 5.2.3 : VIP sans niveau
    return n
end

-- 1.2.0 : tous les métiers sauf les forces de l'ordre (et MetiersExclus)
function I.EstMetierInterdit(nom)
    if not nom then return true end
    local pol = (LPPolice and LPPolice.Config and LPPolice.Config.Metiers) or cfg.MetiersPolice
    return (pol[nom] ~= nil) or (cfg.MetiersPolice[nom] == true) or (cfg.MetiersExclus[nom] == true)
end
function I.EquipeAutorisee(t)
    return not I.EstMetierInterdit(team.GetName(t))
end
function I.MetierAutorise(ply)
    return IsValid(ply) and ply:IsPlayer() and I.EquipeAutorisee(ply:Team())
end

function I.Modele(tier)
    for _, m in ipairs(cfg.Modeles) do if string.lower(m.tier) == string.lower(tier or "") then return m end end
end

---------------------------------------------------------------- catégorie F4 (avant la fusion des catégories de DarkRP)
hook.Add("loadCustomDarkRPItems", "LPImp.Categorie", function()
    DarkRP.createCategory({ name = cfg.Categorie, categorises = "entities", startExpanded = true,
        color = Color(77, 141, 255), canSee = function(ply) return I.MetierAutorise(ply) or ply:IsSuperAdmin() end, sortOrder = 80 })
end)

---------------------------------------------------------------- réglages et F4
local function appliquer()
    local ep = elegant_printers
    if not ep or not ep.config or not DarkRP then return false end
    local c = ep.config
    -- réglages communs
    c.PrintName = cfg.Modeles[1].nom
    c.max = cfg.MaxParJoueur
    c.GlobalMax, c.GlobalMaxVIPs = cfg.MaxParJoueur, {}
    c.SeizeReward = 0
    c.InkSystem, c.CoolingSystem = true, true
    c.MaxInk, c.InkRefill, c.UpgradedMaxInk, c.UpgradedMaxInkVIPs = cfg.Encre.Depart, cfg.Encre.ParCartouche, cfg.Encre.MaxAmeliore, {}
    c.HeatupTime = cfg.Surchauffe
    c.PrinterColor = cfg.Couleur
    c.ItemStore, c.VrondakisLevelSystem = false, false
    c.PrintMultiplierVIPs, c.AllowedVIPs = {}, {}
    c.MaxRenderDistance = cfg.DistanceEcran ^ 2
    c.LogoURL = ""
    c.CommunityName = "Imprimantes"
    -- nos 3 modèles
    c.Tiers = {}
    for _, m in ipairs(cfg.Modeles) do
        c.Tiers[m.tier] = { PrintName = m.nom, price = m.prix, cmd = m.cmd, PrintAmount = m.Montant, PrintTime = m.Intervalle,
            MaxMoney = m.Max, Gradient1 = Color(m.couleur[1], m.couleur[2], m.couleur[3]), Gradient2 = Color(m.couleur[1], m.couleur[2], m.couleur[3]) }
    end
    -- 1.1.0 : cartouche prise seulement si toute l'encre rentre (jamais de cartouche à moitié perdue)
    local encre = ep.Upgrades and ep.Upgrades.sent_elegant_printer_ink
    if encre then
        encre.Callback = function(imp, cartouche)
            local n = imp.InkRefill or cfg.Encre.ParCartouche
            if imp:GetInk() + n <= imp:GetMaxInk() then
                imp:SetInk(imp:GetInk() + n)
                return true
            end
            if SERVER and (imp.LPImpAvisEncre or 0) < CurTime() then
                imp.LPImpAvisEncre = CurTime() + 4
                local p = imp:Getowning_ent()
                if IsValid(p) and DarkRP and DarkRP.notify then
                    DarkRP.notify(p, 1, 5, string.format("Réservoir pas assez vide : la cartouche (%d impressions) sera prise quand il restera %d d'encre ou moins.",
                        n, math.max(0, imp:GetMaxInk() - n)))
                end
            end
        end
    end

    -- consommables : noms et prix
    for classe, d in pairs(cfg.Consommables) do
        local u = ep.Upgrades and ep.Upgrades[classe]
        if u then u.PrintName, u.price = d[1], d[2] end
        local st = scripted_ents.GetStored(classe)
        if st and st.t then st.t.PrintName, st.t.Category = d[1], "Liberty Paris" end
    end
    local st = scripted_ents.GetStored(I.CLASSE)
    if st and st.t then st.t.PrintName, st.t.Category = cfg.Modeles[1].nom, "Liberty Paris" end

    -- F4 : objets de l'addon retirés (trous laissés par DarkRP.removeEntity : on collecte d'abord)
    local aRetirer = {}
    for k, v in pairs(DarkRPEntities) do
        if istable(v) and isstring(v.ent) and v.ent:match("^sent_elegant_printer") then aRetirer[#aRetirer + 1] = k end
    end
    for _, k in ipairs(aRetirer) do DarkRP.removeEntity(k) end
    -- 1.0.1 : DarkRP.removeEntity laisse des trous dans DarkRPEntities ; le F4 (ipairs) s'arrêtait au premier trou
    -- → objets suivants invisibles (consommables, autres entités). Liste recompactée en gardant l'ordre.
    local liste, cles = {}, {}
    for k in pairs(DarkRPEntities) do if isnumber(k) then cles[#cles + 1] = k end end
    table.sort(cles)
    for _, k in ipairs(cles) do liste[#liste + 1] = DarkRPEntities[k] end
    for k in pairs(DarkRPEntities) do DarkRPEntities[k] = nil end
    for i, v in ipairs(liste) do DarkRPEntities[i] = v end
    for _, cat in pairs(DarkRP.getCategories().entities or {}) do
        if cat.name == "Elegant Printers" then cat.canSee = function() return false end end
    end

    local equipes = {}
    for i, job in pairs(RPExtraTeams or {}) do if not I.EstMetierInterdit(job.name) then equipes[#equipes + 1] = i end end
    for _, m in ipairs(cfg.Modeles) do
        local niveau = m.niveau
        DarkRP.createEntity(m.nom, {
            ent = I.CLASSE, model = "models/freeman/compact_printer.mdl", price = m.prix, max = cfg.MaxParJoueur,
            cmd = m.cmd, category = cfg.Categorie, tier = m.tier, allowed = #equipes > 0 and equipes or nil,
            customCheck = function(ply) return I.MetierAutorise(ply) and (niveau == 0 or I.NiveauVIP(ply) >= niveau or ply:IsSuperAdmin()) end,
            CustomCheckFailMsg = niveau == 0 and "Interdit aux forces de l'ordre." or ("Réservé aux " .. (niveau == 2 and "VIP+" or "VIP") .. "."),
        })
    end
    for classe, d in pairs(cfg.Consommables) do
        local u = ep.Upgrades and ep.Upgrades[classe]
        DarkRP.createEntity(d[1], {
            ent = classe, model = u and u.model or "models/props_lab/reciever01d.mdl", price = d[2], max = 4,
            cmd = "lp_" .. classe, category = cfg.Categorie, allowed = #equipes > 0 and equipes or nil,
            customCheck = function(ply) return I.MetierAutorise(ply) end, CustomCheckFailMsg = "Interdit aux forces de l'ordre.",
        })
    end
    I.Applique = true
    return true
end
I.Appliquer = appliquer

hook.Add("Initialize", "LPImp.Reglages", function()
    timer.Simple(0, function()
        if not appliquer() then
            MsgC(Color(230, 80, 80), "[lp_imprimantes] Elegant Printers introuvable : rien n'est modifié.\n")
        end
    end)
end)

---------------------------------------------------------------- action G : saisir (police en service)
local function enregistrerAction()
    local A = LPHud and LPHud.Actions
    if not A or not A.Ajouter then return end
    A.Ajouter("imp_saisir", {
        nom = "Saisir l'imprimante", icone = "police", ordre = 30,
        cible = function(ent) return IsValid(ent) and ent:GetClass() == I.CLASSE end,
        disponible = function(ply, ent) return LPPolice ~= nil and LPPolice.EstAgent ~= nil and LPPolice.EstAgent(ply) end,
        executer = function(ply, ent) if I.Saisir then I.Saisir(ply, ent) end end,
    })
end
enregistrerAction()
hook.Add("Initialize", "LPImp.Actions", enregistrerAction)

