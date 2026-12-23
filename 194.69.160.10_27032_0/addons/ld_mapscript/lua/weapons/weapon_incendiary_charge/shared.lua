-- oink.industries
-- lua source: addons/ld_mapscript/lua/weapons/weapon_incendiary_charge/shared.lua
-- SCP-009 Red Ice Made by Tyrex --
-- https://steamcommunity.com/id/tyrex_de/ --
-- Made for the Community of ShadowFall334´s SCP Maps --

-- ONLY UP HERE YOU CAN CHANGE STUFF :) --

SWEP.PrintName = "Incendiary Device with Remote Detonator"
SWEP.Author = "Tyrex"
SWEP.Spawnable = true
SWEP.Category = "SCP-009"
SWEP.ViewModel = "models/weapons/v_slam.mdl"
SWEP.WorldModel = "models/weapons/w_slam.mdl"
SWEP.HoldType = "slam"
SWEP.UseHands = true
SWEP.Primary.ClipSize = SCP009_CONFIG.MaxCharges
SWEP.Primary.DefaultClip = SCP009_CONFIG.MaxCharges
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

-- LEAVE ALL THIS DOWN HERE ALONE UNLESS YOU KNOW WHAT YOU ARE DOING --

function SWEP:Initialize() 
    self:SetHoldType("slam")
    self:SetClip1(SCP009_CONFIG.MaxCharges)
end

function SWEP:PrimaryAttack() return false end
function SWEP:SecondaryAttack() return false end

if SERVER then
    hook.Add("PlayerButtonDown", "IncendiaryDetonate", function(ply, key)
        if key == KEY_I then
            local wep = ply:GetActiveWeapon()
            if IsValid(wep) and wep:GetClass() == "weapon_incendiary_charge" then
                if IsValid(ply.ActiveBomb) then
                    local bomb = ply.ActiveBomb
                    local ent = bomb:GetParent()
                    local fire = ents.Create("env_fire")
                    fire:SetPos(bomb:GetPos())
                    fire:SetKeyValue("health", SCP009_CONFIG.BurnDuration)
                    fire:Spawn() fire:Activate() fire:Fire("StartFire")
                    timer.Simple(SCP009_CONFIG.BurnDuration, function()
                        if IsValid(ent) then
                            sound.Play("physics/glass/glass_largeshatter1.wav", ent:GetPos())
                            local ed = EffectData()
                            ed:SetOrigin(ent:GetPos())
                            ed:SetEntity(ent)
                            util.Effect("GlassImpact", ed)
                            local gas = ents.Create("scp009_gas")
                            if IsValid(gas) then gas:SetPos(ent:GetPos()) gas:Spawn() end
                            ent:Remove()
                        end
                    end)
                    if IsValid(bomb) then bomb:Remove() end
                    ply.ActiveBomb = nil 
                    local currentAmmo = wep:Clip1() - 1
                    wep:SetClip1(currentAmmo)
                    if currentAmmo <= 0 then
                        ply:StripWeapon("weapon_incendiary_charge")
                        ply:ChatPrint("Charges incendiaires épuisées.")
                    else
                        ply:ChatPrint("Charge déclenchée. Charges restantes : " .. currentAmmo)
                    end
                else
                    ply:ChatPrint("Aucune charge n’est posée.")
                end
            end
        end
    end)
    function SWEP:Think()
        local ply = self.Owner
        if not IsValid(ply) then return end
        local tr = ply:GetEyeTrace()
        local ent = tr.Entity
        local dist = tr.HitPos:Distance(ply:GetShootPos())
        local canTarget = IsValid(ent) and (ent:GetClass() == "scp009_crystal" or ent:GetNWBool("SCP009_IsStatue")) and dist < 150
        if ply:KeyPressed(IN_USE) and canTarget then
            if IsValid(ply.ActiveBomb) then
                ply:ChatPrint("Déclenchez la charge déjà posée avant d’en poser une autre !")
                self.PlantTarget, self.PlantStart = nil, nil
            ply:SetNWFloat("SCP009_PlantStart", 0)
                return 
            end
        end
        if IsValid(ply.ActiveBomb) then
            self.PlantTarget, self.PlantStart = nil, nil
            ply:SetNWFloat("SCP009_PlantStart", 0)
            return
        end
        if not canTarget then
            self.PlantTarget, self.PlantStart = nil, nil
            ply:SetNWFloat("SCP009_PlantStart", 0)
            return
        end
        if ply:KeyDown(IN_USE) then
            if self.PlantTarget ~= ent then
                self.PlantTarget, self.PlantStart = ent, CurTime()
                ply:SetNWFloat("SCP009_PlantStart", self.PlantStart)
            end
            if CurTime() - self.PlantStart >= math.max(0.1, SCP009_CONFIG.PlantingTime) then
                self.PlantTarget, self.PlantStart = nil, nil
                ply:SetNWFloat("SCP009_PlantStart", 0)
                if self:Clip1() <= 0 or IsValid(ent:GetNWEntity("SCP009_AttachedBomb")) then return end
                local bomb = ents.Create("prop_dynamic")
                if not IsValid(bomb) then return end
                bomb:SetModel("models/weapons/w_slam.mdl")
                bomb:SetPos(ent:GetPos() + Vector(0, 0, 10))
                bomb:SetParent(ent)
                bomb:Spawn()
                ply.ActiveBomb = bomb
                ent:SetNWEntity("SCP009_AttachedBomb", bomb)
            end
        else
            self.PlantTarget, self.PlantStart = nil, nil
            ply:SetNWFloat("SCP009_PlantStart", 0)
        end
    end
end

if CLIENT then
    -- Affiche la pose en temps reel avec les composants LockDown (aucun parametre/retour).
    function SWEP:DrawHUD()
        local LDUI = _G.LDUI
        local ply = LocalPlayer()
        if not LDUI or not IsValid(ply) then return end
        local tr = ply:GetEyeTrace()
        local ent = tr.Entity
        if not IsValid(ent) or tr.HitPos:DistToSqr(ply:GetShootPos()) >= 150 * 150 then return end
        if ent:GetClass() ~= "scp009_crystal" and not ent:GetNWBool("SCP009_IsStatue") then return end
        local bomb = ent:GetNWEntity("SCP009_AttachedBomb")
        local text = IsValid(bomb) and "I · Déclencher la charge" or ("Maintenir E pour poser (" .. self:Clip1() .. ")")
        local x, y, w = ScrW() / 2, ScrH() * 0.65, LDUI.S(320)
        draw.SimpleText(text, "LD.Body", x, y, LDUI.C.text, TEXT_ALIGN_CENTER)
        local started = ply:GetNWFloat("SCP009_PlantStart", 0)
        if started <= 0 then return end
        local progress = math.Clamp((CurTime() - started) / math.max(0.1, SCP009_CONFIG.PlantingTime), 0, 1)
        surface.SetDrawColor(LDUI.C.inset)
        surface.DrawRect(x - w / 2, y + LDUI.S(28), w, LDUI.S(8))
        surface.SetDrawColor(LDUI.C.red)
        surface.DrawRect(x - w / 2, y + LDUI.S(28), w * progress, LDUI.S(8))
    end
end

-- Interrompt une pose au changement d'arme (aucun parametre -> boolean).
function SWEP:Holster()
    if SERVER then
        self.PlantTarget, self.PlantStart = nil, nil
        if IsValid(self:GetOwner()) then self:GetOwner():SetNWFloat("SCP009_PlantStart", 0) end
    end
    return true
end
function SWEP:OnRemove() self:Holster() end

