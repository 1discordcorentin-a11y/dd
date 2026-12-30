-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/sh_academy_config.lua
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
--  ARK_ACADEMY — configuration
--
--  Un seul endroit pour les chiffres. Tout ce qui est ici a vocation à passer
--  au panneau d'équilibrage (catégorie « Académie ») une fois le système en
--  service : les valeurs y sont déjà nommées comme des clés.
-- ============================================================================

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Config = ARK_ACADEMY.Config or {}

local C = ARK_ACADEMY.Config

-- ── Les matières ────────────────────────────────────────────────────────────
--
--  La liste décide de tout le reste : c'est elle qui remplit les registres, les
--  bulletins et les intitulés de cours. Elle est volontairement courte — cinq
--  matières qu'on peut vraiment enseigner valent mieux que quinze vides.
C.Matieres = {
    { id = "ninjutsu",  nom = "Ninjutsu",           desc = "Manipulation du chakra et techniques elementaires." },
    { id = "taijutsu",  nom = "Taijutsu",           desc = "Combat au corps a corps, deplacements, esquive." },
    { id = "chakra",    nom = "Theorie du chakra",  desc = "Reseau, natures, cout et controle." },
    { id = "histoire",  nom = "Histoire du village", desc = "Fondation, clans, guerres, protocoles." },
    { id = "secours",   nom = "Premiers secours",   desc = "Gestes qui sauvent avant l'arrivee d'un medecin." },
}

C.MatieresPar = {}
for _, m in ipairs(C.Matieres) do C.MatieresPar[m.id] = m end

-- ── Récompenses d'un cours ──────────────────────────────────────────────────
--
--  L'XP est versée À LA CLÔTURE, par l'instructeur, et proportionnellement à la
--  note. Assister sans rien faire rapporte le plancher ; réussir rapporte le
--  plafond. C'est ce qui empêche le cours de devenir une salle d'attente.
C.XP_Plancher   = 40      -- present, note nulle
C.XP_Plafond    = 260     -- present, note maximale
C.XP_Instructeur = 120    -- ce que gagne celui qui anime, par cours clos

-- Anti-abus : un même élève ne peut être payé que N fois par tranche horaire,
-- sinon deux joueurs se donnent cours en boucle.
C.CoursMaxParHeure = 3
C.CoursDureeMini   = 120   -- secondes : un cours plus court n'est pas payé

-- ── Notation ────────────────────────────────────────────────────────────────
C.NoteMax        = 20
C.NoteReussite   = 10      -- moyenne exigee pour valider une matiere
C.AjustementMax  = 4       -- ce que l'instructeur peut ajouter ou retirer

-- ── Salaires ────────────────────────────────────────────────────────────────
--
--  Le gérant paie ses professeurs depuis la caisse du village. Rien n'est
--  automatique : il décide, il paie, et le registre en garde la trace.
C.SalaireDefaut  = 2500    -- proposition affichee au bureau
C.SalaireMax     = 50000   -- garde-fou par versement

