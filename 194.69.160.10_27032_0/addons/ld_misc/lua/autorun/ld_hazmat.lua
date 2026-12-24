-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_hazmat.lua
if SERVER then AddCSLuaFile() end

LDHazmat = LDHazmat or {}
LDHazmat.Config = {
    PlayerModel = "models/player/cdc_soldier_player.mdl",
    EntityModel = "models/props/facility_backzone/cardboard_box01b_static.mdl",
    UseDistance = 128,
    RespawnDelay = 60 * 60,
}

-- Vérifie le paramètre du métier réel (ply : Player), même en cas de déguisement.
function LDHazmat.CanUseCloset(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = deceive and deceive.GetRealJob and deceive.GetRealJob(ply) or ply:getJobTable()
    return job ~= nil and job.hazmat == true
end

if CLIENT then
    -- Ajoute l'action au vestiaire LDUI, y compris au menu Deceive des métiers concernés.
    hook.Add("LDUI.FrameCreated", "LD.Hazmat.ClosetButton", function(frame)
        timer.Simple(0, function()
            if not IsValid(frame) or not IsValid(frame._content) then return end
            local bodyman = rawget(_G, "BODYMAN")
            local bodymanMenu = bodyman and bodyman.Menu == frame
            local disguise = deceive and deceive.GUI == frame and IsValid(frame.Entity)
                and frame.Entity:GetClass() == "bodyman_closet"
            if not bodymanMenu and not disguise then return end
            local ply = LocalPlayer()
            if not IsValid(ply) or not (LDHazmat.CanUseCloset(ply) or ply:GetNWBool("LD.Hazmat.Equipped")) then return end

            local button = LDUI.Button(frame._content, "Équiper la hazmat", "secondary", function()
                local returning = ply:GetNWBool("LD.Hazmat.Equipped")
                net.Start("LD.Hazmat.EquipCloset")
                net.WriteBool(returning)
                net.SendToServer()
                frame:Close()
            end)
            button:Dock(TOP)
            button:SetZPos(-100)
            button:SetTall(LDUI.S(36))
            button:DockMargin(0, 0, 0, LDUI.S(12))
            local think = button.Think
            button.Think = function(self)
                local ply = LocalPlayer()
                local equipped = IsValid(ply) and ply:GetNWBool("LD.Hazmat.Equipped")
                local returning = equipped and ply:GetNWBool("LD.Hazmat.FromCloset", true)
                if equipped then
                    self._label = returning and "Retirer la hazmat" or "Hazmat équipée · /drophazmat"
                    self:SetEnabled(returning)
                else
                    self._label = "Équiper la hazmat"
                    self:SetEnabled(LDHazmat.CanUseCloset(ply))
                end
                think(self)
            end
        end)
    end)
    return
end

util.AddNetworkString("LD.Hazmat.EquipCloset")

-- Indique si le joueur porte la tenue gérée par ce système (ply : Player).
function LDHazmat.IsEquipped(ply)
    return IsValid(ply) and ply.LDHazmatAppearance ~= nil
        and ply:GetModel() == ply.LDHazmatAppearance.suitModel
end

-- Libère l'état et restaure éventuellement l'apparence sauvegardée (ply, restore : boolean).
local function clearHazmat(ply, restore)
    local appearance = ply.LDHazmatAppearance
    if not appearance then return end
    ply.LDHazmatAppearance = nil
    ply:SetNWBool("LD.Hazmat.Equipped", false)
    ply:SetNWBool("LD.Hazmat.FromCloset", false)
    if not ply.LastPlayermodel then ply.LastPlayermodel = appearance.lastPlayermodel end

    if not restore or ply:GetModel() ~= appearance.suitModel then return end
    ply:SetModel(appearance.model)
    ply:SetSkin(appearance.skin)
    for id, value in pairs(appearance.bodygroups) do
        ply:SetBodygroup(id, value)
    end
end

-- Équipe un joueur vivant et libre (ply : Player, fromCloset : boolean), et renvoie true en cas de succès.
function LDHazmat.Equip(ply, fromCloset)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply:isArrested() then return false end
    local model = LDHazmat.Config.PlayerModel
    if LDHazmat.IsEquipped(ply) or ply:GetModel() == model then
        ply:ChatPrint("Vous portez déjà une hazmat.")
        return false
    end
    if ply.Deceive_OldModel or ply.Deceive_UniformTeam or IsValid(ply.Disguised) then
        ply:ChatPrint("Retirez votre déguisement avant d’équiper une hazmat.")
        return false
    end
    if not util.IsValidModel(model) then
        ply:ChatPrint("Le modèle de la hazmat est indisponible.")
        return false
    end

    clearHazmat(ply, false)
    local appearance = {
        model = ply:GetModel(),
        skin = ply:GetSkin(),
        bodygroups = {},
        lastPlayermodel = ply.LastPlayermodel,
        suitModel = model,
        fromCloset = fromCloset == true,
    }
    for _, group in ipairs(ply:GetBodyGroups()) do
        appearance.bodygroups[group.id] = ply:GetBodygroup(group.id)
    end

    ply.LDHazmatAppearance = appearance
    -- Empêche les rappels différés de Bodygroupr de réappliquer le modèle du métier.
    ply.LastPlayermodel = nil
    ply:SetModel(model)
    ply:SetSkin(0)
    for _, group in ipairs(ply:GetBodyGroups()) do
        ply:SetBodygroup(group.id, 0)
    end
    ply:SetNWBool("LD.Hazmat.FromCloset", appearance.fromCloset)
    ply:SetNWBool("LD.Hazmat.Equipped", true)
    if appearance.fromCloset then
        ply:ChatPrint("Vous avez équipé une hazmat. Retournez à une armoire pour la retirer.")
    else
        ply:ChatPrint("Vous avez équipé une hazmat. Utilisez /drophazmat pour la déposer.")
    end
    return true
end

-- Attribue ou restitue une tenue d'armoire après validation côté serveur.
net.Receive("LD.Hazmat.EquipCloset", function(length, ply)
    if not IsValid(ply) then return end
    local now = CurTime()
    if (ply.LDHazmatNextRequest or 0) > now then return end
    ply.LDHazmatNextRequest = now + 0.5

    local bodyman = rawget(_G, "BODYMAN")
    if length ~= 1 or not ply:Alive() or not bodyman then return end
    local returning = net.ReadBool()
    if not bodyman:CloseEnoughCloset(ply) or not bodyman:CanAccessCommand(ply, "bodyman_openmenu") then return end
    if returning then
        if not LDHazmat.IsEquipped(ply) or ply.LDHazmatAppearance.fromCloset == false then return end
        clearHazmat(ply, true)
        ply:ChatPrint("Vous avez remis votre hazmat dans l’armoire.")
        return
    end
    if not LDHazmat.CanUseCloset(ply) then return end
    LDHazmat.Equip(ply, true)
end)

-- Dépose la tenue physique puis rétablit l'apparence antérieure (ply : Player).
local function dropHazmat(ply)
    if not ply:Alive() then return end
    if not LDHazmat.IsEquipped(ply) then
        clearHazmat(ply, false)
        ply:ChatPrint("Vous ne portez pas de hazmat à déposer.")
        return
    end
    if ply.LDHazmatAppearance.fromCloset ~= false then
        ply:ChatPrint("Cette hazmat doit être remise dans une armoire.")
        return
    end

    local ent = ents.Create("ld_hazmat")
    if not IsValid(ent) then return end
    ent.LDHazmatDropped = true
    local trace = util.TraceLine({
        start = ply:GetShootPos(),
        endpos = ply:GetShootPos() + ply:GetAimVector() * 60,
        filter = ply,
    })
    ent:SetPos(trace.HitPos + trace.HitNormal * 16)
    ent:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    ent:Spawn()
    if not IsValid(ent) then return end
    ent:Activate()

    clearHazmat(ply, true)
    ply:ChatPrint("Vous avez déposé votre hazmat.")
end

hook.Add("PlayerSay", "LD.Hazmat.Drop", function(ply, message)
    if string.Trim(string.lower(message)) ~= "/drophazmat" then return end
    dropHazmat(ply)
    return ""
end)

-- Évite les conflits avec les autres sélections d'apparence pendant le port de la tenue.
local function installBodymanGuard()
    local bodyman = rawget(_G, "BODYMAN")
    if not bodyman or bodyman.LDHazmatGuardInstalled or not PlayerSpawnBodygroups then return end
    bodyman.LDHazmatGuardInstalled = true

    local originalSpawnBodygroups = PlayerSpawnBodygroups
    PlayerSpawnBodygroups = function(ply)
        if LDHazmat.IsEquipped(ply) then return end
        return originalSpawnBodygroups(ply)
    end

    local canAccess = bodyman.CanAccessCommand
    function bodyman:CanAccessCommand(ply, command)
        if LDHazmat.IsEquipped(ply) and (command == "bodyman_model_change"
            or command == "bodygroups_change" or command == "skins_change") then return false end
        return canAccess(self, ply, command)
    end
end

hook.Add("InitPostEntity", "LD.Hazmat.BodymanGuard", installBodymanGuard)
timer.Simple(0, installBodymanGuard)

hook.Add("PlayerPreDisguise", "LD.Hazmat.DisguiseGuard", function(ply)
    if LDHazmat.IsEquipped(ply) then return false, "Retirez votre hazmat avant de vous déguiser." end
end)

-- À la mort, libère la tenue sans créer de boîte à récupérer.
local function onDeath(ply)
    clearHazmat(ply, false)
end

hook.Add("PlayerDeath", "LD.Hazmat.Clear", onDeath)
hook.Add("PlayerSilentDeath", "LD.Hazmat.Clear", onDeath)
hook.Add("PlayerSpawn", "LD.Hazmat.Clear", function(ply) clearHazmat(ply, true) end)
hook.Add("OnPlayerChangedTeam", "LD.Hazmat.Clear", function(ply) clearHazmat(ply, true) end)

-- Libère également l'état si un autre système a remplacé le modèle porté.
timer.Create("LD.Hazmat.Validate", 1, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if ply.LDHazmatAppearance and not LDHazmat.IsEquipped(ply) then
            clearHazmat(ply, false)
        end
    end
end)

