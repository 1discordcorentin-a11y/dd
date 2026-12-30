-- oink.industries
-- lua source: addons/ark_recolte/lua/ark_recolte/cl_recolte_calib_menu.lua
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
--  ARK_RECOLTE — L'EDITEUR VISUEL DES OUTILS
--
--  Regler une pioche a la console demande de deviner quatre nombres, de taper,
--  de regarder, de recommencer. Cet editeur fait la meme chose a la souris, sur
--  son vrai personnage.
--
--  IL NE REFAIT RIEN DE CE QUI EXISTE. Le gros du travail est deja ecrit :
--  `ARK_GIZMO3D` (ark_core) apporte la vue 3D sur le joueur reel, la camera
--  orbitale, le zoom, les fleches de translation et les anneaux de rotation
--  cliquables, les onglets, les champs numeriques avec leurs boutons, et le
--  « Reinitialiser ce mode ». Trois editeurs s'en servent deja : katana, epees,
--  accessoires. On s'y branche, on ne le copie pas — et on ne le MODIFIE pas.
--
--  CE FICHIER N'AJOUTE QUE CE QUI MANQUE : le controle de l'animation, les
--  curseurs, et quatre boutons. Le reste vient du gizmo.
--
--  UNE SEULE TABLE, UN SEUL CALCUL. Les valeurs editees ici sont EXACTEMENT
--  celles des commandes console (`ARK_RECOLTE.CalibEtat().valeurs`), et
--  l'apercu passe par `ARK_RECOLTE.CalibTransforme`, la meme fonction que le
--  rendu du jeu. Deux systemes de reglage qui divergeraient seraient pires que
--  pas d'editeur du tout.
--
--  RIEN N'EST ENREGISTRE. Aucun SQL, aucun message serveur, aucune
--  modification permanente. On cherche des nombres ; c'est a Slayn de les
--  remettre dans `sh_recolte_res.lua`.
-- ============================================================================

if SERVER then return end

ARK_RECOLTE = ARK_RECOLTE or {}

local OS_MAIN = "ValveBiped.Bip01_R_Hand"

--- L'etat de l'editeur. Distinct de la table de reglages, qui est partagee.
local M = {
    ouvert   = false,
    action   = "miner",
    fantome  = nil,
    compagnon = nil,

    -- L'animation d'apercu
    joue     = false,
    cycle    = 0,
    seq      = -1,
    repos    = nil,      -- le cycle d'origine, pour y revenir
    gelGizmo = nil,      -- le hook de gel du gizmo, mis de cote pendant la lecture
}

-- ── L'ANIMATION D'APERCU ────────────────────────────────────────────────────
--
--  LE GIZMO FIGE L'ANIMATION, ET IL A RAISON : sans ca l'os de la main bouge,
--  les poignees dansent avec, et plus rien n'est attrapable a la souris.
--
--  Mais on veut aussi voir l'outil PENDANT le mouvement. Les deux sont
--  legitimes et incompatibles au meme instant, alors on alterne :
--
--    regler   -> anime figee, poignees visibles, tout manipulable
--    jouer    -> anime en boucle, poignees masquees, reglages verrouilles
--    pause    -> fige l'image COURANTE, rend les poignees
--
--  Techniquement, le gel du gizmo est un hook `UpdateAnimation` qui rend
--  `true` — donc il coupe la chaine, et un hook a nous n'aurait jamais la
--  parole. On MET LE SIEN DE COTE pendant la lecture, et on le remet a la
--  pause. On ne touche pas a son fichier : on emprunte sa fonction et on la
--  rend.

local GEL = "ARK_Gizmo3D_FreezeAnim"

local function GelDuGizmo()
    local t = hook.GetTable()
    return t and t.UpdateAnimation and t.UpdateAnimation[GEL] or nil
end

--- Rend la parole au gizmo : il refige l'animation.
local function RendreLeGel()
    if M.gelGizmo then
        hook.Add("UpdateAnimation", GEL, M.gelGizmo)
        M.gelGizmo = nil
    end
end

--- Prend la parole : le gizmo se tait, on pilote le cycle nous-memes.
local function PrendreLaMain()
    if M.gelGizmo then return end
    M.gelGizmo = GelDuGizmo()
    if M.gelGizmo then hook.Remove("UpdateAnimation", GEL) end
end

--- La sequence de l'action courante, sur le modele du joueur.
local function Sequence(ply, action)
    local a = ARK_RECOLTE.Actions and ARK_RECOLTE.Actions[action]
    if not a or not a.sequence then return -1 end
    local id = ply:LookupSequence(a.sequence)
    return (id and id > 0) and id or -1
