-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-anim.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris Animation")

local function checkAnim(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    if not ply:IsAnimCharacter() then
        ply:sam_send_message("Commande réservée au personnage d'animation.")
        return false
    end

    return true
end

local function numberArg(sHint, iMax)
    return {
        hint = sHint,
        min = 1,
        max = iMax,
        round = true
    }
end

local function newAnimCommand(sName, sHelp, tArgs, fnExecute)
    local cmd = command.new(sName):SetPermission(sName, "user")

    for _, tArg in ipairs(tArgs) do
        cmd:AddArg(tArg[1], tArg[2])
    end

    cmd:Help(sHelp)
        :OnExecute(function(ply, ...)
            if not checkAnim(ply) then return end

            local sError = fnExecute(ply, ...)
            ply:sam_send_message(sError or "Fait.")
        end)
    :End()
end

newAnimCommand("animlevel", "Ajoute des niveaux à votre personnage d'animation.", {
    {"number", numberArg("niveaux", 100)}
}, function(ply, iAmount)
    if not Aeris.Leveling:AddLevel(ply, iAmount) then return "Impossible d'ajouter des niveaux." end
end)

newAnimCommand("animpokemonlevel", "Ajoute des niveaux Pokémon à votre personnage d'animation.", {
    {"number", numberArg("niveaux", 100)}
}, function(ply, iAmount)
    if not Aeris.Leveling:AddPokemonLevel(ply, iAmount, "admin") then return "Impossible d'ajouter des niveaux." end
end)

newAnimCommand("animsp", "Ajoute des points de compétence à votre personnage d'animation.", {
    {"number", numberArg("points", 1000)}
}, function(ply, iAmount)
    if not Aeris.Leveling:AddSkillPoints(ply, iAmount) then return "Impossible d'ajouter des points." end
end)

newAnimCommand("animitem", "Donne un item à votre personnage d'animation.", {
    {"text", {
        hint = "classname",
        check = function(sInput)
            return Aeris.Items and Aeris.Items[sInput] ~= nil
        end
    }},
    {"number", {
        hint = "count",
        optional = true,
        default = 1,
        min = 1,
        max = 10000,
        round = true
    }}
}, function(ply, sClass, iCount)
    if not Aeris.Inventory:AddItem(ply, sClass, iCount or 1) then return "Impossible d'ajouter l'item." end
end)

newAnimCommand("animmoney", "Donne de l'argent à votre personnage d'animation.", {
    {"number", numberArg("montant", 100000000)}
}, function(ply, iAmount)
    ply:addMoney(iAmount)
end)

newAnimCommand("animpoke", "Change le Pokémon de votre personnage d'animation.", {
    {"text", {
        hint = "pokemon_id",
        check = function(sInput)
            return Aeris.Config and Aeris.Config.Pokemons and Aeris.Config.Pokemons[sInput] ~= nil
        end
    }}
}, function(ply, sPokemonId)
    if not Aeris.PC.PlayerHasUnlockedPokemon(ply, sPokemonId) then
        local bUnlocked, sErr = Aeris.PC:UnlockPokemon(ply, sPokemonId, true)
        if not bUnlocked then return "Impossible de débloquer (" .. tostring(sErr) .. ")." end
    end

    local bOk, sErr = Aeris.PC:ChangePokemon(ply, sPokemonId)
    if not bOk then return "Impossible de changer (" .. tostring(sErr) .. ")." end
end)

