-- oink.industries
-- lua source: addons/lbdh_config/lua/autorun/lbdh_veille_coeur.lua
-- ============================================================
-- Veille sur les bibliothèques du cœur (math, string, table).
--
-- Le 26/09, trois erreurs clientes : « attempt to index global 'math' (a number
-- value) » dans la boussole, et « attempt to call local '_in' » dans math.Clamp.
-- Chez ces joueurs, la table math avait été remplacée par un nombre : tout le
-- Lua client qui s'en sert tombe alors en panne, boussole, HUD et le reste.
--
-- La cause n'est pas chez nous : aucun des 49 paquets de la collection ni le
-- dépôt n'affecte ces globales, et aucun ne remplace lua/includes/extensions/
-- math.lua. Une pile désignait même un fichier retiré du serveur le 18/09, donc
-- une copie périmée restée sur le disque du joueur.
--
-- Faute de pouvoir corriger chez eux, on répare le symptôme : une référence est
-- gardée au chargement, et si une globale n'est plus la bonne on la remet en
-- place. Le serveur est prévenu une fois par minute au plus, pour qu'on sache
-- que ça arrive et chez qui.
-- ============================================================

local SURVEILLEES = { "math", "string", "table" }
local PERIODE = 1
local SILENCE = 60 -- délai minimum entre deux signalements d'un même client

if SERVER then
    -- Fichier partagé posé dans lua/autorun : sans cet appel il ne part jamais
    -- chez les joueurs, et la veille ne tournerait que côté serveur, où elle ne
    -- sert à rien.
    AddCSLuaFile()

    util.AddNetworkString("LBDH_Veille_Coeur")

    net.Receive("LBDH_Veille_Coeur", function(_, ply)
        if not IsValid(ply) then return end

        local nom = net.ReadString()
        local genre = net.ReadString()

        -- Anti-bavardage : un client qui insisterait ne remplira pas le journal.
        if ply.LBDH_Veille_Dernier and CurTime() - ply.LBDH_Veille_Dernier < SILENCE then return end
        ply.LBDH_Veille_Dernier = CurTime()

        local ligne = string.format("[%s] %s (%s) : la globale « %s » était un %s, remise en place",
            os.date("%d/%m %H:%M:%S"), ply:Nick(), ply:SteamID(), nom, genre)

        MsgN("[LBDH veille] " .. ligne)
        file.Append("lbdh_veille_coeur.txt", ligne .. "\n")
    end)

    return
end

-- ------------------------------------------------------------
-- Client
-- ------------------------------------------------------------

-- Référence prise au chargement. Si une globale est déjà abîmée à cet instant,
-- on ne la retient pas : mieux vaut ne rien surveiller que figer une valeur fausse.
local vraies = {}

for _, nom in ipairs(SURVEILLEES) do
    local v = _G[nom]
    if type(v) == "table" then vraies[nom] = v end
end

local prochainSignalement = 0

timer.Create("LBDH_Veille_Coeur", PERIODE, 0, function()
    for nom, vraie in pairs(vraies) do
        local courante = _G[nom]

        if courante ~= vraie then
            local genre = type(courante)

            _G[nom] = vraie

            -- On écrit dans la console du joueur : s'il nous envoie sa console,
            -- la ligne est là, même si le message réseau n'est jamais parti.
            MsgN(string.format("[LBDH veille] la globale « %s » avait été remplacée par un %s. Remise en place.", nom, genre))

            if CurTime() >= prochainSignalement then
                prochainSignalement = CurTime() + SILENCE

                net.Start("LBDH_Veille_Coeur")
                net.WriteString(nom)
                net.WriteString(genre)
                net.SendToServer()
            end
        end
    end
end)

