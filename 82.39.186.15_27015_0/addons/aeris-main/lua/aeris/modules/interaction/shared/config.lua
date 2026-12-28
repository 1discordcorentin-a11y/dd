-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/shared/config.lua
Aeris.Interaction = Aeris.Interaction or {}
Aeris.Interaction.Config = Aeris.Interaction.Config or {}

local CFG = Aeris.Interaction.Config

CFG.MaxDistance = 55
CFG.DistanceMargin = 20
CFG.MaxBodyRadius = 110
CFG.MaxBodyHeight = 200
CFG.MenuWidth = 208
CFG.ButtonHeight = 42
CFG.MenuOffset = Vector(0, 0, 50)

CFG.Colors = {
    Background = Color(30, 30, 30, 220),
    ButtonBackground = Color(40, 40, 40, 200),
    ButtonHover = Color(60, 60, 60, 220),
    Text = Color(255, 255, 255, 255),
    TextHover = Color(255, 255, 255, 255),
    Border = Color(100, 100, 100, 150),
}

CFG.Cuffs = {
    Item = "menottes",
    Weapon = "aeris_menottes",
    Duration = 2,
    BreakDistance = 110,
    RetryDelay = 3,
    MaxTime = 600,
    SpeedMultiplier = 0.6,
    Drag = {
        Distance = 60,
        BreakDistance = 350,
        MaxSpeed = 400,
        Pull = 6,
    },
}

CFG.Interactions = {
    {
        name = "Donner de l'argent",
        icon = Material("aeris/interaction/give_money.png", "noclamp smooth"),
        action = "give_money",
        sizeIcon = {16, 13},
        function_callback = function(targetPlayer)
            Aeris.Modals:CreateModal({
                title = "Donner de l'argent",
                content = "Combien voulez-vous donner à " .. targetPlayer:Nick() .. " ?",
                confirm = "Confirmer",
                callback = function(self, tCallbackData)
                    local amount = tonumber(tCallbackData.entry_value)
                    if not amount then return end
                    net.Start("AerisInteraction:Action")
                    net.WriteEntity(targetPlayer)
                    net.WriteString("give_money")
                    net.WriteUInt(amount, 32)
                    net.SendToServer()
                end,
                type = "textentry",
                placeholder = "Entrez la quantité désirée",
            })

            return true
        end,
        permission = nil,
    },
    {
        name = "Se présenter",
        icon = Material("aeris/interaction/presentation.png", "noclamp smooth"),
        action = "introduce",
        sizeIcon = {21, 10},
        permission = nil,
        condition = function(pPlayer, targetPlayer)
            if not IsValid(pPlayer) or pPlayer:GetCharacterType() ~= "trainer" then return false end
            if not IsValid(targetPlayer) then return false end

            return targetPlayer:GetCharacterType() == "trainer"
        end,
        function_callback = function(targetPlayer)
            net.Start("AerisInteraction:Action")
            net.WriteEntity(targetPlayer)
            net.WriteString("introduce")
            net.SendToServer()
        end,
    },
    {
        name = "Porter le joueur",
        icon = Material("aeris/interaction/carry.png", "noclamp smooth"),
        action = "carry_player",
        sizeIcon = {14, 15},
        function_callback = function(targetPlayer)
            net.Start("AerisInteraction:Action")
            net.WriteEntity(targetPlayer)
            net.WriteString("carry_player")
            net.SendToServer()
        end,
        permission = nil,
        condition = function(pPlayer, targetPlayer)
            return IsValid(pPlayer) and pPlayer:GetCharacterType() == "trainer"
                and IsValid(targetPlayer) and targetPlayer:GetCharacterType() == "trainer"
        end,
    },
    {
        name = "Porter ce Pokémon",
        icon = Material("aeris/interaction/carry.png", "noclamp smooth"),
        action = "carry_pokemon",
        sizeIcon = {14, 15},
        function_callback = function(targetPlayer)
            net.Start("AerisInteraction:Action")
            net.WriteEntity(targetPlayer)
            net.WriteString("carry_pokemon")
            net.SendToServer()
            Aeris.Interaction:CloseMenu()
        end,
        permission = nil,
        condition = function(pPlayer, targetPlayer)
            return pPlayer:GetCharacterType() == "trainer" and Aeris.Portage:IsLiftable(targetPlayer)
        end,
    },
}

CFG.Messages = {
    TooFar = "Vous êtes trop loin pour interagir avec ce joueur !",
    NoPlayer = "Aucun joueur détecté !",
    InteractionSent = "Interaction envoyée !",
}

