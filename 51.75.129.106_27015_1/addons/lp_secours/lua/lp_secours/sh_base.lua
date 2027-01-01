-- oink.industries
-- lua source: addons/lp_secours/lua/lp_secours/sh_base.lua
--[[-------------------------------------------------------------------------
    lp_secours : fonctions communes, réglages imposés à Advanced Medic Mod, français (partagé)
    L'addon est chargé APRÈS nous (ordre alphabétique de lua/autorun) et règle ses métiers dans un
    timer.Simple(0) : tout est donc appliqué au démarrage du mode de jeu, puis une seconde après.
---------------------------------------------------------------------------]]
local cfg = LPSecours.Config

-- soignant = métier de la catégorie « Sapeurs-pompiers »
function LPSecours.EstSoignant(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.category == cfg.CategorieSoignants
end

function LPSecours.EquipesSoignants()
    local l = {}
    for i, job in pairs(RPExtraTeams or {}) do
        if job.category == cfg.CategorieSoignants then l[#l + 1] = i end
    end
    return l
end

function LPSecours.Actif() return ConfigurationMedicMod ~= nil and MedicMod ~= nil end

---------------------------------------------------------------- noms en français
local ARMES = {
    bandage = "Bandage", defibrillator = "Défibrillateur", first_aid_kit = "Trousse de secours",
    heart_massage = "Massage cardiaque", syringe_antidote = "Seringue d'antidote", syringe_morphine = "Seringue de morphine",
    syringe_poison = "Seringue de poison", analysis_notebook = "Carnet d'analyse", admin_defib = "Défibrillateur (staff)",
}
local ENTITES = {
    ambulance_button_medicmod = "Bouton du brancard", beaker_medicmod = "Bécher", bed_medicmod = "Lit d'hôpital",
    bloodbag_medicmod = "Poche de sang", computer_screen_medicmod = "Écran d'ordinateur", drip_medicmod = "Pied à perfusion",
    drug_medicmod = "Pot à médicament", electrocardiogram_medicmod = "Électrocardiographe", electrocardiogram_att_medicmod = "Électrode",
    firstaidkit_medicmod = "Trousse de secours", mural_defib_medicmod = "Défibrillateur mural", npc_health_seller_medicmod = "Accueil de l'hôpital",
    radio_medicmod = "Radiographie", stretcher_medicmod = "Brancard", terminal_medicmod = "Terminal médical", test_tube_medicmod = "Fiole",
}
local CATEGORIE = "Secours"

local function traduire()
    local la, le = list.GetForEdit("Weapon"), list.GetForEdit("SpawnableEntities")
    for c, nom in pairs(ARMES) do
        local w = weapons.GetStored(c)
        if w then w.PrintName, w.Category = nom, CATEGORIE end
        if la[c] then la[c].PrintName, la[c].Category = nom, CATEGORIE end
    end
    for c, nom in pairs(ENTITES) do
        local e = scripted_ents.GetStored(c)
        if e and e.t then e.t.PrintName, e.t.Category = nom, CATEGORIE end
        if le[c] then le[c].PrintName, le[c].Category = nom, CATEGORIE end
    end
end

---------------------------------------------------------------- réglages imposés
function LPSecours.Appliquer()
    if not LPSecours.Actif() then return false end
    local M, C = ConfigurationMedicMod, cfg.Medic
    -- les fichiers de l'addon ont lu la langue « en » à leur chargement : on met le français à sa place
    if not LPSecours.Francise then
        for _, s in pairs(M.Sentences or {}) do
            if istable(s) and s.fr ~= nil then s.en = s.fr end
        end
        LPSecours.Francise = true
    end
    M.MoneyUnit = " €"
    M.MedicCommand = C.Commande
    M.HealthUnitPrice = C.PrixSoinParPV
    M.FractureRepairPrice = C.PrixFracture
    M.SurgicalOperationTime = C.DureeOperation
    M.MinimumDamageToGetFractures = C.DegatsMinFracture
    M.MinimumDamageToGetBleeding = C.DegatsMinHemorragie
    M.HealedOnChangingJob = C.SoignesAuChangementDeMetier
    M.TimeBeforeRespawnIfNoConnectedMedics = cfg.Coma.SansSoignant
    M.TimeBeforeRespawn = cfg.Coma.AvecSoignant
    M.TimeBeforeRespawnIfStable = cfg.Coma.Stabilise
    M.ForceRespawn = false
    M.OnlyMedicCanUseVehicleButton = true
    M.Terminal3D2D = true
    M.DecalsBleeding = false
    -- soignants : tous les pompiers (les métiers TEAM_MEDIC / TEAM_PARAMEDIC de l'addon n'existent pas ici)
    M.MedicTeams = LPSecours.EquipesSoignants()
    -- boutique des soignants : chimie et poison retirés, français, euros
    M.MedicShopEntities = table.Copy(cfg.Boutique.Entites)
    M.MedicShopWeapons = table.Copy(cfg.Boutique.Armes)
    M.Reagents, M.Drugs = {}, {}
    -- terminal de l'hôpital : un seul article, le bandage (un seul porté à la fois, comme l'addon)
    local tb = cfg.Terminal.Bandage
    M.Entities = { [1] = { name = tb.nom, ent = "bandage", price = tb.prix, mdl = "models/medicmod/bandage/bandage.mdl",
        func = function(ply, ent, price)
            if ply:HasWeapon(ent) then
                local s = M.Sentences["You already carry this element on you"]
                return ply:MedicNotif(s and (s.fr or s.en) or "Tu as déjà un bandage sur toi.")
            end
            ply:addMoney(-price)
            ply:Give(ent)
        end } }
    traduire()
    return true
end

LPSecours.Appliquer()
hook.Add("Initialize", "LPSecours.Config", function()
    timer.Simple(0, LPSecours.Appliquer)
    timer.Simple(1, LPSecours.Appliquer)   -- après le timer.Simple(0) de l'addon (MedicTeams)
end)
hook.Add("OnReloaded", "LPSecours.Config", function() timer.Simple(1, LPSecours.Appliquer) end)