-- Garde-fous de CADENCE, contrôlés au registre avant que l'argent sorte du
-- coffre, quelle que soit la voie (bureau ou commande d'administration) :
--   · un même professeur ne touche qu'un salaire par période ;
--   · une académie ne verse pas plus que ce plafond en salaires sur 24 h.
-- La paie automatique des cours a ses propres bornes et n'entre pas ici.
C.SalairePeriode    = 86400    -- secondes entre deux salaires d'un même professeur
C.SalairesJourMax   = 150000   -- total des salaires versés par une académie en 24 h

-- La paie automatique des COURS a son propre plafond, par académie sur 24 h.
-- Au tarif par défaut (200 par tranche de deux minutes, 6 000 de l'heure), il
-- couvre dix heures de cours dans la journée : une académie bien remplie est
-- payée en entier. Au-delà, le cours est clos et noté, mais pas payé.
C.CoursPaieJourMax  = 60000

-- ── Équipes ─────────────────────────────────────────────────────────────────
C.EquipesMax = 40   -- équipes par village, au-delà la création est refusée

-- ── Le cahier ───────────────────────────────────────────────────────────────
--
--  Un cahier est un OBJET : il se donne, se perd, se vole. Ce qu'on y écrit
--  n'est donc pas une note personnelle mais une chose qui circule — et c'est
--  tout l'intérêt. Un élève qui prête ses notes prend un risque.
--
--  L'ENCRE est ce qui empêche le cahier de devenir un bloc-notes infini. Elle
--  se consomme au CARACTÈRE, se recharge lentement toute seule, et vite avec un
--  encrier acheté. Écrire coûte, donc écrire veut dire quelque chose.
C.Cahier = {
    PagesMax      = 24,      -- au-delà, il faut un deuxième cahier
    CaracteresMax = 1400,    -- par page
    TitreMax      = 48,

    -- Anti-abus d'écriture : une sauvegarde par seconde et demie suffit
    -- largement à quelqu'un qui rédige, et coupe court au spam réseau.
    DelaiEcriture = 1.5,
}

C.Encre = {
    Max          = 3000,     -- réservoir plein, en caractères
    ParCaractere = 1,        -- ce que coûte un signe écrit
    Regen        = 25,       -- rendus à chaque tic
    RegenTic     = 60,       -- secondes entre deux tics

    -- L'encrier : objet consommable qui remplit d'un coup.
    Encrier      = 1200,
}

-- ── Rôles ───────────────────────────────────────────────────────────────────
C.Roles = {
    directeur   = { nom = "Directeur",   rang = 2 },
    professeur  = { nom = "Professeur",  rang = 1 },
}

-- ── Voir le mobilier invisible ──────────────────────────────────────────────
--
--  LE MOBILIER SE MONTRE A QUI LE POSE, ET A PERSONNE D'AUTRE. Il n'y a plus de
--  reglage de serveur a basculer : la regle est dans la main du joueur. Le
--  staff qui tient l'outil de pose des places ou le physgun voit les cadres,
--  les fleches et les etiquettes ; tout le monde voit une salle de classe.
--
--  C'etait une convar archivee et repliquee (« 1 = montage ») : une fois la
--  salle montee, il fallait penser a la passer a 0, et comme elle etait
--  archivee, la valeur en base gagnait sur celle du code. Les eleves ont donc
--  vu des cubes verts pendant des jours apres que tout etait pose.
local _visibleFrame, _visible = -1, false

function ARK_ACADEMY.Visible()
    if SERVER then return false end

    -- Une seule evaluation par image : cette fonction est appelee par chaque
    -- meuble rendu, et il y en a quarante dans une salle.
    local f = FrameNumber()
    if f == _visibleFrame then return _visible end
    _visibleFrame, _visible = f, false

    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local w = lp:GetActiveWeapon()
    if not IsValid(w) then return false end

    local cls = w:GetClass()
    if cls == "gmod_tool" then
        _visible = lp:GetInfo("gmod_toolmode") == "ark_academie_chaise"
    elseif cls == "weapon_physgun" then
        _visible = ARK_ACADEMY.PeutPoser and ARK_ACADEMY.PeutPoser(lp) or false
    end
    return _visible
end

-- ── Où le corps tombe par rapport à la place ────────────────────────────────
--
--  L'ancre est posée sur l'ASSISE DE LA CHAISE : c'est ce qu'on vise, c'est ce
--  qu'on voit. Le corps, lui, n'y atterrit pas pile.
--
--  L'ancre marque l'assise ; ce qui doit reposer dessus, c'est le BASSIN — or
--  l'origine d'un joueur n'est pas son bassin, elle est au niveau des pieds, une
--  vingtaine d'unités plus bas. Poser l'origine sur l'assise revient donc à
--  poser les PIEDS dessus et à faire flotter le reste. On la descend d'autant,
--  et les jambes pendent alors devant le banc, comme il se doit.
--
--  Le décalage propre du siège invisible, lui, n'entre pas ici : il est mesuré
--  à l'assise (`ENT:Recaler`), parce qu'il tourne avec la chaise et qu'aucune
--  constante ne peut le suivre.
--
--  -22 est mesuré en jeu, sur les bancs de l'académie.
C.Assise = {
    hauteur = 0,     -- hauteur du corps AU-DESSUS DU SOL, pas sous l'ancre
    avance  = 0,     -- positif = vers l'avant de la chaise
}

-- Réécrits, jamais recréés : ce calcul est lu à chaque image par l'aperçu de
-- l'outil de pose (OPTIMISATION.md §2).
local cible   = Vector(0, 0, 0)
local depart  = Vector(0, 0, 0)
local arrivee = Vector(0, 0, 0)
local trReq   = { start = depart, endpos = arrivee, mask = MASK_SOLID_BRUSHONLY }
local trRes   = {}

--- Où doit atterrir le CORPS d'un assis, en coordonnées monde.
---
--- C'EST LE SOL QUI DÉCIDE DE LA HAUTEUR, ET PLUS L'ANCRE.
---
--- Le corps se plaçait à `ancre + (0, 0, -22)`. Or la hauteur de l'ancre, c'est
--- celle du POINT QU'ON A VISÉ sur le meuble : viser l'assise d'une chaise et
--- viser son dossier ne donnent pas le même Z, et le même réglage enfonçait donc
--- l'élève dans le sol ici et le faisait flotter là. « Ça change tout le temps »
--- décrivait exactement ça — le réglage était bon, c'est sa référence qui bougeait.
---
--- On sonde donc le SOL sous la place. C'est la seule référence qui ne dépende
--- ni du meuble, ni du modèle, ni de l'endroit précis où le curseur se trouvait :
--- un élève assis a les pieds au sol, sur toutes les chaises de la carte.
---
--- `MASK_SOLID_BRUSHONLY` et pas `MASK_SOLID` : on cherche le plancher, pas la
--- chaise — un masque complet toucherait le meuble lui-même dès la première
--- unité et on retomberait sur le défaut qu'on corrige.
function ARK_ACADEMY.CibleAssise(pos, ang, filtre)
    local f = ang and ang:Forward() or nil
    local av = C.Assise.avance

    cible.x = pos.x + (f and f.x * av or 0)
    cible.y = pos.y + (f and f.y * av or 0)

    depart.x, depart.y, depart.z  = cible.x, cible.y, pos.z + 8
    arrivee.x, arrivee.y, arrivee.z = cible.x, cible.y, pos.z - 96

    trReq.filter = filtre
    trReq.output = trRes
    util.TraceLine(trReq)

    -- Pas de plancher sous la place (au-dessus du vide, plancher en prop) : on
    -- retombe sur l'ancien repère plutôt que d'envoyer l'élève à l'infini.
    cible.z = trRes.Hit and (trRes.HitPos.z + C.Assise.hauteur) or (pos.z - 22)
    return cible
end

--- Où poser une place à partir d'un regard : rend `pos, yaw, surProp`.
---
--- ELLE SE COLLE AU PROP VISÉ. Ces places vont sur les chaises DÉJÀ MAPPÉES :
--- viser le siège au pixel près et corriger à la main quarante fois n'est pas un
--- travail. Quand le rayon touche un prop, on prend le CENTRE de sa boîte et le
--- HAUT de son assise, et on reprend son orientation — la place tombe pile sur
--- la chaise, dans son sens.
---
--- Sinon (un banc taillé dans la carte, un rebord), on garde le point visé et le
--- sens du poseur : on se met devant, dos à l'objet, comme on s'assiérait.
function ARK_ACADEMY.AssiseVisee(ply, tr)
    local pos = tr.HitPos

    -- ON VISE DE FACE, ET L'ELEVE NOUS REGARDE.
    --
    -- La version d'avant prenait l'orientation du poseur telle quelle : il
    -- fallait donc se tenir A LA PLACE de l'eleve, dos au banc, pour que
    -- l'assise tombe droite. Vise de face — le geste naturel — elle asseyait
    -- l'eleve tourne vers le mur. On prend l'oppose : on montre la chaise, et
    -- l'assis regarde vers nous, c'est-a-dire vers la salle.
    local yaw = IsValid(ply) and ((ply:EyeAngles().y + 180) % 360) or 0

    local prop = tr.Entity
    if not IsValid(prop) or prop:IsWorld() or prop:IsPlayer() then
        return pos, yaw, false
    end

    -- Une place déjà posée n'est pas une chaise : sans ça, poser deux places
    -- côte à côte empilerait la seconde sur la première.
    if prop:GetClass():StartWith("ent_ark_academy_") then return pos, yaw, false end

    -- LE POINT VISE DECIDE, LA BOITE NE SERT QUE DE PLAFOND.
    --
    -- Deux defauts venaient de la version qui prenait le centre de la boite :
    --
    --  · TROIS PLACES SUR UN BANC ATTERRISSAIENT AU MEME ENDROIT. La valeur ne
    --    dependait que du prop, jamais du point vise : viser trois endroits
    --    differents d'un canape donnait trois ancres aux coordonnees
    --    identiques, avec chaque fois le message rassurant « collee sur la
    --    chaise ».
    --
    --  · SUR UNE CHAISE A DOSSIER, `maxs.z` est le haut du DOSSIER, pas
    --    l'assise. L'ancre se posait quinze a vingt-cinq unites en l'air, et
    --    aucune valeur de `C.Assise` ne pouvait le rattraper : elle est commune
    --    aux bancs batis dans la carte, ou le point vise sert directement.
    --
    -- On garde donc x/y du point vise, et sa hauteur, plafonnee par la boite.
    local mins, maxs = prop:OBBMins(), prop:OBBMaxs()
    local local_ = prop:WorldToLocal(tr.HitPos)

    return prop:LocalToWorld(Vector(
               math.Clamp(local_.x, mins.x, maxs.x),
               math.Clamp(local_.y, mins.y, maxs.y),
               math.Clamp(local_.z, mins.z, maxs.z))),
           prop:GetAngles().y, true
end

-- ── Qui pose le mobilier ────────────────────────────────────────────────────
--
--  Une seule définition, partagée par les commandes de pose, par le menu de
--  spawn et par le garde-fou serveur. Trois copies auraient fini par diverger,
--  et c'est toujours celle qui garde la porte qui se serait retrouvée en
--  retard.
--
--  Le mobilier de l'académie n'est pas décoratif : un tableau d'inscription
--  posé n'importe où est une salle de classe de plus, donc une source d'XP.
function ARK_ACADEMY.PeutPoser(ply)
    -- `ply` nil = console serveur.
    if not IsValid(ply) then return true end
    if ply:IsSuperAdmin() then return true end

    return (ARK_ACADEMY_STAFF and ARK_ACADEMY_STAFF.IsDirecteur
        and ARK_ACADEMY_STAFF.IsDirecteur(ply)) or false
end

-- ── Combien de meubles, et à quel rythme ────────────────────────────────────
--
--  LE DIRECTEUR POSE, MAIS PAS SANS FIN. Sa commande créait une entité par
--  appel, sans plafond ni cadence : un alias en boucle semait des milliers de
--  places, et la mise en permanence les faisait renaître à chaque démarrage
--  jusqu'à saturer la carte. Le superadmin et la console restent libres — c'est
--  le montage de la carte ; le directeur, lui, pose à un rythme de main humaine
--  et dans la limite de ce qu'une académie peut contenir.
--
--  Les plafonds comptent TOUTE la carte, par classe : une académie de plusieurs
--  salles y tient largement, des milliers d'entités non.
C.MobilierMax = {
    ["ent_ark_academy_seat"]     = 600,
    ["ent_ark_academy_tablette"] = 600,
    ["ent_ark_academy_board"]    = 60,
    ["ent_ark_academy_registry"] = 60,
    ["ent_ark_academy_desk"]     = 60,
}
C.MobilierCadence = 0.3   -- secondes entre deux poses, par joueur

if SERVER then
    --- L'academie d'un meuble : celle de l'affiche de salle la plus proche (seule l'affiche porte un village), "" sinon.
    function ARK_ACADEMY.VillageDuMeuble(e)
        if not IsValid(e) then return "" end
        if e.GetVillage then return e:GetVillage() end
        local pos, village, dMin = e:GetPos(), "", 3000 * 3000
        for _, a in ipairs(ents.FindByClass("ent_ark_academy_registry")) do
            local d = IsValid(a) and a:GetVillage() ~= "" and a:GetPos():DistToSqr(pos)
            if d and d < dMin then village, dMin = a:GetVillage(), d end
        end
        return village
    end

    --- CHACUN SON ACADEMIE (17/12/2026) : le tableau et les places suivent la regle de l'affiche, ou un professeur ne peut
    --- deja pas ouvrir de cours chez l'autre village. Le staff garde la main partout. `muet` : sans message.
    function ARK_ACADEMY.DeSonAcademie(ply, e, muet)
        if not IsValid(ply) or ply:IsAdmin() then return true end
        local v = ARK_ACADEMY.VillageDuMeuble(e)
        if v == "" or v == ply:GetNWString("CharacterFaction", "") then return true end
        if not muet and ARK_SendNotification and (ply.ArkAcademy_NoteVillage or 0) < CurTime() then
            ply.ArkAcademy_NoteVillage = CurTime() + 3
            ARK_SendNotification(ply, "Academie", "C'est l'academie de " .. v .. ".", "error", 5)
        end
        return false
    end

    --- Ce joueur peut-il créer UN meuble de cette classe, maintenant ?
    --- Rend `true`, ou `false, pourquoi` (pourquoi = nil pour un refus de cadence,
    --- qui reste muet).
    function ARK_ACADEMY.PeutCreerMeuble(ply, classe)
        if not IsValid(ply) or ply:IsSuperAdmin() then return true end
        if not ARK_ACADEMY.PeutPoser(ply) then
            return false, "Reserve au staff et au directeur de l'academie."
        end

        if (ply.ArkAcademy_NextMeuble or 0) > CurTime() then return false end
        ply.ArkAcademy_NextMeuble = CurTime() + (C.MobilierCadence or 0.3)

        -- le bureau de direction est un bureau ordinaire réglé autrement
        if classe == "ent_ark_academy_desk_direction" then classe = "ent_ark_academy_desk" end
        local max = C.MobilierMax and C.MobilierMax[classe]
        if max and #ents.FindByClass(classe) >= max then
            return false, "Plafond atteint : " .. max .. " meubles de ce type sur la carte."
        end
        return true
    end
end

--- Pose définitive d'un meuble : la position ET l'angle qu'on a calculés.
---
--- POURQUOI CE N'EST PAS UN SIMPLE SetPos. Le menu de spawn du sandbox ne garde
--- pas la pose rendue par `SpawnFunction` : juste après, il appelle
--- `TryFixPropPosition`, qui trace le long des trois axes locaux depuis les
--- coins de la boîte de collision et REPOUSSE l'entité dès qu'un côté touche.
--- Notre cube de repère fait 6 unités de demi-côté alors qu'on ne décolle le
--- tableau que de 2 : le moteur le trouvait donc « enfoncé dans le mur » et le
--- reposait 4 unités plus loin. Deux parades, et il en faut deux :
---
---   · une boîte de collision NULLE — l'entité est invisible et traversable,
---     elle n'a aucune raison d'en avoir une, et le correcteur n'a plus rien à
---     corriger ;
---   · une réaffirmation au tick suivant, qui a le dernier mot quoi qu'il
---     arrive en amont.
function ARK_ACADEMY.PoserFixe(e, pos, ang)
    if not IsValid(e) then return end

    e:SetCollisionBounds(vector_origin, vector_origin)
    e:SetPos(pos)
    e:SetAngles(ang)

    timer.Simple(0, function()
        if not IsValid(e) then return end
        e:SetPos(pos)
        e:SetAngles(ang)
    end)
end

--- Le meuble visé, ou nil.
---
--- POURQUOI PAS UN CÔNE. La version précédente gardait le meilleur `dot` du
--- regard au-dessus de 0,5. Sur une entité PONCTUELLE et INVISIBLE, c'est
--- impraticable : à un mètre, rater le point de dix centimètres fait chuter le
--- `dot` sous le seuil, et le joueur appuie sur E dans le vide sans comprendre.
--- C'est ce qui rendait les chaises et les tableaux « durs à attraper ».
---
--- On mesure donc la distance du meuble À L'AXE du regard, pas l'angle. La
--- tolérance est un rayon en unités monde : constante de près, elle s'ouvre avec
--- la distance pour rester atteignable de loin. Le plus proche de l'axe gagne —
--- pas le mieux aligné, ce qui départage deux meubles superposés par ce qu'on
--- vise vraiment.
function ARK_ACADEMY.Viser(ply, classe, portee)
    if not IsValid(ply) then return nil end

    portee = portee or 140

    local yeux = ply:EyePos()
    local vue  = ply:GetAimVector()

    local best, bestEcart

    for _, e in ipairs(ents.FindInSphere(yeux, portee)) do
        if e:GetClass() == classe then
            local vers = e:GetPos() - yeux

            -- Projection sur l'axe du regard : négative = derrière soi.
            local avant = vers:Dot(vue)
            if avant > 0 and avant <= portee then
                -- Distance du meuble à l'axe (théorème de Pythagore sur la
                -- décomposition parallèle / perpendiculaire).
                local ecart = math.sqrt(math.max(0, vers:LengthSqr() - avant * avant))

                -- 26 unités au contact, et le cône s'ouvre ensuite : viser reste
                -- naturel de près comme à l'autre bout de la salle.
                local tolerance = math.max(26, avant * 0.35)

                if ecart <= tolerance and (not bestEcart or ecart < bestEcart) then
                    best, bestEcart = e, ecart
                end
            end
        end
    end

    return best, bestEcart
