-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/cl_creator_marques.lua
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

-- ═══════════════════════════════════════════════════════════════
--  ARK_MARQUES — la composition
-- ═══════════════════════════════════════════════════════════════
--
-- Le visage d'un personnage est deja un materiau reconstruit a la volee :
-- ARK_ApplyHeadSkinColor fabrique un VertexLitGeneric, lui pose la teinte de
-- peau en $color2, et le colle sur le sous-materiau 2 de la tete. Ce
-- sous-materiau est RE-POSE a chaque appel, y compris depuis PostPlayerDraw :
-- poser un materiau concurrent dessus serait ecrase a l'image suivante, en
-- silence.
--
-- Les marques entrent donc DANS ce materiau. On peint la plaque de peau puis
-- les marques par-dessus dans une cible de rendu, et cette cible devient le
-- $basetexture. Le personnage garde UN materiau, UNE passe de rendu, ZERO
-- entite en plus, et les trente-et-un endroits du depot qui habillent une tete
-- en heritent sans etre touches.

if not CLIENT then return end

ARK_MARQUES = ARK_MARQUES or {}
local M = ARK_MARQUES

-- ── CE QUE CA COUTE ────────────────────────────────────────────────────────
--
-- GetRenderTarget alloue une texture GLOBALE et DEFINITIVE par nom : le moteur
-- n'en libere jamais aucune. Une cible par joueur fuirait donc a chaque
-- nouveau venu, et un nom qui embarque un numero de version fuirait a chaque
-- coup de curseur. D'ou un POOL de noms fixes, preteS puis rendus.
--
-- LA FINESSE EST LE POINT SENSIBLE. La plaque du visage est uniforme, mais le
-- VISAGE n'occupe qu'un carre de 298 px sur ses 2048 : une cible de 1024 ne lui
-- laissait que 149 texels, et une cicatrice de 62 px en faisait 31, etires sur
-- 400 px d'ecran en gros plan. D'ou les marches d'escalier.
--
-- A 2048 la cible est au format exact de la plaque : la marque garde ses 62
-- pixels. C'est le minimum lisible de pres.
local CV_RES = CreateClientConVar("ark_marques_finesse", "2048", true, false,
    "Finesse des cicatrices du visage : 1024, 2048 ou 4096", 512, 4096)

local RES = math.Clamp(math.pow(2, math.Round(math.log(CV_RES:GetInt()) / math.log(2))), 512, 4096)

-- Le nombre de places suit la finesse, pour que l'enveloppe memoire ne bouge
-- pas : environ 100 Mio de memoire video, quelle que soit la qualite choisie.
-- 1024 -> douze visages, 2048 -> six, 4096 -> deux.
local NB_SLOT = math.Clamp(math.floor(100 / (RES * RES * 4 / 1048576)), 2, 12)

-- Ancien reglage conserve pour les configurations existantes. La texture
-- detaillee utilise maintenant toute la plaque : la fenetre effacait les
-- details situes hors de la zone des marques (bouche, oreilles, cils).
CreateClientConVar("ark_marques_fenetre", "0", true, false,
    "Ancien reglage, sans effet : les details du visage utilisent la plaque complete")

local POOL   = {}           -- [i] = { rt = ITexture, tete = Entity }
local FILE   = {}           -- tetes en attente de cuisson
local ATTENTE = {}          -- tetes marquees qui n'ont pas eu de place

-- ── LES MATERIAUX DE DESSIN ────────────────────────────────────────────────
--
-- On ne peut pas dessiner en 2D avec le materiau de visage lui-meme : c'est un
-- VertexLitGeneric, son eclairage n'a aucun sens dans une cible. On fabrique
-- donc un UnlitGeneric par texture de base rencontree — il y en a une ou deux
-- sur tout le serveur, les deux modeles de tete partagent la meme plaque.
local basesMat = {}

