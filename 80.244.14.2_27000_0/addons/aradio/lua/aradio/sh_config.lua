-- oink.industries
-- lua source: addons/aradio/lua/aradio/sh_config.lua
aradio.Config = {
    // Purpose : Language of the addon
    // Parameters : Text, you can see languages in the languages folder
    Lang = "en",

    // Purpose : Which command should the player use to write in the radio chat
    // Parameters : Text with a / or ! in front
    ChatCommand = "/r",

    // Purpose : Prefix to be displayed in the chat
    // Parameters : Text
    Prefix = "(Radio)",

    // Purpose : The radio should replicate sounds around thers players in the radio ? ( Mainly opening doors, steps, etc... )
    // Parameters : 0 = Off, 1 = Only Gunshots, 2 = Everything ( Steps and others things )
    ReplicateState = 0,

    // Purpose: Modify the zoom factor of the radio
    GPSZoom = 0.145,

    // Purpose : If the radio is not in a network area, do they got network ?
    // Parameters : Boolean, true or false
    DefaultNetwork = true,

    // Purpose : Do you need the radio in hands to hear things ?
    // Parameters = Boolean, true or false
    OnlyRadioInHand = false,

    // Purpose : Change the height at which the hud render
    // Parameters = Float, 0.4 = 40% of height
    HUDHeight = 0.4,

    // Purpose : When you stop talking in the radio, a sound is played
    // Parameters : 0 for no sound, 1 for classic sound, 2 for modern sound
    EndSound = 1,

    // Purpose : How far the jammer goes
    // Paramaters : A Number
    JammerDist = 1000,

    // Purpose : Price of the jammer
    // Paramaters : A Number. If less than 0, the addon won't make the entity buyable
    JammerPrice = 7500,

    // Purpose : Default groups of the radio
    // Parameters : A table with the same structure as below
    RadioGroups = {
        // Radio Name
        ["First Group"] = {
            // Job Name = true
            ["Civils"] = true,
            ["Police"] = true,
        },

        ["Criminals"] = {
            ["Gangsters"] = true,
            ["Hitman"] = true,

            // You can add colours for the group, this will put this colour instead of blue.
            clr = Color(255, 0, 0),
        },
    },

    // Purpose : Auto-Join groups. The first time you get the radio, if your job is listed in, the radio will autojoin this channel.
    AutoJoin = {
        // Job Name = Radio Name
        ["Gangsters"] = "Criminals",
        ["Hitman"] = "Criminals",
    },

    Key_VoiceMute = KEY_O,
    Key_VoiceHear = KEY_P
}
