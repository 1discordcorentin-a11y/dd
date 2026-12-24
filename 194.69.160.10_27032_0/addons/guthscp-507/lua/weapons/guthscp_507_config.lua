-- oink.industries
-- lua source: addons/guthscp-507/lua/weapons/guthscp_507_config.lua
if SERVER then AddCSLuaFile() end

local class = "guthscp_507_config"
local sync = "LD.SCP.507Destinations"

SWEP.Base = "weapon_base"
SWEP.PrintName = "SCP-507 · Points de téléportation"
SWEP.Instructions = "Clic gauche pour poser un point. Clic droit pour supprimer le point visé. R pour afficher le nombre de points."
SWEP.Category = "GuthSCP"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel = "models/MaxOfS2D/camera.mdl"
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

-- Initialise la posture de l'outil (aucun paramètre -> nil).
function SWEP:Initialize()
    self:SetHoldType("camera")
end

-- Vérifie le droit d'utiliser l'outil (Entity -> boolean).
local function is_admin(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:IsAdmin()
end

if SERVER then
    util.AddNetworkString(sync)
    local nextEdit = setmetatable({}, {__mode = "k"})

    -- Récupère le module chargé par GuthSCP (aucun paramètre -> table|nil).
    local function get_module()
        return guthscp and guthscp.modules and guthscp.modules.guthscp507
    end

    -- Envoie les repères aux administrateurs qui tiennent l'outil (Player|table, table -> nil).
    local function send_points(recipients, points)
        net.Start(sync)
        net.WriteUInt(#points, 8)
        for _, point in ipairs(points) do net.WriteVector(point) end
        net.Send(recipients)
    end

    -- Refuse le ramassage aux autres joueurs (Player, Weapon -> boolean|nil).
    hook.Add("PlayerCanPickupWeapon", class, function(ply, weapon)
        if IsValid(weapon) and weapon:GetClass() == class and not is_admin(ply) then return false end
    end)

    -- Synchronise les repères à la sortie de l'outil (aucun paramètre -> boolean).
    function SWEP:Deploy()
        local owner, module = self:GetOwner(), get_module()
        if not is_admin(owner) then return false end
        send_points(owner, module and module.get_destinations and module.get_destinations() or {})
        return true
    end

    -- Applique une modification à partir de la visée calculée sur le serveur (Weapon, boolean -> nil).
    local function edit(weapon, remove)
        local owner = weapon:GetOwner()
        if not is_admin(owner) or not owner:Alive() or owner:GetActiveWeapon() ~= weapon then return end
        local now = CurTime()
        if (nextEdit[owner] or 0) > now then return end
        nextEdit[owner] = now + 1
        weapon:SetNextPrimaryFire(now + 1)
        weapon:SetNextSecondaryFire(now + 1)

        local module = get_module()
        if not module or not module.edit_destination then
            owner:ChatPrint("[SCP-507] Le module est indisponible.")
            return
        end
        local changed, message = module.edit_destination(owner, remove)
        owner:ChatPrint("[SCP-507] " .. message)
        if not changed then return end

        local recipients = {}
        for _, ply in ipairs(player.GetHumans()) do
            local active = ply:GetActiveWeapon()
            if is_admin(ply) and IsValid(active) and active:GetClass() == class then
                recipients[#recipients + 1] = ply
            end
        end
        if #recipients > 0 then send_points(recipients, module.get_destinations()) end
    end

    -- Actualise les repères et indique leur nombre (aucun paramètre -> nil).
    function SWEP:Reload()
        local owner, module = self:GetOwner(), get_module()
        if not is_admin(owner) or owner:GetActiveWeapon() ~= self or not owner:KeyPressed(IN_RELOAD) then return end
        local points = module and module.get_destinations and module.get_destinations()
        if not points then
            owner:ChatPrint("[SCP-507] Impossible de charger les points de la carte.")
            return
        end
        send_points(owner, points)
        owner:ChatPrint(("[SCP-507] Points enregistrés sur cette carte · %d"):format(#points))
    end

    -- Pose un point (aucun paramètre -> nil).
    function SWEP:PrimaryAttack()
        edit(self, false)
    end

    -- Supprime le point visé (aucun paramètre -> nil).
    function SWEP:SecondaryAttack()
        edit(self, true)
    end
else
    function SWEP:PrimaryAttack() end
    function SWEP:SecondaryAttack() end
    function SWEP:Reload() end

    local points = {}
    net.Receive(sync, function()
        points = {}
        for index = 1, net.ReadUInt(8) do points[index] = net.ReadVector() end
    end)

    -- Dessine les points proches pendant la configuration (boolean, boolean -> nil).
    hook.Add("PostDrawTranslucentRenderables", class, function(depth, skybox)
        local ply, ui = LocalPlayer(), _G.LDUI
        if depth or skybox or not ui or not is_admin(ply) then return end
        local weapon = ply:GetActiveWeapon()
        if not IsValid(weapon) or weapon:GetClass() ~= class then return end
        local origin = ply:GetShootPos()
        for _, point in ipairs(points) do
            if origin:DistToSqr(point) <= 1024 ^ 2 then
                render.DrawWireframeSphere(point, 12, 12, 8, ui.C.text, true)
            end
        end
    end)
end