local function MatBase(texName, texObj)
    local m = basesMat[texName]
    if m then return m end
    -- $translucent : sans lui le shader rend un alpha de 1 quoi qu'il arrive, et
    -- la recopie de la plaque dans la cible perdrait son canal alpha — c'est-a-dire
    -- la regle qui dit quels pixels du visage la couleur de peau a le droit de
    -- teinter. Les cils et la ligne des levres y sont a zero.
    m = CreateMaterial("ArkMarquesBase_" .. util.CRC(texName), "UnlitGeneric", {
        ["$basetexture"] = texName,
        ["$vertexcolor"] = 1,
        ["$vertexalpha"] = 1,
        ["$translucent"] = 1,
    })
    -- On lie l'objet texture quand on l'a : CreateMaterial accepte un chemin en
    -- chaine mais ne le lie que si la texture est deja chargee, sinon le
    -- materiau sort muet. Meme lecon que les 131 coiffures devenues invisibles.
    m:SetTexture("$basetexture", texObj or texName)
    basesMat[texName] = m
    return m
end

-- UN ATLAS PAR FAMILLE, charge a la premiere marque reellement dessinee. Celui
-- des tatouages pese 3072 de cote : un serveur ou personne n'en porte n'en paie
-- pas un octet.
local matAtlas = {}

-- UN ATLAS ABSENT REND NIL, ET N'EST PAS MIS EN CACHE.
--
-- Material() ne rate pas : quand le fichier manque, il rend le materiau
-- d'ERREUR, et le damier rose se dessine dans la cible de rendu — qui devient
-- ensuite le $basetexture du visage. Une planche pas encore publiee donnait donc
-- des VISAGES ROSES a tous ceux qui portaient une marque de cette famille.
--
-- Et le mettre en cache scellait la panne : meme une fois le contenu arrive, le
-- client gardait son materiau d'erreur jusqu'a la reconnexion. On ne garde donc
-- que les reussites, et une marque sans planche ne se dessine simplement pas.
local function Atlas(f)
    f = f or 1
    local m = matAtlas[f]
    if m and not m:IsError() then return m end
    m = Material(M.Famille(f).atlas, "noclamp smooth")
    if not m or m:IsError() then return nil end
    matAtlas[f] = m
    return m
end

-- ── LE POOL ────────────────────────────────────────────────────────────────

-- A quelle distance du joueur se tient ce visage. Sert a choisir qui garde une
-- cible quand il n'y en a plus assez.
local function Eloignement(head)
    local moi = LocalPlayer()
    if not IsValid(moi) then return 0 end
    local porteur = head:GetParent()

    -- UN FAUX CORPS EST DANS LE MONDE, PAS DANS UNE FENETRE.
    --
    -- Corps a terre d'un joueur KO, clones du multiclonage, montures, joueur
    -- porte : ARK_CreateFakePlayer monte leur tete sur un corps client, comme
    -- un portrait. La regle ci-dessous les prenait donc pour des tetes
    -- d'interface, prioritaires sur tout le monde : un multiclonage marque ou
    -- trois corps a terre apres une bataille raflaient les places, et les
    -- joueurs debout, a un metre, perdaient leurs tatouages. Ils concourent a
    -- la distance de leur corps, comme un joueur.
    if head._ArkMqMonde and IsValid(porteur) then
        return moi:GetPos():DistToSqr(porteur:GetPos())
    end

    -- UNE TETE D'INTERFACE PASSE AVANT TOUT LE MONDE.
    --
    -- Elle n'est parentee a aucun joueur — c'est ce qui la distingue d'une tete
    -- du monde, toujours montee sur le sien. Sa distance au monde ne veut donc
    -- rien dire : elle vaut celle de la scene ou du point ou l'entite a ete
    -- posee, souvent tres loin. Et c'est pourtant CELLE-LA que le joueur a sous
    -- les yeux, en gros plan, dans son portrait de HUD ou sa fiche F4.
    --
    -- Sans cette regle, le portrait perdait l'arbitrage contre six inconnus
    -- debout derriere le joueur, et gardait la cuisson du personnage PRECEDENT
    -- — d'ou des tatouages qui n'etaient pas les bons.
    if not IsValid(porteur) or not porteur:IsPlayer() then return 0 end

    -- UN JOUEUR HORS DE PORTEE RESEAU NE SE VOIT PAS. Endormi, sa position
    -- reste figee la ou on l'a perdu — souvent tout pres, ou a l'origine de la
    -- carte s'il n'a jamais ete vu — et il gardait sa place contre celui qui
    -- se tient devant nous. Il la cede ; a son retour, ARK_ForceSkinColor
    -- rhabille sa tete et le balayage la remet en file.
    if porteur ~= moi and porteur:IsDormant() then return math.huge end

    return moi:GetPos():DistToSqr(porteur:GetPos())
