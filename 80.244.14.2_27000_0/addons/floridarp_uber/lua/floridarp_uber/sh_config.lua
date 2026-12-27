-- oink.industries
-- lua source: addons/floridarp_uber/lua/floridarp_uber/sh_config.lua
FloridaRP_Uber.Config = {
    -- Metier exact de Florida RP, deja existant dans jobs.lua.
    JobCommand = "uber",
    JobName = "Chauffeur Uber",
    MinFare = 1,
    MaxFare = 100000,
    MaxText = 100,
    WaitingTimeout = 300,
    QuoteTimeout = 90,
    PickupTimeout = 600,
    TripTimeout = 3600,
    MinTripSeconds = 10,
    PickupRadius = 250, -- unites Source
    ArrivalRadius = 400,
    RequireVehicles = true,
    -- VCMod peut creer des sieges separes ; autorise les deux joueurs
    -- tres proches dans leurs sieges si aucun parent commun n'est detecte.
    AllowNearbySeats = true,
    NearbySeatRadius = 180,
    -- Depart volontaire : si le client abandonne apres embarquement,
    -- le chauffeur est paye. Avant embarquement, remboursement.
    PayOnPassengerAbandon = true,
    MenuKey = KEY_F8
}
FloridaRP_Uber.Actions = {
    state=0, request=1, offer=2, accept=3, refuse=4, board=5,
    arrived=6, confirm=7, resumeTrip=8, cancel=9
}
FloridaRP_Uber.NetAction = "FloridaRP_Uber_Action_v1"
FloridaRP_Uber.NetState = "FloridaRP_Uber_State_v1"
FloridaRP_Uber.NetOpen = "FloridaRP_Uber_Open_v1"