end

--- LE meuble visé, toutes classes confondues.
---
--- Les quatre meubles écoutent E chacun de leur côté. Une chaise collée à un
--- tableau d'inscription, et un seul appui asseyait le joueur ET lui ouvrait le
--- panneau : deux réactions pour un geste, dont une non voulue. On tranche donc
--- une fois pour toutes — c'est le plus proche de l'axe du regard qui répond, et
--- les autres se taisent.
--- VISER UN TABLEAU, SUR TOUTE SA SURFACE.
---
--- `Viser` mesure l'ecart a l'axe du regard depuis le CENTRE du meuble : parfait
--- pour une petite place, faux pour un tableau qu'on agrandit. A 260 de large,
--- son centre est a 130 de son bord, et regarder le bord de pres sortait le
--- centre du cone — d'ou le fameux « il faut sauter pour choper le E ».
---
--- Ici on projette le rayon du regard sur le PLAN du tableau et on regarde si le
--- point touche le rectangle (avec une marge). Toute la surface repond, quelle
--- que soit la taille.
function ARK_ACADEMY.ViserTableau(ply, portee)
    if not IsValid(ply) then return nil end
    portee = portee or 150

    local yeux = ply:EyePos()
    local vue  = ply:GetAimVector()

    local best, bestDist
    for _, e in ipairs(ents.FindByClass("ent_ark_academy_board")) do
        if IsValid(e) then
            local ang    = e:GetAngles()
            local normal = ang:Forward()
            local denom  = vue:Dot(normal)

            -- Parallele au tableau (ou dos a lui) : on ne le regarde pas vraiment.
            if math.abs(denom) > 0.01 then
                local t = (e:GetPos() - yeux):Dot(normal) / denom
                if t > 0 and t <= portee + 40 then
                    local hit   = yeux + vue * t
                    local local_ = e:WorldToLocal(hit)   -- x=avant, y=droite, z=haut
                    local w, h = e:Dimensions()

                    -- marge de 12 unites : viser tout pres du bord compte encore
                    if math.abs(local_.y) <= w * 0.5 + 12
                        and math.abs(local_.z) <= h * 0.5 + 12 then
                        if not bestDist or t < bestDist then
                            best, bestDist = e, t
                        end
                    end
                end
            end
        end
    end
    return best, bestDist
