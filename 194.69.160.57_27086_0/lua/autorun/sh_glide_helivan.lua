-- oink.industries
-- lua source: lua/autorun/sh_glide_helivan.lua
if CLIENT then
    list.Set( "GlideCategories", "helivan", {
        name = "Heli-van",
        icon = "glide/icons/helicopter.png"
    } )
end

hook.Add( "InitPostEntity", "helivan.GlideCheck", function()
    if Glide then
        if SERVER then
            local whitelist = Glide.LOCKON_WHITELIST

            whitelist["glide_stuff_man"] = true
        end

        return
    end

    timer.Simple( 5, function()

        local BASE_ADDON_NAME = "Glide // Styled's Vehicle Base"
        local SUB_ADDON_NAME = "Glide // Heli-van"

        local colorHighlight = Color( 255, 0, 0 )
        local colorText = Color( 255, 200, 200 )

        local function Print( ... )
            if SERVER then MsgC( ..., "\n" ) end
            if CLIENT then chat.AddText( ... ) end
        end

        Print(
            colorHighlight, SUB_ADDON_NAME,
            colorText, " is installed, but ",
            colorHighlight, BASE_ADDON_NAME,
            colorText, " is missing! Please install the base addon."
        )

    end )
end )

