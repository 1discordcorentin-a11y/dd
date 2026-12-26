-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_etat.lua
--[[ LBDH Accueil — état du joueur côté client. CLIENT.

     A.Etat = { recu, nouveau, vu, fini, masquee, etapes, conseils } : copie de
     ce que le serveur a enregistré. Chaque réception lance le hook
     « LBDH_Accueil_Etat » (nouvel état, ancien état) : les écouteurs ne
     doivent RIEN renvoyer (hook.Call s'arrête à la 1re valeur renvoyée). ]]

local A = LBDH_Accueil

A.Etat = A.Etat or { recu = false, nouveau = false, vu = false, fini = false, masquee = false, etapes = 0, conseils = 0 }

net.Receive(A.NET.ETAT, function()
    local avant = A.Etat
    local e = A.LireEtat()
    e.recu = true
    A.Etat = e
    hook.Run("LBDH_Accueil_Etat", e, avant)
end)

net.Receive(A.NET.OUVRIR, function()
    local page = net.ReadUInt(4)
    if A.OuvrirGuide then A.OuvrirGuide(page) end
end)

--[[---------------------------------------------------------------------------
    « Prêt » : le serveur n'envoie l'état qu'une fois le client chargé
    (un net envoyé pendant PlayerInitialSpawn peut arriver avant que
    LocalPlayer() existe). Relance au rechargement à chaud.
-----------------------------------------------------------------------------]]

local function Pret()
    if not IsValid(LocalPlayer()) then return end
    net.Start(A.NET.PRET)
    net.SendToServer()
end
A.Pret = Pret

hook.Add("InitPostEntity", "LBDH_Accueil_Pret", function()
    timer.Simple(2, Pret)
end)

if IsValid(LocalPlayer()) then
    timer.Simple(1, Pret)
end

--[[---------------------------------------------------------------------------
    Envoi d'une action au serveur (voir A.ACTION dans sh_core)
-----------------------------------------------------------------------------]]

function A.Action(action, arg)
    net.Start(A.NET.ACTION)
    net.WriteUInt(action, 4)
    net.WriteUInt(arg or 0, 8)
    net.SendToServer()
end

--[[---------------------------------------------------------------------------
    Questions que se posent tous les écrans
-----------------------------------------------------------------------------]]

function A.Actif()
    return A.Cfg().Actif ~= false
end

-- Le joueur local suit le guide (nouveau, guide en marche, pas terminé).
function A.Guide()
    local e = A.Etat
    return A.Actif() and e.recu and e.nouveau and not e.fini
end

function A.EtapeFaite(id)
    local etape = A.ETAPE[id]
    return etape ~= nil and A.Fait(A.Etat.etapes, etape.bit)
end

-- Première étape pas encore faite (nil si tout est fait).
function A.EtapeCourante()
    for _, e in ipairs(A.ETAPES) do
        if not A.Fait(A.Etat.etapes, e.bit) then return e end
    end
    return nil
end

function A.NombreFaites()
    local n = 0
    for _, e in ipairs(A.ETAPES) do
        if A.Fait(A.Etat.etapes, e.bit) then n = n + 1 end
    end
    return n
end

function A.ConseilVu(id)
    local c = A.CONSEIL[id]
    return c == nil or A.Fait(A.Etat.conseils, c.bit)
end

-- Marque un conseil comme vu tout de suite (sans attendre le serveur), puis le dit au serveur.
function A.MarquerConseil(id)
    local c = A.CONSEIL[id]
    if not c or A.Fait(A.Etat.conseils, c.bit) then return end
    A.Etat.conseils = A.Ajouter(A.Etat.conseils, c.bit)
    A.Action(A.ACTION.CONSEIL_VU, c.index)
end

-- Un menu plein écran ou la souris est-il déjà pris ? (pour ne rien ouvrir par-dessus)
function A.EcranOccupe()
    if vgui.CursorVisible() then return true end
    if gui.IsGameUIVisible() then return true end
    if LBDH and LBDH.F4 and LBDH.F4.IsOpen and LBDH.F4.IsOpen() then return true end
    return false
end