end

-- RETIRER LA FENETRE DU MATERIAU. Elle se pose a la construction (un parametre
-- .vmt), donc la retirer, c'est rebatir. On le fait des qu'un visage retombe
-- sur sa plaque nue : plus de marque, place perdue, pas de place.
--
-- Sans ca, la plaque etait relue A TRAVERS la fenetre — un bout de la texture
-- de tete grossi six fois, etale sur le visage : oreilles, nuque, cils. C'est
-- ce que les joueurs prenaient pour « un tatouage par defaut », identique pour
-- tout le monde. Un visage sans marque doit etre un visage nu, pas un faux.
local function RetirerFenetre(head)
    if not IsValid(head) or not head._ArkMqFen then return end
    head._ArkMqFen = false
    local teinte = head._ArkSkinMat and head._ArkSkinMat.GetVector
        and head._ArkSkinMat:GetVector("$color2") or Vector(1, 1, 1)
    head._ArkSkinMat, head._ArkSkinMatName = nil, nil
    head._ArkMqMat, head._ArkMqPose = nil, nil
    if _G.ARK_ApplyHeadSkinColor then _G.ARK_ApplyHeadSkinColor(head, teinte) end
end

-- Rend la cible a une tete : son materiau pointe encore dessus, et la laisser
-- la ferait porter les cicatrices du suivant — pire que de ne pas en avoir.
local function Deposseder(tete)
    if not IsValid(tete) then return end
    if tete._ArkSkinMat and tete._ArkMqBase then
        tete._ArkSkinMat:SetTexture("$basetexture", tete._ArkMqBase)
    end
    tete._ArkMqSlot, tete._ArkMqPose, tete._ArkMqMat = nil, nil, nil
    tete._ArkMqSale = true
    ATTENTE[tete] = true
    -- La plaque revient, la fenetre doit partir avec la cible : sinon ce
    -- visage-la montre le faux tatouage jusqu'au prochain balayage (10 s).
    RetirerFenetre(tete)
end

-- De combien le demandeur doit etre plus pres pour deloger le plus loin. En
-- CARRES de distance : 1,5 = environ 22 % plus pres. Une tete d'interface
-- (eloignement 0) deloge toujours une tete du monde : 0 x 1,5 = 0.
local ECART_ECHANGE = 1.5

local function Slot(head)
    if head._ArkMqSlot and POOL[head._ArkMqSlot]
       and POOL[head._ArkMqSlot].tete == head then
        return head._ArkMqSlot
    end

    -- Une place libre, ou celle d'une tete morte : les tetes sont des
    -- ClientsideModel qui disparaissent au respawn et a la deconnexion.
    local loin, loinD
    for i = 1, NB_SLOT do
        local p = POOL[i]
        if not p then
            -- GetRenderTargetEx, et pas GetRenderTarget : on veut nommer les
            -- drapeaux de texture. TRILINEAR + CLAMP, surtout PAS POINTSAMPLE —
            -- une marque agrandie en echantillonnage ponctuel, ce sont des
            -- carres nets, exactement ce qu'on cherche a eviter.
            POOL[i] = { rt = GetRenderTargetEx("ArkMarquesRT_" .. RES .. "_" .. i,
                RES, RES, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE,
                bit.bor(2, 4, 8, 256), 0, IMAGE_FORMAT_BGRA8888) }
            p = POOL[i]
        end
        if not IsValid(p.tete) then
            p.tete = head
            head._ArkMqSlot = i
            ATTENTE[head] = nil
            return i
        end
        local d = Eloignement(p.tete)
        if not loinD or d > loinD then loin, loinD = i, d end
    end

    -- PLUS UNE PLACE. On sacrifie LE PLUS LOIN, pas le plus ancien.
    --
    -- Une date de derniere cuisson ne dit pas qui merite sa place : elle n'est
    -- ecrite qu'a l'application de la peau, si bien que le visage stable devant
    -- la camera vieillit pendant que celui qui vient de se resynchroniser passe
    -- pour neuf. Le classement par distance dit la meme chose que l'oeil du
    -- joueur.
    --
    -- Et on n'echange que si le demandeur est NETTEMENT plus pres : sinon il n'y
    -- a rien a gagner, et treize visages marques se voleraient la place a tour
    -- de role. « Nettement » depuis que les tetes en attente retentent a chaque
    -- balayage : deux joueurs a la meme distance, qui se croisent en combat, se
    -- repasseraient sinon le tatouage toutes les deux secondes.
    if loin and loinD > Eloignement(head) * ECART_ECHANGE then
        local p = POOL[loin]
        Deposseder(p.tete)
        p.tete = head
        head._ArkMqSlot = loin
        ATTENTE[head] = nil
        return loin
    end

    -- Rien de libre : la tete garde son visage nu et retente au prochain
    -- balayage. Une degradation muette, jamais une erreur.
    ATTENTE[head] = true
