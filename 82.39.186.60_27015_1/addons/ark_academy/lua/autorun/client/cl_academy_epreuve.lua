-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_epreuve.lua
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
--  ARK_ACADEMY — L'ONGLET ÉPREUVE : COMPOSER UN SUJET, LE FAIRE PASSER
--
--  Deux gestes, et un seul écran :
--
--    · CHOISIR un sujet déjà écrit et l'ouvrir sur la classe, en QCM (une
--      question à la fois, commentée au tableau) ou en EXAMEN (chronométré,
--      chacun à son rythme, copie rendue à la fin) ;
--    · ÉCRIRE un sujet, qui restera au village.
--
--  LE SUJET EST DURABLE, LA PASSATION NE L'EST PAS. C'est toute la raison d'être
--  de cette séparation : un questionnaire de vingt questions se tape une fois,
--  et se redonne. Un sujet qui mourrait avec son cours serait un sujet que
--  personne n'écrirait jamais une seconde fois.
--
--  ON N'ÉCRIT PAS DE QUESTIONNAIRE EN PLEIN COURS. L'écran d'écriture est là
--  pour les préparer avant, salle vide — d'où l'avertissement quand une classe
--  attend.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.EpreuveCL = ARK_ACADEMY.EpreuveCL or {}

local EP = ARK_ACADEMY.EpreuveCL

local UI, S, PAP, A

local function Charte()
    if not UI then
        UI  = ARK_UI
        S   = UI and UI.S
        PAP = ARK_ACADEMY.Papier
        A   = ARK_ACADEMY.Activite
    end
    return UI and PAP and A and true or false
end

-- L'état de l'écran, gardé À L'ÉCHELLE DU MODULE et pas dans le panneau : le
-- serveur renvoie l'écran du registre après chaque action, et repartir de zéro
-- effacerait le sujet à moitié tapé sans un mot. Même raison que les notes de
-- l'appel, même remède.
EP.Sujets   = EP.Sujets   or {}     -- la liste du village
EP.EnCours  = EP.EnCours  or {}     -- les epreuves deja ouvertes dans CE cours
EP.Choisi   = EP.Choisi   or nil    -- l'identifiant retenu pour l'ouverture

local function Rafraichir()
    if IsValid(EP.Panneau) and EP.Panneau.Rebatir then EP.Panneau:Rebatir() end
end

local function Demander(id)
    net.Start("ARK_Academie_SujetsDemande")
        net.WriteUInt(id or 0, 24)
    net.SendToServer()
end
EP.Demander = Demander

net.Receive("ARK_Academie_SujetsListe", function()
    -- CE QUI TOURNE DEJA, avant la liste. L'ordre compte : `net` est positionnel.
    EP.EnCours = {}
    local ne = net.ReadUInt(3)
    for i = 1, ne do
        local e = {
            num    = net.ReadUInt(3),
            titre  = net.ReadString(),
            cible  = net.ReadString(),
            examen = net.ReadBool(),
        }
        e.fin = net.ReadBool() and net.ReadFloat() or nil
        EP.EnCours[i] = e
    end

    local n = net.ReadUInt(8)
    local out = {}
    for i = 1, n do
        out[i] = {
            id      = net.ReadUInt(24),
            titre   = net.ReadString(),
            matiere = net.ReadString(),
            auteur  = net.ReadString(),
            -- CE QU'ON S'APPRETE A LANCER. Plus rien ne se regle en classe : ces deux
            -- valeurs viennent du sujet, et c'est le seul endroit ou le professeur les voit
            -- avant de cliquer.
            examen  = net.ReadBool(),
            duree   = net.ReadUInt(16),
            grades  = net.ReadString(),
        }
    end
    EP.Sujets = out
    -- Rebatir repasse par EP.Vue, qui redemande la liste : sans ce drapeau, chaque
    -- reponse relancait une demande, et seule la cadence serveur de 0,5 s coupait la
    -- boucle (un aller-retour plus long la faisait tourner sans fin).
    EP.Reponse = FrameNumber()   -- une erreur dans Rafraichir ne laisse pas le drapeau leve
    Rafraichir()
end)

-- ── L'écriture des sujets a quitté le jeu ──────────────────────────────────
--
--  Elle se fait sur le hub. Un sujet porte des images et des questions ouvertes : une
--  fenêtre de jeu ne compose ni l'une ni l'autre correctement, et deux éditeurs sur la
--  même table, c'était deux jeux de bornes à tenir d'accord.
--
--  Ce qui reste ici : CHOISIR un sujet déjà écrit, et le LANCER. C'est le geste qu'on
--  fait debout devant une classe ; écrire se fait assis.
--
--  `EP.Ecrire` reste déclarée : un tableau posé avant la mise à jour peut encore
--  l'appeler, et une fonction absente planterait la fenêtre entière au lieu d'expliquer.

