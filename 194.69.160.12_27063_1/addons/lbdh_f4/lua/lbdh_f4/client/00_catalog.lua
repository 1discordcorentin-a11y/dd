-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/00_catalog.lua
--[[ Réception du catalogue des jobs : complète RPExtraTeams avec les champs que DarkRP n'envoie pas (régiment, camp,
     tier, spécialité…). On fusionne au lieu de remplacer : les champs déjà présents localement restent valides. ]]--

local A = Limule.GetAddon("lbdh_f4")
local F4 = LBDH.F4

local ASK_COOLDOWN = 15
local MAX_JSON = 2 * 1024 * 1024

local function restoreColors(value)
    if istable(value) then
        if value.__color then
            return Color(value.r or 255, value.g or 255, value.b or 255, value.a or 255)
        end

        for key, sub in pairs(value) do
            value[key] = restoreColors(sub)
        end
    end

    return value
end

F4.CatalogReceived = F4.CatalogReceived or false
local lastAsk = -math.huge

-- Demande le catalogue au serveur, au plus une fois toutes les 15 s. force (commande de diagnostic) : une par seconde
-- au plus, sous la cadence que la lib tolère avant de sanctionner.
function F4.RequestJobSync(force)
    local now = RealTime()
    if now - lastAsk < (force and 1 or ASK_COOLDOWN) then return false end
    lastAsk = now
    return A.Net.SendToServer("catalog_ask")
end

A.Net.Receive("catalog", function()
    local length = net.ReadUInt(16)
    if not length or length <= 0 then return end

    local raw = net.ReadData(length)
    local json = raw and util.Decompress(raw, MAX_JSON)
    if not json then
        F4.Warn("Catalogue de jobs illisible (décompression échouée).")
        return
    end

    local payload = util.JSONToTable(json)
    if not istable(payload) then
        F4.Warn("Catalogue de jobs illisible (JSON).")
        return
    end

    RPExtraTeams = RPExtraTeams or {}

    local received = 0

    for _, jobData in ipairs(payload) do
        local teamID = istable(jobData) and tonumber(jobData.teamID)

        if teamID then
            jobData.teamID = nil
            jobData = restoreColors(jobData)

            RPExtraTeams[teamID] = RPExtraTeams[teamID] or {}

            for key, value in pairs(jobData) do
                RPExtraTeams[teamID][key] = value
            end

            received = received + 1
        end
    end

    F4.CatalogReceived = true
    A.log.debug("catalogue reçu : %d postes", received)

    -- Le menu met ses listes en cache : elles doivent être reconstruites.
    if isfunction(F4.InvalidateData) then F4.InvalidateData() end
    hook.Run("LBDH.F4.CatalogReceived", received)
end)

concommand.Add("lbdh_f4_resync_jobs", function()
    F4.RequestJobSync(true)
    F4.Log("Resynchronisation demandée.")
end)

concommand.Add("lbdh_f4_jobcount", function()
    local total, withRegiment = 0, 0

    for _, jobData in pairs(F4.GetJobs()) do
        total = total + 1
        if jobData.regiment then withRegiment = withRegiment + 1 end
    end

    F4.Log("Postes connus : %d (dont %d rattachés à un régiment).", total, withRegiment)
end)

