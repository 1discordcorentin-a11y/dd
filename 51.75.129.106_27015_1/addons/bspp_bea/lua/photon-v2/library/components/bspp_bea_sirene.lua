-- oink.industries
-- lua source: addons/bspp_bea/lua/photon-v2/library/components/bspp_bea_sirene.lua
if ( Photon2.ReloadComponentFile() ) then return end
local COMPONENT = Photon2.LibraryComponent()

COMPONENT.Base = "siren_prototype"
COMPONENT.Author = "BSPP"
COMPONENT.Title = "BEA Scania - haut-parleur"
COMPONENT.Category = "Speaker"

COMPONENT.Templates = {
    ["Sound"] = {
        Tone = {
            DSP = 118,
            Pitch = 100,
            Level = 97
        }
    }
}

