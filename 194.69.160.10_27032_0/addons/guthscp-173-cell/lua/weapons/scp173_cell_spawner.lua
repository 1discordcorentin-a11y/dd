-- oink.industries
-- lua source: addons/guthscp-173-cell/lua/weapons/scp173_cell_spawner.lua
AddCSLuaFile()
SWEP.PrintName = "SCP-173 Cage [Universal]"
SWEP.Author = "VechniyRabotnik"
SWEP.Instructions = "Clic gauche : capturer SCP-173. Z : retirer votre cage. R : libérer à proximité."
SWEP.Category = "SCP"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.UseHands = false
SWEP.ViewModel = ""
SWEP.WorldModel = ""

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- Lance une capture annulee au moindre changement de cible/arme/metier (aucun parametre/retour).
function SWEP:PrimaryAttack()
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:Alive() then return end
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if IsValid(ply.CapturedCage) or ply:GetNWBool("IsCapturing", false) then return end
    local target = ply:GetEyeTrace().Entity
    if not IsValid(target) or not target:IsPlayer() or not target:Alive() or target:Team() ~= TEAM_SCP173 then return end
    if target:GetNWBool("IsInCage", false) or ply:GetPos():DistToSqr(target:GetPos()) > 10000 then return end
    local finishes, teamID = CurTime() + 2, ply:Team()
    local timerName = "LD173.Capture." .. self:EntIndex()
    self.CaptureTimer, self.CaptureOwner = timerName, ply
    ply:SetNWBool("IsCapturing", true)
    ply:SetNWFloat("LD173CaptureEnd", finishes)
    -- Nettoyage commun, sans appel reseau sur un joueur deconnecte (aucun parametre/retour).
    local function stop()
        timer.Remove(timerName)
        if IsValid(ply) then ply:SetNWBool("IsCapturing", false) ply:SetNWFloat("LD173CaptureEnd", 0) end
        if IsValid(self) then self.CaptureTimer, self.CaptureOwner = nil, nil end
    end
    timer.Create(timerName, 0.1, 0, function()
        if not IsValid(self) or not IsValid(ply) or not ply:Alive() or ply:Team() ~= teamID
            or ply:GetActiveWeapon() ~= self or not IsValid(target) or not target:Alive() or target:Team() ~= TEAM_SCP173
            or target:GetNWBool("IsInCage", false) or ply:GetPos():DistToSqr(target:GetPos()) > 10000
            or ply:GetEyeTrace().Entity ~= target then stop() return end
        if CurTime() < finishes then return end
        stop()
        local cage = ents.Create("scp173cell")
        if not IsValid(cage) then return end
        cage:SetPos(target:GetPos() + Vector(0, 0, 1))
        cage:Spawn()
        if not cage:CapturePlayer(target) then cage:Remove() return end
        ply.CapturedCage = cage
    end)
end

-- Annule la capture quand l'arme disparait (aucun parametre/retour).
function SWEP:OnRemove()
    if not SERVER then return end
    if self.CaptureTimer then timer.Remove(self.CaptureTimer) end
    if IsValid(self.CaptureOwner) then
        self.CaptureOwner:SetNWBool("IsCapturing", false)
        self.CaptureOwner:SetNWFloat("LD173CaptureEnd", 0)
    end
end

if SERVER then
    hook.Add("PlayerButtonDown", "LD173.CageKeys", function(ply, button)
        if not ply:Alive() then return end
        if button == KEY_Z and IsValid(ply.CapturedCage) then ply.CapturedCage:Remove() return end
        local weapon = ply:GetActiveWeapon()
        if button ~= KEY_R or not IsValid(weapon) or weapon:GetClass() ~= "scp173_cell_spawner" then return end
        local cage = ply:GetEyeTrace().Entity
        if IsValid(cage) and cage:GetClass() == "scp173cell" and ply:GetPos():DistToSqr(cage:GetPos()) <= 150 * 150 then
            cage:ReleasePlayer()
        end
    end)
else
    hook.Add("HUDPaint", "LD173.CaptureHUD", function()
        local ply = LocalPlayer()
        local LDUI = _G.LDUI
        if not LDUI or not IsValid(ply) or not ply:GetNWBool("IsCapturing", false) then return end
        local progress = math.Clamp(1 - (ply:GetNWFloat("LD173CaptureEnd", 0) - CurTime()) / 2, 0, 1)
        local w, h = LDUI.S(320), LDUI.S(60)
        local x, y = (ScrW() - w) / 2, ScrH() * 0.8
        LDUI.PaintBevel(x, y, w, h, LDUI.S(6), LDUI.C.scpBg, LDUI.C.border)
        draw.SimpleText("Confinement en cours…", "LD.Body", x + LDUI.S(12), y + LDUI.S(10), LDUI.C.text)
        surface.SetDrawColor(LDUI.C.red)
        surface.DrawRect(x + LDUI.S(12), y + LDUI.S(40), (w - LDUI.S(24)) * progress, LDUI.S(7))
    end)
end

