-- oink.industries
-- lua source: addons/military_stuff/lua/autorun/sh_contextualanims.lua
if SERVER then
    util.AddNetworkString("VManip_BarnacleGrip")

    hook.Add("PlayerUse", "VManip_UseAnim", function(ply, ent)
        local useCooldown = ply.usecooldown or 0

        if ent ~= nil and ply:KeyPressed(IN_USE) and CurTime() > useCooldown and not ent.LFS then -- fix LFS
            net.Start("VManip_SimplePlay")
            net.WriteString("use")
            net.Send(ply)

            ply.usecooldown = CurTime() + 1
        end
    end)

    hook.Add("PlayerPostThink", "VManip_BarnacleCheck", function(ply) -- L'EFlag ne renvoie pas la bonne valeur côté client
        local check = ply.barnaclecheck ~= 2
        local eflag = ply:IsEFlagSet(EFL_IS_BEING_LIFTED_BY_BARNACLE)

        if eflag and check then
            ply.barnaclecheck = 1
        elseif not check and not eflag then
            ply.barnaclecheck = 0
            ply.barnacledelay = CurTime() + 1

            net.Start("VManip_BarnacleGrip")
            net.WriteBool(false)
            net.Send(ply)
        end

        if ply.barnaclecheck == 1 then
            ply.barnaclecheck = 2

            net.Start("VManip_BarnacleGrip")
            net.WriteBool(true)
            net.Send(ply)
        end
    end)

    hook.Add("EntityTakeDamage", "VManip_ShieldExplosion", function(ply, dmg)
        if not ply:IsPlayer() then return end

        local dmgType = dmg:GetDamageType()

        if dmgType == DMG_BLAST or dmgType == 134217792 then
            net.Start("VManip_SimplePlay")
            net.WriteString("shieldexplosion")
            net.Send(ply)
        end
    end)
elseif CLIENT then
    local vmpContextualVoicechat = CreateClientConVar("cl_vmanip_voicechat", 1, true, false, "Active/Désactive l'animation du chat vocal")

    net.Receive("VManip_BarnacleGrip", function(len)
        if not VManip then return end

        local choked = net.ReadBool()
        local ply = LocalPlayer()

        if choked then
            VManip:QueueAnim("barnaclechoke")
            ply.barnaclegrip = true
        else
            VManip:QuitHolding("barnaclechoke")
            ply.barnaclegrip = false
        end
    end)

    hook.Add("CreateMove", "VManip_SwimAnims", function(cmd)
        if not VManip then
            hook.Remove("CreateMove", "VManip_SwimAnims")

            return
        end

        local ply = LocalPlayer()

        if ply:WaterLevel() < 2 then
            local vmpCurAnim = VManip:GetCurrentAnim()

            if vmpCurAnim == "swimleft" or vmpCurAnim == "swimforward" then
                VManip:QuitHolding()
            end

            return
        end

        local buttons = cmd:GetButtons()
        local movingLeft = bit.band(buttons, IN_MOVELEFT) ~= 0
        local movingForward = (bit.band(buttons, IN_FORWARD) ~= 0 or bit.band(buttons, IN_MOVERIGHT) ~= 0)
        local vmpCurAnim = VManip:GetCurrentAnim()

        if not VManip:IsActive() then
            if movingLeft then
                VManip:PlayAnim("swimleft")
            elseif movingForward then
                VManip:PlayAnim("swimforward")
            end
        else
            if not movingLeft and vmpCurAnim == "swimleft" then
                VManip:QuitHolding("swimleft")

                return
            elseif not movingForward and vmpCurAnim == "swimforward" then
                VManip:QuitHolding("swimforward")

                return
            end
        end
    end)

    hook.Add("PlayerStartVoice", "VManip_StartVoiceAnim", function(ply)
        if not VManip then return end

        if vmpContextualVoicechat:GetBool() and ply == LocalPlayer() then
            VManip:PlayAnim("voicechat")
        end
    end)

    hook.Add("PlayerEndVoice", "VManip_EndVoiceAnim", function(ply)
        if not VManip then return end

        if vmpContextualVoicechat:GetBool() and ply == LocalPlayer() then
            VManip:QuitHolding("voicechat")
        end
    end)
end
