-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_activite.lua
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
--  ARK_ACADEMY — LA COPIE DE L'ÉLÈVE ET LE BANDEAU DU PROFESSEUR
--
--  Deux moitiés, et elles ne se ressemblent pas :
--
--    · L'ÉLÈVE a un écran. Il s'ouvre TOUT SEUL quand une question est posée à
--      sa place — il n'y a rien à viser, rien à trouver, aucune touche à
--      connaître. Un élève assis qui ne sait pas qu'on l'interroge, c'est un
--      élève absent.
--
--    · LE PROFESSEUR n'a PAS d'écran, il a un BANDEAU. Un panneau plein écran
--      ferait exactement l'inverse de ce qu'on lui demande : il anime une
--      classe, il ne peut pas la quitter des yeux pour lire une liste. Le
--      bandeau lui dit d'un coup d'œil où on en est et comment sa question est
--      passée, et la molette avance la question sans rien ouvrir.
--
--  LE MÉLANGE DES RÉPONSES EST FAIT PAR LE SERVEUR. Cet écran affiche ce qu'on
--  lui envoie, dans l'ordre où on le lui envoie, et renvoie l'indice AFFICHÉ.
--  Ce fichier ne connaît donc jamais la bonne réponse — avant la correction.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.ActiviteCL = ARK_ACADEMY.ActiviteCL or {}

local ACT = ARK_ACADEMY.ActiviteCL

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

local ENCRE_VERTE = Color(48, 96, 56)

-- ── LES IMAGES DES QUESTIONS ────────────────────────────────────────────────
--
--  GMod ne peint pas une adresse HTTPS : il faut descendre le fichier dans `data/` puis en
--  faire un `Material`. On le fait UNE fois par image et on retient le resultat — une
--  question relue dix fois ne redescend pas dix fois le meme schema.
--
--  L'ECHEC EST UN ETAT, PAS UN SILENCE. Une image qui ne descend pas laisse un cadre qui dit
--  qu'elle manque : un eleve devant un carre vide croit que la question est incomplete et
--  perd du temps a chercher ce qu'il devrait voir.
local Images = {}          -- url -> { mat = Material | false, essai = true }

-- Le fichier garde l'extension de ce qui est arrive : Material lit un .jpg comme un .jpg.
-- Prefixe « j_ » : les PNG lourds descendus avant la version legere ne sont plus relus.
local function CheminImage(url, jpg)
    return "ark_academy/j_" .. util.CRC(url) .. (jpg and ".jpg" or ".png")
end

-- LA VERSION LEGERE DU HUB (04/11/2026). Les images des sujets sont des PNG de 2 a 3 Mo
-- (1448 x 1086) ; le hub sert au jeu, sur `?jeu`, un JPEG de 1024 px de cote au plus,
-- environ quinze fois plus leger et fabrique une fois pour toutes (server.js du hub,
-- servirVersionJeu). Descente rapide, et plus de decodage d'un gros PNG en pleine partie.
local function AdresseJeu(url)
    if string.find(url, "^https://hub%.arkaia%-community%.com/uploads/") then return url .. "?jeu=1" end
    return url
end

-- PLUS D'IMAGE QUI MANQUE AU HASARD (04/11/2026, Slayn : « en tournant les pages elles
-- prennent du temps, des fois elles n'apparaissent pas »). Trois causes, trois remedes :
--   · un seul essai, et le moindre raté du hub laissait « Image indisponible » pour toute
--     la session -> TROIS essais, espaces ;
--   · l'image ne descendait qu'a l'ouverture de SA page -> en examen, le serveur envoie
--     toutes les adresses a l'ouverture et elles descendent en fond (ACT.Precharger) ;
--   · le fichier deja descendu (session precedente) etait ignore -> relu sur le disque.
local ESSAIS = 3
local Telecharger

local function Echec(url, essai)
    if essai < ESSAIS then
        timer.Simple(1.5 * essai, function() Telecharger(url, essai + 1) end)
    else
        Images[url].mat = false
    end
end

Telecharger = function(url, essai)
    http.Fetch(AdresseJeu(url), function(corps, taille)
        -- On refuse ce qui n'est pas une image : un serveur qui repond une page d'erreur en
        -- HTML donnerait un Material illisible et une texture rose a l'ecran.
        local png  = corps and corps:sub(1, 4) == "\137PNG"
        local jpg  = corps and corps:sub(1, 3) == "\255\216\255"
        if not corps or taille <= 0 or not (png or jpg) then return Echec(url, essai) end

        local chemin = CheminImage(url, jpg)
        file.Write(chemin, corps)
        local m = Material("data/" .. chemin, "smooth mips")
        if m and not m:IsError() then Images[url].mat = m else Echec(url, essai) end
    end, function()
        Echec(url, essai)
    end)
end

--- Rend le Material de cette image, ou nil tant qu'elle descend. `false` = echec definitif.
local function ImageDe(url)
    if not url or url == "" then return nil end

    local etat = Images[url]
    if etat then return etat.mat end

    Images[url] = { mat = nil }
    file.CreateDir("ark_academy")

    -- deja descendue (session precedente, ou prechargee) : tout de suite, sans reseau
    for _, jpg in ipairs({ true, false }) do
        local chemin = CheminImage(url, jpg)
        if file.Exists(chemin, "DATA") then
            local m = Material("data/" .. chemin, "smooth mips")
            if m and not m:IsError() then
                Images[url].mat = m
                return m
            end
        end
    end

    Telecharger(url, 1)
    return nil
end

--- Fait descendre en fond les images d'une epreuve, une par une (pas de rafale sur le hub).
function ACT.Precharger(urls)
    for i, url in ipairs(urls) do
        timer.Simple(0.25 * (i - 1), function() ImageDe(url) end)
    end
end



ACT.Etat   = ACT.Etat   or { ouverte = false }
ACT.Q      = ACT.Q      or nil

-- Les questions que l'eleve a CONFIRMEES. Gardees a l'echelle du module et pas dans le
-- panneau : la fenetre se rebatit a chaque question recue, et les ranger dedans les
-- effacerait a chaque fois.
--
-- Ce n'est pas un verrou. C'est un pense-bete : ce qui est fait, ce qui reste.
ACT.Confirmees = ACT.Confirmees or {}

-- VRAI TANT QUE L'ELEVE A LE CURSEUR DANS SON CHAMP DE REPONSE.
--
-- Il retient la reconstruction de la fenetre : un message d'etat arrive et la fenetre se
-- rebatit entierement, ce qui detruit le champ en cours de saisie. L'eleve tapait, son texte
-- partait au bout de 0,8 s, le serveur accusait reception par un etat — et son champ
-- disparaissait avec le curseur dedans.
ACT.Ecrit = false

-- La reponse ecrite pas encore partie, s'il y en a une. Les boutons de navigation
-- l'envoient AVANT de bouger : quitter la question sans que le texte parte, c'est perdre
-- ce qu'on vient d'ecrire, et l'eleve ne le decouvrirait qu'a la correction.
ACT.Pousser = nil
ACT.Prof   = ACT.Prof   or { ouverte = false, liste = {} }
ACT.Fenetre = ACT.Fenetre or nil

-- ── Le battement de fenêtre ─────────────────────────────────────────────────
--
--  UNE SECONDE, TANT QUE L'ÉPREUVE EST OUVERTE, indépendamment de l'écran.
--
--  Ce n'est pas un détail de cadence : mis dans le `Think` du panneau, il
--  suffirait de FERMER la copie pour ne plus rien émettre — le contournement le
--  plus court possible. Le timer vit donc à côté, et la fermeture du panneau
--  n'y change rien.
--
--  On envoie l'état ABSOLU (« au premier plan, oui ou non ») et pas la
--  transition : le premier battement suffit alors à décrire quelqu'un qui était
--  DÉJÀ ailleurs quand l'épreuve s'est ouverte.
local TIMER_BAT = "ARK_Academie_Battement"

--- Ce que l'élève voit de sa propre mesure. Compté ici parce que c'est ici
--- qu'on peut l'AFFICHER : une surveillance dont le surveillé ne sait rien
--- attrape moins de monde qu'un compteur qu'il a sous les yeux.
ACT.Hors = 0

local function Battre()
    local focalise = system.HasFocus() and not gui.IsGameUIVisible()
    if not focalise then ACT.Hors = ACT.Hors + 1 end

    net.Start("ARK_Academie_ActiviteBattement")
        net.WriteBool(focalise)
    net.SendToServer()
end

local function ReglerBattement(actif)
    if actif then
        if timer.Exists(TIMER_BAT) then return end
        timer.Create(TIMER_BAT, 1, 0, Battre)
    else
        timer.Remove(TIMER_BAT)
    end
