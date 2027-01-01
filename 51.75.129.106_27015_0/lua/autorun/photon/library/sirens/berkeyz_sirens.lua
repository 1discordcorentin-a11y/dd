-- oink.industries
-- lua source: lua/autorun/photon/library/sirens/berkeyz_sirens.lua
EMVU.AddCustomSiren("dt_smur", {
    Name = "Deux Tonts SMUR", 
    Category = "Berkeyz",
    Set = {
        {
            Name = "JOUR", 
            Sound = "emv/sirens/berkeyz/is_samu_j.wav",
            Icon = "phaser" 
        },
        {
            Name = "NUIT",
            Sound = "emv/sirens/berkeyz/is_samu_n.wav",
            Icon = "wail"
        },
        {
            Name = "US",
             Sound = "emv/sirens/berkeyz/is_samu_us.wav",
            Icon = "yelp"
        },
    },
    Horn = "emv/horns/emv_standard.wav", 
    Volume = 75 
})

EMVU.AddCustomSiren("dt_sp", {
    Name = "Deux Tonts SP", 
    Category = "Berkeyz",
    Set = {
        {
            Name = "DEUXTONTS-NUIT", 
            Sound = "emv/sirens/berkeyz/is_spold_N.wav",
            Icon = "wail" 
        },
        {
            Name = "DEUXTONTS-JOUR", 
            Sound = "emv/sirens/berkeyz/is_spold_j.wav",
            Icon = "phaser" 
        },
    },
    Horn = "emv/sirens/berkeyz/klx.wav", 
    Volume = 100     
})

EMVU.AddCustomSiren("dt_sp_hr", {
    Name = "Deux Tonts SP HR", 
    Category = "Berkeyz",
    Set = {
        {
            Name = "DEUXTONTS", 
            Sound = "emv/sirens/berkeyz/is_sp_ccf.wav",
            Icon = "phaser" 
        },
    },
    Horn = "emv/horns/emv_standard.wav", 
    Volume = 75 
})

EMVU.AddCustomSiren("dt_gn", {
    Name = "Deux Tonts GN", 
    Category = "Berkeyz",
    Set = {
        {
            Name = "DEUXTONTS", 
            Sound = "emv/sirens/berkeyz/gn_nuit.wav",
            Icon = "phaser" 
        },
        {
            Name = "DEUXTONTS", 
            Sound = "emv/sirens/berkeyz/gn_jour.wav",
            Icon = "phaser" 
        },
    },
    Horn = "emv/sirens/berkeyz/klx.wav", 
    Volume = 100 
})


EMVU.AddCustomSiren("dt_pn", {
    Name = "Deux Tonts PN", 
    Category = "Berkeyz",
    Set = {
        {
            Name = "DEUXTONTS-NUIT", 
            Sound = "emv/sirens/berkeyz/is_pn_old_n.wav",
            Icon = "wail" 
        },
        {
            Name = "DEUXTONTS-JOUR", 
            Sound = "emv/sirens/berkeyz/is_pn_old_j.wav",
            Icon = "phaser" 
        },
    },
    Horn = "emv/horns/emv_standard.wav", 
    Volume = 75 
})


EMVU.AddCustomSiren("td_siren", {
    Name = "Ambulance Privée", 
    Category = "Berkeyz",
    Set = {
        {
            Name = "DEUXTONTS", 
            Sound = "emv/sirens/berkeyz/dt_prv.wav",
            Icon = "phaser" 
        },
        {
            Name = "JOUR", 
            Sound = "emv/sirens/berkeyz/is_samu_j.wav",
            Icon = "phaser" 
        },
        {
            Name = "NUIT",
            Sound = "emv/sirens/berkeyz/is_samu_n.wav",
            Icon = "wail"
        },
        {
            Name = "US",
             Sound = "emv/sirens/berkeyz/is_samu_us.wav",
            Icon = "yelp"
        },
    },
    Horn = "emv/horns/emv_standard.wav", 
    Volume = 75 
})
