-- oink.industries
-- lua source: lua/autorun/parisrp_sounds.lua
if game.GetMap() ~= "rp_simplytown_v3" then return end

if SERVER then
    AddCSLuaFile()

    local function DisableBankAmbience()
        for _, ent in ipairs(ents.FindByClass("env_soundscape")) do
            if ent:GetPos():Distance(Vector(-11401, 4397, -2600)) < 5 then
                ent:Remove()
                print("[ParisRP] Ambiance de la banque supprimee")
            end
        end
    end

    hook.Add("InitPostEntity", "ParisRP_BankAmbience", DisableBankAmbience)
    hook.Add("PostCleanupMap", "ParisRP_BankAmbience", DisableBankAmbience)
end

hook.Add("EntityEmitSound", "ParisRP_UnwantedSounds", function(data)
    local son = string.lower(data.SoundName or "")
    local ent = data.Entity

    if IsValid(ent) and (ent:IsPlayer() or ent:IsWeapon()) then
        return
    end

    if string.find(son, "ambient/levels/prison/inside_battle", 1, true)
    or string.find(son, "ambient/alarms/manhack_alert", 1, true) then
        return false
    end
end)
