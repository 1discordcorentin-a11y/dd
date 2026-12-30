-- oink.industries
-- lua source: addons/[glide]_pig_ride/lua/autorun/sh_psnm_pig_glide_vehicle.lua
list.Set( "GlideCategories", "Google Pig", {
    name = "Google Pig",
    icon = "icon16/heart.png"
} )

if Glide then
    Glide.AddSoundSet( "GooglePig.Horn", 95, 95, 110, {
        "psnm/pig/say1.wav",
        "psnm/pig/say2.wav",
        "psnm/pig/say3.wav"
    } )
end

