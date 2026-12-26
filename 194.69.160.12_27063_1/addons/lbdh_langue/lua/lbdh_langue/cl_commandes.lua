-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/cl_commandes.lua
--[[ LBDH Langue — commandes et messages côté client.

     Console : lbdh_langue_choix en | fr | auto | basculer
     Chat (relayé par sv_langue.lua) : !english, !francais, !langue
     Mot d'accueil : quand l'anglais s'active tout seul (client Garry's Mod
     dans une autre langue que le français), une ligne dans le chat explique
     comment revenir au français. ]]

local M = LBDH_Langue

local function Dire(...)
    chat.AddText(Color(214, 182, 96), "[LBDH] ", Color(235, 235, 235), ...)
end

local function Annoncer()
    if M.Anglais() then
        Dire("Server menus and texts are shown in English. Type !francais for French, or use the Escape menu.")
    else
        Dire("Menus et textes du serveur en français. Tape !english pour l'anglais, ou passe par le menu Échap.")
    end
end

-- 08/11 : la commande ne peut pas porter le nom de la convar « lbdh_langue » (elle ne répondait pas) : c'est
-- lbdh_langue_choix ; les menus appellent LBDH_Langue.Choisir directement.
concommand.Add("lbdh_langue_choix", function(_, _, args)
    local v = string.lower(args[1] or "")
    if not M.Choisir(v) then
        Dire("lbdh_langue_choix en | fr | auto | basculer")
        return
    end
    -- le callback de la convar a déjà recalculé ; on annonce l'état obtenu
    timer.Simple(0, Annoncer)
end, nil, "Langue des menus et textes du serveur : en, fr, auto, basculer")

-- Première entrée en jeu : si l'anglais est venu de gmod_language, le dire.
hook.Add("InitPostEntity", "LBDH_Langue.Accueil", function()
    timer.Simple(8, function()
        if not M.Anglais() then return end
        Dire("Server menus and texts are shown in English. Type !francais for French.")
    end)
end)

