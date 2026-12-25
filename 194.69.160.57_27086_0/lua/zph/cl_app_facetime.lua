-- oink.industries
-- lua source: lua/zph/cl_app_facetime.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local FEED_W, FEED_H = 320, 180
local feedRT = GetRenderTarget("zph_facetime_peer", FEED_W, FEED_H, false)
local feedMat = CreateMaterial("zph_facetime_peer_mat", "UnlitGeneric", {
	["$basetexture"] = feedRT:GetName(),
	["$translucent"] = 0,
})

local function RenderPeerView(peer)
	if not IsValid(peer) or not peer:IsPlayer() then return false end
	local forward = peer:GetForward()
	forward.z = 0
	if forward:LengthSqr() < 0.01 then forward = Angle(0, peer:EyeAngles().y, 0):Forward() end
	forward:Normalize()
	local target = peer:EyePos() - Vector(0, 0, 12)
	local camera = peer:EyePos() + forward * 104 + Vector(0, 0, 5)

	render.PushRenderTarget(feedRT)
	render.Clear(8, 12, 22, 255, true, true)
	cam.Start2D()
	render.RenderView({
		origin = camera,
		angles = (target - camera):Angle(),
		fov = 62,
		x = 0,
		y = 0,
		w = FEED_W,
		h = FEED_H,
		drawhud = false,
		drawmonitors = false,
		drawviewmodel = false,
		drawviewer = false,
		dopostprocess = false,
	})
	cam.End2D()
	render.PopRenderTarget()
	return true
end

ZPH.RegisterApp("facetime", {
	name = "FaceTime", icon = "phone", asset = "zph/apps/ios_facetime.png",
	c1 = Color(70, 180, 100), c2 = Color(24, 120, 63),
	build = function(root)
		local top = UI.TopBar(root, "FaceTime")
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body:DockMargin(S(16), 0, S(16), S(8))
		body.Paint = UI.Nop
		root.Query = root.Query or ""

		function root:Refresh()
			if not IsValid(body) then return end
			body:Clear()

			local voice = ZPH.Voice or { state = "idle" }
			local pending = ZPH.PendingVoiceCall
			if IsValid(pending) then
				top:SetVisible(false)
				ZPH.CallScreen(body, pending:Nick(), function()
					return ZPH.PendingVoiceVideo and "FaceTime Video" or "Incoming Call"
				end)
				ZPH.CallButtons(body, {
					{ "close", C.red, "Decline", function() ZPH.AnswerVoiceCall(false) end },
					{ "video", C.green, "Accept", function() ZPH.AnswerVoiceCall(true) end },
				})
				return
			end

			if voice.state == "active" or voice.state == "connecting" or voice.state == "outgoing" then
				top:SetVisible(false)
				-- кадр співрозмовника на весь екран, а ім'я і таймер поверх нього
				ZPH.CallButtons(body, { { "close", C.red, "End", function() ZPH.EndVoiceCall() end } })
				local feed = vgui.Create("DPanel", body)
				feed:Dock(FILL)
				feed:DockMargin(0, S(4), 0, S(8))
				feed.NextFrame = 0
				feed.Paint = function(s, w, h)
					draw.RoundedBox(S(22), 0, 0, w, h, Color(20, 20, 22))
					if voice.state == "active" and voice.video and IsValid(voice.peer) then
						if CurTime() >= s.NextFrame then
							s.NextFrame = CurTime() + 0.12
							RenderPeerView(voice.peer)
						end
						surface.SetMaterial(feedMat)
						surface.SetDrawColor(255, 255, 255, 255)
						surface.DrawTexturedRect(S(2), S(2), w - S(4), h - S(4))
					else
						draw.SimpleText(voice.video and "Waiting for video…" or "Voice call", "ZPH.md", w / 2, h / 2, Color(200, 200, 205), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					local name = IsValid(voice.peer) and voice.peer:Nick() or "Player"
					draw.SimpleText(UI.Trunc(name, "ZPH.lg", w - S(40)), "ZPH.lg", w / 2 + 1, S(30) + 1, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText(UI.Trunc(name, "ZPH.lg", w - S(40)), "ZPH.lg", w / 2, S(30), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					local status = voice.state == "active" and UI.Dur(CurTime() - (voice.started or CurTime())) or (voice.state == "outgoing" and "Calling…" or "Connecting…")
					draw.SimpleText(status, "ZPH.sm", w / 2, S(56), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return
			end

			top:SetVisible(true)
			ZPH.ContactList(root, body, "video", function(ply) ZPH.CallPlayer(ply, true) end)
		end

		root.Think = function(s)
			if s.NextRefresh and CurTime() >= s.NextRefresh and (ZPH.Voice.state ~= "idle" or IsValid(ZPH.PendingVoiceCall)) then
				s.NextRefresh = CurTime() + 1
				s:Refresh()
			end
		end
		root:Refresh()
	end,
})

