-- oink.industries
-- lua source: addons/aradio/lua/darkrp_modules/aradio/sh_entities.lua
if aradio.Config.JammerPrice >= 0 then
    DarkRP.createEntity( aradio.L("JammerName"), {
        ent = "aradio_jammer",
        model = "models/props_lab/reciever01b.mdl",
        price = aradio.Config.JammerPrice,
        max = 1,
        cmd = "aradiojammer"
    })
end
