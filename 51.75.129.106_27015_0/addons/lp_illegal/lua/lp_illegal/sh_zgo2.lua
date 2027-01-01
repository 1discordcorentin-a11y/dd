-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/sh_zgo2.lua
--[[-------------------------------------------------------------------------
    lp_illegal : Zero's GrowOP 2 — parcours simplifié (partagé)
    Aucun fichier de zgo2 n'est modifié : ses réglages (tables zgo2.config.*) sont remplacés au démarrage
    et à chaque rechargement de sa config, et quelques fonctions sont « enveloppées » (on appelle l'original).
    Les mises à jour de zgo2 restent possibles (à revérifier : noms de fonctions / uniqueid utilisés ici).

    - Réglages : pousse, eau (un seul arrosage), séchage 30 s, batterie longue, PNJ toutes les 2 min,
      4 pots (6 VIP), prix des variétés (Config.Drogue.Varietes), sac zgo2 non dessiné sur le dos.
    - Boutique de la tablette réduite à 7 objets (Config.Drogue.Boutique), noms français, nos prix.
    - Variété exclusive VIP (achat des graines réservé aux VIP).
    - Serveur : vente au PNJ 50 % (Producteur) / 100 % (Dealer) ; pousse VIP plus rapide ; −15 % VIP ;
      journal des ventes.
    Statut VIP : NW2 « LP_VIP » (lp_personnages).
---------------------------------------------------------------------------]]
local D = LPIllegal.Config.Drogue
local function estVIP(ply) return IsValid(ply) and ply:GetNW2Bool("LP_VIP", false) end
LPIllegal.EstVIP = estVIP

-- taux de vente au PNJ (partagé : le serveur paie avec, la fenêtre du PNJ l'affiche)
-- Anti-contournement : un producteur qui passe Dealer pour vendre sa propre récolte à 100 % est payé au taux
-- producteur pendant D.DelaiExProducteur secondes (NW2 « LPIllegal_ExProd » posé par sv_zgo2).
-- 1.5.0 : part prélevée sur une vente par un point de deal (lp_organisations, hook « LPIllegal_Taxe »), 0 à 0,5
function LPIllegal.Taxe(ply)
    if not SERVER then return 0 end
    local t = hook.Run("LPIllegal_Taxe", ply)   -- peut ne rien renvoyer : tonumber() sans argument planterait
    return math.Clamp(tonumber(t) or 0, 0, 0.5)
end

function LPIllegal.TauxVente(ply)
    if not (TEAM_DEALER and IsValid(ply) and ply:Team() == TEAM_DEALER) then return D.TauxProducteur end
    local ex = ply:GetNW2Float("LPIllegal_ExProd", 0)
    if ex > 0 and CurTime() - ex < (D.DelaiExProducteur or 900) then return D.TauxProducteur end
    return D.TauxDealer
end

---------------------------------------------------------------- variétés
local function trouverPlante(nom, uid)
    for k, v in pairs(zgo2.config.Plants or {}) do
        if (uid and tostring(v.uniqueid) == uid) or (not uid and v.name == nom) then return k, v end
    end
end

local function regler(v, r)
    v.grow = v.grow or {}
    v.grow.time = r.temps
    v.grow.water = D.Eau
    v.grow.pref_lightcolor_req = false          -- pas de couleur de lampe imposée
    v.sell = v.sell or {}
    local quantite = (v.weed and v.weed.amount) or 500
    v.sell.value = r.valeur / quantite           -- € par gramme → la plante entière vaut r.valeur au PNJ (100 %)
end

local function varieteVIP()
    local V = D.VarieteVIP
    local k, v = trouverPlante(nil, V.uniqueid)
    if not v then
        local _, base = trouverPlante(V.base)
        if not base then return end
        v = table.Copy(base)
        v.uniqueid, v.name, v.jobs, v.ranks = V.uniqueid, V.nom, {}, {}
        v.style = v.style or {}
        v.style.bud = v.style.bud or {}
        v.style.hair = v.style.hair or {}
        v.style.leaf01 = v.style.leaf01 or {}
        v.style.bud.color01, v.style.bud.color02 = V.bourgeon, V.poils
        v.style.hair.color01, v.style.hair.color02 = V.poils, V.bourgeon
        v.style.leaf01.color01 = V.feuille
        if zgo2.Plant.VerifyData then v = zgo2.Plant.VerifyData(v) end
        k = #zgo2.config.Plants + 1                 -- (table.insert ne renvoie pas l'index en Lua standard)
        zgo2.config.Plants[k] = v
        if CLIENT and zgo2.Plant.RebuildMaterial then
            pcall(zgo2.Plant.RebuildMaterial, v)
            pcall(zgo2.Plant.RebuildMaterial, v, nil, true)
        end
    end
    zgo2.config.Plants_ListID = zgo2.config.Plants_ListID or {}
    zgo2.config.Plants_ListID[v.uniqueid] = k
    regler(v, V)
    LPIllegal.IdVIP = k
end

local function appliquerPlantes()
    if not (zgo2 and zgo2.config and zgo2.config.Plants) then return end
    for _, v in pairs(zgo2.config.Plants) do
        if v.name == "Purble Haze" then v.name = "Purple Haze" end     -- faute de frappe de zgo2
        local r = D.Varietes[v.name]
        if r then regler(v, r) end
    end
    varieteVIP()
end

---------------------------------------------------------------- pots, eau, énergie, PNJ…
local function appliquerReglages()
    local c = zgo2.config
    c.WeedPriceMultiplicator = 1                                  -- la valeur est réglée variété par variété
    if c.Dryline then c.Dryline.DryTime = D.Sechage c.Dryline.CostPerUnit = D.CordeParUnite end
    if c.Battery then c.Battery.Power = D.Batterie end
    if c.Watertank then c.Watertank.UseAmount = D.Arrosage end
    if c.NPC and c.NPC.QuickSell then c.NPC.QuickSell.Cooldown = D.AttentePNJ end
    if c.ShopSpawnLimit then c.ShopSpawnLimit.zgo2_pot = D.Pots end
    if c.Pot then c.Pot.SpawnLimitOverwrite = {} end              -- zgo2 donnait 50 pots au superadmin
    if c.Backpack then c.Backpack.DrawModel = false end           -- sinon le sac zgo2 trahit producteurs et dealers
    -- 1.6.8 : DrawModel est lu par zgo2 au CHARGEMENT de son fichier client, avant ce réglage : son dessin restait actif.
    -- On remplace la fonction appelée à chaque image par une fonction qui retire le modèle (le sac reste une arme normale).
    if CLIENT and zgo2.Backpack then
        zgo2.Backpack.Draw = function(ply)
            if IsValid(ply) and IsValid(ply.zgo2_backpack) and ply.zgo2_backpack.Remove then ply.zgo2_backpack:Remove() end
        end
    end
    if c.Plant then
        c.Plant.branch_count = D.Branches                         -- 1 branche = 1 découpe = 1 bocal par plante
        c.Plant.spawnlimit_jar = D.LimiteBocaux
        c.Plant.spawnlimit_weedbranch = D.LimiteBranches
    end
    if c.Jar then c.Jar.Capacity = D.CapaciteBocal end
    for _, p in pairs(c.Pots or {}) do
        if (p.water_capacity or 0) < D.PotEau then p.water_capacity = D.PotEau end
    end
    for _, w in pairs(c.Watertanks or {}) do
        if w.uniqueid == "4z24zhdafdasf" then w.Capacity = D.ReservoirEau end
    end
    if c.NPC then
        c.NPC.jobs = c.NPC.jobs or {}
        if TEAM_DEALER then c.NPC.jobs[TEAM_DEALER] = (not LPIllegal.DealerPochons()) or nil end     -- 1.12.0 : plus de revente par le dealer
        if TEAM_PRODUCTEUR then c.NPC.jobs[TEAM_PRODUCTEUR] = true end
    end
    if zclib and zclib.config then zclib.config.Currency = "€" end
end

---------------------------------------------------------------- français
-- zgo2 contient une traduction française complète, mais choisie dans SA config : on l'active ici
-- (plus besoin de modifier sh_zgo2_config_main.lua). Les armes ont leurs noms en dur : traduits ici.
local ARMES = {
    zgo2_backpack  = { "Sac à dos (weed)", "Clic gauche : ramasser · Clic droit : ouvrir le sac", "Transporter la récolte : bocaux, branches, graines." },
    zgo2_multitool = { "Tablette de culture", "Clic droit : ouvrir la tablette (boutique, revente)", "Acheter, installer et revendre le matériel de culture." },
    zgo2_bong      = { "Bong", "Maintenir clic gauche : fumer · Clic droit : remplir · Clic molette : poser / partager · R : vider", "Fumer de l'herbe." },
    zgo2_joint     = { "Joint", "Maintenir clic gauche : fumer · R : jeter · Clic molette : poser / partager", "Fumer de l'herbe." },
    zgo2_sniffer   = { "Détecteur de drogue", "Clic gauche : détecter la drogue à proximité", "Détecte les activités illégales." },
}
local function renommerArme(w)
    local t = IsValid(w) and ARMES[w:GetClass()]
    if t then w.PrintName, w.Instructions, w.Purpose = t[1], t[2], t[3] end
end
-- armes déjà créées (données avant notre installation) et à venir : renommées une par une aussi
hook.Add("OnEntityCreated", "LPIllegal.NomsArmes", function(e)
    if not ARMES[e:GetClass()] then return end
    timer.Simple(0, function() renommerArme(e) end)
end)
local function traduire()
    if zgo2.config.SelectedLanguage ~= "fr" then
        zgo2.config.SelectedLanguage = "fr"
        local ok, err = pcall(include, "zgo2/languages/sh_fr.lua")
        if not ok then print("[LP:illegal] traduction zgo2 introuvable : " .. tostring(err)) end
    end
    zgo2.language["Backpack"] = "Sac à dos (weed)"       -- deux sacs à dos sur le serveur : on les distingue
    for classe, t in pairs(ARMES) do
        local w = weapons.GetStored(classe)
        if w then w.PrintName, w.Instructions, w.Purpose = t[1], t[2], t[3] end
        for _, e in ipairs(ents.FindByClass(classe)) do renommerArme(e) end
    end
end

---------------------------------------------------------------- boutique de la tablette
local function uidObjet(it)
    local c = zgo2.config
    local src = (it.class == "zgo2_pot" and c.Pots) or (it.class == "zgo2_lamp" and c.Lamps) or (it.class == "zgo2_watertank" and c.Watertanks)
    local d = src and it.id and src[it.id]
    return d and d.uniqueid
end
local function definition(it)
    for _, d in ipairs(D.Boutique) do
        if it.class == d.classe and (not d.uid or uidObjet(it) == d.uid) then return d end
    end
end
local function elaguer()
    local liste = zgo2.Shop and zgo2.Shop.List
    if not liste then return end
    for cat, c in pairs(liste) do
        if c.items then
            local gardes = {}
            for _, it in ipairs(c.items) do
                local d = definition(it)
                if d then
                    if d.nom then it.name = d.nom end
                    if d.prix then it.price = d.prix end
                    if it.class == "zgo2_seed" then
                        local p = zgo2.config.Plants[it.id]
                        if p then it.name = "Graines : " .. p.name .. (it.id == LPIllegal.IdVIP and " (VIP)" or "") end
                    end
                    gardes[#gardes + 1] = it
                end
            end
            c.items = gardes
            if #gardes == 0 then liste[cat] = nil end
        elseif cat == "Sell" and D.MasquerVente then
            liste[cat] = nil
        end
    end
end

---------------------------------------------------------------- client : fenêtre « vente rapide » du PNJ
-- zgo2 y affiche la quantité et le prix, mais avec SON taux (75 %) et sans les bocaux du sac à dos (weed) :
-- il lit « sac.Inventory », que rien ne remplit. On lui donne notre taux et le contenu du sac (affichage seul,
-- le serveur recalcule tout à la vente).
local function preparerVente()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local qs = zgo2.config.NPC and zgo2.config.NPC.QuickSell
    if qs then qs.Rate = LPIllegal.TauxVente(ply) end
    local sac = ply:GetWeapon("zgo2_backpack")
    if not IsValid(sac) then return end
    local vue = {}
    for k, v in pairs(ply.zgo2_backpack or {}) do
        if istable(v) then vue[k] = { class = v.Class, weed_id = v.weed_id, weed_amount = v.weed_amount } end
    end
    sac.Inventory = vue
end
local function installerClient()
    local ouvrir = zgo2.NPC and zgo2.NPC.QuickSell
    if isfunction(ouvrir) then
        zgo2.NPC.QuickSell = function(...)
            pcall(preparerVente)
            return ouvrir(...)
        end
    end
    -- le contenu du sac change (ramassage, vente, confiscation) : la vue suit
    local recevoir = net.Receivers and net.Receivers["zgo2.backpack.update"]
    if recevoir then
        net.Receivers["zgo2.backpack.update"] = function(...)
            recevoir(...)
            pcall(preparerVente)
        end
    end
end

---------------------------------------------------------------- mise en place
local enveloppe = false
local function installer()
    if not (zgo2 and zgo2.config and zgo2.Shop and zgo2.Shop.Rebuild) then return false end
    traduire()
    appliquerReglages()
    appliquerPlantes()
    if not enveloppe then
        enveloppe = true
        local reconstruire = zgo2.Shop.Rebuild
        zgo2.Shop.Rebuild = function(...)
            reconstruire(...)
            local ok, err = pcall(elaguer)
            if not ok then ErrorNoHalt("[LP:illegal] boutique zgo2 : " .. tostring(err) .. "\n") end
        end
        if SERVER and LPIllegal.InstallerServeur then LPIllegal.InstallerServeur() end
        if CLIENT then installerClient() end
    end
    zgo2.Shop.Rebuild()
    LPIllegal.Zgo2Pret = true
    return true
end

-- zgo2 recharge sa config (démarrage, éditeur en jeu, synchronisation client) : on réapplique
hook.Add("zgo2_OnPlantConfigLoaded", "LPIllegal.zgo2", function()
    if not enveloppe then return end
    appliquerPlantes()
    zgo2.Shop.Rebuild()
end)
hook.Add("zgo2_OnPotConfigLoaded", "LPIllegal.zgo2", function()
    if not enveloppe then return end
    appliquerReglages()
    zgo2.Shop.Rebuild()
end)
hook.Add("InitPostEntity", "LPIllegal.zgo2", function()
    if installer() then return end
    local essais = 0
    timer.Create("LPIllegal.zgo2", 2, 15, function()
        essais = essais + 1
        if installer() then timer.Remove("LPIllegal.zgo2")
        elseif essais >= 15 then print("[LP:illegal] zgo2 introuvable : addon installé ? (zclib requis)") end
    end)
end)

---------------------------------------------------------------- variété VIP : graines réservées (affichage + serveur)
hook.Add("zgo2.Shop.CanBuy", "LPIllegal.VIP", function(ply, data)
    if data and data.class == "zgo2_seed" and LPIllegal.IdVIP and data.id == LPIllegal.IdVIP and not estVIP(ply) then
        return false
    end
end)

