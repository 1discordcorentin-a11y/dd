-- oink.industries
-- lua source: addons/ark_guerre/lua/ark_guerre/sh_guerre.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  /GUERRE (v2, 28/11/2026) — ce que le serveur et l'ecran disent pareil.
--
--  Une guerre oppose DEUX GROUPES :
--   - « village »  : Konoha contre Kiri (les hauts grades lancent et acceptent) ;
--   - « interne »  : un village s'entraine entre lui, en deux camps equilibres
--                    automatiquement (AKA contre SHIRO) ;
--   - « escouade » : une escouade en defie une autre (les chefs d'escouade).
--  Elle est d'ENTRAINEMENT (personne ne meurt, rien ne se perd : on tombe, on
--  se releve hors combat) ou REELLE (mort et pertes normales).
--
--  Le deroule : defi -> rassemblement (chacun rejoint de lui-meme, barre des
--  effectifs, equilibrage) -> compte a rebours -> combat (un joueur mis KO est
--  hors combat jusqu'a la fin) -> fin (vainqueur, MVP, statistiques) ->
--  historique et palmares (honneur, jamais d'argent).
--
--  Ce fichier se charge AVANT ark_core (ordre alphabetique des autorun) : rien
--  ici ne lit une table d'un autre addon a l'inclusion. La capacite du bureau
--  de village s'inscrit au demarrage complet (Initialize / InitPostEntity).
-- ============================================================================

ARK_GUERRE = ARK_GUERRE or {}
local G = ARK_GUERRE

-- ── Les groupes de rang (l'equite des effectifs se lit par groupe) ──────────
--
--  « Chunin confirme et moins » : kakunin est le grade entre chunin et
--  tokubetsu jonin, il part donc avec les bas grades. Un grade inconnu compte
--  en bas grade : c'est le groupe le plus nombreux, une erreur y fausse le
--  moins les compteurs.
G.GROUPES = {
    { cle = "bg",  nom = "BG",  long = "Bas gradés",      grades = { genin = true, genin_confirme = true, chunin = true, kakunin = true } },
    { cle = "tkj", nom = "TKJ", long = "Tokubetsu jonin", grades = { tokubetsu_jonin = true } },
    { cle = "hc",  nom = "HC",  long = "Jonin et plus",   grades = { jonin = true, commandant_jonin = true, kage = true, sannin = true } },
}

--- Index du groupe (1 BG, 2 TKJ, 3 HC) d'une cle de grade.
function G.GroupeDe(grade)
    for i, g in ipairs(G.GROUPES) do
        if g.grades[grade] then return i end
    end
    return 1
end

-- ── Les villages ────────────────────────────────────────────────────────────
--  Deux villages, et seulement deux : Konoha et Kiri (Slayn, 30/09).
G.VILLAGES = { "Konoha", "Kiri" }
function G.EstVillage(v) return v == G.VILLAGES[1] or v == G.VILLAGES[2] end
function G.Autre(v) return (v == G.VILLAGES[1]) and G.VILLAGES[2] or G.VILLAGES[1] end

G.EMBLEMES = {
    Konoha = "ark_hudv2/ark_konoha.png",
    Kiri   = "ark_hudv2/ark_kiri.png",
}

-- Couleurs des camps : celle du village, sinon AKA (rouge) et SHIRO (blanc)
-- quand les deux camps viennent du meme village. Index envoye sur le fil.
G.TEINTES = {
    Color(235, 140, 45),    -- 1 Konoha
    Color(70, 150, 235),    -- 2 Kiri
    Color(214, 72, 62),     -- 3 AKA
    Color(226, 228, 236),   -- 4 SHIRO
}
G.TEINTE_VILLAGE = { Konoha = 1, Kiri = 2 }
function G.Teinte(i) return G.TEINTES[i] or G.TEINTES[4] end

-- ── Les sortes, les etats ───────────────────────────────────────────────────
G.SORTE_VILLAGE, G.SORTE_INTERNE, G.SORTE_ESCOUADE = "village", "interne", "escouade"

G.E_DEFI, G.E_RASSEMBLEMENT, G.E_COMPTE, G.E_COMBAT, G.E_FIN = 1, 2, 3, 4, 5
G.NOMS_ETATS = { "DÉFI ENVOYÉ", "RASSEMBLEMENT", "DÉPART", "COMBAT", "TERMINÉE" }

-- ── Les reglages (valeurs par defaut sensees, repliees a l'ecran) ───────────
G.DUREES          = { 10, 15, 20, 30 }   -- minutes de combat
G.DUREE_DEFAUT    = 15
G.RENFORTS        = { 0, 2, 5, 10 }      -- minutes avant l'entree des HC (0 : tous ensemble)
G.DEFI_DELAI      = 90                   -- s pour accepter un defi
G.RASSEMBLEMENT   = 600                  -- s au plus entre l'acceptation et le lancement
G.COMPTE          = 10                   -- s de compte a rebours
G.FIN_GARDE       = 25                   -- s ou l'ecran de fin reste consultable
G.MAX_CAMP        = 40                   -- shinobis par camp
G.MIN_PALMARES    = 3                    -- par camp, pour que la guerre compte au palmares
G.DUREE_PALMARES  = 60                   -- s de combat au moins, idem
G.RETOUR_S        = 300                  -- s ou la place d'un absent (deconnecte, autre personnage, staff) est gardee
G.ATTENTE_VIDE    = 60                   -- s d'attente quand un camp n'a plus que des absents

-- ── Le fil ──────────────────────────────────────────────────────────────────
G.NET_ACTION   = "ARK_Guerre_Action"     -- client -> serveur
G.NET_ETAT     = "ARK_Guerre_Etat"       -- serveur -> membres et ecrans ouverts : la guerre
G.NET_ACCUEIL  = "ARK_Guerre_Accueil"    -- serveur -> un joueur : creer, en cours, historique, palmares
G.NET_ANNONCE  = "ARK_Guerre_Annonce"    -- serveur -> beaucoup : defi, rassemblement, debut, fin
G.NET_FIN      = "ARK_Guerre_Fin"        -- serveur -> participants : l'ecran de fin

G.A = {
    OUVRIR     = 1,   -- /guerre : le bon ecran selon le contexte
    FERMER     = 2,   -- l'ecran est ferme
    DEFIER     = 3,   -- sorte, cible, reel, duree, renforts, lieu, equilibre auto
    REPONDRE   = 4,   -- accepter / refuser un defi
    REJOINDRE  = 5,
    QUITTER    = 6,
    EQUILIBRER = 7,
    LANCER     = 8,
    ANNULER    = 9,   -- annuler (avant le combat) ou abandonner (pendant)
    CHANGER    = 10,  -- joueur + 1 changer de camp (interne) | 2 exclure | 3 reserve
}
G.BITS_ACTION = 4
G.BITS_JOUEUR = 8          -- EntIndex d'un joueur : 1 a 128

G.ANN_DEFI, G.ANN_RASSEMBLEMENT, G.ANN_DEBUT, G.ANN_FIN, G.ANN_ANNULEE = 1, 2, 3, 4, 5

-- ── Petits textes ───────────────────────────────────────────────────────────
--- « 03:12 », ou « 1 h 03 » au-dela d'une heure.
function G.TexteDuree(s)
    s = math.max(0, math.floor(s or 0))
    if s >= 3600 then return string.format("%d h %02d", math.floor(s / 3600), math.floor(s % 3600 / 60)) end
    return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

function G.TexteMode(reel) return reel and "Guerre réelle" or "Entraînement" end

-- ── Les lieux : les terrains d'entrainement de la map ───────────────────────
--  Lus a la demande (ark_core se charge apres ce fichier). Le centre de la
--  boite (au sol) sert a la balise. Lieu vide : « sur place ».
function G.Lieux()
    local tz = ARK_COORDS and ARK_COORDS.TrainingZones
    local liste = istable(tz) and (tz[game.GetMap()] or (ARK_MAP and tz[ARK_MAP])) or nil
    local out = {}
    for _, z in ipairs(liste or {}) do
        if isstring(z.name) and z.min and z.max then
            out[#out + 1] = {
                nom = z.name, village = z.village,
                centre = Vector((z.min.x + z.max.x) * 0.5, (z.min.y + z.max.y) * 0.5, math.min(z.min.z, z.max.z)),
            }
        end
    end
    return out
end

function G.Lieu(nom)
    if not isstring(nom) or nom == "" then return nil end
    for _, l in ipairs(G.Lieux()) do
        if l.nom == nom then return l end
    end
    return nil
end

-- ── La capacite du bureau de village ────────────────────────────────────────
--
--  « Organiser la guerre » apparait d'elle-meme dans l'onglet Acces du bureau
--  (ark_core/grades). Par defaut : Kage, commandant jonin et jonin. Un village
--  peut ensuite la regler grade par grade. La cle reste « guerre » : les
--  reglages deja faits par les villages valent toujours.
local function InscrireCapacite()
    local VC = ARK_VILLAGE_CONFIG
    if not (VC and istable(VC.Capabilities)) then return end
    local deja = false
    for _, c in ipairs(VC.Capabilities) do
        if c.key == "guerre" then
            deja = true
            c.label = "Lancer et accepter une guerre"
            break
        end
    end
    if not deja then
        VC.Capabilities[#VC.Capabilities + 1] = { key = "guerre", label = "Lancer et accepter une guerre" }
    end
    if istable(VC.DefaultPermissions) then
        for _, grade in ipairs({ "kage", "commandant_jonin", "jonin" }) do
            local d = VC.DefaultPermissions[grade]
            if istable(d) and d.guerre == nil then d.guerre = true end
        end
    end
end
G.InscrireCapacite = InscrireCapacite

InscrireCapacite()
hook.Add("Initialize", "ARK_Guerre_Capacite", InscrireCapacite)
hook.Add("InitPostEntity", "ARK_Guerre_Capacite", InscrireCapacite)

