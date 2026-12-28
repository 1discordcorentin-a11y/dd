-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/hooks.lua
local iBlackscreenAlpha = 0
hook.Add("PostDrawHUD", "Aeris:DrawFramesBackground",function()

	local RNDX = Argon.RNDX

	if IsValid(Aeris.DrawFramesBackgroundCurrPanel) and Aeris.DrawFramesBackgroundCurrPanel:IsVisible() then
		if Aeris.DrawFramesBackgroundBlur then RNDX.Draw(0,0,0,ScrW(),ScrH(),ColorAlpha(color_white,iBlackscreenAlpha),RNDX.BLUR) end
		iBlackscreenAlpha = Lerp(FrameTime()*10,iBlackscreenAlpha,150)
	else
		iBlackscreenAlpha = Lerp(FrameTime()*10,iBlackscreenAlpha,0)	
	end

	if iBlackscreenAlpha < 1 then return end

	RNDX.Draw(0,0,0,ScrW(),ScrH(),ColorAlpha(color_black,iBlackscreenAlpha))
end)
function Aeris:DrawBackground(vPanel,bBlur)
	Aeris.DrawFramesBackgroundCurrPanel = vPanel
	Aeris.DrawFramesBackgroundBlur = bBlur
end
