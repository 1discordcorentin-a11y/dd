-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/client/team.lua
Aeris.PokemonCatch.ClientTeams = Aeris.PokemonCatch.ClientTeams or {}
Aeris.PokemonCatch.ActiveCharacterSlot = Aeris.PokemonCatch.ActiveCharacterSlot or 0

net.Receive("Aeris.PokemonCatch:SyncTeam", function()
    Aeris.PokemonCatch.ActiveCharacterSlot = net.ReadUInt(3)
    local iMaxCharacterSlots = net.ReadUInt(3)

    Aeris.PokemonCatch.ClientTeams = {}

    for iTrainerSlot = 1, iMaxCharacterSlots do
        local tTeam = {}

        for iTeamSlot = 1, Aeris.PokemonCatch:GetTeamMaxSlots() do
            if net.ReadBool() then
                local tEntry = {
                    pokemon_steamid = net.ReadString(),
                    pokemon_slot = net.ReadUInt(3),
                    character_id = net.ReadString(),
                }
                local sHeldItem = net.ReadString()
                tEntry.held_item = sHeldItem ~= "" and sHeldItem or nil
                tEntry.surnom = net.ReadString()

                tTeam[iTeamSlot] = tEntry
            end
        end

        Aeris.PokemonCatch.ClientTeams[iTrainerSlot] = tTeam
    end
end)

net.Receive("Aeris.PokemonCatch:MyTrainer", function()
    if not net.ReadBool() then
        Aeris.PokemonCatch.MyTrainer = false
        return
    end

    Aeris.PokemonCatch.MyTrainer = {
        name = net.ReadString(),
        online = net.ReadBool(),
    }
end)

function Aeris.PokemonCatch:RequestMyTrainer()
    net.Start("Aeris.PokemonCatch:MyTrainer")
    net.SendToServer()
end

function Aeris.PokemonCatch:RequestLeaveTrainer()
    net.Start("Aeris.PokemonCatch:LeaveTrainer")
    net.SendToServer()
end

function Aeris.PokemonCatch:RequestDismissPokemon(iTeamSlot, tEntry)
    net.Start("Aeris.PokemonCatch:DismissPokemon")
        net.WriteUInt(iTeamSlot, 3)
        net.WriteString(tEntry.pokemon_steamid)
        net.WriteUInt(tEntry.pokemon_slot, 3)
    net.SendToServer()
end

function Aeris.PokemonCatch:GetClientTeam(iTrainerSlot)
    iTrainerSlot = math.floor(tonumber(iTrainerSlot) or 0)
    if iTrainerSlot < 1 then return {} end

    return self.ClientTeams[iTrainerSlot] or {}
end

function Aeris.PokemonCatch:GetLocalTrainerCharacterSlot()
    local pLocal = LocalPlayer()
    if IsValid(pLocal) then
        local iSlot = pLocal:GetCharacterSlot()
        if iSlot and iSlot > 0 then return iSlot end
    end

    local iSlot = self.ActiveCharacterSlot
    if iSlot and iSlot > 0 then return iSlot end
end

function Aeris.PokemonCatch:GetLocalTrainerTeam()
    local iSlot = self:GetLocalTrainerCharacterSlot()
    if not iSlot then return {} end

    return self:GetClientTeam(iSlot)
end

function Aeris.PokemonCatch:GetLocalTrainerTeamEntry(iTeamSlot)
    iTeamSlot = math.floor(tonumber(iTeamSlot) or 0)
    if iTeamSlot < 1 then return end

    return self:GetLocalTrainerTeam()[iTeamSlot]
end

