-- oink.industries
-- lua source: addons/perfect-hands-3.0.5/lua/mvp/packages/perfecthands/sh_package.lua
local P = mvp.meta.package:New()

P:SetIcon(Material("mvp/perfecthands/package_icon.png", "smooth"))
P:SetName("Perfect Hands")
P:SetVersion("3.0.3")
P:SetDescription("Perfect hands, addon which adds perfect hands SWEP, as its name says!")
P:SetAuthor("Kot")

P:AddDependency("radialmenu")

P:AddConfigsFolder()
P:AddFolder("languages")
P:AddFolder("animations")
P:AddFile("sh_themes.lua")
P:AddFile("cl_credits.lua")

hook.Add("mvp.package.Registered", "mvp.phands.RegisterThemes", function(pckg)
    if (pckg ~= P) then
        return
    end

    mvp.q.LogInfo("Perfect Hands", "Registering themes")
    hook.Run("mvp.phands.RegisterThemes")
    mvp.q.LogInfo("Perfect Hands", "Themes registered")
end)

hook.Add("PlayerSpawn", "testHook", function(ply)
    local bones = ply:GetBoneCount()

    -- reset bones
    for i = 0, bones - 1 do
        --print("Resetting bone: " .. i, " " .. ply:GetBoneName(i))
        ply:ManipulateBoneScale(i, Vector(1, 1, 1))
        ply:ManipulateBonePosition(i, Vector(0, 0, 0))
        ply:ManipulateBoneAngles(i, Angle(0, 0, 0))
    end

    --print("Reset bones")
end)

mvp.package.Register(P)
