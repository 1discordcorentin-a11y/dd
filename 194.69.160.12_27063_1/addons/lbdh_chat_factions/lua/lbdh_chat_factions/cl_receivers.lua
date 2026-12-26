-- oink.industries
-- lua source: addons/lbdh_chat_factions/lua/lbdh_chat_factions/cl_receivers.lua
-- lbdh_chat_factions / cl_receivers.lua
-- Indicateur "qui peut t'entendre" quand on tape /all, /us ou /staff.

local FC = LBDH_ChatFactions

local function RegisterReceivers()
    if not DarkRP or not DarkRP.addChatReceiver then return end

    for _, channel in ipairs(FC.Channels) do
        DarkRP.addChatReceiver("/" .. channel.cmd, channel.listener, function(listener)
            -- nil = on masque l'indicateur (le joueur n'a pas acces au canal)
            if not FC.CanSpeak(LocalPlayer(), channel) then return nil end
            return FC.CanHear(listener, channel)
        end)
    end
end

-- echat remplace DarkRP.addChatReceiver quand son module ChatListeners s'active
-- (apres le chargement des autorun). OnDarkRPReady enregistre a la fin du
-- chargement DarkRP puis a nouveau une seconde apres InitPostEntity : le second
-- passage ecrase l'entree posee dans le DarkRP.addChatReceiver d'echat.
FC.OnDarkRPReady("Receivers", RegisterReceivers)

