-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/sh_zmlab2.lua
--[[-------------------------------------------------------------------------
    lp_illegal : Zero's Methlab 2 (zmlab2) — fournée simplifiée (partagé) — 1.4.2, 28/10/2026
    Aucun fichier de zmlab2 n'est modifié : ses tables zmlab2.config.* sont remplacées une fois l'addon chargé
    (il s'initialise dans un timer.Simple(0)), des deux côtés, pour que les interfaces affichent nos valeurs.

    - Métiers : Chimiste (fabrique et vend), Dealer (vend) ; personne d'autre ne touche au laboratoire.
    - 3 variétés (Meth, Blue Sky, Kalaxienne VIP) : prix, durées, difficulté, recette (Config.Meth.Varietes).
    - 7 machines (une de chaque, ventilation retirée : pollution coupée), produits du stockage, tentes : nos prix.
    - Fournée ≈ 10 min : four 45 s, plateaux de 500 g (4 par fournée, une seule congélation), caisse de 2 500 g,
      nettoyage en un appui, pas d'explosion sur un incident raté (le feu reste possible au-delà de la difficulté 5).
    - Vente : mode 4 de zmlab2 (caisses posées près du PNJ, payées à celui qui parle au PNJ) ; taux par métier
      (sv_zmlab2). Pas d'avis de recherche automatique, pas de prime à la police pour une caisse détruite.
    - Effets de la meth consommée : vitesse modérée, plus de réduction des dégâts (avantage en combat).
    - Français, euros. PNJ : panneau « ACHETEUR DE METH » lisible (1.4.2).
---------------------------------------------------------------------------]]
local M = LPIllegal.Config.Meth

local function estVIP(ply) return LPIllegal.EstVIP and LPIllegal.EstVIP(ply) or false end

local function langueFr()
    zmlab2.config.SelectedLanguage = "fr"
    pcall(include, "zmlab2_languages/sh_language_fr.lua")
    if zclib and zclib.Language and zmlab2.language then
        for _, k in ipairs({ "Minutes", "Seconds", "Cancel" }) do
            if zmlab2.language[k] then zclib.Language[k] = zmlab2.language[k] end
        end
    end
end

local function parClasse(liste, classe)
    for _, v in pairs(liste or {}) do if istable(v) and v.class == classe then return v end end
end

function LPIllegal.MethPret()
    return zmlab2 ~= nil and zmlab2.config ~= nil and zmlab2.config.MethTypes ~= nil and zmlab2.config.Equipment ~= nil
        and zmlab2.config.Equipment.List ~= nil and zmlab2.config.Storage ~= nil and zmlab2.config.Storage.Shop ~= nil
        and zmlab2.config.Tent ~= nil and zclib ~= nil and zclib.config ~= nil
end

function LPIllegal.AppliquerMeth()
    if not LPIllegal.MethPret() then return false end
    local C = zmlab2.config
    langueFr()
    local L = zmlab2.language or {}

    -- argent
    C.Currency, C.CurrencyInvert = "€", true
    zclib.config.Currency, zclib.config.CurrencyInvert = "€", true

    -- métiers
    C.Jobs, C.SellJobs = {}, {}
    if TEAM_CHIMISTE then C.Jobs[TEAM_CHIMISTE] = true C.SellJobs[TEAM_CHIMISTE] = true end
    if TEAM_DEALER and not LPIllegal.DealerPochons() then C.SellJobs[TEAM_DEALER] = true end              -- 1.12.0 : plus de revente par le dealer
    C.SharedEquipment = false
    C.DropMethOnDeath = false

    -- tables d'origine gardées une fois (on reconstruit toujours depuis elles)
    LPIllegal.MethOrig = LPIllegal.MethOrig or { equip = C.Equipment.List, shop = C.Storage.Shop, tentes = C.Tent, types = C.MethTypes }
    local O = LPIllegal.MethOrig

    -- variétés (index 1 à 3 d'origine : matériaux et effets de zmlab2 inchangés)
    local types = {}
    for id, r in pairs(M.Varietes) do
        local o = O.types[id]
        if o then
            local t = table.Copy(o)
            t.name, t.desc, t.price, t.batch_size, t.difficulty = r.nom, r.desc, r.prix, r.lot, r.difficulte
            t.recipe_barrel, t.recipe_alu = r.recipe_baril or r.recette_baril, r.recette_alu
            t.mix_time, t.vent_time, t.filter_time = r.melange, r.ventilation, r.filtre
            t.rank, t.job = nil, nil
            t.customcheck = r.vip and function(ply) return estVIP(ply) end or nil
            local ef = M.Effets[id] or {}
            t.OnConsumption = function(ply, _, qualite)
                ply.zmlab2_Effect_Speed = ef.vitesse
                ply.zmlab2_Effect_DMG = nil
                if ef.saut then ply:SetJumpPower(200 + ef.saut * math.Clamp(tonumber(qualite) or 0, 0, 100) / 100) end
            end
            t.OnEffectEnd = function(ply) if ef.saut and IsValid(ply) then ply:SetJumpPower(200) end end
            types[id] = t
        end
    end
    C.MethTypes = types

    -- machines (ventilation retirée), une de chaque
    local equip = {}
    for _, m in ipairs(M.Machines) do
        local o = parClasse(O.equip, m.classe)
        if o then
            local e = table.Copy(o)
            e.name, e.desc = L[m.cle .. "_title"] or e.name, L[m.cle .. "_desc"] or e.desc
            e.price, e.limit = m.prix, 1
            equip[#equip + 1] = e
        end
    end
    C.Equipment.List = equip
    C.Equipment.Refund = M.Remboursement
    C.Equipment.RestrictToTent = true

    -- produits du stockage
    local shop = {}
    for _, p in ipairs(M.Produits) do
        local o = parClasse(O.shop, p.classe)
        if o then
            local e = table.Copy(o)
            e.name, e.desc = L[p.cle .. "_title"] or e.name, L[p.cle .. "_desc"] or e.desc
            e.price, e.limit = p.prix, p.limite
            e.rank, e.job, e.customcheck = nil, nil, nil
            shop[#shop + 1] = e
        end
    end
    C.Storage.Shop = shop

    -- tentes
    local tentes = {}
    for _, t in ipairs(M.Tentes) do
        local o = O.tentes[tonumber(string.match(t.cle, "(%d+)$"))]
        if o then
            local e = table.Copy(o)
            e.name, e.desc = L[t.cle .. "_title"] or e.name, L[t.cle .. "_desc"] or e.desc
            e.price = t.prix
            tentes[#tentes + 1] = e
        end
    end
    C.Tent = tentes

    -- fabrication
    if C.PollutionSystem then C.PollutionSystem.Enabled = false end
    if C.Furnace then C.Furnace.HeatingCylce_Duration = M.Four end
    if C.Frezzer then C.Frezzer.Tray_Capacity, C.Frezzer.Time = M.Plateau, M.Congelation end
    if C.Crate then C.Crate.Capacity = M.Caisse end
    if C.MiniGame then
        C.MiniGame.OccurrenceMultiplier = M.MiniJeux
        local P = C.MiniGame.Punishment
        if P then P.Pollu_Chance, P.Fire_Difficulty, P.Explo_Difficulty = 0, M.FeuDifficulte, 99 end
    end

    -- vente, police
    C.NPC.Name, C.NPC.SellMode, C.NPC.SellRanks = M.PNJ, 4, { ["default"] = 1 }
    if C.Police then C.Police.WantedOnMethSell, C.Police.PoliceCut = false, 0 end
    if C.Lockpick then C.Lockpick.Enabled = false end   -- pas de crochet DarkRP sur le serveur

    -- « exemples » laissés ACTIFS dans sh_custom_hooks.lua de zmlab2 : retirés (remplacés côté serveur)
    hook.Remove("zmlab2_PreMethSell", "zmlab2_PreSell_test")                       -- renvoyait le gain sans taux
    hook.Remove("zmlab2_Equipment_GetItemLimit", "zmlab2_Equipment_GetItemLimit_test") -- superadmin : 5 × plus de machines
    hook.Remove("zmlab2_OnMethObjectDestroyed", "zmlab2_OnMethObjectDestroyed_test")   -- prime à la police (argent créé)
    if CLIENT then LPIllegal.PanneauPNJMeth() end
    LPIllegal.MethApplique = true
    return true
end

---------------------------------------------------------------- panneau au-dessus du PNJ (client)
-- zmlab2 écrit le nom dans un cadre fixe de 300 px (trop étroit pour « Acheteur de meth » en police 50)
-- et redessine le modèle une 2e fois : notre panneau s'adapte au texte, sans second DrawModel.
if CLIENT then
    surface.CreateFont("LPIllegal.PNJSous", { font = "Roboto", extended = true, size = 26, weight = 500 })
    local fond, blanc, gris = Color(0, 0, 0, 200), Color(255, 255, 255), Color(200, 200, 200)
    function LPIllegal.PanneauPNJMeth()
        if not zmlab2.NPC then return end
        local visible = (M.PNJVisible or 800) ^ 2
        zmlab2.NPC.Draw = function(pnj)
            local lp = LocalPlayer()
            if not IsValid(lp) or pnj:GetPos():DistToSqr(lp:GetPos()) > visible then return end
            if zclib and zclib.Convar and zclib.Convar.Get("zmlab2_cl_drawui") == 0 then return end
            local titre, sous = string.upper(M.PNJ or "Acheteur de meth"), M.PNJSousTitre or ""
            local police = zclib and zclib.GetFont and zclib.GetFont("zmlab2_font02") or "DermaLarge"
            surface.SetFont(police)
            local lt = surface.GetTextSize(titre)
            surface.SetFont("LPIllegal.PNJSous")
            local ls = sous ~= "" and surface.GetTextSize(sous) or 0
            local l = math.max(lt, ls) + 60
            local h = sous ~= "" and 100 or 64
            cam.Start3D2D(pnj:LocalToWorld(Vector(0, 0, 82)), Angle(0, lp:EyeAngles().y - 90, 90), 0.1)
                draw.RoundedBox(6, -l / 2, -h / 2, l, h, fond)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawOutlinedRect(-l / 2, -h / 2, l, h, 3)
                if sous ~= "" then
                    draw.SimpleText(titre, police, 0, -14, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw.SimpleText(sous, "LPIllegal.PNJSous", 0, 28, gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(titre, police, 0, 0, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            cam.End3D2D()
        end
    end
end

-- limite d'une machine de chaque, pour tout le monde (staff compris)
hook.Add("zmlab2_Equipment_GetItemLimit", "LPIllegal.Meth", function(_, id)
    local e = zmlab2 and zmlab2.config and zmlab2.config.Equipment and zmlab2.config.Equipment.List[id]
    return e and e.limit or nil
end)

---------------------------------------------------------------- mise en place (zmlab2 se charge dans un timer)
local function installer()
    if not LPIllegal.AppliquerMeth() then return false end
    if SERVER and LPIllegal.InstallerMethServeur then LPIllegal.InstallerMethServeur() end
    return true
end
hook.Add("Initialize", "LPIllegal.Meth", function() timer.Simple(1, installer) end)
timer.Create("LPIllegal.Meth", 2, 30, function()
    if installer() then
        timer.Remove("LPIllegal.Meth")
        timer.Simple(5, LPIllegal.AppliquerMeth)          -- une fois de plus, au cas où un autre addon recharge sa config
    end
end)

