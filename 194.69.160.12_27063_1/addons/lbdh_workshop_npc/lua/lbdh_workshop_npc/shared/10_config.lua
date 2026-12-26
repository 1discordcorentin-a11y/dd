-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/lbdh_workshop_npc/shared/10_config.lua
--[[ PNJ d'accueil : les quatre PNJ, la configuration (menu LimuleLib > PNJ d'accueil > Configuration) et les
     messages réseau. Tout ce qu'un admin peut vouloir changer sans déployer de Lua est dans A.Config : les trois
     adresses, le délai entre deux appuis, la portée, les distances de l'étiquette.

     Messages : le serveur ne fait que dire au client quoi ouvrir. Rien ne monte du client vers le serveur.
     Leurs noms ont changé avec le passage à A.Net.Message (avant : LBDH_OpenWorkshop, LBDH_OpenDiscord,
     LBDH_OpenReglement) ; aucun autre addon ne les utilisait. ]]

local A = Limule.GetAddon("lbdh_workshop_npc")

LBDH_PNJ = LBDH_PNJ or {}
local P = LBDH_PNJ
P.Cfg = P.Cfg or {}

--[[ Les quatre PNJ, par genre (ENT.Genre de chaque entité).
     couleur : nom dans UI.Colors, lu au dessin (or = Workshop, bleu = Discord, rouge = Règlement, vert = Spécialités).
     lien : champ de la configuration qui porte l'adresse ; sans lien, le PNJ ouvre un menu (Spécialités).
     Titre et action : textes pnj.<genre>.titre et pnj.<genre>.action (shared/00_lang.lua). ]]
P.Genres = {
    workshop    = { classe = "lbdh_workshop_npc",    icone = "steam-logo",     couleur = "AccentText", lien = "LienWorkshop" },
    discord     = { classe = "lbdh_discord_npc",     icone = "discord-logo",   couleur = "Info",       lien = "LienDiscord" },
    reglement   = { classe = "lbdh_reglement_npc",   icone = "book-open-text", couleur = "Bad",        lien = "LienReglement" },
    specialites = { classe = "lbdh_specialites_npc", icone = "medal-military", couleur = "Ok" },
}
P.Ordre = { "workshop", "discord", "reglement", "specialites" }

--[[ Texte vu par le joueur, dans la langue qu'il a choisie pour LBDH (lbdh_langue : auto, fr ou en) et non dans
     celle de son jeu : le PNJ parle la même langue que les autres menus du serveur. Le texte part déjà traduit au
     dessin, en entier (un libellé découpé au dessin, « [E] Rejoindre », n'était plus reconnu par lbdh_langue).
     Sans lbdh_langue : la langue de la lib. ]]
function P.T(cle, vars)
    local M = LBDH_Langue
    return A.L(cle, vars, M and M.Code and M.Code() or nil)
end

-- Une adresse que le jeu peut ouvrir : https seulement.
function P.LienValide(url)
    return isstring(url) and string.match(url, "^https://[%w%-]+%.[%w%-%.]+") ~= nil
end

-- Adresse réglée pour ce genre de PNJ, ou nil (genre inconnu, PNJ sans lien, adresse invalide).
function P.Lien(genre)
    local def = P.Genres[genre]
    local url = def and def.lien and P.Cfg[def.lien]
    if P.LienValide(url) then return url end
    return nil
end

--------------------------------------------------------------------------------
-- Configuration. Valeurs recopiées dans LBDH_PNJ.Cfg (côté client : les champs « client » seulement).
--------------------------------------------------------------------------------
local function adresse(v)
    if not P.LienValide(v) then return A.Error("url") end
end

A.Config({
    name = "lbdh_workshop_npc.nom",
    perm = "lbdh_workshop_npc.config",
    bind = P.Cfg,
    fields = {
        { key = "LienWorkshop", type = "string", max = 300, client = true, validate = adresse,
          default = "https://steamcommunity.com/sharedfiles/filedetails/?id=3744631576",
          name = "lbdh_workshop_npc.cfg.lien_workshop", desc = "lbdh_workshop_npc.cfg.lien_workshop_desc",
          category = "lbdh_workshop_npc.cfg.cat_liens" },
        { key = "LienDiscord", type = "string", max = 300, client = true, validate = adresse,
          default = "https://discord.com/invite/cdVQXRgfG2",
          name = "lbdh_workshop_npc.cfg.lien_discord", desc = "lbdh_workshop_npc.cfg.lien_discord_desc",
          category = "lbdh_workshop_npc.cfg.cat_liens" },
        { key = "LienReglement", type = "string", max = 300, client = true, validate = adresse,
          default = "https://docs.google.com/document/d/1hDsvGtCaJf7BfEkOjXFGk7kxmhYSXqTWygHtqaWUAf0/edit?usp=sharing",
          name = "lbdh_workshop_npc.cfg.lien_reglement", desc = "lbdh_workshop_npc.cfg.lien_reglement_desc",
          category = "lbdh_workshop_npc.cfg.cat_liens" },

        -- serveur seulement
        { key = "Delai", type = "float", default = 1, min = 0.5, max = 10, step = 0.5, decimals = 1,
          name = "lbdh_workshop_npc.cfg.delai", desc = "lbdh_workshop_npc.cfg.delai_desc",
          category = "lbdh_workshop_npc.cfg.cat_usage" },
        -- le jeu ne laisse utiliser qu'à 80 unités environ : marge large pour la boîte du PNJ
        { key = "Portee", type = "int", default = 250, min = 100, max = 1000,
          name = "lbdh_workshop_npc.cfg.portee", desc = "lbdh_workshop_npc.cfg.portee_desc",
          category = "lbdh_workshop_npc.cfg.cat_usage" },

        { key = "DistPleine", type = "int", default = 300, min = 50, max = 3000, client = true,
          name = "lbdh_workshop_npc.cfg.dist_pleine", desc = "lbdh_workshop_npc.cfg.dist_pleine_desc",
          category = "lbdh_workshop_npc.cfg.cat_etiquette" },
        { key = "DistMax", type = "int", default = 1000, min = 100, max = 5000, client = true,
          name = "lbdh_workshop_npc.cfg.dist_max", desc = "lbdh_workshop_npc.cfg.dist_max_desc",
          category = "lbdh_workshop_npc.cfg.cat_etiquette",
          validate = function(v, tout)
              if v <= (tonumber(tout and tout.DistPleine) or 0) then return A.Error("dist") end
          end },
    },
})

-- Après A.Config, qui déclare la permission avec une description en anglais : la nôtre la remplace.
A.Perm.Register("config", { min = "superadmin", desc = "lbdh_workshop_npc.perm.config" })

--------------------------------------------------------------------------------
-- Messages réseau, tous du serveur vers le client. Reçus dans client/10_etiquette.lua et client/20_discord.lua.
--------------------------------------------------------------------------------
-- Ouvre l'adresse d'un PNJ (l'adresse est lue chez le client, dans sa copie de la configuration).
A.Net.Message("lien", { dir = "toClient", schema = { genre = "str(16)" } })
-- Ouvre la fenêtre du lien Discord à copier (commande !liendiscord).
A.Net.Message("discord", { dir = "toClient", schema = {} })
-- Avertissement : cle = texte avis.<cle>, traduit chez le joueur.
A.Net.Message("avis", { dir = "toClient", schema = { cle = "str(24)" } })