end

--- Pilote l'animation du joueur pendant l'edition.
hook.Add("UpdateAnimation", "ARK_Recolte_CalibAnim", function(ply)
    if not M.ouvert or ply ~= LocalPlayer() then return end
    if M.seq < 0 then return end
    -- On ne prend la parole que quand on l'a demandee : sinon le gel du gizmo
    -- est en place et c'est lui qui commande.
    if M.gelGizmo == nil then return end

    if M.joue then
        M.cycle = (M.cycle + FrameTime() / math.max(0.1, ply:SequenceDuration(M.seq))) % 1
        if IsValid(M.compagnon) and M.compagnon.SuivreCycle then
            M.compagnon:SuivreCycle(M.cycle)
        end
    end

    ply:SetSequence(M.seq)
    ply:SetPlaybackRate(0)
    ply:SetCycle(M.cycle)
    return true
end)

-- ── L'APERCU DE L'OUTIL ─────────────────────────────────────────────────────

--- Monte l'apercu d'un outil. APPELE A L'OUVERTURE ET AU CHANGEMENT D'ONGLET,
--- JAMAIS PAR IMAGE.
---
--- L'ancienne version vivait dans `drawGhost`, donc dans le rendu : elle
--- refaisait le controle du modele a chaque image, et quand il echouait elle
--- remettait `M.fantome` a nil sans garder trace de l'echec. Le garde de tete
--- ne pouvait donc jamais court-circuiter, et la meme plainte repartait a la
--- frame suivante — 434 fois de suite dans la console.
---
--- Deux memoires, pas une : celle qui a MARCHE et celle qui a ECHOUE. Sans la
--- seconde, un echec se retente indefiniment.
---
--- La creation elle-meme passe par `ARK_RECOLTE.OutilCreer`, le chemin du
--- rendu reel : un seul endroit ou un outil devient un modele, donc plus de
--- divergence possible entre ce que le jeu affiche et ce que l'editeur montre.
--- UN ENSEMBLE, PAS UNE SEULE CASE.
---
--- Une memoire a un seul emplacement ne tient pas l'alternance : on regle la
--- pioche, on passe a la hache, on revient — chaque bascule chasse l'entree
--- precedente, aucune ne court-circuite, et le va-et-vient rend exactement le
--- spam qu'on voulait supprimer. Cent bascules, cent-une plaintes.
local rates = {}

local function MonterFantome(modele)
    if IsValid(M.fantome) and M.fantome._chemin == modele then return M.fantome end
    if modele and rates[modele] then return nil end

    if IsValid(M.fantome) then M.fantome:Remove() end
    M.fantome = nil

    local e = ARK_RECOLTE.OutilCreer and
              ARK_RECOLTE.OutilCreer(modele, "editeur")
    if not IsValid(e) then
        -- ON SE TAIT ICI. `OutilCreer` vient de dire ce qui n'a pas marche, et
        -- il le dit mieux : il sait si c'est le nom, le moteur ou le montage.
        -- Une seconde ligne ne ferait que doubler chaque echec.
        if modele then rates[modele] = true end
        return nil
    end

    e._chemin = modele
    M.fantome = e
    return e
end

local function LacherFantome()
    if IsValid(M.fantome) then M.fantome:Remove() end
    M.fantome = nil
    -- LES ECHECS S'OUBLIENT A LA FERMETURE. Rouvrir l'editeur doit retenter :
    -- le workshop a pu finir de monter entre-temps, et un echec retenu pour
    -- toujours condamnerait l'outil jusqu'au redemarrage du client.
    for k in pairs(rates) do rates[k] = nil end
end

-- ── LE PANNEAU COMPAGNON ────────────────────────────────────────────────────
--
--  Ce que le gizmo ne fait pas : jouer l'animation, la mettre en pause, la
--  parcourir image par image, et quatre boutons. On le pose a cote du sien,
--  sans clavier ni souris capturee au-dela de ses propres controles.