end

local function Rendre(head)
    local i = head._ArkMqSlot
    if i and POOL[i] and POOL[i].tete == head then POOL[i].tete = nil end
    head._ArkMqSlot = nil
    head._ArkMqPose = nil
    head._ArkMqMat  = nil
    ATTENTE[head]   = nil
end

-- ── LA CUISSON ─────────────────────────────────────────────────────────────

local POLY = { {}, {}, {}, {} }

-- Origine du repere de la cible, posee par Cuire avant chaque fournee. Deux
-- variables de fichier plutot qu'un argument de plus : Cadrer est appele par
-- les deux passes, et la geometrie doit etre IDENTIQUE entre elles.
local OX, OY = 0, 0

-- LA COULEUR DE PEAU MULTIPLIE TOUT LE VISAGE. Le materiau porte $color2 et
-- $blendtintbybasealpha : la teinte s'applique proportionnellement a l'ALPHA de
-- la texture de base. Une cicatrice laissee a alpha 255 se fait donc multiplier
-- comme le reste, et ce n'est plus la couleur de la palette — sur une peau mate
-- (bleu x 0,26), une cicatrice « chair » ressort orange, et rien ne peut la
-- rattraper : une couleur ecrite ne depasse pas 255.
--
-- On repasse donc sur chaque marque en n'ecrivant QUE l'alpha, pour le ramener
-- a zero sous le dessin. La cicatrice garde alors exactement la couleur choisie,
-- sur toutes les peaux, et ses bords fondus se teintent progressivement — ce qui
-- est precisement ce qu'on veut voir.
local PASSE_ALPHA = render.OverrideBlend and render.OverrideColorWriteEnable
                    and render.OverrideAlphaWriteEnable and BLEND_ZERO ~= nil

-- Repli quand le moteur ne sait pas isoler l'alpha : on divise par la teinte de
-- peau pour s'en approcher. Imparfait — le plancher a 0,2 borne la casse — mais
-- toujours mieux que la couleur brute.
local function Teinter(m, c2)
    if PASSE_ALPHA or not c2 or M.Famille(m.f).peau then
        surface.SetDrawColor(m.r, m.g, m.b, 255)
        return
    end
    surface.SetDrawColor(
        math.min(255, m.r / math.max(0.2, c2.x)),
        math.min(255, m.g / math.max(0.2, c2.y)),
        math.min(255, m.b / math.max(0.2, c2.z)), 255)
end

-- Pose les quatre coins d'une marque dans POLY. Rend false si l'identifiant ne
-- designe rien — les deux passes doivent sauter la meme.
local function Cadrer(m, ech)
    local cat = M.Entree(m.f, m.id)
    if not cat then return false end
    local Z = M.ZONE
    M.Coins(cat, m.taille, m.angle,
        (Z.x + m.x * Z.w - OX) * ech, (Z.y + m.y * Z.h - OY) * ech, ech, POLY)
    return true
end

-- Rend false quand la PLANCHE manque (pas encore chargee ou pas publiee) : la
-- marque n'a pas ete dessinee et devra l'etre plus tard. Une entree inconnue,
-- elle, rend true — il n'y aura jamais rien de plus a attendre.
local function Marque(m, ech, c2)
    local at = Atlas(m.f)
    if not at then return false end
    if not Cadrer(m, ech) then return true end
    -- Le materiau se pose par marque : elles sont huit au plus, et deux
    -- familles peuvent se cotoyer sur le meme visage.
    surface.SetMaterial(at)
    Teinter(m, c2)
    surface.DrawPoly(POLY)
    return true
