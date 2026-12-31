-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/sh_base.lua
--[[-------------------------------------------------------------------------
    lp_telephone : fonctions communes (partagées)
---------------------------------------------------------------------------]]
local cfg = LPTel.Config

-- Actions client → serveur (net « LPTel.Action », UInt 8)
LPTel.OP = {
    SORTIR = 1, RANGER = 2, DEVERROUILLER = 3, VERROUILLER = 4, ACTIF = 5,
    CONTACTS = 10, CONTACT_SAUVER = 11, CONTACT_SUPPRIMER = 12,
    CONVERSATIONS = 20, CONVERSATION = 21, ENVOYER = 22,
    REGLAGE = 30, CODE = 31,
    POSER = 40,
    BANQUE = 50, PREPARER_VIREMENT = 51, VIRER = 52, BENEFICIAIRES = 53,
    APPELER = 60, DECROCHER = 61, RACCROCHER = 62, APPEL_OPTION = 63, APPELS = 64, DISPO_SERVICE = 65, APPEL_POSITION = 66,
    URGENCE = 70, URGENCE_MESSAGE = 71, URGENCES = 72,
    ANNONCES = 80, ANNONCE_PUBLIER = 81, ANNONCE_SUPPRIMER = 82,
    POSITION = 90, PARTAGER = 91,
    PHOTOS = 100, PHOTO_PUBLIER = 101, PHOTO_IMAGE = 102, PHOTO_AIMER = 103, PHOTO_SUPPRIMER = 104,
    PHOTO_PROFIL = 105, PHOTO_PROFIL_SAUVER = 106, PHOTO_RECHERCHE = 107, PHOTO_SUIVRE = 108,
    PHOTO_COMMENTAIRES = 109, PHOTO_COMMENTER = 110, PHOTO_COMMENTAIRE_SUPPRIMER = 111,
}
LPTel.Photos = {
    Largeur = 512, Hauteur = 512, Octets = 48000, Legende = 160, Page = 6, Conservation = 100,
    Pseudo = 20, Bio = 140, Commentaire = 200, Stories = 16, StoriesParCompte = 5, DureeStory = 86400,
}
-- Signalements d'urgence : états, motifs de clôture, actions de la centrale (net « LPTel.Centrale », UInt 3)
LPTel.URG = { ENVOYE = 1, PRIS = 2, SUR_PLACE = 3, CLOS = 4 }
LPTel.MOTIF = { [1] = "Traité", [2] = "Fausse alerte", [3] = "Sans suite" }
LPTel.CENTRALE = { LISTE = 0, PRENDRE = 1, ASSIGNER = 2, MESSAGE = 3, CLORE = 4, ATTRIBUER = 5 } -- ATTRIBUER : à une patrouille (police)

-- Position partagée dans un message : « @pos:x,y,z » (créé par le serveur seulement, jamais tapé par un joueur)
function LPTel.LirePosition(texte)
    local x, y, z = string.match(tostring(texte or ""), "^@pos:(%-?%d+),(%-?%d+),(%-?%d+)$")
    if not x then return nil end
    return Vector(tonumber(x), tonumber(y), tonumber(z))
end

-- service d'urgence (table de config) par id
function LPTel.ServiceUrgence(id)
    for i, s in ipairs(LPTel.Config.Urgences.Services) do
        if s.id == id then return s, i end
    end
end

-- service que ce joueur reçoit en ce moment (agent de police en service, sapeur-pompier…) ou nil
-- memeMort : vrai = seul le métier compte (un intervenant mort garde ses signalements le temps de réapparaître)
function LPTel.ServiceDe(ply, memeMort)
    if not IsValid(ply) or not ply:IsPlayer() or (not memeMort and not ply:Alive()) then return nil end
    if LPPolice and LPPolice.InfoMetier and LPPolice.InfoMetier(ply) ~= nil then return "police" end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    local cat = job and job.category
    if cat then
        for _, s in ipairs(LPTel.Config.Urgences.Services) do
            for _, c in ipairs(s.categories or {}) do if c == cat then return s.id end end
        end
    end
end
-- Réglages (action REGLAGE : clé UInt 4, valeur UInt 8)
LPTel.REG = { SILENCIEUX = 1, VIBREUR = 2, NE_PAS_DERANGER = 3, FOND = 4, COQUE = 5, SONNERIE = 6 }
local sonnerieClassique = { nom = "Liberty classique", son = cfg.Sons.Sonnerie }
function LPTel.Sonnerie(id) return cfg.Sonneries[id] or sonnerieClassique end
-- Événements serveur → client (net « LPTel.Evt », UInt 4)
LPTel.EVT = { MESSAGE = 1, INFO = 2, FERMER = 3, BANQUE = 4, APPEL = 5, NUMERO = 6, ANNONCE = 7, APPEL_POSITION = 8 }
-- État d'un appel vu par un joueur (événement APPEL)
LPTel.APPEL = { FIN = 0, SORTANT = 1, ENTRANT = 2, ACTIF = 3 }
-- Option d'appel (APPEL_OPTION : clé UInt 2)
LPTel.OPTION = { MUET = 1, HAUT_PARLEUR = 2 }
-- États d'un téléphone (base)
LPTel.ETAT = { PORTE = 1, SOL = 2, SAISI = 3, INACTIF = 4 }