end

-- ── LES TOUCHES, PENDANT QU'ON ECRIT ────────────────────────────────────────
--
--  Le serveur ignore deja `R` (lever la main, carnet) et `E` (se lever) pendant une
--  epreuve. Restent les commandes que le CLIENT declenche seul, sans rien demander a
--  personne — au premier rang desquelles le chat : taper « t'as vu » dans une reponse
--  ouvrait la fenetre de discussion sur le « t ».
--
--  PENDANT LA FRAPPE, LES TOUCHES SONT DES LETTRES — RIEN D'AUTRE.
--
--  La premiere version tenait une liste fermee de commandes a taire (chat, saut,
--  rechargement...). L'examen Chunin du 28/08 a montre pourquoi une liste perd
--  toujours : en tapant leur reponse, des eleves ouvraient la boutique, le menu
--  des emotes, le chat — chaque addon apporte ses binds, et la liste ne connait
--  que ceux d'hier. On inverse : TOUT est muet pendant la saisie.
--
--  UNE SEULE EXCEPTION, LA VOIX. Le push-to-talk n'ecrit rien dans le champ et
--  les eleves parlent au professeur en redigeant ; le taire n'aurait que des
--  inconvenients.
--
--  SEULEMENT PENDANT LA SAISIE. Hors du champ, l'eleve garde son jeu : il doit
--  pouvoir parler, regarder autour de lui, et repondre au professeur.
hook.Add("PlayerBindPress", "ARK_Academie_BindsPendantSaisie", function(_, bind, appuye)
    if not ACT.Ecrit then return end
    if not appuye then return end

    -- `bind` porte parfois des arguments (« +attack ; wait »). On compare sur le premier mot.
    local nom = string.lower(string.match(tostring(bind or ""), "^%s*(%S+)") or "")
    if nom == "+voicerecord" then return end
    return true
end)

-- ── L'écran de l'élève ──────────────────────────────────────────────────────

