-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/shared/20_reseau.lua
--[[ LBDH : messages réseau du parc automobile (lot 9 du plan de migration vers LimuleLib v3, 11/11).

     Un message de la lib par action (A.Net.Message, nom réseau « limule:lbdh_parc.<nom> »), schéma borné, à la
     place des trois messages à opcodes « RCD:LBDH:Parc », « RCD:LBDH:Pieces », « RCD:LBDH:Gestion » et des
     opérations 2, 4 et 6 (sortir, rentrer, rentrer autour) de « RCD:Main:Client ». Client et serveur changent
     ensemble au même changement de carte ; personne d'autre ne lisait ces messages (audit du 10/11).
     Les récepteurs sont posés dans server/ et client/ (A.Net.Receive).

     - Joueur : messages ouverts à tous (public), chaque récepteur revérifie (PNJ ouvert à portée, droit au
       véhicule, existence de l'identifiant). Les petits délais d'avant (0,4 s, 0,5 s, 1 s) restent en plus.
     - Gestion du staff : permission « gestion » (superadmin), vérifiée par la lib avant de lire ; au plus 20 par
       seconde (essai du 29/10 : clics en rafale après un client figé).
     Les noms sont reçus en octets (UTF-8) : str(160) pour 40 caractères, str(192) pour 48 ; le serveur recompte
     les caractères comme avant. ]]

local A = Limule.GetAddon("lbdh_parc")

-- Coupe un texte à n octets sans couper un caractère UTF-8 (envois du serveur, schémas bornés)
function RCD.LBDH_Couper(s, n)
    s = tostring(s or "")
    if #s <= n then return s end
    if not utf8.len(s) then return string.sub(s, 1, n) end
    local fin = 0
    for p, c in utf8.codes(s) do
        local fin2 = p - 1 + #utf8.char(c)
        if fin2 > n then break end
        fin = fin2
    end
    return string.sub(s, 1, fin)
end

--------------------------------------------------------------------------------
-- Parc du joueur
--------------------------------------------------------------------------------
-- Sortir, rentrer un véhicule, rentrer ceux qui sont autour (près du PNJ ouvert ; sv_nets.lua avant le 11/11)
A.Net.Message("sortir", { dir = "toServer", public = true, rate = 4, maxBytes = 16, schema = { id = "u32" } })
A.Net.Message("rentrer", { dir = "toServer", public = true, rate = 4, maxBytes = 16, schema = { id = "u32" } })
A.Net.Message("rentrer_autour", { dir = "toServer", public = true, rate = 2, maxBytes = 8, schema = {} })

-- État des véhicules du PNJ ouvert : demandé à l'ouverture puis toutes les 3 s
A.Net.Message("etat_demander", { dir = "toServer", public = true, rate = 4, maxBytes = 8, schema = {} })
A.Net.Message("etat", { dir = "toClient", schema = {
    plafonds = { "list", { id = "u32", en_jeu = "i8", max = "u8", raison = "str(160)" }, 250 },
    camp = { "list", { id = "u32", n = "u8" }, 255 },
    dehors = { "list", { id = "u32", m = "u16", sante = "u8", proche = "bool" }, 15 },
} })

-- « Me prévenir quand une place se libère », et la réponse quand elle se libère
A.Net.Message("prevenir", { dir = "toServer", public = true, rate = 6, maxBytes = 16, schema = { id = "u32", on = "bool" } })
A.Net.Message("place_libre", { dir = "toClient", schema = { id = "u32", nom = "str(96)" } })

-- Pièces au choix (mode « Équipement ») : choix gardés d'un véhicule, en changer un
A.Net.Message("pieces_demander", { dir = "toServer", public = true, rate = 8, maxBytes = 16, schema = { id = "u32" } })
A.Net.Message("pieces_choisir", { dir = "toServer", public = true, rate = 8, maxBytes = 96,
    schema = { id = "u32", cle = "str(48)", valeur = "u8" } })
A.Net.Message("pieces_etat", { dir = "toClient", schema = {
    id = "u32", choix = { "list", { cle = "str(48)", valeur = "u8" }, 31 },
} })

--------------------------------------------------------------------------------
-- Gestion du staff (!parc)
--------------------------------------------------------------------------------
local G = { dir = "toServer", perm = "gestion", rate = 20 }
local function Gestion(nom, schema, maxBytes)
    local d = { schema = schema, maxBytes = maxBytes or 512 }
    for k, v in pairs(G) do d[k] = v end
    A.Net.Message(nom, d)
end

Gestion("gestion_demander", {})
-- État complet de l'outil : JSON compressé écrit et lu à la main (60 000 octets au plus, comme avant)
A.Net.Message("gestion_etat", { dir = "toClient" })

Gestion("groupe_enregistrer", { id = "u32", nom = "str(160)", tous = "bool", postes = { "list", "str(255)", 120 } }, 32768)
Gestion("vehicule_ajouter", { groupe = "u32", classe = "str(96)", nom = "str(192)" })
-- escouades : types d'escouade qui peuvent le sortir à la place du poste (vide = règle du poste ; 11/11)
Gestion("vehicule_modifier", { id = "u32", nom = "str(192)", groupe = "u32", skin = "u8",
    escouades = { "list", "str(32)", 24 } }, 1536)
Gestion("vehicule_retirer", { id = "u32" })
Gestion("parc_enregistrer", { id = "u32", nom = "str(192)", modele = "str(255)", groupes = { "list", "u32", 200 } }, 2048)
Gestion("parc_supprimer", { id = "u32" })
Gestion("parc_poser", { pos = "vec", lacet = "f32" })
Gestion("plateformes", { id = "u32", liste = { "list", { pos = "vec", lacet = "f32" }, 32 } }, 1024)
Gestion("parc_aller", { id = "u32" })
Gestion("liste_unique", { id = "u32" })
Gestion("pnj_deplacer", { id = "u32", pos = "vec", lacet = "f32" })

