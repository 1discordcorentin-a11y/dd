-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/autorun/sh_vmanipproppull.lua

if !ConVarExists("vmanip_proppull_screenbob") then
    CreateConVar("vmanip_proppull_screenbob", '1', FCVAR_ARCHIVE)
end

if !ConVarExists("vmanip_proppull_reachdist") then
    CreateConVar("vmanip_proppull_reachdist", 70, FCVAR_ARCHIVE)
end

if !ConVarExists("vmanip_proppull_pullforce") then
    CreateConVar("vmanip_proppull_pullforce", 1, FCVAR_ARCHIVE)
end

if !ConVarExists("vmanip_proppull_disableuse") then
    CreateConVar("vmanip_proppull_disableuse", '0', FCVAR_ARCHIVE)
end

if !ConVarExists("vmanip_proppull_enableuse") then
    CreateConVar("vmanip_proppull_enableuse", '0', FCVAR_ARCHIVE)
end

hook.Add("PopulateToolMenu", "VmanipEnitiyPullOptionsMenu", function()
    spawnmenu.AddToolMenuOption("Options", "VmanipEnitiyPull", "VmanipEnitiyPull_options", "EnitiyPullOptions", "", "", function(panel)
        panel:AddControl("slider", {
            type = "float",
            label = "Entity Reach Distance",
            command = "vmanip_proppull_reachdist",
            min = 15,
            max = 150,
        })

        panel:AddControl("slider", {
            type = "float",
            label = "Player Entity Pull Force",
            command = "vmanip_proppull_pullforce",
            min = 0.1,
            max = 10,
        })

        panel:AddControl("toggle", {
            label = "Enable Viewbob",
            command = "vmanip_proppull_screenbob"
        })

        panel:AddControl("toggle", {
            label = "Disable Walk+E mode(for debug)",
            command = "vmanip_proppull_disableuse"
        })

        panel:AddControl("toggle", {
            label = "Only Walk+E mode(for debug)",
            command = "vmanip_proppull_enableuse"
        })
    end)
end)

hook.Add("PlayerUse", "Vmanip_PreventUse", function(ply, ent)
    if ent:GetClass() == "prop_door_rotating" or ent:GetClass() == "func_door_rotating" then return end
    if GetConVarNumber('vmanip_proppull_disableuse') == 1 then return true end
    local JmodStuff = false
    local cn = ent:GetClass()
    if string.find(cn, "ent_jack") then
        JmodStuff = true
    end
    if ply:KeyDown(IN_WALK) and not JmodStuff then -- 如果同时按下了Caps Lock（默认的IN_WALK键）
        return false -- 阻止默认使用行为
    end
    return true -- 否则允许正常使用行为
end)

