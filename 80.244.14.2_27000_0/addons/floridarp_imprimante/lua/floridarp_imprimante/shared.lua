-- oink.industries
-- lua source: addons/floridarp_imprimante/lua/floridarp_imprimante/shared.lua
local addon = FloridaRPBankPrinter
local cfg = addon.Config

addon.Status = {
    [0] = "À l'arrêt",
    [1] = "Impression",
    [2] = "Bac plein",
    [3] = "Papier épuisé",
    [4] = "Encre épuisée",
    [5] = "Batterie vide",
    [6] = "Refroidissement",
    [7] = "Bourrage",
    [8] = "Entretien requis",
    [9] = "Propriétaire indisponible",
    [10] = "Maintenance",
}

function addon.IsResident(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    if not istable(job) then return false end
    local name = string.lower(tostring(job.name or ""))
    local cmd = string.lower(tostring(job.command or ""))
    return cfg.JobNames[name] == true or cfg.JobCommands[cmd] == true
end

function addon.Money(amount)
    if DarkRP and isfunction(DarkRP.formatMoney) then return DarkRP.formatMoney(amount) end
    return tostring(amount) .. " €"
end

-- Enregistrement F4 sur le serveur ET les clients après le chargement de DarkRP.
-- La catégorie a un filtre de visibilité, et allowed/customCheck protègent l'achat.
local function register()
    if not DarkRP or not isfunction(DarkRP.createEntity) or not isfunction(DarkRP.createCategory)
        or not istable(RPExtraTeams) or not istable(DarkRPEntities) then return false end
    for _, entry in pairs(DarkRPEntities) do
        if entry.ent == cfg.EntityClass then return true end
    end

    local teams = {}
    for id, job in pairs(RPExtraTeams) do
        if isnumber(id) and istable(job) then
            local name = string.lower(tostring(job.name or ""))
            local cmd = string.lower(tostring(job.command or ""))
            if cfg.JobNames[name] or cfg.JobCommands[cmd] then
                teams[#teams + 1] = id
            end
        end
    end
    if #teams == 0 then return false end

    local exists = false
    if isfunction(DarkRP.getCategories) then
        local categories = DarkRP.getCategories()
        for _, category in pairs(categories and categories.entities or {}) do
            if category.name == cfg.Category then exists = true break end
        end
    end
    if not exists then
        DarkRP.createCategory({
            name = cfg.Category,
            categorises = "entities",
            startExpanded = true,
            color = Color(38, 117, 103),
            canSee = function(ply)
                if CLIENT and not IsValid(ply) then ply = LocalPlayer() end
                return addon.IsResident(ply)
            end,
            sortOrder = 20,
        })
    end

    DarkRP.createEntity(cfg.Name, {
        ent = cfg.EntityClass,
        model = cfg.PreviewModel,
        price = cfg.PurchasePrice,
        max = cfg.MaxPrinters,
        cmd = "buyfloridabankprinter",
        allowed = teams,
        customCheck = addon.IsResident,
        CustomCheckFailMsg = "Cette imprimante est réservée au métier Habitant.",
        category = cfg.Category,
        allowTools = false,
    })
    if SERVER then print("[FloridaRP Imprimante] Entité F4 enregistrée pour Habitant.") end
    return true
end

hook.Add("DarkRPFinishedLoading", "FloridaRPBankPrinter_Register", function() register() end)
hook.Add("InitPostEntity", "FloridaRPBankPrinter_Register", function()
    if not register() and SERVER then
        print("[FloridaRP Imprimante] Métier Habitant introuvable. Vérifie JobNames/JobCommands.")
    end
end)
timer.Simple(0, register)

