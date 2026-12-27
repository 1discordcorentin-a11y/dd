-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/shared.lua
-- Jailbreak started under the folder name "darkrp": the server browser groups servers by that name.
-- There is no game code here, everything lives in gamemodes/jailbreak. To go back: +gamemode jailbreak.

-- Addons must keep behaving as on "jailbreak". ArcCW, for one, gives no spare ammo with a new gun and adds a
-- "drop" button typing "/drop" in the chat when the gamemode is called darkrp. The browser does not use this function.
function engine.ActiveGamemode() return "jailbreak" end

DeriveGamemode("jailbreak")

GM.Name = "Jailbreak"

-- Lua refresh: gamemode.Register updates the jailbreak table only, and this gamemode holds copies of its functions
function GM:OnReloaded()
    local base = self.BaseClass
    if not base or base.FolderName ~= "jailbreak" then return end
    for name, value in pairs(base) do
        if isfunction(value) and name ~= "OnReloaded" then self[name] = value end
    end
end