--- Decoupe un texte en lignes qui tiennent dans `largeur`. Rend les lignes et leur hauteur.
---
--- ON COUPE AUX ESPACES, et seulement en dernier recours au milieu d'un mot : un enonce
--- coupe au hasard se lit deux fois. Le cas du mot plus long que la ligne existe quand meme
--- (une adresse, un nom compose) — sans le traiter, il deborderait de la fiche en silence.
local function Envelopper(texte, police, largeur)
    surface.SetFont(police)
    local _, hauteur = surface.GetTextSize("Ag")
    hauteur = hauteur + 4

    local lignes, courante = {}, ""
    for mot in string.gmatch(tostring(texte or ""), "%S+") do
        -- Un mot seul plus large que la ligne : on le tranche, sinon il sortirait du cadre.
        while surface.GetTextSize(mot) > largeur and #mot > 1 do
            local coupe = #mot
            while coupe > 1 and surface.GetTextSize(string.sub(mot, 1, coupe)) > largeur do
                coupe = coupe - 1
            end
            if courante ~= "" then lignes[#lignes + 1] = courante courante = "" end
            lignes[#lignes + 1] = string.sub(mot, 1, coupe)
            mot = string.sub(mot, coupe + 1)
        end

        local essai = (courante == "") and mot or (courante .. " " .. mot)
        if courante == "" or surface.GetTextSize(essai) <= largeur then
            courante = essai
        else
            lignes[#lignes + 1] = courante
            courante = mot
        end
    end
    if courante ~= "" then lignes[#lignes + 1] = courante end
    if #lignes == 0 then lignes[1] = "" end

    return lignes, hauteur
end

local function Temps(s)
    s = math.max(0, math.floor(s or 0))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function Repondre(slot)
    net.Start("ARK_Academie_ActiviteRepond")
        net.WriteUInt(ACT.Q and ACT.Q.idx or 1, 5)
        net.WriteUInt(slot, 3)
    net.SendToServer()

    -- On coche TOUT DE SUITE : le serveur ne parle que s'il refuse, et attendre
    -- son accord ferait clignoter chaque clic d'un aller-retour réseau.
    ACT.Q.choisi = slot
    PAP.Son("plume")
end

local function Voir(idx)
    net.Start("ARK_Academie_ActiviteVoir")
        net.WriteUInt(math.Clamp(idx, 1, 31), 5)
    net.SendToServer()
end

--- Reconstruit le contenu de la copie. Appelé à chaque question reçue.
local function Batir(f)
    if not IsValid(f) or not IsValid(f.Body) then return end
    f.Body:Clear()

    -- Le champ de la question precedente n'existe plus : sa fonction d'envoi pointerait
    -- sur un panneau detruit.
    ACT.Pousser = nil

    local e = ACT.Etat
    local q = ACT.Q

    if not e.ouverte then
        PAP.Vide(f.Body, "Rien a faire", "Attendez la prochaine question.")
        return
    end

    if e.rendu then
        PAP.Vide(f.Body, "Copie rendue",
            "Vous pouvez vous lever. La correction arrivera a la fin de l'epreuve.")

        -- ELLE S'EFFACE D'ELLE-MEME. Une fois la copie partie il n'y a plus rien a faire
        -- dedans, et la laisser ouverte, c'est laisser une fenetre modale devant les yeux
        -- d'un eleve qui est redevenu libre. Deux secondes pour lire, puis on rend l'ecran.
        --
        -- `RouvrirSiEpreuve` ne la rappellera pas : elle ne revient que tant que la copie
        -- n'est PAS rendue.
        timer.Simple(2, function()
            if not IsValid(f) then return end
            if not ACT.Etat or not ACT.Etat.rendu then return end   -- l'etat a change entre-temps
            ACT.Fermer()
        end)
        return
    end

    if not q then
        PAP.Vide(f.Body, "...", "La question arrive.")
        Voir(e.actuelle or 1)
        return
    end

    -- ── L'ORDRE DE CREATION DECIDE DU DOCKING (CLAUDE.md §26) ───────────────────
    --
    --  On pose D'ABORD tout ce qui est ancre en bas, puis l'image prend ce qui reste.
    --
    --  C'EST L'INVERSE DE CE QU'IL Y AVAIT, et c'est le correctif. L'image reservait 260 px,
    --  l'enonce 118, et les reponses se partageaient les miettes : sur une fenetre de 640, la
    --  troisieme reponse etait deja hors de l'ecran. Un eleve chronometre ne defile pas pour
    --  trouver ses reponses. Elles reservent donc leur place, et l'image s'adapte — grande
    --  sur une question a deux reponses, plus modeste sur une question a six.

    local barre
    if e.examen then
        barre = vgui.Create("EditablePanel", f.Body)
        barre:Dock(BOTTOM)
        barre:SetTall(S(56))

        -- LA MESURE A SON PROPRE BANDEAU. Elle etait peinte par la FENETRE a 30 px du bas,
        -- c'est-a-dire par-dessus les boutons : les deux textes se chevauchaient. Deux
        -- panneaux ancres, eux, ne peuvent pas se marcher dessus.
        local mesure = vgui.Create("EditablePanel", f.Body)
        mesure:Dock(BOTTOM)
        mesure:SetTall(S(24))
        mesure.Paint = function(_, w, h)
            local m = ACT.Hors >= 15
                and ("Fenetre quittee : " .. Temps(ACT.Hors))
                or  "Le temps passe hors du jeu est releve pendant l'epreuve."
            PAP.Texte(m, PAP.F("Label"), S(UI.SP.lg), h * 0.5,
                ACT.Hors >= 15 and PAP.ROUGE or PAP.ENCRE_MORTE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- ── LES REPONSES, SANS DEFILEMENT ───────────────────────────────────────────
    if not q.libre then
        local n = #q.choix

        -- DEUX COLONNES DES QU'IL Y A DE QUOI. Six reponses sur une colonne, c'est un
        -- defilement ; sur deux, tout tient sous les yeux. Au-dela de huit on resserre
        -- aussi les lignes, parce qu'a ce moment-la c'est la hauteur qui manque.
        local cols   = (n >= 4) and 2 or 1
        local rangs  = math.max(1, math.ceil(n / cols))
        -- La hauteur brute d'abord : `PAP.Ligne` met l'echelle lui-meme, la lui donner
        -- deja mise a l'echelle la compterait deux fois.
        local hBrut  = (n > 8) and 46 or 56
        local hL     = S(hBrut)
        local ecart  = S(6)

        local grille = vgui.Create("EditablePanel", f.Body)
        grille:Dock(BOTTOM)
        grille:SetTall(rangs * hL + (rangs - 1) * ecart)
        grille:DockMargin(0, S(UI.SP.md), 0, S(UI.SP.sm))

        local cellules = {}
        for i, texte in ipairs(q.choix) do
            local ligne = PAP.Ligne(grille, { h = hBrut, clickable = true })
            -- ON LUI RETIRE SON DOCKING. `UI.Row` fait `Dock(TOP)` de lui-meme : sans ca,
            -- les deux mises en page se battent — le docking empile les six cases sur une
            -- colonne dans un panneau haut de trois rangs (donc quatre disparaissent), et
            -- les clics atterrissent sur des cases qui ne sont pas la ou elles sont
            -- peintes. La grille est la seule a savoir qu'il y a deux colonnes.
            ligne:Dock(NODOCK)
            ligne:DockMargin(0, 0, 0, 0)
            cellules[i] = ligne

            local lettre = A.LETTRES[i] or "?"

            ligne.PaintInner = function(_, w, h)
                local coche = ACT.Q and ACT.Q.choisi == i

                -- La case cochée à la plume : un rond d'encre, pas un fond coloré.
                -- Sur du papier, un rectangle qui s'éclaire ne veut rien dire.
                local cx, cy, r = S(28), h * 0.5, S(12)
                surface.SetDrawColor(PAP.C(PAP.ENCRE_PALE, 200))
                surface.DrawOutlinedRect(cx - r, cy - r, r * 2, r * 2, S(2))
                if coche then
                    surface.SetDrawColor(PAP.C(ENCRE_VERTE, 235))
                    surface.DrawRect(cx - r + S(4), cy - r + S(4),
                        r * 2 - S(8), r * 2 - S(8))
                end

                PAP.Texte(lettre, PAP.F("MainB"), S(52), h * 0.5,
                    coche and ENCRE_VERTE or PAP.ENCRE_PALE,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- ELLE PASSE A LA LIGNE, elle ne se coupe pas. En deux colonnes la largeur
                -- utile est divisee par deux : une reponse un peu longue finissait en points
                -- de suspension, et une reponse qu'on ne peut pas lire en entier n'est pas
                -- une reponse. Les lignes sont preparees dans `PerformLayout`, seul endroit
                -- ou la largeur d'une colonne est connue.
                local lignes = grille.Lignes and grille.Lignes[i]
                local hl = grille.HLigne or S(20)
                if not lignes then
                    PAP.Texte(texte, PAP.F("Main"), S(80), h * 0.5,
                        coche and PAP.ENCRE_FORT or PAP.ENCRE,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    return
                end
                local haut = h * 0.5 - (#lignes * hl) * 0.5
                for k, ligne in ipairs(lignes) do
                    PAP.Texte(ligne, PAP.F("Main"), S(80), haut + (k - 1) * hl,
                        coche and PAP.ENCRE_FORT or PAP.ENCRE,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end

            ligne.DoClick = function() Repondre(i) end
        end

        -- LA LARGEUR SE LIT DANS `PerformLayout`, jamais au moment du remplissage : le
        -- docking n'a pas encore donne sa taille, et tout se serait empile dans le coin.
        grille.PerformLayout = function(self, w)
            local cw = (w - (cols - 1) * ecart) / cols
            if cw <= 0 then return end

            -- ON DECOUPE ICI, parce que la largeur d'une colonne n'est connue que d'ici. On
            -- garde la reponse la plus longue comme etalon : des cases de hauteurs
            -- differentes obligeraient a suivre un decalage cumulatif colonne par colonne,
            -- pour un resultat qui ressemblerait a un mur casse.
            local dispo = cw - S(96)
            local maxi, hl = 1, S(20)
            self.Lignes = {}
            for i, texte in ipairs(q.choix) do
                local lignes, h1 = Envelopper(texte, PAP.F("Main"), math.max(dispo, S(40)))
                -- TROIS LIGNES AU PLUS : au-dela, la grille mangerait la place de l'image et
                -- de l'enonce. Les reponses sont bornees a 80 caracteres a l'ecriture, donc
                -- deux lignes suffisent en pratique.
                while #lignes > 3 do table.remove(lignes) end
                self.Lignes[i] = lignes
                hl = h1
                if #lignes > maxi then maxi = #lignes end
            end
            self.HLigne = hl

            -- La hauteur d'une case : celle d'avant tant qu'une seule ligne suffit, sinon
            -- juste ce qu'il faut pour les tenir.
            local hCase = math.max(hL, maxi * hl + S(18))
            local voulu = rangs * hCase + (rangs - 1) * ecart
            if math.abs(self:GetTall() - voulu) > 1 then
                self:SetTall(voulu)
                self:InvalidateParent(true)
            end

            for i, c in ipairs(cellules) do
                if IsValid(c) then
                    local col  = (i - 1) % cols
                    local rang = math.floor((i - 1) / cols)
                    c:SetPos(col * (cw + ecart), rang * (hCase + ecart))
                    c:SetSize(cw, hCase)
                end
            end
        end
    end

    -- ── L'ENONCE ────────────────────────────────────────────────────────────────
    -- Ancre EN BAS quand il y a une image, pour que celle-ci garde sa place au-dessus —
    -- c'est elle qu'on regarde d'abord quand la question porte sur un schema. Sans image,
    -- il remonte en tete, sinon un vide s'ouvrirait au-dessus de lui.
    local enonce = PAP.Fiche(f.Body, { h = 104 })
    enonce:Dock(q.img and BOTTOM or TOP)
    enonce:DockMargin(0, 0, 0, S(UI.SP.md))

    -- LA FICHE GRANDIT AVEC SON TEXTE. Envelopper sans ajuster la hauteur reviendrait a
    -- peindre les lignes en trop en dehors du cadre : c'est le meme resultat qu'avant, en
    -- moins visible. La largeur n'est connue qu'ici, donc le decoupage aussi.
    local ancienneMEP = enonce.PerformLayout
    enonce.PerformLayout = function(self, w, h)
        if ancienneMEP then ancienneMEP(self, w, h) end

        local dispo = w - S(UI.SP.lg) * 2
        if dispo <= 0 then return end

        local lignes, hl = Envelopper(q.texte, PAP.F("MainB"), dispo)
        -- SIX LIGNES AU PLUS. L'enonce est borne a 160 caracteres a l'ecriture, donc trois
        -- lignes suffisent en pratique ; le plafond est la pour qu'un sujet pose a la main
        -- ne mange jamais toute la fenetre et ne pousse pas les reponses dehors.
        while #lignes > 6 do table.remove(lignes) end
        self.Lignes, self.HLigne = lignes, hl

        local voulu = S(44) + #lignes * hl + S(14)
        -- Le garde-fou de la boucle : `SetTall` redemande une mise en page, donc on ne
        -- change la hauteur que si elle differe vraiment.
        if math.abs(self:GetTall() - voulu) > 1 then
            self:SetTall(voulu)
            self:InvalidateParent(true)
        end
    end

    enonce.PaintInner = function(self, w, h)
        PAP.Texte("QUESTION " .. q.idx .. " / " .. (e.total or 1),
            PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local lignes = self.Lignes
        if not lignes then
            -- Avant la premiere mise en page, on n'a pas encore de largeur : on ecrit la
            -- premiere ligne plutot que rien, elle sera remplacee a l'image suivante.
            PAP.Texte(q.texte, PAP.F("MainB"), S(UI.SP.lg), S(44),
                PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            return
        end
        for i, ligne in ipairs(lignes) do
            PAP.Texte(ligne, PAP.F("MainB"), S(UI.SP.lg), S(44) + (i - 1) * (self.HLigne or S(26)),
                PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    -- ── QUESTION OUVERTE : un champ, pas des cases ──────────────────────────────
    if q.libre then
        -- Il prend ce qui reste quand il n'y a pas d'image ; sinon il lui laisse la place.
        local fiche = PAP.Fiche(f.Body, { h = 200 })
        fiche:Dock(q.img and BOTTOM or FILL)
        fiche:DockMargin(0, 0, 0, S(UI.SP.md))

        local zone = vgui.Create("DTextEntry", fiche)
        zone:Dock(FILL)
        zone:DockMargin(S(UI.SP.lg), S(UI.SP.lg), S(UI.SP.lg), S(34))
        zone:SetMultiline(true)
        zone:SetFont(PAP.F("Main"))
        zone:SetDrawLanguageID(false)
        -- LES ACCENTS. Sans ca un eleve ne peut pas ecrire « chakra maitrise » correctement :
        -- GMod filtre le non-ASCII par defaut sur un champ de saisie.
        zone:SetAllowNonAsciiCharacters(true)
        zone:SetValue(q.ecrit or "")
        zone.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 12)
            surface.DrawRect(0, 0, w, h)
            self:DrawTextEntryText(PAP.ENCRE, PAP.ENCRE_PALE, PAP.ENCRE)
            if self:GetValue() == "" and not self:HasFocus() then
                PAP.Texte("Ecris ta reponse ici...", PAP.F("Main"), S(6), S(4),
                    PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end

        -- ── LE CLAVIER, RENDU AU CHAMP LE TEMPS D'ECRIRE ────────────────────────
        --
        --  `UI.Frame` coupe le clavier de toutes les fenetres de l'Academie
        --  (`SetKeyboardInputEnabled(false)`), et c'est voulu : un eleve doit pouvoir parler
        --  en jeu pendant qu'une fenetre est ouverte. `PAP.Champ` contourne ca en rallumant
        --  le clavier de la fenetre HOTE a la prise de focus ; ce champ-ci est un
        --  `DTextEntry` nu, il doit le faire lui-meme.
        --
        --  ON LE REND AU JEU DES LA PERTE DE FOCUS, et aussi a la fermeture : une fenetre
        --  fermee pendant qu'on ecrit laisserait le clavier confisque.
        -- Declares ICI, definis plus bas : `zone.OnRemove` a besoin d'eux, et il s'ecrit
        -- avant. `ACT.Pousser` ne conviendrait pas — il est reassigne a chaque
        -- reconstruction de la fenetre, et pousserait donc le texte dans le champ SUIVANT.
        local enVol, Pousser

        --  `IsValid` NE SUFFIT PAS QUAND C'EST LA FENETRE QUI PART.
        --
        --  `zone.OnRemove` se declenche aussi quand la fenetre entiere est retiree : le
        --  champ est un enfant, il meurt avec elle. A cet instant `f` est deja MARQUEE POUR
        --  DESTRUCTION — l'enveloppe Lua passe encore `IsValid`, mais toucher une methode
        --  leve « Tried to use a NULL Panel! ». C'etait 96 occurrences au journal, une par
        --  fermeture d'epreuve, chez tous les eleves qui avaient ecrit une reponse.
        --
        --  `IsMarkedForDeletion` est le test exact : vrai des l'appel a `Remove()`, donc il
        --  couvre la croix, ECHAP et les retraits explicites sans qu'on ait a poser un
        --  drapeau a chaque endroit qui ferme.
        --
        --  Ne rien faire est CORRECT ici : une fenetre qui disparait rend le clavier au jeu
        --  d'elle-meme. Le seul cas qui comptait vraiment — perdre le focus en cours de
        --  frappe — passe par `OnLoseFocus`, ou la fenetre est bien vivante.
        local function ClavierAuChamp(pris)
            if not IsValid(f) then return end
            if f.IsMarkedForDeletion and f:IsMarkedForDeletion() then return end
            f:SetKeyboardInputEnabled(pris and true or false)
        end

        -- ── LE SERVEUR DOIT SAVOIR QU'ON ECRIT ──────────────────────────────────
        --
        --  `ACT.Ecrit` ne vit que sur ce client, et le blocage de binds au-dessus ne muselle
        --  que des commandes LOCALES. Les crochets de touche du serveur, eux, se declenchent
        --  quand meme — et ESPACE y sert de sortie de secours du siege. Un eleve qui redigeait
        --  se levait donc a chaque espace, sa derniere frappe etait refusee (« il faut etre
        --  assis »), et il retrouvait son ancien texte : sa reponse semblait s'effacer.
        --
        --  On le dit a l'entree ET a la sortie du champ. Cote serveur le drapeau PERIME tout
        --  seul, donc un client qui meurt sans prevenir ne reste pas colle a sa chaise.
        local function DireLaSaisie(dedans)
            net.Start("ARK_Academie_ActiviteSaisie")
                net.WriteBool(dedans and true or false)
            net.SendToServer()
        end

        --  LE DRAPEAU SERVEUR EXPIRE (12 s) : sans ce rappel, un eleve qui reflechit plus
        --  longtemps qu'une phrase reprendrait un espace en pleine figure.
        local rappel = "ArkAcademieSaisie_" .. q.idx
        local function TenirLaSaisie(tenir)
            timer.Remove(rappel)
            if not tenir then return end
            timer.Create(rappel, 5, 0, function()
                if not IsValid(zone) or not zone:HasFocus() then timer.Remove(rappel) return end
                DireLaSaisie(true)
            end)
        end

        zone.OnGetFocus = function()
            ACT.Ecrit = true
            ClavierAuChamp(true)
            DireLaSaisie(true)
            TenirLaSaisie(true)
        end

        -- LE DERNIER TEXTE PART AVANT QUE LE CHAMP NE MEURE, et le differe en attente est
        -- annule dans la foulee. Sans ce passage, changer de question dans les 0,8 s qui
        -- suivent une frappe perdait la phrase en cours : le minuteur se declenchait apres
        -- la destruction du champ et sortait sans rien envoyer.
        zone.OnRemove = function()
            ACT.Ecrit = false
            if enVol then timer.Remove(enVol) enVol = nil end
            if Pousser then Pousser() end
            ClavierAuChamp(false)
            -- On rend ESPACE au siege : la fenetre part, plus personne n'ecrit.
            TenirLaSaisie(false)
            DireLaSaisie(false)
        end

        -- ON N'ENVOIE PAS A CHAQUE TOUCHE. Une reponse de six cents caracteres ferait six
        -- cents messages reseau. On envoie quand l'eleve s'arrete d'ecrire, et de toute
        -- facon a la perte du focus — c'est la que le texte est fini.
        Pousser = function()
            -- LE MINUTEUR SURVIT AU PANNEAU, ET C'EST TOUT LE PROBLEME.
            --
            -- `OnTextChanged` arme un differe de 0,8 s. Si dans cet intervalle l'eleve
            -- change de question, ferme sa fenetre, ou voit l'epreuve se terminer, le champ
            -- est detruit — mais le minuteur, lui, se declenche quand meme et lit un
            -- panneau mort. `GetValue` levait alors « Tried to use a NULL Panel! » : 335
            -- occurrences au journal, chez tous les eleves qui ecrivaient.
            --
            -- On ne perd rien en sortant ici : `OnLoseFocus` et `OnRemove` poussent deja le
            -- texte pendant que le champ est vivant.
            if not IsValid(zone) then return end

            local v = string.sub(zone:GetValue() or "", 1, 600)
            if v == (q.ecrit or "") then return end
            q.ecrit = v
            net.Start("ARK_Academie_ActiviteEcrire")
                net.WriteUInt(q.idx, 5)
                net.WriteString(v)
            net.SendToServer()
        end
        zone.OnTextChanged = function()
            if enVol then timer.Remove(enVol) end
            enVol = "ArkAcademieEcrire_" .. q.idx
            timer.Create(enVol, 0.8, 1, Pousser)
        end
        zone.OnLoseFocus = function(self)
            if enVol then timer.Remove(enVol) enVol = nil end
            Pousser()
            self:SetText(q.ecrit or "")
            ACT.Ecrit = false
            ClavierAuChamp(false)
            TenirLaSaisie(false)
            DireLaSaisie(false)
        end

        -- La barre du bas s'en sert avant de changer de question : le texte part meme si
        -- l'eleve clique directement sur SUIVANTE sans quitter le champ.
        ACT.Pousser = function()
            if enVol then timer.Remove(enVol) enVol = nil end
            Pousser()
        end

        fiche.PaintInner = function(_, w, h)
            PAP.Texte("Ta reponse sera relue par le professeur — elle n'est pas corrigee "
                .. "automatiquement.", PAP.F("Label"), S(UI.SP.lg), h - S(26),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    -- ── L'IMAGE PREND CE QUI RESTE ──────────────────────────────────────────────
    if q.img then
        local cadre = PAP.Fiche(f.Body, { h = 160 })
        cadre:Dock(FILL)
        cadre:DockMargin(0, 0, 0, S(UI.SP.md))
        cadre.PaintInner = function(_, w, h)
            local m = ImageDe(q.img)
            if m == false then
                PAP.Texte("Image indisponible", PAP.F("Label"), w / 2, h / 2,
                    PAP.ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end
            if not m then
                PAP.Texte("Chargement de l'image...", PAP.F("Label"), w / 2, h / 2,
                    PAP.ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end
            -- On garde les PROPORTIONS : une image ecrasee sur un schema de moudras rend
            -- les positions de doigts fausses, ce qui est pire que pas d'image du tout.
            local iw, ih = m:Width(), m:Height()
            if iw <= 0 or ih <= 0 then return end
            local ech = math.min((w - S(20)) / iw, (h - S(20)) / ih)
            local dw, dh = iw * ech, ih * ech
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(m)
            surface.DrawTexturedRect((w - dw) / 2, (h - dh) / 2, dw, dh)
        end
    end

    if not barre then return end

    -- En examen, on navigue soi-même, et on rend sa copie quand on a fini.
    -- CHANGER DE QUESTION ENVOIE CE QUI EST ECRIT. Sans ca, un eleve qui redige puis
    -- clique aussitot sur SUIVANTE perd son paragraphe : le champ n'a jamais perdu le
    -- focus, donc rien n'est parti.
    local function Aller(vers)
        if ACT.Pousser then ACT.Pousser() end
        PAP.Son("page")
        Voir(math.Clamp(vers, 1, e.total or 1))
    end

    local prec = PAP.Bouton(barre, "PRECEDENTE", { style = "ghost", h = 52 })
    prec:Dock(LEFT)
    prec:SetWide(S(150))
    prec.DoClick = function() Aller(q.idx - 1) end

    local suiv = PAP.Bouton(barre, "SUIVANTE", { style = "ghost", h = 52 })
    suiv:Dock(LEFT)
    suiv:DockMargin(S(UI.SP.sm), 0, 0, 0)
    suiv:SetWide(S(150))
    suiv.DoClick = function() Aller(q.idx + 1) end

    -- CONFIRMER : « celle-la est faite, je passe a la suite ». C'est le geste normal
    -- d'un eleve qui avance ; PRECEDENTE et SUIVANTE restent pour revenir se relire.
    local deja = ACT.Confirmees[q.idx]
    local ok = PAP.Bouton(barre,
        deja and "REPONSE CONFIRMEE" or "CONFIRMER MA REPONSE",
        { style = deja and "success" or "primary", h = 52 })
    ok:Dock(FILL)
    ok:DockMargin(S(UI.SP.sm), 0, S(UI.SP.sm), 0)
    ok.DoClick = function()
        if ACT.Pousser then ACT.Pousser() end

        -- CONFIRMER LE VIDE N'A PAS DE SENS. Le bouton sert a se rassurer sur ce qui est
        -- fait : le laisser marquer une question sans reponse rendrait le pense-bete
        -- menteur, et l'eleve rendrait sa copie en croyant l'avoir remplie.
        local repondu
        if q.libre then
            repondu = (q.ecrit or "") ~= ""
        else
            repondu = q.choisi ~= nil
        end
        if not repondu then
            PAP.Son("rature")
            PAP.Prevenir({
                title = "AUCUNE REPONSE",
                text  = q.libre
                    and "Ecrivez votre reponse avant de confirmer."
                    or  "Choisissez une reponse avant de confirmer.",
            })
            return
        end

        -- LE SERVEUR FIGE, PAS NOUS. Sans ce message, la case restait modifiable de son
        -- cote : le pense-bete disait « confirmee » et l'epreuve acceptait encore des
        -- changements, ce qui est la pire des deux moities.
        net.Start("ARK_Academie_ActiviteConfirmer")
            net.WriteUInt(q.idx, 5)
        net.SendToServer()

        ACT.Confirmees[q.idx] = true
        PAP.Son("cachet")

        -- La derniere : on ne va nulle part, on propose de rendre. Reafficher la meme
        -- question sans un mot laisserait croire que le clic n'a rien fait.
        if q.idx >= (e.total or 1) then
            local reste = 0
            for i = 1, (e.total or 1) do
                if not ACT.Confirmees[i] then reste = reste + 1 end
            end
            f:Rebatir()
            PAP.Prevenir({
                title = reste == 0 and "TOUT EST CONFIRME" or "DERNIERE QUESTION",
                text  = reste == 0
                    and "Vous pouvez rendre votre copie."
                    or  ("Il reste " .. reste .. " question(s) sans reponse confirmee. "
                         .. "Utilisez PRECEDENTE pour y revenir."),
            })
            return
        end

        Voir(q.idx + 1)
    end

    -- « RENDRE MA COPIE » N'APPARAIT QU'A LA DERNIERE QUESTION. Rendre est irreversible ;
    -- pose des la premiere question, a portee de clic d'un bouton qu'on utilise treize fois
    -- de suite, il finit par etre clique par erreur. Tant qu'il reste des questions, la
    -- seule sortie est d'avancer.
    if q.idx < (e.total or 1) then return end

    local rendre = PAP.Bouton(barre, "RENDRE MA COPIE", { style = "primary", h = 52 })
    rendre:Dock(RIGHT)
    rendre:SetWide(S(210))
    rendre:DockMargin(S(UI.SP.sm), 0, 0, 0)
    rendre.DoClick = function()
        PAP.Confirmer({
            title   = "RENDRE LA COPIE",
            text    = (function()
                local reste = 0
                for i = 1, (e.total or 1) do
                    if not ACT.Confirmees[i] then reste = reste + 1 end
                end
                -- ON COMPTE AVANT DE DEMANDER. Rendre est definitif : l'eleve doit
                -- apprendre ici, et pas a la correction, qu'il laisse des questions
                -- derriere lui.
                if reste > 0 then
                    return reste .. " question(s) ne sont pas confirmees. Vos reponses "
                        .. "seront definitives et vous ne pourrez plus revenir dessus."
                end
                return "Vos reponses seront definitives et vous ne pourrez plus "
                    .. "revenir dessus."
            end)(),
            confirm = "RENDRE",
            onConfirm = function()
                net.Start("ARK_Academie_ActiviteRendre")
                net.SendToServer()
            end,
        })
    end
end

function ACT.Ouvrir()
    if not Charte() then return end
    if IsValid(ACT.Fenetre) then ACT.Fenetre:Remove() end

    local e = ACT.Etat
    if not e.ouverte then return end

    local f = PAP.Fenetre({
        title  = e.examen and "EXAMEN" or "QUESTION",
        sub    = e.titre or "",
        w      = 900, h = 640,
        accent = e.examen and PAP.ROUGE or PAP.ENCRE,
        -- PAS DE VOILE (04/11/2026, Slayn : « quand un examen est lance, tout disparait, les
        -- HUD, les places, nous »). Le voile des fenetres ARK_UI noircit l'ecran a 75 % :
        -- pour une copie qui reste ouverte toute l'epreuve, la salle, les eleves et les HUD
        -- disparaissaient derriere. La copie se pose sur la salle, qui reste visible.
        dim    = false,
        -- LE TITRE DANS LA MEME POLICE QUE LE RESTE DE L'ECRAN. Les fenetres de l'Academie
        -- titrent en Caveat, une ecriture manuscrite ; ici les boutons et les etiquettes
        -- sont deja en Chinese Rocks, et le titre detonnait.
        titrePolice = UI.F("Display"),
    })
    if not IsValid(f) then return end

    ACT.Fenetre = f
    f.Rebatir = function() Batir(f) end

    -- Fermee par la croix ou par autre chose : tant que la copie n'est pas rendue, elle
    -- revient (voir `RouvrirSiEpreuve`).
    f.OnRemove = function()
        if ACT.Fenetre == f then ACT.Fenetre = nil end
        ACT.RouvrirSiEpreuve()
    end

    -- LE CHRONOMÈTRE EST PEINT, PAS RECONSTRUIT. Un panneau rebâti chaque
    -- seconde perdrait le survol, le défilement et le clic en cours.
    local anciennePeinture = f.PaintOver
    f.PaintOver = function(self, w, h)
        if anciennePeinture then anciennePeinture(self, w, h) end
        if not ACT.Etat.ouverte then return end

        if ACT.Etat.fin then
            local reste = ACT.Etat.fin - CurTime()

            -- LA DERNIERE PHRASE PART AVANT LA CLOCHE. Le texte est envoye avec 0,8 s de
            -- retard (sinon ce serait un message par touche), et le serveur refuse tout ce
            -- qui arrive apres la fin : sans ce coup de pouce, l'eleve qui ecrivait encore
            -- perdait sa derniere phrase sans jamais savoir pourquoi.
            if reste <= 3 and not ACT.PousseFin and ACT.Pousser then
                ACT.PousseFin = true
                ACT.Pousser()
            elseif reste > 5 then
                ACT.PousseFin = nil
            end
            -- A GAUCHE DU CACHET, pas dessous. Le cachet de l'etablissement est pose a
            -- `pw - S(88)` avec un rayon de `S(46)` : il occupe la bande `pw-134` a
            -- `pw-42`, et le chronometre aligne a droite sur `pw-46` tombait pile dedans.
            -- Un compte a rebours a moitie masque, sur une epreuve chronometree, c'est la
            -- seule information que l'eleve regarde vraiment.
            PAP.Texte(Temps(reste), UI.F("Num"), w - S(150), S(30),
                reste < 30 and PAP.ROUGE or PAP.ENCRE_FORT,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end

        -- LA MESURE EST ANNONCÉE, ET SON RÉSULTAT AUSSI. La dissuasion visible
        -- attrape plus de monde que la détection invisible, et elle a
        -- l'avantage d'être honnête : celui qui quitte la fenêtre sait ce que
        -- le professeur lira à la fin.
        -- LA MESURE EST DESCENDUE DANS SON PROPRE BANDEAU (voir `Batir`). Peinte ici, a
        -- 30 px du bas de la FENETRE, elle tombait par-dessus les boutons de navigation :
        -- deux textes au meme endroit, dont aucun ne se lisait.
    end

    Batir(f)
    if not ACT.Q then Voir(e.actuelle or 1) end
end

--- Ferme la copie. Le battement, lui, CONTINUE : c'est ce qui empêche « je
--- ferme le panneau » d'être un moyen de ne plus être mesuré.
function ACT.Fermer()
    if IsValid(ACT.Fenetre) then ACT.Fenetre:Remove() end
    ACT.Fenetre = nil
end

--- La copie se rouvre TOUTE SEULE tant qu'elle n'est pas rendue.
---
--- LA RAISON EST UN PIEGE QU'ON VIENT DE POSER. On ne peut plus quitter sa chaise avant
--- d'avoir rendu ; un eleve qui fermait sa fenetre au croix se retrouvait donc assis, sans
--- copie a l'ecran et sans moyen de la rappeler — la seule porte etait une commande console
--- que personne ne connait.
---
--- On ne l'empeche pas de cliquer sur la croix : on la lui rend, avec un mot. C'est la meme
--- regle que le siege, dite deux fois — une epreuve commencee se termine.
--- Champ de table, pas `local` : elle est appelee depuis `ACT.Ouvrir`, declaree PLUS HAUT.
--- Un `local` reference avant sa declaration se resout en une GLOBALE nil — ca ne plante pas
--- au chargement, ca plante le jour ou un eleve ferme sa copie.
function ACT.RouvrirSiEpreuve()
    local e = ACT.Etat
    if not e or not e.ouverte or not e.examen or e.rendu then return end
    if IsValid(ACT.Fenetre) then return end

    -- Au tour suivant : rouvrir DANS le `OnRemove` du panneau qu'on est en train de
    -- detruire laisserait une fenetre a moitie batie.
    timer.Simple(0, function()
        local etat = ACT.Etat
        if not etat or not etat.ouverte or not etat.examen or etat.rendu then return end
        if IsValid(ACT.Fenetre) then return end
        ACT.Ouvrir()
        if ARK_SendNotification then
            ARK_SendNotification(LocalPlayer(), "Examen",
                "Rendez votre copie pour quitter l'epreuve.", "info", 5)
        end
    end)
end

function ACT.Basculer()
    if IsValid(ACT.Fenetre) then ACT.Fermer() else ACT.Ouvrir() end
end

concommand.Add("ark_academie_copie", ACT.Basculer)

-- ── Réception ───────────────────────────────────────────────────────────────

net.Receive("ARK_Academie_ActiviteEtat", function()
    -- LA CHARTE D'ABORD. `PAP` n'est rempli que par `Charte()` : sans cet appel, le tout
    -- premier message recu par un eleve qui n'a ouvert aucune autre fenetre de l'academie
    -- plantait sur `PAP.Son`, et l'erreur coupait le handler AVANT `ACT.Ouvrir()` — la
    -- fenetre d'examen ne s'ouvrait jamais, sans un mot pour l'eleve.
    --
    -- On ne sort PAS quand elle echoue : ce message porte l'etat de l'activite, et
    -- l'ignorer laisserait l'eleve sur un etat perime. On lit tout, et on protege
    -- seulement ce qui a besoin de l'interface.
    local pret = Charte()

    local ouverte = net.ReadBool()
    local ancien  = ACT.Etat
    local avant   = ACT.Etat.ouverte
    local avantQ  = ACT.Etat.actuelle

    if not ouverte then
        ACT.Etat = { ouverte = false }
        ACT.Q    = nil
        -- CEINTURE. `zone.OnRemove` remet ce drapeau a zero, mais s'il manquait une fois,
        -- l'eleve garderait un clavier muet apres la fin de l'epreuve — sans rien pour le
        -- lui expliquer. L'activite fermee, plus personne n'ecrit.
        ACT.Ecrit = false
        ReglerBattement(false)
        if avant then ACT.Fermer() end
        return
    end

    local e = {
        ouverte  = true,
        examen   = net.ReadBool(),
        titre    = net.ReadString(),
        actuelle = net.ReadUInt(5),
        total    = net.ReadUInt(5),
    }
    e.fin    = net.ReadBool() and net.ReadFloat() or nil
    e.rendu  = net.ReadBool()
    e.faites = net.ReadUInt(5)

    -- UNE NOUVELLE EPREUVE, DES CONFIRMATIONS NEUVES. Sans cette remise a zero, les
    -- questions confirmees au controle de ce matin s'afficheraient comme faites a celui
    -- de cet apres-midi, et l'eleve rendrait une copie blanche en croyant l'avoir remplie.
    if not avant or e.titre ~= (ACT.Etat and ACT.Etat.titre) then
        ACT.Confirmees = {}
    end

    ACT.Etat = e
    ReglerBattement(e.examen and not e.rendu)

    -- La question a changé : la précédente ne vaut plus rien.
    if avantQ ~= e.actuelle then ACT.Q = nil end

    -- L'OUVERTURE EST AUTOMATIQUE. C'est la seule façon qu'un élève assis
    -- apprenne qu'on l'interroge : il ne va pas deviner une touche, et `E` ne
    -- peut pas servir — assis, `E` fait se lever.
    if not pret then return end   -- l'etat est range ; l'interface suivra au prochain message

    if not avant then
        PAP.Son("ouvre")
        ACT.Ouvrir()
    elseif IsValid(ACT.Fenetre) and ACT.Fenetre.Rebatir then
        -- PAS SOUS LES DOIGTS DE QUELQU'UN QUI ECRIT. Rebatir vide le corps de la fenetre :
        -- le champ de reponse, son curseur et sa saisie partent avec. Tant que l'eleve a le
        -- curseur dedans et que la question n'a pas change, on garde l'ecran tel quel —
        -- l'etat est deja range, l'affichage se remettra a jour des qu'il cliquera ailleurs.
        --
        -- Une activite qui SE FERME passe quand meme : `avant` est alors faux, ou la sortie
        -- anticipee plus haut a deja tout demonte.
        if ACT.Ecrit and avantQ == e.actuelle then return end

        -- LA PAGE NE SE REBATIT QUE SI ELLE CHANGE (04/11/2026, Slayn : « a chaque reponse
        -- cochee, ca refresh la page »). Le serveur renvoie l'etat apres CHAQUE reponse (le
        -- compteur de questions traitees) : la copie entiere etait detruite et rebatie, image
        -- comprise, pour un nombre qu'elle n'affiche meme pas. La coche se peint deja d'elle-
        -- meme (ACT.Q.choisi), le chronometre aussi (ACT.Etat.fin, dans PaintOver).
        local change = ancien.examen ~= e.examen or ancien.titre ~= e.titre
            or ancien.actuelle ~= e.actuelle or ancien.total ~= e.total or ancien.rendu ~= e.rendu
        if not change then return end
        ACT.Fenetre:Rebatir()
    end
end)

-- LES IMAGES DE L'EXAMEN, A L'OUVERTURE. En examen l'eleve feuillette librement toutes
-- les questions : descendre leurs images d'avance ne revele rien, et tourner la page
-- n'attend plus le hub. (Rien de tel en questionnaire pilote : la question suivante
-- n'y est pas encore posee.)
net.Receive("ARK_Academie_ActiviteImages", function()
    local n, urls = net.ReadUInt(5), {}
    for i = 1, n do urls[i] = net.ReadString() end
    ACT.Precharger(urls)
end)

net.Receive("ARK_Academie_ActiviteQuestion", function()
    local q = { idx = net.ReadUInt(5), texte = net.ReadString(), choix = {} }
    local img = net.ReadString()
    q.img = img ~= "" and img or nil
    q.libre = net.ReadBool()
    q.ecrit = net.ReadString()
    -- LA CONFIRMATION VIENT DU SERVEUR. Gardee ici seule, elle disparaissait a la
    -- reconstruction de la fenetre et ne correspondait pas forcement a ce que le serveur
    -- acceptait encore.
    q.confirmee = net.ReadBool()
    local n = net.ReadUInt(3)
    for i = 1, n do q.choix[i] = net.ReadString() end

    local slot = net.ReadUInt(3)
    q.choisi = slot > 0 and slot or nil

    ACT.Q = q
    -- Le pense-bete suit ce que le serveur retient, jamais l'inverse.
    ACT.Confirmees[q.idx] = q.confirmee or nil
    if IsValid(ACT.Fenetre) and ACT.Fenetre.Rebatir then ACT.Fenetre:Rebatir() end
end)

-- ── La correction ───────────────────────────────────────────────────────────

net.Receive("ARK_Academie_ActiviteBilan", function()
    local titre  = net.ReadString()
    local note   = net.ReadFloat()
    local justes = net.ReadUInt(5)
    local total  = net.ReadUInt(5)
    local hors   = net.ReadUInt(16)
    local mesure = net.ReadBool()
    -- Combien de questions attendent la main de l'instructeur.
    local aLaMain = net.ReadUInt(5)

    local lignes = {}
    local n = net.ReadUInt(5)
    for i = 1, n do
        lignes[i] = { bonne = net.ReadUInt(3), donnee = net.ReadUInt(3) }
    end

    if not Charte() then return end

    ACT.Fermer()
    ReglerBattement(false)
    ACT.Hors = 0
    PAP.Son("cachet")

    local f = PAP.Fenetre({
        title = "CORRECTION", sub = titre,
        w = 720, h = 620, accent = ENCRE_VERTE,
    })
    if not IsValid(f) then return end

    local entete = PAP.Fiche(f.Body, { h = 104 })
    entete:Dock(TOP)
    entete:DockMargin(0, 0, 0, S(UI.SP.md))
    -- UN ZERO N'EST PAS UNE NOTE QUAND RIEN N'A ETE CORRIGE.
    --
    -- La note affichee ici ne vient que des cases cochees. Sur une epreuve entierement
    -- REDIGEE il n'y a rien a cocher : l'eleve rendait sa copie et lisait « 0.0 » comme un
    -- verdict, alors que l'instructeur n'avait pas encore lu une seule ligne. On ne montre
    -- donc un chiffre que s'il correspond a quelque chose de reellement corrige.
    local toutALaMain = aLaMain > 0 and total <= 0

    entete.PaintInner = function(_, w, h)
        if toutALaMain then
            PAP.Texte("Copie rendue — correction a la main",
                PAP.F("Main"), S(UI.SP.lg), h * 0.38,
                PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            PAP.Texte(aLaMain .. (aLaMain > 1 and " questions attendent " or " question attend ")
                .. "la lecture de votre instructeur.",
                PAP.F("Petit"), S(UI.SP.lg), h * 0.68,
                PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            PAP.Cachet(w - S(150), h * 0.5, S(56), PAP.ENCRE_MORTE, -12)
            return
        end

        PAP.Texte(justes .. " / " .. total .. " bonnes reponses",
            PAP.F("Main"), S(UI.SP.lg), aLaMain > 0 and h * 0.38 or h * 0.5,
            PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Epreuve MIXTE : le chiffre est vrai, mais il ne couvre qu'une partie du sujet.
        -- Le dire evite qu'un eleve conteste une note qui n'est pas encore la sienne.
        if aLaMain > 0 then
            PAP.Texte("+ " .. aLaMain .. (aLaMain > 1 and " questions redigees, corrigees a la main"
                    or " question redigee, corrigee a la main"),
                PAP.F("Petit"), S(UI.SP.lg), h * 0.68,
                PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        PAP.Texte(string.format("%.1f", note), UI.F("NumBig"),
            w - S(UI.SP.lg), h * 0.5, PAP.ENCRE_FORT,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        PAP.Cachet(w - S(150), h * 0.5, S(56), PAP.ROUGE, -12)
    end

    local liste = PAP.Defilement(f.Body)
    liste:Dock(FILL)

    for i, l in ipairs(lignes) do
        local ligne = PAP.Ligne(liste, { h = 50 })
        ligne:Dock(TOP)
        ligne:DockMargin(0, 0, 0, S(UI.SP.xs))

        -- 7/7 = SENTINELLE « QUESTION REDIGEE » (voir l'emetteur serveur : le champ fait
        -- 3 bits et LETTRES s'arrete a 6). Une redaction n'a ni lettre donnee ni lettre
        -- attendue : l'afficher comme un QCM produisait « rien · attendu ? » en rouge
        -- chez un eleve qui avait ecrit — sa reponse attend un professeur, pas une lettre.
        local redigee = l.bonne == 7
        local juste = not redigee and l.donnee > 0 and l.donnee == l.bonne
        ligne.PaintInner = function(_, w, h)
            PAP.Texte("Question " .. i, PAP.F("Main"), S(UI.SP.lg), h * 0.5,
                PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if redigee then
                PAP.Texte("rédigée — relue par le professeur",
                    PAP.F("Petit"), w - S(UI.SP.lg), h * 0.5,
                    PAP.ENCRE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                return
            end

            local dit = l.donnee > 0 and (A.LETTRES[l.donnee] or "?") or "rien"
            PAP.Texte(juste and ("juste : " .. dit)
                    or (dit .. "  ·  attendu " .. (A.LETTRES[l.bonne] or "?")),
                PAP.F("Petit"), w - S(UI.SP.lg), h * 0.5,
                juste and ENCRE_VERTE or PAP.ROUGE,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- Le relevé de fenêtre est dit à l'élève AUSSI, et dans les mêmes termes
    -- qu'au professeur. Une mesure qu'on ne montre qu'à l'accusateur n'est pas
    -- contestable, donc pas défendable.
    if mesure and hors >= 15 then
        local pied = PAP.Fiche(f.Body, { h = 58, accent = PAP.ROUGE })
        pied:Dock(BOTTOM)
        pied:DockMargin(0, S(UI.SP.sm), 0, 0)
        pied.PaintInner = function(_, w, h)
            PAP.Texte("Fenetre quittee : " .. Temps(hors)
                .. "  ·  releve transmis a l'instructeur",
                PAP.F("Petit"), S(UI.SP.lg), h * 0.5,
                PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end)

-- ── Le resultat d'un examen officiel ────────────────────────────────────────
--
--  Envoye par l'Examinateur automatique des que la copie est rendue (ou ramassee). Il dit
--  la note, le verdict et le grade, et juste/faux par question — JAMAIS la bonne reponse :
--  les questions viennent d'une banque reutilisee d'une session a l'autre.
net.Receive("ARK_Academie_ExamenResultat", function()
    local titre   = net.ReadString()
    local note    = net.ReadFloat()
    local seuil   = net.ReadFloat()
    local admis   = net.ReadBool()
    local justes  = net.ReadUInt(5)
    local total   = net.ReadUInt(5)
    local grade   = net.ReadString()
    local statut  = net.ReadString()
    local message = net.ReadString()
    local lignes  = {}
    local n = net.ReadUInt(5)
    for i = 1, n do lignes[i] = net.ReadBool() end

    if not Charte() then return end

    ACT.Fermer()
    ReglerBattement(false)
    ACT.Hors = 0
    PAP.Son("cachet")

    local f = PAP.Fenetre({
        title = admis and "ADMIS" or "AJOURNE", sub = titre,
        w = 720, h = 620, accent = admis and ENCRE_VERTE or PAP.ROUGE,
    })
    if not IsValid(f) then return end

    local verdict
    if not admis then
        verdict = string.format("Il fallait %s/20. Un rattrapage vous sera propose.", string.format("%g", seuil))
    elseif statut == "donne" then
        verdict = "Vous etes desormais " .. grade .. "."
    elseif statut == "en_attente" then
        verdict = "Grade " .. grade .. " en cours d'attribution..."
    else
        verdict = "Grade non attribue : " .. (message ~= "" and message or "la direction est prevenue") .. "."
    end

    local entete = PAP.Fiche(f.Body, { h = 120 })
    entete:Dock(TOP)
    entete:DockMargin(0, 0, 0, S(UI.SP.md))
    entete.PaintInner = function(_, w, h)
        PAP.Texte(justes .. " / " .. total .. " bonnes reponses", PAP.F("Main"), S(UI.SP.lg), h * 0.32,
            PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        PAP.Texte(verdict, PAP.F("Petit"), S(UI.SP.lg), h * 0.68,
            admis and ENCRE_VERTE or PAP.ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        PAP.Texte(string.format("%.1f", note), UI.F("NumBig"), w - S(UI.SP.lg), h * 0.5, PAP.ENCRE_FORT,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        PAP.Cachet(w - S(150), h * 0.5, S(56), admis and ENCRE_VERTE or PAP.ROUGE, -12)
    end

    local liste = PAP.Defilement(f.Body)
    liste:Dock(FILL)
    for i, juste in ipairs(lignes) do
        local ligne = PAP.Ligne(liste, { h = 44 })
        ligne:Dock(TOP)
        ligne:DockMargin(0, 0, 0, S(UI.SP.xs))
        ligne.PaintInner = function(_, w, h)
            PAP.Texte("Question " .. i, PAP.F("Main"), S(UI.SP.lg), h * 0.5, PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            PAP.Texte(juste and "juste" or "faux", PAP.F("Petit"), w - S(UI.SP.lg), h * 0.5,
                juste and ENCRE_VERTE or PAP.ROUGE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end)

-- ── Le bandeau du professeur ────────────────────────────────────────────────

net.Receive("ARK_Academie_ActiviteProf", function()
    if not net.ReadBool() then ACT.Prof = { ouverte = false, liste = {} } return end

    -- IL LES VOIT TOUTES. Un examen de Chunin et un questionnaire de Genin peuvent tourner
    -- en meme temps : n'en afficher qu'un laisserait le professeur sans nouvelles de la
    -- moitie de sa classe.
    local liste = {}
    local n = net.ReadUInt(3)
    for i = 1, n do
        local p = {
            num      = net.ReadUInt(3),
            cible    = net.ReadString(),
            titre    = net.ReadString(),
            examen   = net.ReadBool(),
            actuelle = net.ReadUInt(5),
            total    = net.ReadUInt(5),
            presents = net.ReadUInt(6),
            repondu  = net.ReadUInt(6),
            rendus   = net.ReadUInt(6),
        }
        p.fin = net.ReadBool() and net.ReadFloat() or nil

        p.repartition = {}
        local nr = net.ReadUInt(3)
        for k = 1, nr do p.repartition[k] = net.ReadUInt(6) end
        p.bonne = net.ReadUInt(3)

        liste[i] = p
    end

    -- L'INSTANT DE RECEPTION, pour que le bandeau puisse expirer. Voir `HUDPaint`.
    ACT.Prof = { ouverte = #liste > 0, liste = liste, recu = RealTime() }
end)

local BANDEAU_FOND = Color(24, 20, 16, 205)

--- Dessine UNE epreuve. Rend la hauteur consommee, pour que la suivante se pose dessous.
local function BandeauUn(p, x, y, w)
    -- La repartition ne concerne qu'un questionnaire : un examen n'a pas de question
    -- commune a la classe, donc rien a repartir.
    local barres = (not p.examen) and #p.repartition > 0
    local h = barres and S(148) or S(80)

    draw.RoundedBox(S(8), x, y, w, h, BANDEAU_FOND)

    local titre = p.examen and "EXAMEN"
        or ("QUESTION " .. p.actuelle .. " / " .. p.total)
    draw.SimpleText(titre, "ArkUI_BodyB", x + S(16), y + S(12),
        color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    if p.fin then
        draw.SimpleText(Temps(p.fin - CurTime()), "ArkUI_Body",
            x + w - S(16), y + S(12), color_white,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    -- LA CIBLE, TOUJOURS. Avec deux bandeaux a l'ecran, « EXAMEN » deux fois ne dit pas
    -- lequel est lequel — et c'est justement quand il y en a deux qu'on en a besoin.
    draw.SimpleText(p.cible, "ArkUI_Tiny", x + S(16), y + S(34),
        Color(150, 190, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    local compte = p.examen
        and (p.rendus .. " / " .. p.presents .. " rendues")
        or  (p.repondu .. " / " .. p.presents .. " ont repondu")
    draw.SimpleText(compte, "ArkUI_Small", x + S(16), y + S(52),
        Color(210, 200, 185), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- LA RÉPARTITION, ANONYME. C'est la seule chose qui dise au professeur ce
    -- qu'il a besoin de savoir pendant l'épreuve : si sa question est passée.
    -- Qui a répondu quoi ne l'aiderait pas à enseigner, et regarder son écran
    -- au lieu de sa classe, si.
    if barres then
        local bx, by = x + S(16), y + S(84)
        local bw = (w - S(32)) / #p.repartition
        for i, n in ipairs(p.repartition) do
            local part = p.repondu > 0 and (n / p.repondu) or 0
            local bh = S(38)

            surface.SetDrawColor(60, 54, 46, 220)
            surface.DrawRect(bx + (i - 1) * bw + S(2), by, bw - S(4), bh)

            surface.SetDrawColor(i == p.bonne and 96 or 150,
                                 i == p.bonne and 190 or 140,
                                 i == p.bonne and 110 or 130, 235)
            surface.DrawRect(bx + (i - 1) * bw + S(2), by + bh * (1 - part),
                bw - S(4), bh * part)

            draw.SimpleText(A.LETTRES[i] or "?", "ArkUI_Tiny",
                bx + (i - 1) * bw + bw * 0.5, by + bh + S(2),
                Color(190, 180, 165), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    return h
end

-- Sans nouvelles pendant ce temps-la, le bandeau s'efface. Le filet en envoie un par
-- seconde tant qu'une epreuve tourne : cinq secondes laissent passer un hoquet de reseau
-- sans laisser trainer un ecran qui ment.
local BANDEAU_PEREMPTION = 5

hook.Add("HUDPaint", "ARK_Academie_ActiviteBandeau", function()
    local p = ACT.Prof
    if not p or not p.ouverte or not p.liste then return end

    -- IL S'EFFACE TOUT SEUL, et c'est necessaire : ce bandeau n'est envoye qu'au professeur
    -- de la session. Quelqu'un qui CESSE de l'etre — il change de personnage, ou la session
    -- se ferme pendant qu'il est ailleurs — ne recoit jamais le message qui l'efface. Il
    -- gardait donc un « EXAMEN 9:25 » a l'ecran, avec un chronometre qui continuait de
    -- descendre tout seul puisque c'est le client qui le calcule.
    if RealTime() - (p.recu or 0) > BANDEAU_PEREMPTION then
        ACT.Prof = { ouverte = false, liste = {} }
        return
    end

    if not Charte() then return end

    local w = S(430)
    local x = S(24)

    -- On empile, et on centre l'ENSEMBLE : avec deux epreuves, garder la premiere au
    -- milieu de l'ecran pousserait la seconde hors du cadre en 16:10.
    local total = 0
    for _, e in ipairs(p.liste) do
        total = total + (((not e.examen) and #e.repartition > 0) and S(148) or S(80)) + S(8)
    end

    local y = math.max(S(60), ScrH() * 0.5 - total * 0.5)
    for _, e in ipairs(p.liste) do
        y = y + BandeauUn(e, x, y, w) + S(8)
    end
end)

-- ── Piloter sans rien ouvrir ────────────────────────────────────────────────
--
--  « Question suivante » ne doit pas coûter un aller-retour de menu : le
--  professeur est debout devant sa classe, il commente, et il enchaîne. La
--  molette est libre pendant qu'une activité tourne, elle avance et recule.

--- `num` designe l'epreuve ; zero veut dire « celle qui va de soi ».
---
--- La touche `R` et les commandes console n'ont pas de numero a donner, et c'est normal :
--- on ne pilote qu'un questionnaire a la fois, le serveur le retrouve seul. Seule la
--- fermeture demande une designation quand plusieurs epreuves tournent — elle se fait alors
--- depuis l'onglet EPREUVE, qui les liste.
local function Piloter(quoi, num)
    net.Start("ARK_Academie_ActivitePiloter")
        net.WriteString(quoi)
        net.WriteUInt(num or 0, 3)
    net.SendToServer()
end
ACT.Piloter = Piloter

concommand.Add("ark_academie_question_suivante",   function() Piloter("suivante") end)
concommand.Add("ark_academie_question_precedente", function() Piloter("precedente") end)
concommand.Add("ark_academie_activite_fermer",     function() Piloter("fermer") end)

--- La touche est `R`, et elle est attrapée CÔTÉ SERVEUR (sv_academy_activite),
--- exactement comme le réglage des tableaux : c'est la même touche, dans la même
--- salle, pour le même métier. Le serveur donne la priorité au réglage quand un
--- tableau est visé — sinon `R` ferait deux choses au même moment et on ne
--- saurait jamais laquelle.
---
--- Rien à intercepter ici : voler la molette casserait le changement d'arme d'un
--- professeur qui en porte une, et une touche qui marche parfois est pire qu'une
--- touche qui ne marche pas.

-- ── Le filet ────────────────────────────────────────────────────────────────

--- Un changement de carte, une mort, une déconnexion : on n'accumule jamais du
--- temps « hors fenêtre » pour une épreuve qui n'existe plus.
hook.Add("ShutDown", "ARK_Academie_ActiviteFin", function()
    ReglerBattement(false)
end)