function EP.Ecrire()
    PAP.Prevenir({
        title = "SUJETS SUR LE HUB",
        text  = "Les evaluations s'ecrivent sur le hub, onglet Enseignement : on y importe "
             .. "des images et on y compose des questions ouvertes. Elles apparaissent ici "
             .. "des qu'elles sont enregistrees.",
    })
end

-- ── L'onglet ────────────────────────────────────────────────────────────────

--- Construit la vue « épreuve » dans `corps`. Appelée par le registre.
function EP.Vue(f, corps, tableau, d)
    if not Charte() then return end

    EP.Panneau = f
    EP.Tableau = tableau
    f.Rebatir  = f.Rebatir or function() end

    -- L'EN-TETE DE REGLAGES A DISPARU. Il portait deux boutons QCM/EXAMEN et un champ de
    -- duree : ces deux reglages appartiennent maintenant au SUJET et se posent sur le hub,
    -- au calme, une fois pour toutes. Les retaper devant une classe a chaque lancement ne
    -- garantissait meme pas que le controle de l'apres-midi ait la duree de celui du matin.
    --
    -- Il ne reste donc rien a regler ici : on choisit un sujet, on lance.

    -- La barre du bas AVANT la liste qui remplit.
    local barre = vgui.Create("EditablePanel", corps)
    barre:Dock(BOTTOM)
    barre:SetTall(S(56))

    -- ── CE QUI TOURNE DEJA ──────────────────────────────────────────────────
    --
    --  Jusqu'a trois epreuves cohabitent dans une salle, chacune pour ses grades. Le
    --  professeur doit les voir ici : c'est de cet ecran qu'il en ferme une, parce que la
    --  commande « fermer » refuse de deviner laquelle quand il y en a plusieurs.
    if #EP.EnCours > 0 then
        local entete = PAP.Fiche(corps, { h = 30 + 44 * #EP.EnCours, accent = PAP.BLEU })
        entete:Dock(TOP)
        entete:DockMargin(0, 0, 0, S(UI.SP.sm))
        entete.PaintInner = function(_, w, h)
            PAP.Texte(#EP.EnCours == 1 and "EPREUVE EN COURS" or "EPREUVES EN COURS",
                PAP.F("Label"), S(UI.SP.lg), S(8),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        for i, e in ipairs(EP.EnCours) do
            local ligne = vgui.Create("EditablePanel", entete)
            ligne:SetTall(S(40))
            ligne:Dock(TOP)
            ligne:DockMargin(S(UI.SP.lg), i == 1 and S(26) or S(4), S(UI.SP.lg), 0)

            local fermer = PAP.Bouton(ligne, "FERMER", { style = "ghost", h = 36 })
            fermer:Dock(RIGHT)
            fermer:SetWide(S(130))
            fermer.DoClick = function()
                PAP.Confirmer({
                    title = "FERMER L'EPREUVE",
                    text  = "« " .. e.titre .. " » (" .. e.cible .. ") sera corrigee "
                         .. "et les copies conservees.",
                    confirm = "FERMER",
                    onConfirm = function()
                        net.Start("ARK_Academie_ActivitePiloter")
                            net.WriteString("fermer")
                            net.WriteUInt(e.num, 3)
                        net.SendToServer()
                        timer.Simple(0.4, function() Demander(0) end)
                    end,
                })
            end

            ligne.Paint = function(_, w, h)
                PAP.Texte(PAP.Clip(e.titre, PAP.F("MainB"), w - S(150)), PAP.F("MainB"),
                    0, S(2), PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                PAP.Texte(PAP.Clip((e.examen and "Examen" or "Questionnaire")
                        .. "  ·  " .. e.cible, PAP.F("Label"), w - S(150)),
                    PAP.F("Label"), 0, S(22), PAP.BLEU, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
    end

    local liste = PAP.Defilement(corps)
    liste:Dock(FILL)
    liste:DockMargin(0, 0, 0, S(UI.SP.sm))

    if #EP.Sujets == 0 then
        PAP.Vide(liste, "Aucun sujet",
            "Les sujets s'ecrivent sur le hub, onglet Enseignement. Ils apparaissent "
            .. "ici des qu'ils sont enregistres.")
    end

    for _, su in ipairs(EP.Sujets) do
        local r = PAP.Ligne(liste, { h = 68, clickable = true })
        r:Dock(TOP)
        r:DockMargin(0, 0, 0, S(UI.SP.xs))

        r.PaintInner = function(_, w, h)
            local actif = EP.Choisi == su.id
            if actif then
                surface.SetDrawColor(PAP.C(PAP.BLEU, 26))
                surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(PAP.BLEU)
                surface.DrawRect(0, 0, S(3), h)
            end

            PAP.Texte(PAP.Clip(su.titre, PAP.F("MainB"), w - S(220)),
                PAP.F("MainB"), S(UI.SP.lg), S(12),
                actif and PAP.BLEU or PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            -- LE DEROULEMENT EN PREMIER, avant la matiere et l'auteur : c'est ce qui
            -- change tout pour la classe, et c'est la seule chose que le professeur ne
            -- peut plus corriger d'ici.
            local quoi = su.examen
                and ("Examen  ·  " .. math.floor((su.duree or 0) / 60) .. " min")
                or  "Questionnaire pilote"
            -- A QUI ELLE S'ADRESSE. Deux epreuves cohabitent si elles visent des grades
            -- differents : sans cette mention, le professeur apprend le chevauchement par
            -- un refus, apres avoir clique devant sa classe.
            -- LES GRADES EN CLAIR, et en evidence. Un sujet intitule « Chunin » qui vise
            -- les Genin Confirmes est parfaitement coherent — c'est l'examen POUR DEVENIR
            -- Chunin — mais si la cible n'est pas lisible d'un coup d'oeil, le professeur
            -- lance et ne comprend pas pourquoi la moitie de sa classe n'a rien.
            local cible = "TOUS GRADES"
            if (su.grades or "") ~= "" then
                local noms = {}
                for cle in string.gmatch(su.grades, "[^,]+") do
                    noms[#noms + 1] = string.upper(
                        (ARK_GetGradeLabel and ARK_GetGradeLabel(cle)) or cle)
                end
                cible = table.concat(noms, ", ")
            end
            quoi = quoi .. "  ·  POUR " .. cible
            -- CLIPPEE COMME LE TITRE AU-DESSUS. Elle a gagne jusqu'a vingt-cinq
            -- caracteres avec le deroulement : une matiere longue et un nom long
            -- faisaient tomber l'auteur hors de la ligne, sans ellipse.
            PAP.Texte(PAP.Clip(quoi .. "  ·  " .. su.matiere .. "  ·  " .. su.auteur,
                    PAP.F("Label"), w - S(2 * UI.SP.lg)),
                PAP.F("Label"), S(UI.SP.lg), S(42),
                su.examen and PAP.BLEU or PAP.ENCRE_PALE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        r.DoClick = function() EP.Choisi = su.id f:Rebatir() end
    end

    -- A LA PLACE DU BOUTON D'ECRITURE : ou aller. Un professeur qui cherche le bouton
    -- disparu doit trouver la reponse ici, pas sur Discord.
    local ou = vgui.Create("EditablePanel", barre)
    ou:Dock(LEFT)
    ou:SetWide(S(300))
    ou.Paint = function(_, w, h)
        -- CLIPPES TOUS LES DEUX. Le premier libelle depassait de son panneau et se
        -- terminait sous le bouton LANCER : c'est la seule phrase qui dit ou sont passes
        -- les reglages, elle ne peut pas etre celle qu'on coupe.
        PAP.Texte(PAP.Clip("Sujets et reglages", PAP.F("MainB"), w), PAP.F("MainB"),
            0, S(8), PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(PAP.Clip("sur le hub, onglet Enseignement", PAP.F("Label"), w),
            PAP.F("Label"), 0, S(30), PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local go = PAP.Bouton(barre, "LANCER", { style = "primary", h = 52 })
    go:Dock(FILL)
    go:DockMargin(S(UI.SP.sm), 0, 0, 0)
    go.DoClick = function()
        if not EP.Choisi then
            PAP.Prevenir({ title = "AUCUN SUJET",
                text = "Choisissez un sujet dans la liste." })
            return
        end

        -- ON N'ENVOIE PLUS QUE LE SUJET. Le déroulement et la durée sont lus en base par
        -- le serveur : les faire voyager ici, c'était laisser un paquet forgé décider de
        -- la durée d'un examen.
        net.Start("ARK_Academie_ActiviteOuvrir")
            net.WriteEntity(tableau)
            net.WriteUInt(EP.Choisi, 24)
        net.SendToServer()

        f:Remove()
    end

    -- La liste est demandée à CHAQUE ouverture de l'onglet : un sujet écrit par
    -- un collègue il y a dix minutes doit être là. Pas quand c'est la réponse
    -- elle-même qui rebâtit l'écran.
    if EP.Reponse ~= FrameNumber() then Demander(0) end
end

