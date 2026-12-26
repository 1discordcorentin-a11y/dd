-- oink.industries
-- lua source: addons/lbdh_extras/lua/lbdh_extras/cl_extras.lua
--[[
    LBDH - Extras : CLIENT (donnees)
    - recoit les titres de tous les joueurs (pour le tab) et ma propre fiche
]]

local C = LBDH_Extras.Config

LBDH_Extras.Titres = LBDH_Extras.Titres or {} -- [sid64] = "titre"
LBDH_Extras.Self = LBDH_Extras.Self or {
    owned = { titre = false, tenue = false },
    titre = "", tenue = false, tenueDispo = false,
}

--------------------------------------------------------------------------------
--                                 SYNCHRO                                     --
--------------------------------------------------------------------------------
net.Receive("lbdh_extras_titres", function()
    local n = net.ReadUInt(16)
    local t = {}
    for _ = 1, n do
        local sid = net.ReadString()
        t[sid] = net.ReadString()
    end
    LBDH_Extras.Titres = t
    hook.Run("lbdh_extras_changed")
end)

net.Receive("lbdh_extras_self", function()
    local s = LBDH_Extras.Self
    s.owned.titre  = net.ReadBool()
    s.owned.tenue  = net.ReadBool()
    s.titre        = net.ReadString()
    s.tenue        = net.ReadBool()
    s.tenueDispo   = net.ReadBool()
    hook.Run("lbdh_extras_self_changed")
end)

net.Receive("lbdh_extras_open", function()
    if LBDH_Extras.OpenMenu then LBDH_Extras.OpenMenu() end
end)

-- Le serveur n'envoie rien avant que le client soit pret.
hook.Add("InitPostEntity", "lbdh_extras_ready", function()
    timer.Simple(2, function()
        net.Start("lbdh_extras_ready")
        net.SendToServer()
    end)
end)

-- Rechargement a chaud du fichier : on redemande la synchro.
if LocalPlayer and IsValid(LocalPlayer()) then
    timer.Simple(1, function()
        net.Start("lbdh_extras_ready")
        net.SendToServer()
    end)
end

--------------------------------------------------------------------------------
--                                   API                                       --
--------------------------------------------------------------------------------
function LBDH_Extras.GetTitre(ply)
    if not IsValid(ply) then return nil end
    local sid = ply:SteamID64()
    if not sid then return nil end
    local t = LBDH_Extras.Titres[sid]
    if t and t ~= "" then return t end
    return nil
end

-- Texte affiche dans le tab : "· dit le Renard"
function LBDH_Extras.TitreTab(ply)
    local t = LBDH_Extras.GetTitre(ply)
    if not t then return nil end
    return C.TitreSep .. " " .. t
end

function LBDH_Extras.SendChoice(action, value)
    net.Start("lbdh_extras_set")
        net.WriteString(action)
        net.WriteString(tostring(value))
    net.SendToServer()
end

