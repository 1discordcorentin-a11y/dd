-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/attachments_bulk/lbdh_finitions.lua
-- Finitions et peintures LBDH, gagnees dans les caisses de l'Intendance (lbdh_caisses).
-- Verrou, filtre du catalogue et pose des skins : arc9/common/sh_lbdh_finitions.lua

local RESERVE = "\n\nÀ gagner dans les caisses (!caisses), arme par arme."

-- Enregistrement stable. Si ce fichier est recharge a chaud (autorefresh en local, ecriture SFTP
-- sur un serveur qui tourne), ARC9.LoadAttachment sans identifiant donne un NOUVEAU numero a chaque
-- accessoire sans recalculer ARC9.Attachments_Bits : au-dela de 2^bits, la pose part sur le reseau
-- avec un numero tronque et le serveur la refuse (vu le 16/09 : 342 accessoires pour 8 bits, la
-- plupart des skins impossibles a poser). On garde le numero deja attribue, et la taille reseau
-- suit le nombre d'accessoires.
local function Charger(att, nom)
    local ancien = ARC9.Attachments[nom]
    ARC9.LoadAttachment(att, nom, ancien and ancien.ID or nil)
    local bits = math.min(math.ceil(math.log(ARC9.Attachments_Count + 1, 2)), 32)
    if bits > ARC9.Attachments_Bits then ARC9.Attachments_Bits = bits end
end

-- Icone : rendu de l'arme en jeu, detoure (materials/arc9_lbdh/icones/<accessoire>.png, pack ARC9 LBDH).
-- Remplace le 16/09 les pastilles (zoom sur une texture d'arme) : celle de « Arme neuve »
-- pointait une texture absente et s'affichait en damier.
local function Icone(nom)
    if SERVER then return nil end

    return Material("arc9_lbdh/icones/" .. nom .. ".png", "mips smooth")
end


-- skin = skin du modele ; peint = skin quand une PEINTURE est posee aussi.
-- Skins communs a c_kar98k, c_garand, c_springfield et c_g43 :
--   0 metal neuf + bois neuf    1 metal use + bois use (defaut)
--   2 metal use + bois neuf     3 metal neuf + bois use
--   4 metal neuf + bois peint   5 metal use + bois peint
local FUSIL = {
    {
        nom = "lbdh_finition_neuve", titre = "Arme neuve", court = "Neuve", skin = 0, peint = 4,
        desc = "Métal bleui et bois clair, tels qu'ils sortent de l'arsenal.",
    },
    {
        nom = "lbdh_finition_metal", titre = "Métal neuf", court = "Métal neuf", skin = 3, peint = 4,
        desc = "Métal bleui neuf, bois patiné par le service.",
    },
    {
        nom = "lbdh_finition_bois", titre = "Bois neuf", court = "Bois neuf", skin = 2, peint = 5,
        desc = "Bois clair neuf, métal patiné par le service.",
    },
}

for i, f in ipairs(FUSIL) do
    ATT = {}

    ATT.PrintName = f.titre
    ATT.CompactName = f.court
    ATT.Description = f.desc .. RESERVE
    ATT.Icon = Icone(f.nom)
    ATT.Category = "lbdh_finition_fusil"
    ATT.SortOrder = i

    ATT.LBDH = true
    ATT.LBDH_Reserve = true
    ATT.LBDH_Skin = f.skin
    ATT.LBDH_SkinPeint = f.peint

    ATT.Free = true
    ATT.AttNotForNPCs = true -- ni PNJ ni bouton "aleatoire"
    ATT.DoNotRegister = true -- pas de boite d'accessoire au menu de spawn

    Charger(ATT, f.nom)
end

-- Walther PPK (c_waltherpp.mdl) : 0 acier, 1 grave, 2 grave or.
-- Les materiaux walther_ppk/ arrivent avec la republication du pack ARC9 LBDH ;
-- avant, le modele n'a aucune texture (damier), avec ou sans finition.

local PPK = {
    {
        nom = "lbdh_finition_ppk_acier", titre = "Gravure acier", court = "Gravé", skin = 1,
        desc = "Rinceaux gravés sur l'acier, pistolet de présentation d'officier.",
    },
    {
        nom = "lbdh_finition_ppk_or", titre = "Gravure or", court = "Or", skin = 2,
        desc = "Rinceaux gravés et dorure, pistolet de présentation d'officier.",
    },
}

for i, f in ipairs(PPK) do
    ATT = {}

    ATT.PrintName = f.titre
    ATT.CompactName = f.court
    ATT.Description = f.desc .. RESERVE
    ATT.Icon = Icone(f.nom)
    ATT.Category = "lbdh_finition_ppk"
    ATT.SortOrder = i

    ATT.LBDH = true
    ATT.LBDH_Reserve = true
    ATT.LBDH_Skin = f.skin

    ATT.Free = true
    ATT.AttNotForNPCs = true
    ATT.DoNotRegister = true

    Charger(ATT, f.nom)
end

-- Peintures unies RETIREES le 23/09 a sa demande (« enlever tout ce qui est dans la categorie peinture ») :
-- les quatre teintes (O.D., vert foret, terre, noir) et leurs textures (materials/models/weapons/arc9/camo)
-- sont sorties du pack. Les etats d'usure et les finitions d'epoque couvrent deja les armes peintes.

-- Camouflages a motifs (Splittertarn, Leibermuster, Denison... ajoutes le 12/09) RETIRES le 16/09 :
-- un motif imprime sur une arme n'est pas realiste. Les camouflages de terrain sont des
-- accessoires 3D (feuillage, jute, toile d'hiver, filet) dans attachments_bulk/lbdh_skins.lua.

