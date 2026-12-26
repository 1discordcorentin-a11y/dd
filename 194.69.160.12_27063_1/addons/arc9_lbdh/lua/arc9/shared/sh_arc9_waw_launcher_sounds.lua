-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/shared/sh_arc9_waw_launcher_sounds.lua
-- Sons des lance-roquettes WaW / Bazooka (transferes depuis le pack ARC9 Black Ops)

sound.Add( {
    name = "ARC9_WAW.Launcher_Fire",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/fire.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Woosh",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/front_00.wav",
        "^weapons/arc9/waw_launchers/front_01.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Mech",
    channel = CHAN_USER_BASE,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/mech.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Down",
    channel = CHAN_ITEM,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/down.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Ground",
    channel = CHAN_ITEM,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/ground.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Start",
    channel = CHAN_ITEM,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/start.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Tap",
    channel = CHAN_ITEM,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/tap.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Up",
    channel = CHAN_ITEM,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/up.wav",
    }
} )
sound.Add( {
    name = "ARC9_WAW.Launcher_Impact",
    channel = CHAN_USER_BASE + 5,
    volume = 1.0,
    level = 100,
    sound = {
        "^weapons/arc9/waw_launchers/blast.wav",
    }
} )

