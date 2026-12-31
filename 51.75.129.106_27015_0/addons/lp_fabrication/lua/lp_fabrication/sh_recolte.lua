-- oink.industries
-- lua source: addons/lp_fabrication/lua/lp_fabrication/sh_recolte.lua
--[[-------------------------------------------------------------------------
    lp_fabrication : réglage des deux addons de récolte, SANS toucher à leurs fichiers.
    Mining (ch_mining) et Realistic Wood Cutter lisent leurs réglages au moment de s'en servir : on les change
    après leur chargement (Initialize + 1 s, et à chaque rechargement Lua).
---------------------------------------------------------------------------]]
local F = LPFab
local R = F.Config.Recolte

function F.ReglerRecolte()
    local etat = { mine = false, bois = false }
    -- Mining
    if CH_Mining and CH_Mining.Config then
        local c = CH_Mining.Config
        etat.mine = true
        if R.Francais then c.Language = "fr" end
        if R.MineToutLeMonde then c.UseMiningTeams = false end
        if not R.CommandeMining then c.UseMiningChatCommand = false end
        if not R.MinageAFK then c.GodModeAFKMiners = false c.StopArrestingAFKMiners = false end
        if not R.MarteauParRang then c.GiveJackhammerRanks = false end
        -- 0.1.18 : marteau-piqueur retiré. Mining le donne à tout mineur de niveau 10 à chaque réapparition, le vend au F4
        -- (lot créé 5 s après son chargement : ce réglage passe avant) et le propose dans ses recettes.
        if R.MarteauPiqueur == false then
            c.GiveJackhammerAtLevel = 0
            c.GiveJackhammerRanks = false
            c.F4MenuJackhammer = false
            if istable(CH_Mining.Crafting) then CH_Mining.Crafting["item_jackhammer"] = nil end
        end
        if R.Francais and istable(R.TextesMining) and istable(c.Lang) then
            for cle, texte in pairs(R.TextesMining) do
                if istable(c.Lang[cle]) then c.Lang[cle]["fr"] = texte end
            end
        end
        if R.Francais and istable(R.CompetencesMining) and istable(CH_Mining.Skills) then
            for cle, texte in pairs(R.CompetencesMining) do
                if istable(CH_Mining.Skills[cle]) then CH_Mining.Skills[cle].Description = texte end
            end
        end
        -- 0.1.14 : compétences bornées, pioches décoratives, bonus d'argent et de points retirés, XP des rangs à 1
        if R.CompetencesBornees and istable(R.Competences) and istable(CH_Mining.Skills) and not CH_Mining.LPFabBorne then
            CH_Mining.LPFabBorne = true
            for cle, niveaux in pairs(R.Competences) do
                local sk = CH_Mining.Skills[cle]
                if istable(sk) then
                    local t, dernier = {}, 0
                    for n, v in pairs(niveaux) do
                        t[n] = v
                        if n > dernier then dernier = n end
                    end
                    -- un niveau déjà acheté au-delà du nouveau maximum prend la valeur du dernier niveau (sinon : erreur de l'addon)
                    setmetatable(t, { __index = function(tab, k)
                        if isnumber(k) and k > dernier then return rawget(tab, dernier) end
                    end })
                    sk.Levels = t
                end
            end
            if istable(c.PickaxeExtractionMultiplier) and isnumber(R.PiocheOrDiamant) then
                for k in pairs(c.PickaxeExtractionMultiplier) do c.PickaxeExtractionMultiplier[k] = R.PiocheOrDiamant end
            end
            if istable(CH_Mining.Bonuses) then
                for _, id in ipairs(R.BonusRetires or {}) do CH_Mining.Bonuses[id] = nil end
            end
            if R.XPRangs == false and istable(c.RankXPMultiplier) then
                for k in pairs(c.RankXPMultiplier) do c.RankXPMultiplier[k] = 1 end
            end
            -- marteau-piqueur : un coup par seconde dans l'addon, quelle que soit la compétence Vitesse
            local mp = weapons.GetStored("ch_mining_jackhammer")
            if mp and isnumber(R.MarteauCadence) and isfunction(mp.PrimaryAttack) and not mp.LPFabCadence then
                mp.LPFabCadence = true
                local origine = mp.PrimaryAttack
                mp.PrimaryAttack = function(self, ...)
                    origine(self, ...)
                    local t, mini = CurTime(), CurTime() + R.MarteauCadence
                    local suivant = self:GetNextPrimaryFire()
                    if suivant > t and suivant < mini then self:SetNextPrimaryFire(mini) end
                end
            end
            -- 0.1.17 : le marteau-piqueur refroidit aussi quand il est rangé. Dans l'addon, la température ne
            -- baisse que dans le Think de l'arme, donc seulement quand elle est en main ; elle est gardée sur le
            -- joueur (CH_Mining_JackhammerTemperature) et reprise telle quelle à chaque sortie de l'arme.
            -- On note le dernier instant où l'arme a « pensé » ; à la sortie, on retire ce qu'elle aurait perdu
            -- entre-temps, à la vitesse de l'addon (CH_Mining_JackhammerCooling par tick, selon le niveau).
            local froid = tonumber(R.MarteauFroidRange) or 0
            if mp and froid > 0 and isfunction(mp.Deploy) and isfunction(mp.Think) and not mp.LPFabFroid then
                mp.LPFabFroid = true
                local deployer, penser = mp.Deploy, mp.Think
                mp.Think = function(self, ...)
                    local ply = self:GetOwner()
                    if IsValid(ply) then ply.LPFabMarteauVu = CurTime() end
                    return penser(self, ...)
                end
                mp.Deploy = function(self, ...)
                    local ply = self:GetOwner()
                    if IsValid(ply) then
                        local temp, vu = ply.CH_Mining_JackhammerTemperature, ply.LPFabMarteauVu
                        if isnumber(temp) and temp > 0 and isnumber(vu) then
                            local ecoule = CurTime() - vu
                            if ecoule > 0.5 then
                                local parSeconde = (tonumber(ply.CH_Mining_JackhammerCooling) or 0) / engine.TickInterval()
                                ply.CH_Mining_JackhammerTemperature = math.Clamp(temp - parSeconde * ecoule * froid, 0, 100)
                            end
                        end
                        ply.LPFabMarteauVu = CurTime()
                    end
                    return deployer(self, ...)
                end
            end
        end
        -- 0.1.11 : prix de base des minerais (la variation de l'addon garde la même proportion)
        if istable(R.PrixVente) and istable(CH_Mining.Rocks) then
            for nom, prix in pairs(R.PrixVente) do
                local roche = CH_Mining.Rocks[nom]
                if istable(roche) and isnumber(prix) and prix > 0 and not roche.LPFabPrix then
                    local ancien = tonumber(roche.BasePrice) or prix
                    roche.LPFabPrix = ancien
                    if ancien > 0 and isnumber(roche.MaxPriceAdjust) then roche.MaxPriceAdjust = roche.MaxPriceAdjust * prix / ancien end
                    roche.BasePrice = prix
                end
            end
        end
        -- 0.1.4 : prix à 2 décimales (l'addon affichait « 26.949047€ »)
        if CH_Mining.FormatMoney and not F.OrigFormatMoney then
            F.OrigFormatMoney = CH_Mining.FormatMoney
            CH_Mining.FormatMoney = function(montant)
                return F.OrigFormatMoney(isnumber(montant) and math.Round(montant, 2) or montant)
            end
        end
        if CLIENT and F.ReglerAffichageMine then F.ReglerAffichageMine() end
        if not R.CraftMining and istable(CH_Mining.Crafting) then
            for k in pairs(CH_Mining.Crafting) do CH_Mining.Crafting[k] = nil end
        end
    end
    -- 0.1.6 : noms français des outils et objets (lus par le sélecteur d'armes, le sac à dos et les coffres)
    if R.Francais then
        for classe, nom in pairs(R.NomsArmes or {}) do
            local sw = weapons.GetStored(classe)
            if sw then sw.PrintName = nom end
        end
        for classe, nom in pairs(R.NomsEntites or {}) do
            local se = scripted_ents.GetStored(classe)
            if se and istable(se.t) then se.t.PrintName = nom end
        end
    end
    -- métier « Mine Worker » de Mining : nom et description en français
    local M = R.MetierMineur
    if M and TEAM_MINEWORKER and RPExtraTeams and RPExtraTeams[TEAM_MINEWORKER] and RPExtraTeams[TEAM_MINEWORKER].name ~= M.nom then
        local job = RPExtraTeams[TEAM_MINEWORKER]
        job.name = M.nom
        if M.description then job.description = M.description end
        team.SetUp(TEAM_MINEWORKER, M.nom, job.color or Color(52, 152, 219))
    end
    -- affichages de Mining : position par défaut déplacée, une fois par joueur
    local Hm = R.HudMining
    if CLIENT and Hm and CH_Mining and cookie.GetString("lp_fab_hud_mining") ~= "1" and GetConVar("CH_Mining_InventoryHUD_X") then
        RunConsoleCommand("CH_Mining_InventoryHUD_X", tostring(Hm.inventaireX))
        RunConsoleCommand("CH_Mining_InventoryHUD_Y", tostring(Hm.inventaireY))
        RunConsoleCommand("CH_Mining_LevelHUD_X", tostring(Hm.niveauX))
        RunConsoleCommand("CH_Mining_LevelHUD_Y", tostring(Hm.niveauY))
        cookie.Set("lp_fab_hud_mining", "1")
    end
    -- Realistic Wood Cutter
    if Realistic_Woodcutter then
        etat.bois = true
        if R.Francais and istable(Realistic_Woodcutter.Language) and Realistic_Woodcutter.Language["fr"] then
            Realistic_Woodcutter.Lang = "fr"
            for cle, texte in pairs(R.TextesBois or {}) do Realistic_Woodcutter[cle] = texte end
        end
        -- 0.1.11 : prix de rachat du bois (lus par le PNJ au moment de la vente)
        if istable(R.PrixVente) then
            if isnumber(R.PrixVente.planche) then Realistic_Woodcutter.Sell_Plank = R.PrixVente.planche end
            if isnumber(R.PrixVente.buche) then Realistic_Woodcutter.Sell_CutLog = R.PrixVente.buche end
        end
        if R.BoisToutLeMonde and istable(Realistic_Woodcutter.JobTable) and not getmetatable(Realistic_Woodcutter.JobTable) then
            setmetatable(Realistic_Woodcutter.JobTable, { __index = function() return true end })   -- tout métier accepté
        end
        -- 0.1.10 : « rwc_swep_log/shared.lua:98: attempt to call method 'GetViewModel' (a nil value) » chez un joueur.
        -- OnRemove et DrawHUD de la bûche en main appellent LocalPlayer():GetViewModel(0) sans vérifier : erreur quand une
        -- bûche disparaît alors que le joueur local n'existe pas encore (connexion) ou n'a pas de modèle de vue.
        -- On n'appelle l'original que si les deux existent ; sinon il n'y a rien à remettre en état.
        if CLIENT then
            local sw = weapons.GetStored("rwc_swep_log")
            if sw and not sw.LPFabSur then
                sw.LPFabSur = true
                for _, cle in ipairs({ "OnRemove", "DrawHUD" }) do
                    local orig = sw[cle]
                    if isfunction(orig) then
                        sw[cle] = function(self, ...)
                            local ply = LocalPlayer()
                            if not IsValid(ply) or not isfunction(ply.GetViewModel) or not IsValid(ply:GetViewModel(0)) then return end
                            orig(self, ...)
                        end
                    end
                end
            end
        end
        if CLIENT and not F.OrigClicBois then
            -- 0.1.2 : son hook HUDPaint plante (« Tried to use a NULL entity ») quand le regard ne touche rien (ciel, vide)
            -- ou qu'aucune arme n'est en main. On ne l'appelle que lorsque ces deux choses existent.
            local t = hook.GetTable().HUDPaint
            local orig = t and t["RealisticWoodCutter:ClickSwep"]
            if isfunction(orig) then
                F.OrigClicBois = orig
                hook.Add("HUDPaint", "RealisticWoodCutter:ClickSwep", function()
                    local ply = LocalPlayer()
                    if not IsValid(ply) or not IsValid(ply:GetActiveWeapon()) then return end
                    local tr = ply:GetEyeTrace()
                    if not tr.Hit or tr.Entity == NULL then return end
                    orig()
                end)
            end
        end
        if CLIENT and not R.CamionBois then
            -- interface 3D du camion de l'addon : ents.FindInSphere à chaque image chez tous les joueurs
            hook.Remove("PostDrawTranslucentRenderables", "Paint3D2DUIpdva")
        end
    end
    -- planches dans le coffre des véhicules (lp_inventaire)
    if R.PlanchesAuCoffre and LPInv and LPInv.Config and istable(LPInv.Config.CoffreVehicule) then
        local cv = LPInv.Config.CoffreVehicule
        cv.EntitesEnPlus = cv.EntitesEnPlus or {}
        cv.EntitesEnPlus[F.Config.Planche] = true
    end
    F.EtatRecolte = etat
    return etat
end

------------------------------------------------------------------------------
-- 0.1.18 : marteau-piqueur retiré (Recolte.MarteauPiqueur = false). Les réglages ci-dessus ferment les trois sources
-- de Mining ; ce bloc ferme le reste côté serveur, quel que soit le chemin (lot F4 déjà créé, marteau rangé dans un
-- sac, arme rendue à la reconnexion, marteau posé au sol) : il ne peut plus être ni acheté ni pris en main.
------------------------------------------------------------------------------
F.MARTEAU = "ch_mining_jackhammer"
function F.SansMarteau() return R.MarteauPiqueur == false end

-- lot F4 du marteau-piqueur déjà créé par Mining (réglage arrivé trop tard) : retiré de la liste, des deux côtés
function F.RetirerLotMarteau()
    if not F.SansMarteau() or not istable(CustomShipments) then return 0 end
    local aRetirer = {}
    for i, lot in pairs(CustomShipments) do
        if istable(lot) and lot.entity == F.MARTEAU then aRetirer[#aRetirer + 1] = i end
    end
    table.sort(aRetirer, function(a, b) return a > b end)
    local n = 0
    if DarkRP and isfunction(DarkRP.removeShipment) then
        for _, i in ipairs(aRetirer) do DarkRP.removeShipment(i) n = n + 1 end
    end
    return n, #aRetirer
end

if SERVER then
    local function estMarteau(arme) return IsValid(arme) and arme:GetClass() == F.MARTEAU end

    -- retire le marteau-piqueur d'un joueur ; renvoie true s'il en avait un
    function F.RetirerMarteau(ply)
        if not IsValid(ply) or not F.SansMarteau() or not ply:HasWeapon(F.MARTEAU) then return false end
        ply:StripWeapon(F.MARTEAU)
        if not ply.LPFabMarteauDit then
            ply.LPFabMarteauDit = true
            if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 8, "Le marteau-piqueur a été retiré du serveur : la mine se fait à la pioche.") end
        end
        return true
    end

    -- personne ne peut plus le prendre (ply:Give passe aussi par ici) ; l'arme restée au sol est supprimée
    hook.Add("PlayerCanPickupWeapon", "LPFab.SansMarteau", function(ply, arme)
        if not F.SansMarteau() or not estMarteau(arme) then return end
        if not arme.LPFabRetrait then
            arme.LPFabRetrait = true
            timer.Simple(0, function()
                if IsValid(arme) and not IsValid(arme:GetOwner()) then arme:Remove() end
            end)
        end
        return false
    end)
    -- s'il arrive quand même en main par un autre chemin : retiré au tick suivant
    hook.Add("WeaponEquip", "LPFab.SansMarteau", function(arme, ply)
        if not F.SansMarteau() or not estMarteau(arme) then return end
        timer.Simple(0, function() F.RetirerMarteau(ply) end)
    end)
    hook.Add("PlayerSpawn", "LPFab.SansMarteau", function(ply)
        if not F.SansMarteau() then return end
        timer.Simple(1.5, function() F.RetirerMarteau(ply) end)
    end)
    -- achat refusé même si le lot existe encore (lot entier ou à l'unité)
    local function refuserAchat(ply, lot)
        if F.SansMarteau() and istable(lot) and lot.entity == F.MARTEAU then
            return false, false, "Le marteau-piqueur n'est plus disponible."
        end
    end
    hook.Add("canBuyShipment", "LPFab.SansMarteau", refuserAchat)
    hook.Add("canBuyPistol", "LPFab.SansMarteau", refuserAchat)
end

hook.Add("Initialize", "LPFab.Recolte", function()
    timer.Simple(1, function()
        local e = F.ReglerRecolte()
        timer.Simple(8, F.RetirerLotMarteau)        -- Mining crée ses lots F4 5 s après son chargement
        if SERVER then
            if not e.mine then print("[lp_fabrication] Mining (ch_mining) introuvable : pas de minerais à l'établi.") end
            if not e.bois then print("[lp_fabrication] Realistic Wood Cutter introuvable : pas de planches à l'établi.") end
        end
    end)
end)
hook.Add("OnReloaded", "LPFab.Recolte", function()
    timer.Simple(1, function()
        F.ReglerRecolte()
        F.RetirerLotMarteau()
        if SERVER then for _, ply in ipairs(player.GetAll()) do F.RetirerMarteau(ply) end end
    end)
end)

