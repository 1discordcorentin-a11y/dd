-- oink.industries
-- lua source: addons/ld_player_overlay/lua/ld_player_overlay/client/cl_talk.lua
-- LD Player Overlay · discreet 3D talk / typing sprite above speakers
LD_PlayerOverlay = LD_PlayerOverlay or {}

local MAT_VOICE = Material("ld_player_overlay/voice.png", "smooth")
local MAT_TEXT = Material("ld_player_overlay/text.png", "smooth")
local talkColor = Color(255, 255, 255, 255)

-- ply -> { a = 0..1, voice = bool } (fade + last icon while fading out)
local talkStateCache = {}

--- World position of the talk icon (just above the eyes).
---@param ply Player
---@return Vector
local function talkPos(ply)
	local attachId = ply:LookupAttachment("eyes")
	if attachId and attachId > 0 then
		local att = ply:GetAttachment(attachId)
		if att and att.Pos then
			return att.Pos + Vector(0, 0, LD_PlayerOverlay.TalkZ or 8)
		end
	end
	return ply:EyePos() + Vector(0, 0, LD_PlayerOverlay.TalkZ or 8)
end

--- Whether the local player should see a talk icon on this ply.
---@param ply Player
---@return boolean speaking
---@return boolean typing
local function talkState(ply, me)
	if not IsValid(ply) or not ply:Alive() or ply:GetNoDraw() then
		return false, false
	end

	local speaking = ply:IsSpeaking()
	local typing = false
	if LD_PlayerOverlay.TalkShowTyping ~= false then
		typing = ply:GetNW2Bool("ld_istyping", false)
	end

	if (speaking or typing) and ply == me and GetViewEntity() == me and not ply:ShouldDrawLocalPlayer() then
		return false, false
	end

	return speaking, typing
end

hook.Add("Think", "LD.PlayerOverlay.TalkFade", function()
	local speed = LD_PlayerOverlay.TalkFadeSpeed or 10
	local dt = FrameTime() * speed
	local me = LocalPlayer()

	for _, ply in player.Iterator() do
		if LD_PlayerOverlay.IsJobHidden(ply) then
			talkStateCache[ply] = nil
			continue
		end

		local speaking, typing = talkState(ply, me)
		local want = (speaking or typing) and 1 or 0
		local st = talkStateCache[ply]
		local cur = st and st.a or 0

		if want > 0 or cur > 0.01 then
			cur = Lerp(dt, cur, want)
			if cur < 0.01 and want == 0 then
				talkStateCache[ply] = nil
			else
				if not st then
					st = {voice = false}
					talkStateCache[ply] = st
				end
				st.a = cur
				if speaking then
					st.voice = true
				elseif typing then
					st.voice = false
				end
			end
		elseif st then
			talkStateCache[ply] = nil
		end
	end

	for ply in pairs(talkStateCache) do
		if not IsValid(ply) then
			talkStateCache[ply] = nil
		end
	end
end)

hook.Add("PostPlayerDraw", "LD.PlayerOverlay.Talk", function(ply)
	local st = talkStateCache[ply]
	if not st or st.a < 0.02 then return end
	if LD_PlayerOverlay.IsJobHidden(ply) then return end

	local eye = EyePos()
	local pos = talkPos(ply)
	local maxDist = LD_PlayerOverlay.TalkMaxDist or 600
	local distSqr = eye:DistToSqr(pos)
	if distSqr > maxDist * maxDist then return end

	-- Soft distance falloff past half range
	local distAlpha = 1
	local half = maxDist * 0.5
	if distSqr > half * half then
		local d = math.sqrt(distSqr)
		distAlpha = 1 - math.Clamp((d - half) / half, 0, 1)
	end

	local size = LD_PlayerOverlay.TalkSize or 7
	local baseA = LD_PlayerOverlay.TalkAlpha or 190
	local colA = math.floor(baseA * st.a * distAlpha)
	if colA < 2 then return end

	render.SetMaterial(st.voice and MAT_VOICE or MAT_TEXT)
	local warn = st.voice and ply:GetNWBool("SCPR_VoiceJammed", false) and LDUI and LDUI.C.warn
	talkColor.r, talkColor.g, talkColor.b = warn and warn.r or 255, warn and warn.g or 255, warn and warn.b or 255
	talkColor.a = colA
	render.DrawSprite(pos, size, size, talkColor)
end)

-- Sync typing state (optional, discreet text bubble)
local chatIndicatorActive = false
hook.Add("StartChat", "LD.PlayerOverlay.Talk", function(isteam)
	if LD_PlayerOverlay.TalkShowTyping == false then return end
	if isteam and LD_PlayerOverlay.TalkIgnoreTeamChat ~= false then return end
	if chatIndicatorActive then return end
	chatIndicatorActive = true

	net.Start("LD.PlayerOverlay.TalkChat")
		net.WriteBool(true)
	net.SendToServer()
end)

hook.Add("FinishChat", "LD.PlayerOverlay.Talk", function()
	if not chatIndicatorActive then return end
	chatIndicatorActive = false

	net.Start("LD.PlayerOverlay.TalkChat")
		net.WriteBool(false)
	net.SendToServer()
end)

-- Drop stock DarkRP / GMod chat bubbles (we own the indicator)
hook.Add("InitPostEntity", "LD.PlayerOverlay.RemoveChatBubble", function()
	hook.Remove("StartChat", "StartChatIndicator")
	hook.Remove("FinishChat", "EndChatIndicator")
	hook.Remove("PostPlayerDraw", "DarkRP_ChatIndicator")
	hook.Remove("CreateClientsideRagdoll", "DarkRP_ChatIndicator")
	hook.Remove("player_disconnect", "DarkRP_ChatIndicator")
	hook.Remove("PostPlayerDraw", "TalkIcon")
end)