end

-- Le repere de la cible : ou tombe le pixel (0,0) de la plaque, et de combien
-- on la grossit. Avec la fenetre, la cible ne montre qu'un bout de plaque
-- fortement agrandi ; sans elle, elle la montre en entier.
local function Repere(fen)
    if not fen then return 0, 0, RES / M.PLAQUE end
    local u0, v0, u1, v1 = M.Fenetre()
    return u0 * M.PLAQUE, v0 * M.PLAQUE, RES / ((u1 - u0) * M.PLAQUE)
end

-- La seconde passe : meme geometrie, ni couleur ni texture nouvelles, on ne
-- touche qu'a l'alpha. dest = 0 x source + (1 - alpha source) x dest, donc
-- l'alpha tombe a zero sous le trait et reste intact ailleurs.
local function Detourer(liste, ech)
    if not PASSE_ALPHA then return end
    render.OverrideColorWriteEnable(true, false)
    render.OverrideAlphaWriteEnable(true, true)
    render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
        surface.SetDrawColor(255, 255, 255, 255)
        for k = 1, #liste do
            -- Les deux passes doivent sauter EXACTEMENT les memes marques :
            -- une marque detouree mais jamais dessinee laisserait un trou.
            -- Un detail de peau n'est pas detoure : il reste multiplie par la carnation.
            local at = not M.Famille(liste[k].f).peau and Atlas(liste[k].f)
            if at and Cadrer(liste[k], ech) then
                surface.SetMaterial(at)
                surface.DrawPoly(POLY)
            end
        end
    render.OverrideBlend(false)
    render.OverrideAlphaWriteEnable(false, false)
    render.OverrideColorWriteEnable(false, false)
end

