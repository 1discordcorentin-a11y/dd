-- oink.industries
-- lua source: lua/doudou_pet/sh_properties.lua
-- Doudou Pet: C menu (hold C, right click her) commands
properties.Add("doudou_pet", {
    MenuLabel = "Doudou",
    Order = 40,
    MenuIcon = "icon16/heart.png",

    Filter = function(self, ent, ply)
        if not IsValid(ent) or ent:GetClass() ~= "doudou_pet" then return false end
        if not IsValid(ply) then return false end
        return ent:GetOwnerPlayer() == ply or ply:IsAdmin()
    end,

    MenuOpen = function(self, option, ent, tr)
        local sub = option:AddSubMenu()
        local DP = DoudouPet
        local me = LocalPlayer()
        local mine = ent:GetOwnerPlayer() == me
        local function add(menu, label, icon, cmd, arg)
            local o = menu:AddOption(label, function() self:SendCmd(ent, cmd, arg or "") end)
            if icon then o:SetImage(icon) end
            return o
        end
        -- one line that flips her between following you and staying put
        local following = ent:GetMode() == DP.MODE_FOLLOW
        add(sub, following and "follow / stay  (now: following)" or "follow / stay  (now: staying)",
            following and "icon16/arrow_right.png" or "icon16/anchor.png", "toggle")
        add(sub, "come here", "icon16/arrow_in.png", "come")
        if ent:GetMode() == DP.MODE_SLEEP or ent:GetAct() == DP.ACT.SLEEP then
            add(sub, "wake up", "icon16/weather_sun.png", "wake")
        else
            add(sub, "take a nap", "icon16/weather_clouds.png", "sleep")
        end
        add(sub, "do a trick", "icon16/star.png", "trick")
        -- carrying
        if ent.GetCarrier and ent:GetCarrier() == me then
            add(sub, "put her down", "icon16/arrow_down.png", "put")
        elseif ent.GetCarrier and not IsValid(ent:GetCarrier()) and DP.CanCarry(me, ent) then
            add(sub, "pick her up", "icon16/heart_add.png", "carry")
        end
        if ent.GetRiding and ent:GetRiding() then
            add(sub, "hop down (off my head)", "icon16/arrow_down.png", "down")
        elseif mine then
            add(sub, "sit on my head (hat mode)", "icon16/user.png", "hat")
        end
        local g = add(sub, ent:GetGuarding() and "guard mode: on" or "guard mode: off", "icon16/shield.png", "guard", ent:GetGuarding() and "off" or "on")
        if not DP.cv.guard:GetBool() then g:SetText("guard mode (off on this server)") end
        local pickup = ent:GetCanPickUp()
        add(sub, pickup and "can pickup (now: everyone)" or "can pickup (now: owner)",
            pickup and "icon16/lock_open.png" or "icon16/lock.png", "canpickup")
        if mine then
            sub:AddSpacer()
            -- her look: fur + hat (saved on your pc, everyone sees it)
            local coatMenu, coatOpt = sub:AddSubMenu("her fur")
            coatOpt:SetImage("icon16/color_wheel.png")
            local curCoat = DP.CoatOf(ent)
            for i, c in ipairs(DP.Coats) do
                local o = add(coatMenu, c.name, nil, "skin", c.id)
                o:SetImage(DP.CoatIcon and DP.CoatIcon(i) or "doudou_pet/hud_face.png")
                if i == curCoat then o:SetChecked(true) end
            end
            local hatMenu, hatOpt = sub:AddSubMenu("her hat")
            hatOpt:SetImage("icon16/rosette.png")
            local curHat = DP.HatOf(ent)
            for i, h in ipairs(DP.Hats) do
                local o = add(hatMenu, h.name, nil, "wear", h.id)
                if i == curHat then o:SetChecked(true) end
            end
            local r = sub:AddOption("rename...", function()
                Derma_StringRequest("doudou", "new name for her:", DP.PetName(ent), function(txt)
                    RunConsoleCommand("doudou_pet_name", DP.CleanName(txt))
                end)
            end)
            r:SetImage("icon16/textfield_rename.png")
        end
        sub:AddSpacer()
        add(sub, "send her home", "icon16/door_out.png", "bye")
    end,

    Action = function(self, ent) end, -- the submenu does the work

    SendCmd = function(self, ent, cmd, arg)
        self:MsgStart()
        net.WriteEntity(ent)
        net.WriteString(cmd)
        net.WriteString(arg or "")
        self:MsgEnd()
    end,

    Receive = function(self, length, ply)
        local ent = net.ReadEntity()
        local cmd = net.ReadString()
        local arg = net.ReadString()
        if not properties.CanBeTargeted(ent, ply) then return end
        if not self:Filter(ent, ply) then return end
        DoudouPet.RunCommand(ply, cmd, arg, ent)
    end,
})

-- someone else's cat on a server with doudou_pet_carry_anyone 1: only "pick her up"
properties.Add("doudou_pet_pickup", {
    MenuLabel = "pick her up",
    Order = 41,
    MenuIcon = "icon16/heart_add.png",

    Filter = function(self, ent, ply)
        if not IsValid(ent) or ent:GetClass() ~= "doudou_pet" or not IsValid(ply) then return false end
        if ent:GetOwnerPlayer() == ply or ply:IsAdmin() then return false end -- (they have the full menu)
        return DoudouPet.CanCarry(ply, ent) and not IsValid(ent:GetCarrier())
    end,

    Action = function(self, ent)
        self:MsgStart()
        net.WriteEntity(ent)
        self:MsgEnd()
    end,

    Receive = function(self, length, ply)
        local ent = net.ReadEntity()
        if not properties.CanBeTargeted(ent, ply) then return end
        if not self:Filter(ent, ply) then return end
        DoudouPet.RunCommand(ply, "carry", "", ent)
    end,
})