local function Compagnon()
    local UI = ARK_UI

    -- ENFANT DU FOND DU GIZMO, ET A GAUCHE. Ce fond est une popup plein
    -- ecran : pose hors de sa hierarchie, le compagnon passait dessous et ne
    -- recevait aucun clic. Et la fenetre du gizmo tient le bord droit sur
    -- presque toute la hauteur : a droite, il disparaissait derriere elle.
    local fond = ARK_GIZMO3D and ARK_GIZMO3D._basePanel
    local f = vgui.Create("DFrame", IsValid(fond) and fond or nil)
    f:SetSize(340, 430)
    f:SetPos(20, 120)
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(true)
    -- LE CLAVIER RESTE AU JEU. Seuls les champs le prennent, le temps de la
    -- saisie : sinon le joueur ne peut plus parler ni bouger.
    f:SetKeyboardInputEnabled(false)

    local FOND    = UI and UI.SURFACE or Color(19, 24, 33)
    local BORD    = UI and UI.BORDER  or Color(44, 55, 74)
    local TEXTE   = UI and UI.TEXT    or Color(232, 238, 246)
    local MUET    = UI and UI.MUTED   or Color(146, 160, 181)
    local ACCENT  = UI and UI.GOLD    or Color(232, 168, 72)

    function f:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, FOND)
        surface.SetDrawColor(BORD)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        surface.SetDrawColor(ACCENT)
        surface.DrawRect(0, 0, 3, 46)
        draw.SimpleText("APERÇU", "ArkUI_H2", 16, 12, TEXTE)
        draw.SimpleText("animation et outil", "ArkUI_Small", 16, 30, MUET)
    end

    local y = 56
    local function Bouton(texte, hauteur, action)
        local b = vgui.Create("DButton", f)
        b:SetText(texte)
        b:SetFont("ArkUI_Small")
        b:SetTextColor(TEXTE)
        b:SetPos(14, y)
        b:SetSize(312, hauteur or 28)
        b.Paint = function(s, w, h)
            local c = s:IsHovered() and BORD or FOND
            draw.RoundedBox(6, 0, 0, w, h, c)
            surface.SetDrawColor(BORD)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        b.DoClick = action
        y = y + (hauteur or 28) + 6
        return b
    end

    -- ── L'animation ─────────────────────────────────────────────────────────
    local btnJouer = Bouton("Jouer l'animation", 30, function() end)
    local scrub = vgui.Create("DNumSlider", f)
    scrub:SetPos(4, y) scrub:SetSize(330, 34)
    scrub:SetText("Cycle %")
    scrub:SetMin(0) scrub:SetMax(100) scrub:SetDecimals(1)
    scrub:SetValue(0)
    y = y + 38

    local btnRepos = Bouton("Revenir au repos", 26, function()
        M.joue = false
        M.cycle = M.repos or 0
        scrub:SetValue(M.cycle * 100)
        RendreLeGel()
        btnJouer:SetText("Jouer l'animation")
    end)

    function btnJouer.DoClick()
        M.joue = not M.joue
        if M.joue then
            -- On prend la main : le gel du gizmo se tait, les poignees se
            -- masquent, et les reglages se verrouillent le temps de la lecture.
            PrendreLaMain()
            btnJouer:SetText("Pause")
        else
            -- PAUSE FIGE L'IMAGE COURANTE, sans revenir au debut : c'est tout
            -- l'interet, regler l'outil sur une position precise du mouvement.
            btnJouer:SetText("Reprendre")
            scrub:SetValue(M.cycle * 100)
        end
    end

    --- Le curseur ne pilote que quand on est en pause.
    function scrub:OnValueChanged(v)
        if M.joue then return end
        M.cycle = math.Clamp(v / 100, 0, 0.999)
    end
    function f:SuivreCycle(c)
        -- Pendant la lecture le curseur SUIT sans piloter.
        scrub:SetValue(c * 100)
    end

    -- ── Les quatre boutons ──────────────────────────────────────────────────
    y = y + 8
    Bouton("Reprendre la configuration déployée", 26, function()
        ARK_RECOLTE.CalibReprendre(M.action)
        ARK_RECOLTE.CalibDire("« %s » repart de la configuration déployée", M.action)
    end)

    local btnTenir
    btnTenir = Bouton("Maintenir l'outil dans le monde", 26, function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local tient = ARK_RECOLTE.CalibTientOutil(ply)
        ARK_RECOLTE.CalibTenir(ply, M.action, not tient)
        btnTenir:SetText(ARK_RECOLTE.CalibTientOutil(ply)
            and "Arrêter l'aperçu dans le monde"
            or  "Maintenir l'outil dans le monde")
    end)

    Bouton("Copier la configuration Lua", 26, function()
        local texte = ARK_RECOLTE.CalibImprimer(M.action)
        SetClipboardText(texte or "")
        ARK_RECOLTE.CalibDire("configuration copiée dans le presse-papiers")
    end)

    Bouton("Imprimer dans la console", 26, function()
        ARK_RECOLTE.CalibImprimer(M.action)
    end)

    y = y + 10
    Bouton("Fermer", 30, function()
        if ARK_GIZMO3D and ARK_GIZMO3D.Close then ARK_GIZMO3D.Close() end
    end)

    return f
