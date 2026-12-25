-- oink.industries
-- lua source: lua/autorun/client/outfitter_arms.lua
local function FileExistsClient(path)
    return file.Exists(path, "GAME")
end

local function StripSuffixes(name)
    return name:gsub("(_pm)$", ""):gsub("(_player)$", "")
end

local function FindAnyHandsModelInFolder(PlayerModel)
    local folder = string.GetPathFromFilename(PlayerModel)
    local files = file.Find(folder .. "*.mdl", "GAME")
    for _, fname in ipairs(files) do
        local lowerName = fname:lower()
        if lowerName:find("arm") or lowerName:find("hand") then
            print(folder .. fname)
            return folder .. fname
        end
    end

    return nil
end

local function FindHandsModelFromPlayerModel()
    local playerModel = LocalPlayer().enforce_model
    if playerModel == nil then
        return
    end
    local baseName = string.GetFileFromFilename(playerModel)
    baseName = string.StripExtension(baseName)
    baseName = StripSuffixes(baseName)

    local folder = string.GetPathFromFilename(playerModel)

    local candidates = {
        folder .. baseName .. "_arms.mdl",
        folder .. baseName .. "_Arms.mdl",
        folder .. baseName .. "_hands.mdl",
        folder .. baseName .. "_Hands.mdl",
        folder .. "c_arms/" .. baseName .. "_arms.mdl",
        folder .. "arms/" .. baseName .. "_arms.mdl",
        folder .. "c_hands/" .. baseName .. "_hands.mdl",
        folder .. "c_arms/" .. baseName .. "_c_arms.mdl",
        folder .. "c_arms/" .. baseName .. "c_arms.mdl",
        folder .. "c_arms/" .. baseName .. "_c_hands.mdl",
        folder .. "c_arm/" .. baseName .. "_c_arms.mdl",
        folder .. "c_arm/" .. baseName .. "c_arms.mdl",
        folder .. "c_arm/" .. baseName .. "_c_hands.mdl",
        folder .. "c_arm/" .. baseName .. ".mdl",
        folder .. "c_hands/" .. baseName .. "_c_hands.mdl",
        folder .. "c_hands/" .. baseName .. "c_hands.mdl",
        folder .. "c_hands/" .. baseName .. "_c_arms.mdl",
        folder .. "hands/" .. baseName .. "_hands.mdl",
        "models/arms/" .. baseName .. "_arms.mdl",
        "models/arms/" .. baseName .. "_Arms.mdl",
        "models/arms/" .. baseName .. "c_arms.mdl",
        "models/arms/" .. baseName .. "_c_arms.mdl",
        folder .. baseName .. "arms.mdl",
        folder .. baseName .. "Arms.mdl",
        folder .. baseName .. "hands.mdl",
        folder .. baseName .. "Hands.mdl",
        folder .. "hands/" .. baseName .. ".mdl",
        folder .. "c_hands/" .. baseName .. ".mdl",
        folder .. "c_arms/" .. baseName .. ".mdl",
        folder .. "arms/" .. baseName .. ".mdl",
        "models/arms/" .. baseName .. ".mdl",
    }

    for _, path in ipairs(candidates) do
        if FileExistsClient(path) then
            return path
        end
    end

    return FindAnyHandsModelInFolder(playerModel)
end

local function ApplySkinAndBodygroups(hands)
    local ply = LocalPlayer()
    if not IsValid(ply) or not IsValid(hands) then
        return
    end

    local handsSkinCount = hands:SkinCount()
    if handsSkinCount > 0 then
        local plySkin = ply:GetSkin()
        hands:SetSkin(math.Clamp(plySkin, 0, handsSkinCount - 1))
    end

    local plyBodygroups = ply:GetBodyGroups()
    if plyBodygroups then
        for _, bg in ipairs(plyBodygroups) do
            local handsBGID = hands:FindBodygroupByName(bg.name)
            if handsBGID ~= -1 then
                local plyValue = ply:GetBodygroup(bg.id)
                local handsMax = hands:GetBodygroupCount(handsBGID)
                if handsMax > 0 then
                    hands:SetBodygroup(handsBGID, math.min(plyValue, handsMax - 1))
                end
            end
        end
    end
end

local enforceModel

local function PreDrawPlayerHands(ent)
    if not enforceModel then
        return
    end
    if ent:GetModel() ~= enforceModel then
        ent:SetModel(enforceModel)
        ApplySkinAndBodygroups(ent)
    end
end

local function hackt()
    local lply = LocalPlayer()
    local h = lply:GetHands()
    if IsValid(h) then
        h:SetModel(h:GetModel())
        ApplySkinAndBodygroups(h)
    end
end

local function EnforceHands(mdl)
    enforceModel = mdl
    if enforceModel then
        hook.Add("PreDrawPlayerHands", "EnforceHands_Fix", PreDrawPlayerHands)
        if not timer.Exists("MyEnforceHandsTimer") then
            timer.Create("EnforceHandsFixTimer", 5, 0, hackt)
        end
    else
        hook.Remove("PreDrawPlayerHands", "EnforceHands_Fix")
        timer.Remove("EnforceHandsFixTimer")
    end
end

hook.Add("OutfitApply", "OutfitterArmsFix", function(pl)
		if pl != LocalPlayer() then return end
    local arms = FindHandsModelFromPlayerModel()
    if arms == nil then
        if not timer.Exists("MyEnforceHandsTimer") then
            hook.Remove("PreDrawPlayerHands", "EnforceHands_Fix")
            timer.Remove("EnforceHandsFixTimer")
        end
        return
    end
    EnforceHands(arms)

    local hands = LocalPlayer():GetHands()
    if IsValid(hands) then
        ApplySkinAndBodygroups(hands)
    end
end)
