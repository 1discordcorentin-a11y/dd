-- oink.industries
-- lua source: addons/guthscp-507/lua/weapons/guthscp_507.lua
if SERVER then AddCSLuaFile() end
local guthscp = _G.guthscp

SWEP.Base = "weapon_base"
SWEP.PrintName = "SCP-507"
SWEP.Instructions = "SCP-507 se téléporte par intermittence avec les joueurs tout proches. Pendant la phase, CG traverse la porte visée, CD permet de revenir par cette porte et R signale votre présence."
SWEP.Author = "LockDown"
SWEP.Category = "GuthSCP"
SWEP.IconOverride = "ld_content/icons/scp-foundation.png"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.ViewModel = ""
SWEP.UseHands = true
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.Weight = 1
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = false
SWEP.GuthSCPLVL = 0
SWEP.LDSCPWeapon = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- Initialise la posture et les horloges de recharge (aucun retour).
function SWEP:Initialize()
    self:SetHoldType("normal")
    local runtime = guthscp and guthscp.ld_sweps
    local module = runtime and runtime.modules[self:GetClass()]
    if module then
        local view = runtime.option(module, "view_model")
        local world = runtime.option(module, "world_model")
        if view then self.ViewModel = util.IsValidModel(view) and view or "models/weapons/c_crowbar.mdl" end
        if world then self.WorldModel = world ~= "" and util.IsValidModel(world) and world or "" end
    end
end

-- Arme donnee : capture les statistiques apres le loadout du metier (Player -> nil).
function SWEP:Equip(ply)
    if not SERVER then return end
    timer.Simple(0, function()
        if IsValid(self) and IsValid(ply) and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.setup(self) end
    end)
end

-- Reequipe une arme sans reinitialiser ses delais ni sa vie (aucun parametre -> boolean).
function SWEP:Deploy()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.setup(self) end
    return true
end

-- Lance le canal principal cote serveur (aucun retour).
function SWEP:PrimaryAttack()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.perform(self, "primary") end
end

-- Lance le canal secondaire cote serveur (aucun retour).
function SWEP:SecondaryAttack()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.perform(self, "secondary") end
end

-- Action contextuelle R, bornee par sa propre horloge (aucun retour).
function SWEP:Reload()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.perform(self, "reload") end
end

-- Interrompt les operations et les transformations lors du rangement (aucun parametre -> boolean).
function SWEP:Holster()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.release(self, "holster") end
    return true
end

-- Restaure les effets appartenant a l'arme lors de son retrait (aucun retour).
function SWEP:OnRemove()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.release(self, "remove") end
end

-- Retire les armes de metier deposees (aucun retour).
function SWEP:OnDrop()
    if SERVER and guthscp and guthscp.ld_sweps then guthscp.ld_sweps.release(self, "drop") self:Remove() end
end

-- Interdit les butins de pouvoirs SCP (aucun parametre -> boolean).
function SWEP:ShouldDropOnDie()
    return false
end

-- Le HUD utilise les composants et polices LockDown existants (aucun retour).
function SWEP:DrawHUD()
    if CLIENT and guthscp and guthscp.ld_sweps and guthscp.ld_sweps.draw_hud then guthscp.ld_sweps.draw_hud(self) end
end

if CLIENT and guthscp and guthscp.spawnmenu then guthscp.spawnmenu.add_weapon(SWEP, "SCPs") end

