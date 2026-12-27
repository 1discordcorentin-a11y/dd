-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/_core/cl_fonts.lua
local t = {
    ["SVG_15"] = {
        font = "Akulla_ARadio",
        weight = 550,
        size = 15,
    },

    ["SVG_19"] = {
        font = "Akulla_ARadio",
        weight = 550,
        size = 19,
    },

    ["SVG_30"] = {
        font = "Akulla_ARadio",
        weight = 550,
        size = 30,
    },

    ["SVG_70"] = {
        font = "Akulla_ARadio",
        weight = 550,
        size = 70,
    },

    ["SVG_230"] = {
        font = "Akulla_ARadio",
        weight = 550,
        size = 230,
    },

    ["Roboto_20"] = {
        font = "Roboto",
        weight = 550,
        size = 20,
    },

    ["Roboto_25"] = {
        font = "Roboto",
        weight = 550,
        size = 25,
    },

    ["Roboto_30"] = {
        font = "Roboto",
        weight = 550,
        size = 30,
    },

    ["Roboto_45"] = {
        font = "Roboto",
        weight = 550,
        size = 45,
    },

    ["Roboto_60"] = {
        font = "Roboto",
        weight = 550,
        size = 60,
    },
}

local function createfonts()
    local ratio_w, ratio_h = ScrW() / 1920, ScrH() / 1080
    aradio.screenratio = (ratio_w < ratio_h and ratio_w or ratio_h)

    for k, v in pairs(t) do
        surface.CreateFont("aradio_" .. k, {
            font = v.font,
            weight = v.weight,
            size = v.size,
            antialias = true,
        })
    end
end
createfonts()

hook.Add("OnScreenSizeChanged", "ARadio_RegenFonts", createfonts)
