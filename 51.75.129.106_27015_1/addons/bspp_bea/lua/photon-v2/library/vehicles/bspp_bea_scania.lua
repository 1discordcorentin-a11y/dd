-- oink.industries
-- lua source: addons/bspp_bea/lua/photon-v2/library/vehicles/bspp_bea_scania.lua
if ( Photon2.ReloadVehicleFile() ) then return end
local VEHICLE = Photon2.LibraryVehicle()

VEHICLE.Title = "BEA Scania P360 (BSPP)"
VEHICLE.Vehicle = "bspp_bea_scania"
VEHICLE.Category = "Photon 2 - BSPP"
VEHICLE.Author = "BSPP"
VEHICLE.Default = true
VEHICLE.Siren = "bspp_deux_tons"

VEHICLE.Equipment = {
    {
        Category = "Feux",
        Options = {
            {
                Option = "BSPP",
                Components = {
                    {
                        Component = "bspp_bea_sirene",
                        Position = Vector( 186, 0, -14 ),
                        Angles = Angle( 0, -90, 0 ),
                        Scale = 0.8,
                        Siren = 1
                    }
                },
                VirtualComponents = {
                    {
                        Component = "bspp_bea_feux"
                    }
                }
            }
        }
    }
}