end

-- ── OUVRIR ──────────────────────────────────────────────────────────────────

local function Etat() return ARK_RECOLTE.CalibEtat and ARK_RECOLTE.CalibEtat() end

--- Ferme proprement : animation rendue, outil de reglage retire, fantome lache.
function ARK_RECOLTE.CalibFermerMenu()
    if not M.ouvert then return end
    M.ouvert = false
    M.joue = false

    -- L'ANIMATION EST RENDUE AU JOUEUR. Sans ca il reste fige a vie, et il faut
    -- se reconnecter pour bouger.
    RendreLeGel()
    local ply = LocalPlayer()
    if IsValid(ply) then
        ply:SetPlaybackRate(1)
        if M.repos then ply:SetCycle(M.repos) end
    end

    LacherFantome()
    if IsValid(M.compagnon) then M.compagnon:Remove() end
    M.compagnon = nil

    -- L'outil de REGLAGE part. Celui d'une vraie recolte, jamais : il
    -- appartient au serveur.
    if ARK_RECOLTE.CalibNettoyer then
        ARK_RECOLTE.CalibNettoyer("editeur ferme")
    end
end

concommand.Add("ark_recolte_calib_menu", function()
    if not ARK_GIZMO3D or not ARK_GIZMO3D.Open then
        ARK_RECOLTE.CalibDire("le gizmo 3D n'est pas charge")
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local etat = Etat()
    if not etat then return end

    -- ALLUMER LA CALIBRATION, sinon le rendu du jeu ignorerait nos valeurs.
    etat.actif = true
    ARK_RECOLTE.CalibReveiller("miner")
    ARK_RECOLTE.CalibReveiller("couper")
    M.action = etat.action or "miner"

    -- Fermer AVANT de batir : `Open` commence par un nettoyage qui declenche
    -- l'`onClose` precedent — celui-ci effacerait l'etat tout juste monte.
    if ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then ARK_GIZMO3D.Close() end

    M.ouvert = true
    M.repos  = ply:GetCycle()
    M.cycle  = M.repos
    M.joue   = false
    M.seq    = Sequence(ply, M.action)

    -- L'APERCU EST MONTE ICI, ET C'EST INDISPENSABLE.
    --
    -- `drawGhost` ne monte plus qu'au CHANGEMENT d'onglet. Or le gizmo ouvre
    -- toujours sur son premier mode, « miner », et `M.action` vaut deja
    -- « miner » dans le cas courant : la comparaison serait vraie des la
    -- premiere image, le montage serait saute, et l'editeur s'ouvrirait sans
    -- aucun outil — l'inverse exact du defaut qu'on corrige.
    --
    -- APRES le `Close` ci-dessus : sa fermeture appelle `LacherFantome`, qui
    -- retirerait l'apercu tout juste monte.
    local ouverture = ARK_RECOLTE.Outil(M.action)
    MonterFantome(ouverture and ouverture.modele)

    local function Ancre()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
        local b = lp:LookupBone(OS_MAIN)
        if not b then return end
        local m = lp:GetBoneMatrix(b)
        if not m then return end
        return m:GetTranslation(), m:GetAngles()
    end

    local function Mode(cle, libelle)
        local base = ARK_RECOLTE.Outil(cle)
        return {
            key = cle, label = libelle,
            composition = "l2w",
            freezeAnchor = true,
            getAnchor = Ancre,
            defaults = {
                x = base.pos.x, y = base.pos.y, z = base.pos.z,
                p = base.ang.p, w = base.ang.y, r = base.ang.r,
                gx = base.grip.x, gy = base.grip.y, gz = base.grip.z,
                s = base.echelle or 1,
            },
        }
    end

    local function ChampGrip(libelle, cle)
        return { label = libelle, field = cle, min = -60, max = 60,
                 step = 0.5, decimals = 2 }
    end

    ARK_GIZMO3D.Open({
        title = "Outils de récolte",

        -- LES ONGLETS SONT LA SELECTION D'OUTIL. Chaque mode a ses propres
        -- valeurs et ses propres defauts : « Reinitialiser ce mode » ne touche
        -- donc que l'outil affiche, jamais l'autre.
        modes = { Mode("miner", "Pioche"), Mode("couper", "Hache") },

        -- LA TABLE PARTAGEE, mutee en place. C'est elle que lisent le rendu du
        -- jeu et les commandes console.
        values = etat.valeurs,

        extras = {
            fields = {
                ChampGrip("Grip X", "gx"),
                ChampGrip("Grip Y", "gy"),
                ChampGrip("Grip Z", "gz"),
                { label = "Taille", field = "s", isScale = true,
                  min = 0.05, max = 10, step = 0.05, decimals = 2 },
            },
        },

        -- L'APERCU PASSE PAR LE CALCUL DU JEU. `pos` et `ang` arrivent deja
        -- composes par le gizmo (ancre + valeurs) ; on n'applique donc ici que
        -- le recul du grip, exactement comme `PostPlayerDraw`.
        drawGhost = function(modeKey, pos, ang)
            -- LE CHANGEMENT D'ONGLET EST LE SEUL MOMENT OU L'ON MONTE QUOI QUE
            -- CE SOIT. Comparer deux chaines coute une instruction ; c'est ce
            -- qui permet de ne plus rien verifier ni journaliser dans le rendu.
            if M.action ~= modeKey then
                M.action = modeKey
                local lp = LocalPlayer()
                if IsValid(lp) then M.seq = Sequence(lp, modeKey) end
                -- CHANGER D'OUTIL ARRETE L'APERCU EN COURS : l'animation et
                -- l'outil tenu appartenaient a l'autre outil.
                M.joue = false
                RendreLeGel()
                if ARK_RECOLTE.CalibNettoyer then
                    ARK_RECOLTE.CalibNettoyer("changement d'outil")
                end

                local b = ARK_RECOLTE.Outil(modeKey)
                MonterFantome(b and b.modele)
            end

            -- ICI, PLUS AUCUN CONTROLE. On dessine ce qui a ete monte, ou rien.
            local e = M.fantome
            if not IsValid(e) then return end

            local v = etat.valeurs[modeKey]
            local echelle = tonumber(v and v.s) or 1
            local grip = Vector(v and v.gx or 0, v and v.gy or 0, v and v.gz or 0)

            local decalage = LocalToWorld(grip * echelle, angle_zero,
                                          vector_origin, ang)
            e:SetPos(pos - decalage)
            e:SetAngles(ang)

            if e._echelle ~= echelle then
                e._echelle = echelle
                e:SetModelScale(echelle, 0)
            end
            e:SetupBones()
            e:DrawModel()
        end,

        onSave = function()
            ARK_RECOLTE.CalibImprimer(M.action)
            local t = ARK_RECOLTE.CalibImprimer(M.action)
            SetClipboardText(t or "")
        end,

        onClose = function()
            ARK_RECOLTE.CalibFermerMenu()
        end,
    })

    M.compagnon = Compagnon()
    ARK_RECOLTE.CalibJournal("menu     | ouvert | outil=%s seq=%d", M.action, M.seq)
end)