local function Cuire(head)
    if not IsValid(head) then return end
    if not head._ArkSkinMat then return end

    local liste = head._ArkMq
    if not liste or #liste == 0 then
        -- Plus de marque : on rend la plaque d'origine et la place.
        if head._ArkMqBase then
            head._ArkSkinMat:SetTexture("$basetexture", head._ArkMqBase)
        end
        Rendre(head)
        head._ArkMqSale = false
        -- Sans marque, le materiau n'a plus rien a cadrer.
        RetirerFenetre(head)
        return
    end

    local i = Slot(head)
    if not i then
        -- PAS DE PLACE. On rend la plaque d'origine.
        --
        -- Sortir en laissant le materiau ou il est, c'est garder la cuisson
        -- PRECEDENTE — celle d'un autre personnage, puisque le portrait du HUD
        -- et la fiche F4 reutilisent la meme tete pour tout le monde. Montrer le
        -- tatouage de quelqu'un d'autre est pire que de n'en montrer aucun ;
        -- c'est deja ce que dit Deposseder, et ca vaut aussi ici.
        --
        -- _ArkMqSale reste vrai : la fournee suivante retentera.
        if head._ArkMqBase then
            head._ArkSkinMat:SetTexture("$basetexture", head._ArkMqBase)
        end
        RetirerFenetre(head)
        return
    end
    local rt = POOL[i].rt
    if not rt then return end

    -- La plaque de peau, telle que le materiau l'a resolue. On la relit sur le
    -- modele plutot que de la supposer : head_01 et head_02 pourraient un jour
    -- ne plus partager la meme.
    local mats    = head:GetMaterials()
    local face    = mats and mats[3] or "arkaia/slayn/2/naruto_head/T_CHR_Face_BC"
    local faceMat = Material(face)
    local baseT   = (faceMat and not faceMat:IsError())
        and faceMat:GetTexture("$basetexture") or nil

    -- LA PLAQUE NE SE CUIT PAS TANT QU'ELLE N'EST PAS CHARGEE.
    --
    -- Material() ne rate jamais : sur un chemin pas encore resolu il rend le
    -- materiau d'ERREUR, dont le $basetexture est le damier rose. Recopie dans
    -- la cible, et la cible devient le $basetexture du visage : TETE ROSE. Le
    -- nom etait ensuite retenu sur la tete et le materiau garde dans basesMat,
    -- ce qui scellait la panne jusqu'a la reconnexion.
    --
    -- Meme piege que les planches de tatouages (voir Atlas) et que les coiffures
    -- (LierTexture dans sh_characters_core) : la garde manquait sur la peau, et
    -- seulement sur elle. Une tete du monde peut encore charger ses materiaux
    -- quand les marques arrivent ; dans le createur le modele est deja pret,
    -- d'ou un defaut qui ne se voit qu'en jeu.
    if not baseT or baseT:IsError() or baseT:GetName():lower() == "error"
        or baseT:GetName():lower() == "__error" then
        head._ArkMqAttente = (head._ArkMqAttente or 0) + 1
        if head._ArkMqAttente <= 60 then
            head._ArkMqSale = true
            FILE[head] = true
        end
        return
    end
    head._ArkMqAttente = nil
    head._ArkMqBase    = baseT:GetName()
    head._ArkMqBaseTex = baseT

    -- LE MATERIAU PORTE LA FENETRE OU NE LA PORTE PAS, et ca se decide a sa
    -- construction. Quand l'etat voulu change — premiere marque posee, derniere
    -- retiree, reglage bascule — on le fait rebatir, et la cuisson reprend a la
    -- fournee suivante.
    -- La plaque detaillee porte aussi bouche, cils et oreilles hors de la
    -- zone des marques. Le zoom global les remplacait par les pixels du bord.
    -- Garder les UV complets, y compris chez les clients avec l'ancien cvar a 1.
    local veut = false
    if (head._ArkMqFen or false) ~= veut then
        head._ArkMqFen = veut
        local teinte = head._ArkSkinMat.GetVector
            and head._ArkSkinMat:GetVector("$color2") or Vector(1, 1, 1)
        head._ArkSkinMat, head._ArkSkinMatName = nil, nil
        head._ArkMqMat, head._ArkMqPose = nil, nil
        if _G.ARK_ApplyHeadSkinColor then _G.ARK_ApplyHeadSkinColor(head, teinte) end
        return
    end

    local ech
    OX, OY, ech = Repere(head._ArkMqFen)
    local c2 = head._ArkSkinMat.GetVector and head._ArkSkinMat:GetVector("$color2") or nil

    local planches = true
    render.PushRenderTarget(rt)
        -- Alpha a 255 : le materiau du visage porte $blendtintbybasealpha, donc
        -- la teinte de peau ne s'applique QUE la ou l'alpha vaut 1. Une cible
        -- effacee a alpha 0 rendrait un visage insensible a la couleur de peau.
        render.Clear(0, 0, 0, 255, true, true)
        cam.Start2D()
            -- LA PLAQUE SE RECOPIE, ELLE NE SE MELANGE PAS.
            --
            -- Le visage n'est plus un blanc uniforme : il porte les cils, le
            -- contour des yeux, la ligne des levres et les dents, et c'est son
            -- ALPHA qui dit lesquels de ces pixels la couleur de peau a le droit
            -- de teinter (zero = jamais). Un melange normal ecraserait cet alpha
            -- a 255 en arrivant dans la cible, et les cils prendraient la teinte
            -- de peau — c'est-a-dire disparaitraient, exactement le defaut qu'on
            -- vient de corriger. On force donc une copie franche, source telle
            -- quelle, alpha compris.
            surface.SetDrawColor(255, 255, 255, 255)
            if head._ArkMqBase then
                if PASSE_ALPHA then
                    render.OverrideAlphaWriteEnable(true, true)
                    render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
                end
                surface.SetMaterial(MatBase(head._ArkMqBase, head._ArkMqBaseTex))
                if head._ArkMqFen then
                    local u0, v0, u1, v1 = M.Fenetre()
                    surface.DrawTexturedRectUV(0, 0, RES, RES, u0, v0, u1, v1)
                else
                    surface.DrawTexturedRect(0, 0, RES, RES)
                end
                if PASSE_ALPHA then
                    render.OverrideBlend(false)
                    render.OverrideAlphaWriteEnable(false, false)
                end
            end

            -- LA MARQUE RESTE SUR LE VISAGE. Seul son centre est borne ; une
            -- grande cicatrice posee au bord deborderait sinon sur les UV
            -- voisines de la meme plaque — la nuque, une oreille, l'interieur
            -- de la bouche — et se verrait a un endroit que personne n'a
            -- choisi. Le pave d'apercu decoupe au meme endroit.
            local Z = M.ZONE
            render.SetScissorRect(math.floor((Z.x - OX) * ech), math.floor((Z.y - OY) * ech),
                math.ceil((Z.x + Z.w - OX) * ech), math.ceil((Z.y + Z.h - OY) * ech), true)
            for k = 1, #liste do
                if Marque(liste[k], ech, c2) == false then planches = false end
            end
            Detourer(liste, ech)
            render.SetScissorRect(0, 0, 0, 0, false)
        cam.End2D()
    render.PopRenderTarget()

    head._ArkSkinMat:SetTexture("$basetexture", rt)
    head._ArkMqPose = rt
    -- LE MATERIAU AUSSI. ARK_ApplyHeadSkinColor en reconstruit un neuf des que
    -- le modele de tete change, et le neuf repart de la plaque nue. Retenir la
    -- cible seule ferait croire qu'elle est encore posee, et les cicatrices
    -- disparaitraient a la premiere coiffure qui change de tete.
    head._ArkMqMat  = head._ArkSkinMat

    -- UNE PLANCHE MANQUAIT : on garde ce qu'on a cuit (la cible est coherente
    -- avec la fenetre), mais la marque reste SALE et repasse au four, le temps
    -- que la planche arrive. Avant, elle etait declaree faite : perdue jusqu'au
    -- prochain changement de liste.
    if not planches then
        head._ArkMqAtlasAttente = (head._ArkMqAtlasAttente or 0) + 1
        if head._ArkMqAtlasAttente <= 60 then
            head._ArkMqSale = true
            FILE[head] = true
            return
        end
    end
    head._ArkMqAtlasAttente = nil
    head._ArkMqSale = false
