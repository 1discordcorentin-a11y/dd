-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/cl_app.lua



KavenCapital.AppHTML = {}
include("kaven_capital/cl_app_1.lua")
include("kaven_capital/cl_app_2.lua")
include("kaven_capital/cl_app_3.lua")
include("kaven_capital/cl_app_img_1.lua")
include("kaven_capital/cl_app_img_2.lua")
include("kaven_capital/cl_app_img_3.lua")
include("kaven_capital/cl_app_img_4.lua")
include("kaven_capital/cl_app_img_5.lua")
include("kaven_capital/cl_app_img_6.lua")
include("kaven_capital/cl_app_img_7.lua")
include("kaven_capital/cl_app_img_8.lua")
include("kaven_capital/cl_app_img_9.lua")
include("kaven_capital/cl_app_img_10.lua")
include("kaven_capital/cl_app_img_11.lua")
include("kaven_capital/cl_app_img_12.lua")
include("kaven_capital/cl_app_img_13.lua")
include("kaven_capital/cl_app_img_14.lua")
include("kaven_capital/cl_app_img_15.lua")
include("kaven_capital/cl_app_img_16.lua")
include("kaven_capital/cl_app_img_17.lua")
include("kaven_capital/cl_app_img_18.lua")
include("kaven_capital/cl_app_img_19.lua")
include("kaven_capital/cl_app_img_20.lua")
include("kaven_capital/cl_app_img_21.lua")
include("kaven_capital/cl_app_img_22.lua")
include("kaven_capital/cl_app_img_23.lua")
include("kaven_capital/cl_app_img_24.lua")
include("kaven_capital/cl_app_img_25.lua")
include("kaven_capital/cl_app_img_26.lua")
include("kaven_capital/cl_app_img_27.lua")
include("kaven_capital/cl_app_img_28.lua")
include("kaven_capital/cl_app_img_29.lua")
include("kaven_capital/cl_app_img_30.lua")
include("kaven_capital/cl_app_img_31.lua")
include("kaven_capital/cl_app_img_32.lua")
include("kaven_capital/cl_app_img_33.lua")
include("kaven_capital/cl_app_img_34.lua")
include("kaven_capital/cl_app_img_35.lua")
include("kaven_capital/cl_app_img_36.lua")
include("kaven_capital/cl_app_img_37.lua")
include("kaven_capital/cl_app_img_38.lua")
include("kaven_capital/cl_app_img_39.lua")
include("kaven_capital/cl_app_img_40.lua")

include("kaven_capital/cl_app_img_41.lua")
include("kaven_capital/cl_app_img_42.lua")
include("kaven_capital/cl_app_img_43.lua")
include("kaven_capital/cl_app_img_44.lua")
include("kaven_capital/cl_app_img_45.lua")
include("kaven_capital/cl_app_img_46.lua")
include("kaven_capital/cl_app_img_47.lua")
function KavenCapital.HTML() return table.concat(KavenCapital.AppHTML) end


function KavenCapital.Ressources()
    if KavenCapital.Images then return KavenCapital.Images end
    local imgs = {}
    local tout = table.concat(KavenCapital.ImagesParts or {})
    for ligne in tout:gmatch("[^\n]+") do
        local cle, b64 = ligne:match("^([^|]+)|(.+)$")
        if cle == "ui/logo_petit" then KavenCapital.LogoPetitPNG = b64
        elseif cle then imgs[#imgs + 1] = { cle, "data:image/webp;base64," .. b64 } end
    end
    KavenCapital.ImagesParts = nil
    KavenCapital.Images = imgs
    return imgs
end

