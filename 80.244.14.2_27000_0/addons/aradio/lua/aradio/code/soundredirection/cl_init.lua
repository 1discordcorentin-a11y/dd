-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/soundredirection/cl_init.lua
// We don't need to load this file if the setting is off
if aradio.Config.ReplicateState <= 0 then return end
aradio.Config.SoundDist = aradio.Config.SoundDist or 200

local cache_clrwhite = aradio.Colors.Text
local dist = aradio.Config.SoundDist^2
local gunSounds = {"gun", "fire", "shot"}

local function holdingRadio(ply)
    return ply:GetActiveWeapon():GetClass() == "aradio"
end

hook.Add("EntityEmitSound", "aradio:SoundRedirection", function(infos)
    local lp = LocalPlayer()

    // No channel or mute
    if !lp.aradioChannelID or aradio.stateHear or aradio.noSignal then return end
    if aradio.Config.OnlyRadioInHand and !holdingRadio(lp) then return end

    // If it's a gunshot, we need to check if the shootpos of the sound author is around our listener
    local bestDist, bestPly
    if infos.Entity:IsPlayer() then
        local v = infos.Entity
        if v == lp or v.aradioChannelID != lp.aradioChannelID or v.aradiomuted or (aradio.Config.OnlyRadioInHand and !holdingRadio(v)) then return end

        local isBullet = false

        for k, v in ipairs(gunSounds) do
            if string.find(infos.SoundName, v) then
                isBullet = true
                break
            end
        end

        infos.Pos = infos.Entity:GetEyeTrace().HitPos
        bestPly = infos.Entity

        if aradio.Config.ReplicateState == 1 then
            bestDist = 50
        else
            bestDist = isBullet and 50 or infos.Entity:GetPos():DistToSqr(infos.Pos)
        end

        bestPly.aradio_lastgunshot = CurTime()
    end

    // Check if pos is close to our local player
    if !infos.Pos or lp:GetPos():DistToSqr(infos.Pos) < (aradio.Config.IgnoreSound or 800)^2 then return end

    // Now check if it's close to one of the channel members
    // We want the best player so we can adjust volume based on distance
    if !bestPly then
        for k, v in ipairs(ents.FindInSphere(infos.Pos, aradio.Config.SoundDist)) do
            if v != lp and v.aradioChannelID == lp.aradioChannelID and !v.aradiomuted and (!aradio.Config.OnlyRadioInHand or holdingRadio(v)) then
                // Now, check his distance
                local b = v:GetShootPos()
                local sqrt = b:DistToSqr(infos.Pos)

                if (!bestDist and sqrt <= dist) or (bestDist and sqrt < bestDist) then
                    bestDist = b:DistToSqr(infos.Pos)
                    bestPly = v
                end
            end
        end
    end

    if bestDist then
        local vol = infos.Volume * ((math.sqrt(bestDist) / aradio.Config.SoundDist) / aradio.Config.SoundDist / 2) * 100
        lp:EmitSound(infos.SoundName, 75, 100, vol, nil, 0, 57)

        bestPly.aradio_lastgunshot = CurTime()

        if IsValid(aradio.playerscrolllist) then
            local p = aradio.playerscrolllist:getMeterPanelPlayer(bestPly)
            p:SetTextColor(aradio.Colors.Red)
            p:ColorTo(cache_clrwhite, 1, 0)
        end
    end
end)
