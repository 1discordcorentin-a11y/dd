-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/voicelevels.lua
Aeris.HUD.voiceLevels = Aeris.HUD.voiceLevels or {}

hook.Add("PostDrawTranslucentRenderables", "Aeris.HUD.VoiceLevels", function()
    if not Aeris.HUD.ShouldDraw() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local vEye = EyePos()

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end
        if not Aeris.HUD.IsOverheadVisible(ply, vEye) then continue end

        local voiceLevels = Aeris.HUD.voiceLevels
        local currentVoice = voiceLevels[ply] or 0
        local targetVoice = 0
        if ply:IsSpeaking() then
            targetVoice = math.Clamp(ply:VoiceVolume() or 0, 0, 1)
        end
        currentVoice = Lerp(FrameTime() * 10, currentVoice, targetVoice)
        voiceLevels[ply] = currentVoice
        if currentVoice <= 0.005 then continue end

        local eyeAng = lp:EyeAngles()
        local renderAng = Angle(0, eyeAng.y - 90, 90)

        local basePos = Aeris.Bones:GetDisplayOverheadPos(ply)
        local forward = ply:GetForward()
        forward.z = 0
        forward:Normalize()
        basePos = basePos + forward * 4
        local scale = 0.18

        local RNDX = Argon.RNDX

        cam.Start3D2D(basePos, renderAng, scale)
            if currentVoice > 0.005 then
                local barW, barH = 280, 30
                local barX, barY = -barW / 2, -65

				local bPokemonTalkMode = ply:GetNWBool("bPokemonTalkMode", false)

                local barCount = 4
                local eqWidth, eqSpacing = 4, 4
                local eqCenterY = barY + barH + 55
                local totalWidth = (barCount * (eqWidth + eqSpacing)) - eqSpacing
                local baseX = -totalWidth / 2

                for i = 1, barCount do
                    local centerOffset = (i - (barCount + 1) / 2) * (eqWidth + eqSpacing)
                    local symmetry = barCount > 1 and (1 - math.abs((i - (barCount + 1) / 2)) / ((barCount - 1) / 2)) or 1
                    symmetry = math.max(symmetry, 0)
                    local anim = math.abs(math.sin(CurTime() * (5 + symmetry * 2) + i * 0.8))

                    local baseHeight = 4 + 10 * symmetry
                    local volumeHeight = (32 + 48 * symmetry) * currentVoice
                    local animHeight = (10 + 18 * symmetry) * anim
					local height = baseHeight + volumeHeight + animHeight
					local maxHeight = (80)
					if height > maxHeight then height = maxHeight end

                    local cColor = Aeris:Color(255, 255, 255, 230)
                    if bPokemonTalkMode then
						cColor = Aeris:Color(66, 167, 226, 230)
					end

                    RNDX.Draw(0, centerOffset - eqWidth / 2, eqCenterY - height / 2, eqWidth, height, cColor)
                end
            end
        cam.End3D2D()
    end
end)
