-- oink.industries
-- lua source: addons/floridarp_soins_police/lua/floridarp_soins_police/config.lua
FloridaRPSoinsPolice = FloridaRPSoinsPolice or {}
FloridaRPSoinsPolice.Config = {
    HeavyArmor = 200, -- points d'armure GMod, pas une arme ou un objet transportable
    HealToMax = true,
    HealSeconds = 3,
    ReuseCooldown = 10,
    DamageDelay = 5, -- attendre 5 secondes après des dégâts
    UseDistance = 150,
    MaxStations = 32,
    Model = "models/items/ammocrate_smg1.mdl",
    -- Les exclusions passent TOUJOURS avant les autorisations.
    ExcludedCommands = {
        asvp = true, policemunicipale = true, municipal = true,
        pm = true, police_municipale = true,
    },
    ExcludedNames = {
        ["ASVP"] = true, ["Police Municipale"] = true,
        ["Agent de surveillance de la voie publique"] = true,
    },
    AllowedCommands = {
        policenationale = true, pn = true, police = true,
        bst = true, crs = true, bac = true, bri = true,
        responsablegeneral = true, responsable_general = true,
        commissaire = true, agentpenitentiaire = true,
        eris = true, mirador = true, opj = true,
        directeurprison = true, armurierpolice = true,
    },
    AllowedNames = {
        ["Police Nationale"] = true,
        ["BST"] = true, ["Brigade spécialisée de terrain (BST)"] = true,
        ["CRS"] = true,
        ["BAC"] = true, ["Brigade anticriminalité (BAC)"] = true,
        ["BRI"] = true, ["Brigade de recherche et d'intervention (BRI)"] = true,
        ["Responsable général"] = true, ["Commissaire"] = true,
        ["Agent pénitentiaire"] = true, ["ERIS"] = true,
        ["Mirador"] = true, ["OPJ"] = true,
        ["Officier de police judiciaire"] = true,
        ["Directeur de la prison"] = true,
        ["Armurier de la police"] = true,
    },
}