-- ── LES FILETS ──────────────────────────────────────────────────────────────
--
--  Fermer le panneau ne perd PAS les reglages : ils vivent dans la table
--  partagee, et rouvrir les retrouve. Ce qui doit partir, c'est l'apercu.

hook.Add("Think", "ARK_Recolte_CalibMenage", function()
    if not M.ouvert then return end
    local ply = LocalPlayer()

    -- Joueur parti ou invalide.
    if not IsValid(ply) then ARK_RECOLTE.CalibFermerMenu() return end

    -- CHANGEMENT DE PERSONNAGE : le squelette n'est plus le meme, la sequence
    -- non plus. On arrete plutot que de regler sur un modele qui n'est plus la.
    if M.modeleJoueur and M.modeleJoueur ~= ply:GetModel() then
        ARK_RECOLTE.CalibDire("changement de personnage — aperçu arrêté")
        ARK_RECOLTE.CalibFermerMenu()
        if ARK_GIZMO3D and ARK_GIZMO3D.Close then ARK_GIZMO3D.Close() end
        return
    end
    M.modeleJoueur = ply:GetModel()
end)

hook.Add("ShutDown", "ARK_Recolte_CalibShutdown", function()
    ARK_RECOLTE.CalibFermerMenu()
end)

hook.Add("InitPostEntity", "ARK_Recolte_CalibCarte", function()
    ARK_RECOLTE.CalibFermerMenu()
end)

--- Pour le banc.
function ARK_RECOLTE.CalibMenuEtat() return M end

