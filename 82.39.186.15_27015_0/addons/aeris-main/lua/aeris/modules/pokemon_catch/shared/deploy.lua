-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/shared/deploy.lua
Aeris.PokemonCatch = Aeris.PokemonCatch or {}

function Aeris.PokemonCatch:IsPokemonInBall(pPokemon)
    return IsValid(pPokemon) and pPokemon:GetNWBool("AerisInPokeball", false)
end

function Aeris.PokemonCatch:IsPokemonFainted(pPokemon)
    return IsValid(pPokemon) and pPokemon:GetNWBool("AerisFainted", false)
end

function Aeris.PokemonCatch:IsPokemonFainting(pPokemon)
    return IsValid(pPokemon) and pPokemon:GetNWBool("AerisFainting", false)
end

function Aeris.PokemonCatch:IsPokemonCapturing(pPokemon)
    return IsValid(pPokemon) and pPokemon:GetNWBool("AerisCapturing", false)
end

function Aeris.PokemonCatch:GetCaptureChance(flRate, pTarget)
    if not flRate or flRate <= 0 then flRate = self.Config.DefaultCaptureRate end

    local flHealth = math.Clamp(pTarget:Health() / math.max(pTarget:GetMaxHealth(), 1), 0, 1)

    return math.Clamp(flRate + self.Config.CaptureLowHealthBonus * (1 - flHealth), 0, 1)
end

function Aeris.PokemonCatch:GetCaptureStateReason(pTarget)
    if self:IsPokemonCapturing(pTarget) then return "Une capture est déjà en cours." end
    if self:IsPokemonInBall(pTarget) then return "Ce Pokémon est dans sa Ball." end
    if self:IsPokemonFainting(pTarget) or self:IsPokemonFainted(pTarget) then return "Ce Pokémon est K.O." end
    if Aeris.Fight.IsStaffOnDuty(pTarget) then return "Ce joueur est un staff en service." end
    if pTarget:InPVP() then return "Ce Pokémon est en combat." end
end

function Aeris.PokemonCatch:GetPokemonBallTrainer(pPokemon)
    if not IsValid(pPokemon) then return end

    local pTrainer = pPokemon:GetNWEntity("AerisPokeballTrainer")
    return IsValid(pTrainer) and pTrainer or nil
end

hook.Add("SetupMove", "Aeris.PokemonCatch:BlockBallMovement", function(pPlayer, mv, cmd)
    if not IsValid(pPlayer) then return end
    if not Aeris.PokemonCatch:IsPokemonInBall(pPlayer)
        and not Aeris.PokemonCatch:IsPokemonFainting(pPlayer)
        and not Aeris.PokemonCatch:IsPokemonCapturing(pPlayer)
    then
        return
    end

    cmd:ClearButtons()
    cmd:ClearMovement()
    mv:SetVelocity(vector_origin)
end)