-- « 06 12 34 56 78 » / « 0612345678 » → « 0612345678 » ou nil
-- 1.6.0 : contacts « système » ajoutés par d'autres addons (ex. lp_bijouterie : « Receleur de bijoux »).
-- Présents dans le répertoire de TOUS les téléphones, en lecture seule (id négatif). À appeler des deux côtés.
LPTel.ContactsSysteme = LPTel.ContactsSysteme or {}
function LPTel.AjouterContactSysteme(numero, nom)
    for _, c in ipairs(LPTel.ContactsSysteme) do if c.numero == numero then c.nom = nom return end end
    LPTel.ContactsSysteme[#LPTel.ContactsSysteme + 1] = { id = -(#LPTel.ContactsSysteme + 1), numero = numero, nom = nom, sys = true }
end
function LPTel.ContactSysteme(numero)
    for _, c in ipairs(LPTel.ContactsSysteme) do if c.numero == numero then return c end end
end

function LPTel.Normaliser(n)
    n = string.gsub(tostring(n or ""), "[%s%.%-]", "")
    if #n ~= 10 or not string.match(n, "^0[1-9]%d%d%d%d%d%d%d%d$") then return nil end
    return n
end

-- Le préfixe ne concerne que les appels, jamais les contacts ou les SMS.
LPTel.PrefixeMasque = "#31#"
function LPTel.ServiceParNumero(numero)
    for _, s in ipairs(cfg.Urgences.Services) do
        if s.numero == numero then return s end
    end
end

function LPTel.LireComposition(saisie)
    saisie = tostring(saisie or "")
    local prefixe = LPTel.PrefixeMasque
    local masque = string.sub(saisie, 1, #prefixe) == prefixe
    local numero = masque and string.sub(saisie, #prefixe + 1) or saisie
    if string.match(numero, "^%+33[1-9]%d%d%d%d%d%d%d%d$") then
        numero = "0" .. string.sub(numero, 4)
    end
    if LPTel.ServiceParNumero(numero) then return numero, masque end
    return LPTel.Normaliser(numero), masque
end

function LPTel.Formater(n)
    n = tostring(n or "")
    if #n ~= 10 then return n end
    return string.sub(n, 1, 2) .. " " .. string.sub(n, 3, 4) .. " " .. string.sub(n, 5, 6) .. " " .. string.sub(n, 7, 8) .. " " .. string.sub(n, 9, 10)
end

-- Texte saisi par un joueur : sans caractères de contrôle, espaces resserrés, UTF-8 valide, coupé à max octets
function LPTel.Nettoyer(texte, max)
    texte = tostring(texte or "")
    texte = string.gsub(texte, "[%c]", " ")
    texte = string.gsub(texte, "%s+", " ")
    texte = string.Trim(texte)
    if not utf8.len(texte) then return "" end
    return LPCore.Couper(texte, max)
end

function LPTel.CodeValide(c)
    return isstring(c) and #c == 4 and string.match(c, "^%d%d%d%d$") ~= nil
end

-- Le joueur peut-il se servir d'un téléphone en ce moment ?
function LPTel.PeutUtiliser(ply)
    if not IsValid(ply) or not ply:Alive() then return false, "Impossible pour le moment." end
    if LPPolice then
        if LPPolice.EstMenotte and LPPolice.EstMenotte(ply) then return false, "Tu es menotté." end
        if LPPolice.EnCellule and LPPolice.EnCellule(ply) then return false, "Pas de téléphone en cellule." end
    end
    if ply.isArrested and ply:isArrested() then return false, "Pas de téléphone en cellule." end
    if LPReddition and LPReddition.Entrave and LPReddition.Entrave(ply) then return false, "Impossible : tu as les mains en l'air." end
    return true
end

-- Réglage du téléphone tenu en main : valeurs bornées (reçues du staff, jamais aveuglément)
local function borner(v, a, b) return math.Clamp(tonumber(v) or 0, a, b) end
function LPTel.ValiderMain(t)
    if not istable(t) then return nil end
    local p, a = t.Pos or {}, t.Ang or {}
    return {
        Os = cfg.Main.Os,
        Pos = Vector(borner(p.x or p[1], -30, 30), borner(p.y or p[2], -30, 30), borner(p.z or p[3], -30, 30)),
        Ang = Angle(borner(a.p or a[1], -180, 180), borner(a.y or a[2], -180, 180), borner(a.r or a[3], -180, 180)),
        Echelle = borner(t.Echelle, 0.5, 2),
        Main = (function()
            local m = t.Main or {}
            local d = cfg.Main.Main
            return Vector(borner(m.x or m[1] or d.x, -6, 6), borner(m.y or m[2] or d.y, -2, 8), borner(m.z or m[3] or d.z, -1, 6))
        end)(),
        Oreille = (function()
            local o = istable(t.Oreille) and t.Oreille or {}
            local op = o.Pos or {}
            local d = cfg.Main.Oreille
            return {
                Pos = Vector(borner(op.x or op[1] or d.Pos.x, -10, 10), borner(op.y or op[2] or d.Pos.y, -10, 10), borner(op.z or op[3] or d.Pos.z, -10, 10)),
                Incl = borner(o.Incl or d.Incl, -90, 90),
            }
        end)(),
    }
end
LPTel.ReglageMain = LPTel.ReglageMain or LPTel.ValiderMain(table.Copy(cfg.Main))

-- Le serveur précharge le modèle : sans cela, util.IsValidModel répond « faux » chez les joueurs
-- tant qu'aucun téléphone n'a été posé au sol.
util.PrecacheModel(cfg.Modele)

-- Le fichier du modèle est-il présent (pack Workshop monté) ?
function LPTel.ModelePresent()
    return file.Exists(cfg.Modele, "GAME")
end

