-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_scp173_job_immunity.lua
if SERVER then
    AddCSLuaFile()
end

-- Extension LD du menu et des comportements de GuthSCP, sans modifier l'addon tiers.
LDSCP173Jobs = LDSCP173Jobs or {}
local state = LDSCP173Jobs
local CONFIG_ID = "ld_immune_teams"

-- Indique si un joueur est immunise pour son metier (Entity, number|nil -> boolean).
local function isImmune(ply, teamID)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local guth = _G.guthscp
    local config = guth and guth.configs and guth.configs.guthscp173
    local teams = config and config[CONFIG_ID]
    if not istable(teams) then return false end
    local key = guth.get_team_keyname(teamID or ply:Team())
    return key ~= nil and teams[key] == true
end
state.isImmune = isImmune

-- Ajoute le selecteur natif au formulaire (table -> nil), une seule fois.
local function extendForm(form)
    for _, entry in ipairs(form) do
        if istable(entry) and entry.id == CONFIG_ID then return end
    end
    form[#form + 1] = "Immunités"
    form[#form + 1] = {
        type = "Teams",
        name = "Métiers immunisés à SCP-173",
        id = CONFIG_ID,
        desc = "Les métiers cochés ne peuvent pas être tués par SCP-173, ne clignent pas des yeux et ne bloquent pas ses déplacements en le regardant.",
        default = {},
    }
end

-- Masque les cibles immunisees pour les attaques et leur preparation (Player -> table).
state.traceWrapper = state.traceWrapper or function(ply)
    local trace = state.originalTrace(ply)
    if state.isImmune(trace.Entity) then
        trace.Entity = NULL
        trace.Hit = false
    end
    return trace
end

-- Installe l'extension apres chargement de GuthSCP (aucun parametre/retour).
local function install()
    local guth = _G.guthscp
    local module = guth and guth.modules and guth.modules.guthscp173
    local meta = guth and guth.config_metas and guth.config_metas.guthscp173
    if not module or not meta or not module.player_attack_trace then return end

    extendForm(module.menu.config.form)
    if meta.form ~= module.menu.config.form then extendForm(meta.form) end
    local config = guth.configs.guthscp173
    if config[CONFIG_ID] == nil then config[CONFIG_ID] = {} end

    if module.player_attack_trace ~= state.traceWrapper then
        state.originalTrace = module.player_attack_trace
        module.player_attack_trace = state.traceWrapper
    end
end

-- Exclut aussi ces joueurs de la jauge YEUX du HUD LD (Entity -> boolean|nil).
hook.Add("guthscp173:should_blink", "LD.SCP173.JobImmunity", function(ply)
    if isImmune(ply) then return false end
end)

-- Le regard des metiers immunises ne fige jamais SCP-173 (Entity -> boolean|nil).
hook.Add("guthscp173:can_freeze_173", "LD.SCP173.JobImmunity", function(ply)
    if isImmune(ply) then return false end
end)

if SERVER then
    -- Annule une cible devenue immunisee, y compris une attaque deja preparee (Player -> nil).
    local function clearQueuedTarget(ply)
        local target = ply.guthscp173_next_target
        if not isImmune(target) then return end
        ply.guthscp173_next_target = nil
        net.Start("guthscp173:action")
            net.WriteBool(true)
            net.WriteBool(false)
        net.Send(ply)
    end

    -- Protege egalement une attaque en cours lors d'un changement de configuration.
    hook.Add("EntityTakeDamage", "LD.SCP173.JobImmunity", function(target, damage)
        if not isImmune(target) then return end
        local attacker, inflictor = damage:GetAttacker(), damage:GetInflictor()
        local module = guthscp and guthscp.modules and guthscp.modules.guthscp173
        if (IsValid(inflictor) and inflictor:GetClass() == "guthscp_173")
            or (module and IsValid(attacker) and attacker:IsPlayer() and module.is_scp_173(attacker)) then
            damage:SetDamage(0)
            return true
        end
    end)

    -- Applique les exclusions aux attaques et compteurs existants (string -> nil).
    hook.Add("guthscp.config:applied", "LD.SCP173.JobImmunity", function(id)
        if id ~= "guthscp173" then return end
        install()
        for _, ply in ipairs(player.GetAll()) do
            clearQueuedTarget(ply)
            if isImmune(ply) then ply:SetNWInt("guthscp173:blink_counter", 1) end
        end
    end)

    -- Revalide les cibles a chaque changement de metier (Player, number, number -> nil).
    hook.Add("OnPlayerChangedTeam", "LD.SCP173.JobImmunity", function(changed, _, newTeam)
        if not isImmune(changed, newTeam) then return end
        changed:SetNWInt("guthscp173:blink_counter", 1)
        for _, ply in ipairs(player.GetAll()) do clearQueuedTarget(ply) end
    end)
end

install()
timer.Simple(0, install)
hook.Add("InitPostEntity", "LD.SCP173.JobImmunity", install)
hook.Add("OnReloaded", "LD.SCP173.JobImmunity", install)

