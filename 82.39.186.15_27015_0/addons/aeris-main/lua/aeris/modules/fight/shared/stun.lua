-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/stun.lua
local meta = FindMetaTable("Player")

if SERVER then
    util.AddNetworkString("Aeris.Fight:Stun")

    function Aeris.Fight.SpawnStunEffect(eTarget, fDuration)
        local eStun = ents.Create("stun_ent")
        if not IsValid(eStun) then return end

        local vStunPos = Aeris.Bones:GetDisplayOverheadPos(eTarget)
        eStun:SetPos(vStunPos)
        eStun:SetAngles(angle_zero)
        eStun:SetOwner(eTarget)
        eStun:SetParent(eTarget)
        eStun:SetLocalPos(Aeris.Bones:WorldToParentLocal(eTarget, vStunPos))
        eStun:Spawn()

        SafeRemoveEntityDelayed(eStun, fDuration)

        return eStun
    end
end

function meta:Stun(timeStun, stunEffect)
    if Aeris.Fight.IsUntouchable(self) or Aeris.Fight.IsDodging(self) then return end
    if stunEffect and timeStun then
        if CurTime() < (self.StunResistance or 0) then return end

        self.StunResistance = CurTime() + timeStun + Aeris.Fight.Config.StunImmunity
        self.AerisDazedUntil = CurTime() + timeStun
    end

    self.stunned = math.max((self.stunned or 0) + 1, 0)

    if SERVER then
        net.Start("Aeris.Fight:Stun")
        net.WriteBool(true)
        net.Send(self)

        if timeStun then
            if stunEffect and timeStun > 0 then
                local eStun = Aeris.Fight.SpawnStunEffect(self, timeStun)

                Aeris.Fight.Status.ApplyParalysis(self, timeStun, function()
                    self.AerisDazedUntil = nil
                    self:RemoveStun()
                    SafeRemoveEntity(eStun)
                end)

                return
            end

            timer.Simple(timeStun, function()
                if IsValid(self) then
                    self:RemoveStun()
                end
            end)
        end
    end
end

function meta:RemoveStun()
    if not IsValid(self) then return end
    self.stunned = math.max((self.stunned or 0) - 1, 0)
    if self.stunned == 0 then self.AerisDazedUntil = nil end

    if SERVER then
        net.Start("Aeris.Fight:Stun")
        net.WriteBool(false)
        net.Send(self)
    end
end

if CLIENT then
    net.Receive("Aeris.Fight:Stun", function()
        if net.ReadBool() then
            LocalPlayer():Stun(nil, nil)
        else
            LocalPlayer():RemoveStun()
        end
    end)
end

hook.Add("StartCommand", "Aeris.Fight:StunStartCommand", function(ply, userCmd)
    if not ply.stunned or ply.stunned <= 0 then return end

    userCmd:SetForwardMove(0)
    userCmd:SetSideMove(0)
    userCmd:RemoveKey(IN_JUMP)
    userCmd:RemoveKey(IN_DUCK)

    if Aeris.Fight.Status.IsDisabled(ply) and Aeris.Fight.IsPokemonPlayer(ply) then
        userCmd:RemoveKey(IN_ATTACK)
    end
end)

