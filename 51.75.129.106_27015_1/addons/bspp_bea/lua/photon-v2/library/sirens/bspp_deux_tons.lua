-- oink.industries
-- lua source: addons/bspp_bea/lua/photon-v2/library/sirens/bspp_deux_tons.lua
Photon2.RegisterSiren( {
    Name = "bspp_deux_tons",
    Make = "BSPP",
    Model = "Deux tons",
    Author = "BSPP",
    Sounds = {
        ["HILO"] = { Sound = "bspp_bea/deux_tons.wav", Default = "T1", Label = "2 TONS" },
        ["MANUAL"] = { Sound = "bspp_bea/deux_tons.wav", Default = "MAN", Label = "2 TONS" },
        ["AIRHORN"] = { Sound = "bspp_bea/klaxon.wav", Default = "AIR", Label = "KLAX" }
    }
} )

