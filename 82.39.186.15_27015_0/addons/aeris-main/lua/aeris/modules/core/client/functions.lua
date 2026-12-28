-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/functions.lua
Aeris.Fonts = {}

function Aeris:Font(iSize, sType, iBlurSize)

    iSize = iSize or 15
    sType = sType or "Medium"
    iBlurSize = iBlurSize or 0

    local sName = ("Aeris:Font:%i:%s:%i"):format(iSize, sType, iBlurSize)
    if not Aeris.Fonts[sName] then

        surface.CreateFont(sName, {
            font = ("Campton %s"):format(sType):Trim(),
            size = RY(iSize),
            weight = 0,
            extended = false,
            blursize = iBlurSize
        })

        Aeris.Fonts[sName] = true

    end

    return sName

end

hook.Add("OnScreenSizeChanged", "aeris/core/reset-fonts", function()
    Aeris.Fonts = {}
    Argon.Fonts = {}
end)

concommand.Add("aeris_getpos", function()
    local pos = LocalPlayer():GetPos()
    local ang = LocalPlayer():GetAngles()
    print("pos : Vector("..pos.x..", "..pos.y..", "..pos.z..")")
    print("ang : Angle("..ang.p..", "..ang.y..", "..ang.r..")")
end)

local tSounds = {
    ["ccc/close"] = "aeris/ui/ccc/close.wav",
    ["ccc/play"] = "aeris/ui/ccc/play.wav",
    ["npc/complete"] = "aeris/ui/npc/complete.wav",
    ["npc/icon"] = "aeris/ui/npc/icon.wav",
    ["npc/success"] = "aeris/ui/npc/success.wav",
    ["npc/quit"] = "aeris/ui/npc/quit.wav",
    ["select"] = "aeris/ui/select.wav",
    ["hover"] = "argon_sfx/hover.wav",
    ["error"] = "aeris/ui/error.wav",
    ["notification"] = "aeris/ui/notification.mp3",
    ["pc/animation"] = "aeris/ui/pc/animation.mp3",
    ["pc/click"] = "aeris/ui/pc/click.mp3",
    ["pc/enter"] = "aeris/ui/pc/enter.mp3",
    ["pokeball/throw"] = "aeris/ui/pokeball/throw.wav",
    ["pokeball/animation"] = "aeris/ui/pokeball/animation.mp3",
    ["pokeball/caught"] = "aeris/ui/pokeball/caught.mp3",
    ["pokeball/clac"] = "aeris/ui/pokeball/clac.mp3",
    ["pokeball/out"] = "aeris/ui/pokeball/out.mp3",
    ["gift/open"] = "aeris/ui/gift/open.mp3",
    ["gift/spawn"] = "aeris/ui/gift/spawn.mp3",
    ["gift/click"] = "aeris/ui/gift/click.mp3",
    ["case_open"] = "aeris/ui/case_open.mp3",
    ["case_tick"] = "aeris/ui/case_tick.mp3",
    ["case_reward"] = "aeris/ui/case_reward.mp3",
}

for _, sName in ipairs({
    "common_decide", "common_select", "common_open", "common_close", "common_cancel", "common_tab",
    "common_sort", "common_item_count", "common_reset", "common_remove", "common_zoom_in", "common_zoom_out",
    "common_decide_poke", "page_scroll", "hud_pokedex_new", "hud_ball_select",
    "shop_in", "shop_out", "shop_menu_change", "message", "common_message_on", "title_open", "title_start",
}) do
    tSounds[sName] = "aeris/ui_v2/" .. sName .. ".ogg"
end

function Aeris:PlaySound(sSound, iVolume, iPitch)
    iVolume = iVolume or 1.0 
    iPitch = iPitch or 100
    local sPath = tSounds[sSound]
    local pPlayer = LocalPlayer()
    if sPath and IsValid(pPlayer) then
        pPlayer:EmitSound(sPath, 0, math.Clamp(iPitch, 0, 255), math.Clamp(iVolume, 0, 1))
    end
end

function Aeris:FormatMoney(iMoney)
    return string.Comma(iMoney):Replace(",", ".")
end