if SERVER then
    util.AddNetworkString("Vmanip_ProppullStart")
    util.AddNetworkString("Vmanip_ProppullStop")

    local function CanPickup(ply, ent)
        if ent:IsNPC() or ent:IsPlayer() or ent:IsWorld() then return false end
        if IsValid(ent:GetPhysicsObject()) and ent:GetPhysicsObject():IsMotionEnabled() then return true end
        return false
    end

    hook.Add("KeyPress", "Vmanip_Proppull", function(ply, key)
        if (GetConVarNumber('vmanip_proppull_enableuse') == 1 and key == IN_USE and ply:KeyDown(IN_WALK)) or (GetConVarNumber('vmanip_proppull_enableuse') == 0 and key == IN_USE) then
            local offsetAngle = Angle(13, 5, 0) -- 向下偏移30度
            local viewAngle = ply:EyeAngles() + offsetAngle
            local tr = util.TraceLine({
                start = ply:GetShootPos(),
                endpos = ply:GetShootPos() + viewAngle:Forward() * 100,
                filter = ply
            })

            if IsValid(tr.Entity) and CanPickup(ply, tr.Entity) then
                if tr.Entity:GetClass() == "prop_door_rotating" or tr.Entity:GetClass() == "func_door_rotating" then return end
                local Dist = (ply:GetShootPos() - tr.HitPos):Length()
                -- print('sup')
                if Dist < GetConVarNumber("vmanip_proppull_reachdist") then -- 60 is the reach distance
                    ply.CarryEnt = tr.Entity
                    ply.CarryBone = tr.PhysicsBone
                    ply.CarryPos = tr.Entity:WorldToLocal(tr.HitPos)
                    ply.CarryDist = Dist

                    net.Start("Vmanip_ProppullStart")
                    net.WriteEntity(tr.Entity)
                    net.WriteVector(ply.CarryPos)
                    net.WriteFloat(Dist)
                    net.Send(ply)
                    ply:EmitSound('VmanipPull_Reach')
                    if IsValid(ply:GetActiveWeapon()) and GetConVarNumber("vmanip_proppull_screenbob") == 1 then
                        local wpn = ply:GetActiveWeapon():GetClass()
                        if string.find(wpn, "mg_") then
                            ply:ViewPunch( Angle( 2, 0, -2 ) )
                        else
                            ply:ViewPunch( Angle( 1, 0, -1 ) )
                        end
                    end
                end
            end
        end
    end)

    hook.Add("KeyRelease", "Vmanip_Proppull", function(ply, key)
        if key == IN_USE and IsValid(ply.CarryEnt) then
            net.Start("Vmanip_ProppullStop")
            net.Send(ply)
            ply:EmitSound('VmanipPull_Release')
            if IsValid(ply:GetActiveWeapon()) and GetConVarNumber("vmanip_proppull_screenbob") == 1 then
                local wpn = ply:GetActiveWeapon():GetClass()
                if string.find(wpn, "mg_") then
                    ply:ViewPunch( Angle( -1.4, 0, -2 ) )
                else
                    ply:ViewPunch( Angle( -0.7, 0, 1 ) )
                end
            end
            ply.CarryEnt = nil
        elseif key == IN_USE then
            net.Start("Vmanip_ProppullStop")
            net.Send(ply)
        end
    end)
    
    hook.Add("Think", "Vmanip_ProppullThink", function()
        for _, ply in pairs(player.GetAll()) do
            if ply:KeyDown(IN_USE) and IsValid(ply.CarryEnt) then
                local offsetAngle = Angle(13, 0, 0) -- 向下偏移30度
                local viewAngle = ply:EyeAngles() + offsetAngle
                local target = viewAngle:Forward() * ply.CarryDist + ply:GetShootPos() + Vector(0, 0, 5)
                local phys = ply.CarryEnt:GetPhysicsObjectNum(ply.CarryBone)

                if IsValid(phys) then
                    local TargetPos = phys:GetPos()

                    if ply.CarryEnt:GetClass() == "prop_ragdoll" then
                        ply.CarryPos = nil
                    end

                    if ply.CarryPos then
                        TargetPos = ply.CarryEnt:LocalToWorld(ply.CarryPos)
                    end

                    local vec = target - TargetPos
                    local len = vec:Length()
                    local mass = ply.CarryEnt:GetPhysicsObject():GetMass()
                    local ReachDistance = GetConVarNumber("vmanip_proppull_reachdist") -- Match original reach distance

                    -- Check if object should be released
                    local StandingEnt = ply:GetGroundEntity()
                    local StandingOn = IsValid(StandingEnt) and ((StandingEnt == ply.CarryEnt) or (StandingEnt:IsConstrained() and table.HasValue(constraint.GetAllConstrainedEntities(StandingEnt), ply.CarryEnt)))
                    local PlyIn = (ply.CarryEnt == ply:GetVehicle())
                    if len > ReachDistance or StandingOn or PlyIn or ply:InVehicle() then
                        ply.CarryEnt = nil
                        net.Start("Vmanip_ProppullStop")
                        net.Send(ply)
                        continue
                    end

                    -- Adjust force based on entity type
                    if ply.CarryEnt:GetClass() == "prop_ragdoll" then
                        mass = mass*10
                    end

                    vec:Normalize()
                    local avec = vec * len^1.5
                    local velo = phys:GetVelocity() - ply:GetVelocity()
                    local Force = (avec - velo / 2) * mass
                    local ForceMagnitude = math.Clamp(Force:Length(), 0, 2000 * GetConVarNumber("vmanip_proppull_pullforce"))
                    Force = Force:GetNormalized() * ForceMagnitude

                    -- Apply force
                    if ply.CarryPos then
                        phys:ApplyForceOffset(Force, ply.CarryEnt:LocalToWorld(ply.CarryPos))
                    else
                        phys:ApplyForceCenter(Force)
                    end

                    phys:ApplyForceCenter(Vector(0, 0, mass))
                    phys:AddAngleVelocity(-phys:GetAngleVelocity() / 10)
                end
            end
        end
    end)
else
    net.Receive("Vmanip_ProppullStart", function()
        local ent = net.ReadEntity()
        local pos = net.ReadVector()
        local dist = net.ReadFloat()
        if not IsValid(ent) then return end

        local ply = LocalPlayer()
        ply.CarryEnt = ent
        ply.CarryPos = pos
        ply.CarryDist = dist
        if (VManip) then
            VManip:PlayAnim("pull")
        end
    end)

    net.Receive("Vmanip_ProppullStop", function()
        LocalPlayer().CarryEnt = nil
        if (VManip) then
            VManip:QuitHolding("pull")
        end
    end)
end

sound.Add({
    ["name"] = "VmanipPull_Reach",
    ["channel"] = CHAN_STATIC,
    ["sound"] = {"vmanip/vault/reach_1.wav", "vmanip/vault/reach_2.wav"},
    ["pitch"] = {85, 95},
    volume = 0.17
})

sound.Add({
    ["name"] = "VmanipPull_Release",
    ["channel"] = CHAN_STATIC,
    ["sound"] = {"vmanip/vault/reach_1.wav", "vmanip/vault/reach_2.wav"},
    ["pitch"] = {55, 65},
    volume = 0.1
})

