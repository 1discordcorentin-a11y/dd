-- oink.industries
-- lua source: addons/azlink/lua/autorun/azlink_autorun.lua
if SERVER then
    -- Ne pas réinitialiser la configuration ou les délais lors d'une seconde inclusion.
    if AzLink and AzLink.LPChargementTermine then return end
    include( "azlink/azlink.lua" )
    include( "azlink/logger/logger.lua" )
    include( "azlink/fetcher.lua" )
    include( "azlink/http/http_client.lua" )
    include( "azlink/http/promise.lua" )
    include( "azlink/commands/azlink_command.lua" )
    AzLink.LPChargementTermine = true
end