end

function ARK_ACADEMY.MeubleVise(ply)
    local best, bestEcart

    for classe in pairs(ARK_ACADEMY.MOBILIER or {}) do
        local e, ecart
        if classe == "ent_ark_academy_board" then
            -- Le tableau se vise sur toute sa surface : on convertit la distance
            -- au plan en un « ecart » comparable (plus proche = mieux).
            e, ecart = ARK_ACADEMY.ViserTableau(ply, 150)
        else
            e, ecart = ARK_ACADEMY.Viser(ply, classe, 150)
        end
        if e and (not bestEcart or ecart < bestEcart) then
            best, bestEcart = e, ecart
        end
    end

    return best
end

--- Les classes de mobilier, pour le garde-fou du menu de spawn.
ARK_ACADEMY.MOBILIER = {
    ["ent_ark_academy_seat"]     = true,
    ["ent_ark_academy_board"]    = true,
    ["ent_ark_academy_registry"] = true,
    ["ent_ark_academy_desk"]     = true,
    ["ent_ark_academy_desk_direction"] = true,   -- entree de menu du bureau de direction
    ["ent_ark_academy_tablette"]  = true,        -- la tablette devant chaque place
    ["ent_ark_academy_livre"]     = true,        -- le livre de l'Academie pose sur une table
}

