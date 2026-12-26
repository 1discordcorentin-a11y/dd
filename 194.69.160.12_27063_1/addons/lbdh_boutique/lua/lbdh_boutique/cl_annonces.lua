-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/cl_annonces.lua
--[[ LBDH Boutique — annonce publique des achats de grade (client).
     Une ligne dans le chat de tout le monde :
         [BOUTIQUE] Pseudo soutient le serveur avec le grade PREMIUM pour 1 mois. Merci !
     Couleurs : doré de LimuleLib pour l'étiquette, couleur du badge du TAB pour le grade. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}

local CFG = LBDH_BOUTIQUE.Config

local OR     = Color(210, 160, 50)
local BLANC  = Color(239, 232, 216)
local GRIS   = Color(200, 195, 182)

-- echat lit les balises <...> et les :emoji: dans le texte : un pseudo doit
-- s'afficher tel quel, jamais être interprété.
local function Brut(s)
    s = tostring(s or "")
    if echat and echat.EscapeParsed then
        local ok, r = pcall(echat.EscapeParsed, echat, s)
        if ok and isstring(r) then return r end
    end
    return s
end

net.Receive("LBDH_Boutique_Annonce", function()
    local nom  = net.ReadString()
    local pack = CFG.AnnoncePacks[net.ReadString()]
    if not pack then return end

    chat.AddText(
        OR, "[BOUTIQUE] ",
        BLANC, Brut(nom),
        GRIS, " soutient le serveur avec le grade ",
        pack.col, pack.grade,
        GRIS, " pour " .. pack.duree .. ". Merci !"
    )
end)

