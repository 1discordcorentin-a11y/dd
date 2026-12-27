-- oink.industries
-- lua source: addons/floridarp_laboratoire/lua/floridarp_laboratoire/shared.lua
local A = FloridaRPLabo
local C = A.Config

A.Kinds = {
    [1]={name="Bureau du gérant", token="bureau", radius=43, height=66},
    [2]={name="Atelier cannabis RP", token="cannabis", radius=45, height=92},
    [3]={name="Atelier méthamphétamine RP", token="meth", radius=45, height=76},
    [4]={name="Dépôt de marchandises", token="depot", radius=43, height=85},
    [5]={name="Contact de revente", token="vente", radius=22, height=75},
    [6]={name="Coffre de l'organisation", token="coffre", radius=44, height=66},
}

function A.Player(p)
    return IsValid(p) and p:IsPlayer()
end

function A.VIP(p)
    return A.Player(p) and C.VIPGroups[string.lower(p:GetUserGroup() or "")] == true
end

function A.Role(p)
    if not A.Player(p) then return 0 end
    local j = RPExtraTeams and RPExtraTeams[p:Team()]
    if not istable(j) then return 0 end
    for i, v in ipairs(C.Jobs) do
        if j.command == v.command then
            if v.vip and not A.VIP(p) then return 0 end
            return i
        end
    end
    return 0
end

function A.IsPolice(p)
    if not A.Player(p) then return false end
    local job = RPExtraTeams and RPExtraTeams[p:Team()]
    return istable(job) and (C.PoliceNames[string.lower(job.name or "")] == true or
        C.PoliceCommands[string.lower(job.command or "")] == true)
end

function A.Money(n)
    if DarkRP and isfunction(DarkRP.formatMoney) then return DarkRP.formatMoney(n) end
    return tostring(n) .. " €"
end

local function register()
    if not DarkRP or not isfunction(DarkRP.createJob) or not isfunction(DarkRP.createCategory)
        or not istable(RPExtraTeams) then return end
    local exists = false
    if isfunction(DarkRP.getCategories) then
        local cats = DarkRP.getCategories()
        for _, c in pairs(cats and cats.jobs or {}) do
            if c.name == C.Category then exists = true break end
        end
    end
    if not exists then
        DarkRP.createCategory({name=C.Category,categorises="jobs",startExpanded=true,
            color=Color(57,78,66),canSee=function()return true end,sortOrder=80})
    end
    local descriptions = {
        "Dirigez le laboratoire, achetez les fournitures RP, autorisez la production et gérez le coffre commun.",
        "Travaillez à un poste de production fictive. Les lots terminés sont transférés au dépôt de l'organisation.",
        "Récupérez les lots au dépôt et livrez une cargaison au contact PNJ pour obtenir votre commission.",
    }
    local colors = {Color(174,132,49), Color(64,123,93), Color(91,100,161)}
    local jobModels = {
        [1] = {"models/player/arctic.mdl"},
        [2] = {"models/player/police.mdl"},
        [3] = {
            "models/player/Group03/male_01.mdl",
            "models/player/Group03/male_03.mdl"
        }
    }
    local jobWeapons = {
        [1] = {"weapon_fists", "idcard", "m9k_m60"},
        [2] = {"weapon_fists", "idcard"},
        [3] = {"weapon_fists", "idcard"}
    }

    for i, job in ipairs(C.Jobs) do
        local found = false
        for _, t in pairs(RPExtraTeams) do
            if istable(t) and t.command == job.command then
                found = true
                break
            end
        end
        if not found then
            local data = {
                color = colors[i],
                model = jobModels[i],
                description = descriptions[i],
                weapons = jobWeapons[i],
                command = job.command,
                max = job.max,
                salary = job.salary,
                admin = 0,
                vote = false,
                hasLicense = false,
                category = C.Category
            }
            if job.vip then
                data.customCheck = A.VIP
                data.CustomCheckFailMsg = "Ce poste de gérant est réservé aux VIP et au staff."
            end
            local id=DarkRP.createJob(job.name,data)
            if SERVER then print("[FloridaRP Labo] Métier enregistré : "..job.name.." ("..tostring(id)..")") end
        end
    end
end
hook.Add("DarkRPFinishedLoading","FloridaRPLabo_RegisterJobs",function()register()end)
hook.Add("InitPostEntity","FloridaRPLabo_RegisterJobs",function()register()end)
timer.Simple(0,register)