end

-- ── L'API ──────────────────────────────────────────────────────────────────

-- Pose la liste de marques d'une tete. A appeler partout ou une tete est
-- habillee ; ne cuit rien, se contente de noter que ca a change.
function M.Poser(head, liste)
    if not IsValid(head) then return end
    local sig = M.Signature(liste)
    if head._ArkMqSig == sig then return end
    head._ArkMqSig  = sig
    head._ArkMq     = M.NettoyerListe(liste)
    head._ArkMqSale = true

    -- LA FENETRE SE DECIDE AVANT LE MATERIAU, PAS APRES.
    --
    -- Poser est appelee juste avant ARK_ApplyHeadSkinColor, qui construit le
    -- materiau du visage. _ArkMqFen etait encore nul a cet instant : le premier
    -- materiau naissait SANS fenetre, la premiere cuisson le constatait, le
    -- detruisait, en faisait rebatir un second, et ne cuisait qu'a la fournee
    -- d'apres. Entre les deux, la plaque nue se lisait a travers la fenetre du
    -- second : le « tatouage par defaut ». On decide ici, une fois, quand aucun
    -- materiau n'existe encore ; s'il existe deja, il porte son propre etat et
    -- c'est Cuire qui tranche, comme avant.
    if not head._ArkSkinMat then
        head._ArkMqFen = false
    end

    -- LA PLANCHE SE CHARGE QUAND LA LISTE ARRIVE, pas au moment de dessiner.
    -- Elle etait resolue a la premiere marque reellement peinte : un PNG de
    -- 3072 decode d'un coup, pile quand le tatouage se posait — c'etait l'a-coup
    -- visible. Ici il tombe avec le reste de l'apparence, et seuls les clients
    -- qui VOIENT un visage marque paient la planche (elle reste hors du
    -- prechargement general, voir cl_creator_ui.lua).
    for k = 1, #head._ArkMq do Atlas(head._ArkMq[k].f) end
end

-- Appelee depuis la queue de ARK_ApplyHeadSkinColor, donc potentiellement en
-- PLEINE PASSE DE RENDU (PostPlayerDraw). On n'y cuit surtout pas : une cible
-- de rendu poussee dans une autre casse la passe en cours. On met en file, et
-- le Think s'en occupe.
function M.Appliquer(head)
    if not IsValid(head) then return end
    if not head._ArkMq or #head._ArkMq == 0 then
        if head._ArkMqSale then FILE[head] = true end
        return
    end

    if head._ArkMqSale then
        FILE[head] = true
        return
    end

    -- Le materiau vient peut-etre d'etre reconstruit (changement de modele de
    -- tete) : il a repris la plaque nue, il faut lui remettre la cible.
    local i = head._ArkMqSlot
    if i and POOL[i] and POOL[i].tete == head and head._ArkSkinMat then
        if head._ArkMqPose ~= POOL[i].rt or head._ArkMqMat ~= head._ArkSkinMat then
            head._ArkSkinMat:SetTexture("$basetexture", POOL[i].rt)
            head._ArkMqPose = POOL[i].rt
            head._ArkMqMat  = head._ArkSkinMat
        end
    else
        head._ArkMqSale = true
        FILE[head] = true
    end
end

-- Oubli complet d'une tete : a appeler quand on la detruit soi-meme.
function M.Oublier(head)
    if not IsValid(head) then return end
    FILE[head] = nil
    Rendre(head)
    head._ArkMq, head._ArkMqSig, head._ArkMqSale = nil, nil, nil
end

-- Les places se liberent (un joueur part, une tete meurt). Les visages restes
-- sans cicatrice retentent alors leur chance.
local function Reveiller()
    for tete in pairs(ATTENTE) do
        if IsValid(tete) then FILE[tete] = true else ATTENTE[tete] = nil end
    end
end

-- TROIS cuissons par image au plus. Une cuisson, c'est un blit et au plus huit
-- quads : c'est court, mais ca reste un changement de cible de rendu, et
-- l'enchainer sur trente tetes au meme moment se verrait. A une par image, un
-- groupe qui arrivait s'egrenait pendant une demi-seconde de visages nus.
hook.Add("Think", "ArkMarques_Cuisson", function()
    for _ = 1, 3 do
        local head = next(FILE)
        if not head then return end
        FILE[head] = nil
        if IsValid(head) then Cuire(head) end
    end
end)

-- Les tetes meurent sans prevenir (respawn, deconnexion, fermeture d'un
-- apercu). On balaie de temps en temps pour rendre leurs places.
--
-- ET LES DISTANCES BOUGENT. Une tete refusee faute de place ne retentait que
-- si une place se liberait par une tete MORTE : celui qui s'eloignait gardait
-- la sienne, celui qui arrivait jusque devant nous restait sans tatouage
-- jusqu'a son prochain rhabillage, parfois toute la session. « La fournee
-- suivante retentera » (Cuire) n'etait vrai que dans ce cas-la. Les tetes en
-- attente repassent donc a chaque balayage : un refus coute une boucle sur
-- les places et une comparaison, seule une place reellement gagnee cuit.
timer.Create("ArkMarques_Balayage", 2, 0, function()
    for i = 1, NB_SLOT do
        local p = POOL[i]
        if p and p.tete and not IsValid(p.tete) then p.tete = nil end
    end
    if next(ATTENTE) then Reveiller() end
end)

-- QUI TIENT LES PLACES. Un visage sans tatouage ne dit pas pourquoi : place
-- refusee, planche absente, liste vide. Rapport local, rien sur le reseau ;
-- les portraits, vignettes et faux corps y apparaissent aussi.
concommand.Add("ark_marques_etat", function()
    print(string.format("[ARK Marques] finesse %d | %d places", RES, NB_SLOT))
    for i = 1, NB_SLOT do
        local t = POOL[i] and POOL[i].tete
        if not IsValid(t) then
            print(string.format("  place %d : libre", i))
        else
            local porteur = t:GetParent()
            local qui = (IsValid(porteur) and porteur:IsPlayer())
                and ("joueur " .. porteur:EntIndex())
                or (t._ArkMqMonde and "faux corps" or "interface")
            print(string.format("  place %d : %s | distance %.0f", i, qui,
                math.sqrt(Eloignement(t))))
        end
    end
    local n = 0
    for tete in pairs(ATTENTE) do if IsValid(tete) then n = n + 1 end end
    print(string.format("  en attente d'une place : %d", n))
end, nil, "Etat local des places de cuisson des marques du visage")

