-- oink.industries
-- lua source: addons/ark_recolte/lua/ark_recolte/cl_recolte_outil.lua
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
--  ARK_RECOLTE — L'OUTIL DANS LA MAIN
--
--  UNE PIOCHE, UNE HACHE, ET RIEN D'AUTRE. Ce fichier met un modele dans la
--  main droite pendant la recolte, et l'en retire. C'est du DECOR : aucune
--  entite physique, aucune arme, rien dans le sac F4, rien de persistant.
--
--  ON REPREND LE CHEMIN DU PROJET, pas un nouveau. `ark_accessories` et les
--  lames du kenjutsu font deja exactement ca : un `ClientsideModel` en
--  `SetNoDraw(true)`, place chaque image sur la matrice de l'os de la main,
--  dessine a la main dans un hook de rendu. Deux pieges y ont deja ete payes,
--  et on les reprend tels quels :
--
--    LES OS D'UN JOUEUR ASSIS NE SONT PAS PRETS. En vehicule, le moteur ne
--    monte pas le squelette avant qu'on le demande : `GetBoneMatrix` rend nil.
--    Un `SetupBones` explicite les monte.
--
--    UNE MATRICE MANQUANTE NE DOIT PAS FAIRE CLIGNOTER. Si elle manque quand
--    meme, on garde la derniere position connue : un outil fige une image se
--    voit infiniment moins qu'un outil qui disparait une image sur deux.
--
--  `PostPlayerDraw` se declenche pour CHAQUE joueur qu'on voit — donc les
--  joueurs proches et la camera troisieme personne sont servis sans rien de
--  plus. Le joueur en vue subjective ne voit pas ses propres mains, c'est le
--  comportement normal de GMod et ce n'est pas notre affaire.
-- ============================================================================

if SERVER then return end

ARK_RECOLTE = ARK_RECOLTE or {}

--- Les outils en cours, par joueur. UN SEUL PAR JOUEUR, jamais deux.
local portes = {}

local cvDebug = CreateClientConVar("ark_recolte_outil_debug", "0", true, false,
    "Journalise la pose et le retrait des outils de recolte", 0, 1)

local function Debug()
    return cvDebug and cvDebug:GetBool()
end

--- Journalise, et NE FORMATE QUE SI C'EST ALLUME. Composer la phrase pour la
--- jeter ensuite coute pour rien, et lire `ply:Nick()` sur une entite partie
--- fait tomber toute la fonction appelante.
local function Journal(format, ...)
    if not Debug() then return end
    print("[recolte/outil] " .. string.format(format, ...))
end

-- ── LA CALIBRATION ──────────────────────────────────────────────────────────
--
--  UNE SEULE TABLE, UN SEUL CALCUL. L'editeur visuel et les commandes console
--  ecrivent au MEME endroit et passent par la MEME transformation : deux
--  systemes de reglage qui donneraient deux resultats differents seraient pires
--  qu'un seul systeme imparfait.
--
--  LA TABLE EST PLATE — x,y,z / p,w,r / gx,gy,gz / s — parce que c'est la forme
--  que `ARK_GIZMO3D` mute EN PLACE pendant qu'on tire sur les fleches. Lui
--  donner des Vector et des Angle l'obligerait a les reconstruire a chaque
--  image, et le lien direct entre la poignee et l'apercu serait rompu.
--
--  ETEINTE PAR DEFAUT, et purement locale : rien n'est envoye, rien n'est
--  enregistre, personne d'autre ne voit ces reglages.

local calib = {
    actif   = false,
    action  = "miner",
    valeurs = {},        -- [action] = table PLATE, mutee en place par le gizmo
}

--- La forme plate d'un outil de la configuration.
local function Aplatir(outil)
    return {
        x  = outil.pos.x,   y  = outil.pos.y,   z  = outil.pos.z,
        p  = outil.ang.p,   w  = outil.ang.y,   r  = outil.ang.r,
        gx = outil.grip.x,  gy = outil.grip.y,  gz = outil.grip.z,
        s  = outil.echelle or 1,
    }
end

--- Prepare la table de reglage d'une action, sans ecraser ce qui existe deja.
local function Reveiller(action)
    local base = ARK_RECOLTE.Outil and ARK_RECOLTE.Outil(action)
    if not base then return nil end
    calib.valeurs[action] = calib.valeurs[action] or Aplatir(base)
    return calib.valeurs[action]
end

--- Reprend la configuration DEPLOYEE pour cette action, en ecrasant les
--- reglages en cours. C'est le « je repars de ce qui tourne ».
local function Reprendre(action)
    local base = ARK_RECOLTE.Outil and ARK_RECOLTE.Outil(action)
    if not base then return nil end
    calib.valeurs[action] = Aplatir(base)
    return calib.valeurs[action]
end

-- ── LE SEUL CALCUL ──────────────────────────────────────────────────────────
--
--  ZERO ALLOCATION PAR IMAGE. Ces trois objets sont reutilises : le rendu
--  tourne soixante fois par seconde et pour chaque joueur visible ; fabriquer
--  trois tables a chaque passage se paierait au bout de la soiree.

local sPos, sAng, sGrip = Vector(), Angle(), Vector()

--- Les reglages effectifs d'une action.
--- @return Vector pos, Angle ang, Vector grip, number echelle
function ARK_RECOLTE.CalibReglages(action)
    local base = ARK_RECOLTE.Outil and ARK_RECOLTE.Outil(action)
    if not base then return nil end

    local v = calib.actif and calib.valeurs[action]
    if not v then
        return base.pos, base.ang, base.grip, base.echelle or 1
    end

    sPos.x,  sPos.y,  sPos.z  = v.x,  v.y,  v.z
    sAng.p,  sAng.y,  sAng.r  = v.p,  v.w,  v.r
    sGrip.x, sGrip.y, sGrip.z = v.gx, v.gy, v.gz
    return sPos, sAng, sGrip, tonumber(v.s) or 1
end

--- OU POSER LE MODELE pour que son point de prise tombe sur l'os.
---
--- APPELE PAR LES DEUX : le rendu du jeu reel et l'apercu de l'editeur. C'est
--- ce qui garantit qu'un reglage trouve dans l'editeur se retrouve tel quel en
--- jeu — il n'y a pas deux formules a garder d'accord.
---
--- @return Vector origine, Angle orientation
function ARK_RECOLTE.CalibTransforme(basePos, baseAng, pos, ang, grip, echelle)
    local cible, oriente = LocalToWorld(pos or vector_origin,
                                        ang or angle_zero, basePos, baseAng)
    if not grip then return cible, oriente end

    local decalage = LocalToWorld(grip * (echelle or 1), angle_zero,
                                  vector_origin, oriente)
    return cible - decalage, oriente
end

-- ── RETIRER ─────────────────────────────────────────────────────────────────
--
--  APPELE SUR TOUS LES CHEMINS. Le serveur diffuse un ordre de retrait sur
--  chacune des sorties de recolte ; ce nettoyage-ci est le dernier maillon, et
--  il doit etre incapable de laisser quoi que ce soit derriere lui.

local function Retirer(ply, pourquoi)
    local t = portes[ply]
    if not t then return end

    portes[ply] = nil
    if IsValid(t.ent) then
        t.ent:Remove()
        Journal("retire  | %s | %s | %s",
            IsValid(ply) and ply:Nick() or "?", t.modele, pourquoi or "?")
    end
end

--- Tout retirer. Le filet de securite des changements de personnage et des
--- rechargements de carte.
local function ToutRetirer(pourquoi)
    for ply in pairs(portes) do Retirer(ply, pourquoi) end
end

-- ── POSER ───────────────────────────────────────────────────────────────────

--- Cree le modele client d'un outil. LE MEME CHEMIN POUR LES DEUX RENDUS.
---
--- LE JUGE EST LA CREATION, PAS LE NOM DU FICHIER.
---
--- `util.IsValidModel` interroge le systeme de fichiers. Or les deux outils
--- — `props_mining/pickaxe01` et `props_forest/axe` — ne sont nulle part sur
--- le disque : ils arrivent par `+host_workshop_collection`, monte par le
--- moteur. Un controle par le nom peut donc refuser un modele que le jeu
--- affiche parfaitement.
---
--- C'est exactement ce qui se passait : la recolte reelle sortait la pioche
--- sans broncher pendant que l'editeur la declarait introuvable. On cree donc
--- d'abord, et c'est l'entite obtenue qui tranche.
---
--- @return Entity|nil
function ARK_RECOLTE.OutilCreer(modele, pourquoi)
    if not isstring(modele) or modele == "" then return nil end

    local e = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(e) then
        -- AUCUN REPLI EN CAISSE. Un modele absent se dit, il ne se remplace
        -- pas : une caisse en bois dans la main serait plus deroutante que
        -- rien du tout.
        ErrorNoHalt(string.format(
            "[recolte/outil] ClientsideModel a echoue pour %s (%s)\n",
            modele, pourquoi or "?"))
        return nil
    end

    -- Le nom disait non, le moteur a dit oui. On garde l'outil, et on le note
    -- UNE fois : c'est utile le jour ou un modele disparait vraiment.
    if not util.IsValidModel(modele) then
        Journal("modele  | %s absent du disque, monte par le workshop — "
            .. "cree quand meme (%s)", modele, pourquoi or "?")
    end

    e:SetNoDraw(true)              -- on le dessine nous-memes, a la bonne place
    return e
end

local function Poser(ply, action)
    -- UN SEUL OUTIL PAR JOUEUR. Un second message — double clic, relance
    -- rapide — remplace le premier au lieu de s'ajouter a cote.
    Retirer(ply, "remplace")

    local outil = ARK_RECOLTE.Outil and ARK_RECOLTE.Outil(action)
    if not outil or not outil.modele then return end

    local e = ARK_RECOLTE.OutilCreer(outil.modele, "recolte " .. tostring(action))
    if not IsValid(e) then return end

    e:SetModelScale(outil.echelle or 1, 0)

    portes[ply] = { ent = e, outil = outil, modele = outil.modele, action = action }

    Journal("pose    | %s | action=%s | %s | pos=%s ang=%s",
        IsValid(ply) and ply:Nick() or "?", action, outil.modele,
        tostring(outil.pos), tostring(outil.ang))
end

-- ── DESSINER ────────────────────────────────────────────────────────────────

hook.Add("PostPlayerDraw", "ARK_Recolte_OutilMain", function(ply)
    local t = portes[ply]
    if not t then return end

    if not IsValid(t.ent) or not IsValid(ply) then
        Retirer(ply, "entite ou joueur invalide")
        return
    end

    local os = ARK_RECOLTE.OsMainDroite or "ValveBiped.Bip01_R_Hand"
    local idx = ply:LookupBone(os)
    if not idx then
        -- Ce modele joueur n'a pas cet os. On le dit UNE FOIS, pas a chaque
        -- image : soixante lignes par seconde noieraient la console.
        if not t.prevenu then
            t.prevenu = true
            ErrorNoHalt(string.format(
                "[recolte/outil] os « %s » absent du modele %s — outil non affiche\n",
                os, ply:GetModel() or "?"))
        end
        return
    end

    local m = ply:GetBoneMatrix(idx)
    if not m then
        ply:SetupBones()
        m = ply:GetBoneMatrix(idx)
    end

    local basePos, baseAng
    if m then
        basePos, baseAng = m:GetTranslation(), m:GetAngles()
        t.dernierePos, t.derniereAng = basePos, baseAng
    else
        basePos, baseAng = t.dernierePos, t.derniereAng
        if not basePos then return end
    end

    -- LE GRIP TOMBE SUR L'OS, PAS L'ORIGINE DU MODELE. Le calcul vit dans
    -- `CalibTransforme`, partage avec l'apercu de l'editeur.
    local rPos, rAng, rGrip, echelle = ARK_RECOLTE.CalibReglages(t.action)
    if not rPos then return end

    local pos, ang = ARK_RECOLTE.CalibTransforme(basePos, baseAng,
                                                 rPos, rAng, rGrip, echelle)

    if t.echelleAppliquee ~= echelle then
        t.echelleAppliquee = echelle
        t.ent:SetModelScale(echelle, 0)
    end

    -- AUCUN JOURNAL ICI. `PostPlayerDraw` tourne a chaque image et pour chaque
    -- joueur visible : une seule ligne y devient des centaines par seconde. Ce
    -- qui merite d'etre dit — creation, changement de valeur, os introuvable,
    -- suppression — l'est ailleurs, et une seule fois.

    t.ent:SetRenderOrigin(pos)
    t.ent:SetRenderAngles(ang)
    t.ent:SetupBones()
    t.ent:DrawModel()
    t.ent:SetRenderOrigin()
    t.ent:SetRenderAngles()
end)

-- ── CE QUE LE SERVEUR DIT ───────────────────────────────────────────────────

net.Receive("ARK_Recolte_Outil", function()
    local ply = net.ReadEntity()
    local n   = net.ReadUInt(ARK_RECOLTE.BITS_OUTIL or 3)

    if not IsValid(ply) then return end

    if n == 0 then
        Retirer(ply, "ordre du serveur")
        return
    end

    local action = ARK_RECOLTE.OUTILS and ARK_RECOLTE.OUTILS[n]
    if not action then return end
    Poser(ply, action)
end)

-- ── LES FILETS ──────────────────────────────────────────────────────────────
--
--  Le serveur diffuse un retrait sur chaque sortie. Ces filets couvrent ce qui
--  ne passe PAS par lui : un joueur qui sort du champ de vision, un changement
--  de personnage qui change le modele sous l'outil, un changement de carte.

hook.Add("Think", "ARK_Recolte_OutilMenage", function()
    for ply, t in pairs(portes) do
        if not IsValid(ply) then
            portes[ply] = nil
            if IsValid(t.ent) then t.ent:Remove() end
        elseif t.modeleJoueur and t.modeleJoueur ~= ply:GetModel() then
            -- CHANGEMENT DE PERSONNAGE. Le squelette n'est plus le meme ; garder
            -- l'outil colle dessus n'a aucun sens.
            Retirer(ply, "changement de modele joueur")
        elseif not t.modeleJoueur then
            t.modeleJoueur = ply:GetModel()
        end
    end
end)

hook.Add("ShutDown", "ARK_Recolte_OutilShutdown", function()
    ToutRetirer("arret du client")
end)

--- Filet de securite au rechargement de la carte.
hook.Add("InitPostEntity", "ARK_Recolte_OutilCarte", function()
    ToutRetirer("changement de carte")
end)

--- Pour le banc et pour un diagnostic a chaud.
function ARK_RECOLTE.OutilPorte(ply)
    local t = portes[ply]
    return t and t.modele or nil
end

function ARK_RECOLTE.OutilsPortes()
    local n = 0
    for _ in pairs(portes) do n = n + 1 end
    return n
end

-- ── LES COMMANDES DE CALIBRATION ────────────────────────────────────────────
--
--  Toutes locales, toutes sans effet sur le serveur. Elles ecrivent dans la
--  MEME table que l'editeur visuel : ouvrir le panneau apres avoir tape une
--  commande retrouve la valeur, et l'inverse aussi.
--
--    ark_recolte_calib 1              allume
--    ark_recolte_calib_menu           l'editeur visuel (le confortable)
--    ark_recolte_calib_outil couper   choisit l'outil regle
--    ark_recolte_calib_tenir          garde l'outil en main
--    ark_recolte_calib_grip 0 12 0    le point tenu
--    ark_recolte_calib_ang 90 0 -90   l'orientation
--    ark_recolte_calib_pos 0 0 0      l'ajustement fin
--    ark_recolte_calib_echelle 1      la taille
--    ark_recolte_calib_pas grip y 1   un cran
--    ark_recolte_calib_voir           imprime la configuration a recopier
--    ark_recolte_calib_reset          reprend la configuration deployee

local function Dire(msg, ...)
    MsgC(Color(232, 168, 72), "[calibration] ",
         Color(232, 238, 246), string.format(msg, ...), "\n")
end

local function Chiffres(args, n, defaut)
    local t = {}
    for i = 1, n do t[i] = tonumber(args[i]) or defaut end
    return t
end

local function Courant()
    local v = Reveiller(calib.action)
    if not v then Dire("« %s » n'a pas d'outil.", calib.action) end
    return v
end

--- Retire les outils poses PAR LA REGLETTE, et eux seuls.
local function RetirerCalibration(pourquoi)
    local n = 0
    for ply, t in pairs(portes) do
        if t.calibration then Retirer(ply, pourquoi) n = n + 1 end
    end
    return n
end

concommand.Add("ark_recolte_calib", function(_, _, args)
    calib.actif = (args[1] or "1") ~= "0"

    if calib.actif then
        Reveiller(calib.action)
        Journal("calib    | allumee | outil=%s", calib.action)
        Dire("calibration ALLUMEE — outil : %s", calib.action)
        Dire("ark_recolte_calib_menu pour l'editeur visuel")
        return
    end

    -- ETEINDRE REPREND CE QU'ON TENAIT, et rien d'autre : l'outil d'une vraie
    -- recolte appartient au serveur.
    if ARK_RECOLTE.CalibFermerMenu then ARK_RECOLTE.CalibFermerMenu() end
    local repris = RetirerCalibration("calibration eteinte")
    Journal("calib    | eteinte | %d outil(s) repris", repris)
    Dire("calibration eteinte%s",
        repris > 0 and (" — " .. repris .. " outil(s) repris") or "")
end)

concommand.Add("ark_recolte_calib_outil", function(_, _, args)
    local a = args[1]
    if not (a == "miner" or a == "couper") then
        Dire("outils reglables : miner, couper")
        return
    end
    calib.action = a
    Reveiller(a)
    Journal("calib    | outil courant = %s", a)
    Dire("on regle : %s", a)
end)

--- Garde l'outil en main indefiniment. Une recolte dure trois secondes :
--- impossible d'ajuster quoi que ce soit dans cette fenetre.
concommand.Add("ark_recolte_calib_tenir", function(ply)
    if not calib.actif then Dire("allume d'abord : ark_recolte_calib 1") return end
    local moi = ply or LocalPlayer()
    if not IsValid(moi) then return end

    if ARK_RECOLTE.OutilPorte(moi) then
        Retirer(moi, "calibration")
        Dire("outil retire")
    else
        Poser(moi, calib.action)
        -- ON MARQUE CE QUI EST TENU POUR REGLER, et rien d'autre.
        if portes[moi] then portes[moi].calibration = true end
        Dire("outil %s en main — ark_recolte_calib_voir quand c'est bon", calib.action)
    end
end)

--- LES CHAMPS PLATS. Les commandes ecrivent exactement la ou l'editeur ecrit.
local CHAMPS = {
    pos  = { "x",  "y",  "z"  },
    ang  = { "p",  "w",  "r"  },
    grip = { "gx", "gy", "gz" },
}

local function Poseur(nom, champ)
    concommand.Add("ark_recolte_calib_" .. nom, function(_, _, args)
        local v = Courant() if not v then return end

        if champ == "echelle" then
            v.s = math.max(0.05, tonumber(args[1]) or 1)
            Journal("valeur   | %s | echelle = %.3f", calib.action, v.s)
            Dire("echelle = %.3f", v.s)
            return
        end

        local cles = CHAMPS[champ]
        local c = Chiffres(args, 3, 0)
        for i = 1, 3 do v[cles[i]] = c[i] end
        Journal("valeur   | %s | %s = %g %g %g", calib.action, champ, c[1], c[2], c[3])
        Dire("%s = %s(%g, %g, %g)", champ,
            champ == "ang" and "Angle" or "Vector", c[1], c[2], c[3])
    end)
end
Poseur("pos", "pos")
Poseur("ang", "ang")
Poseur("grip", "grip")
Poseur("echelle", "echelle")

local RANG = { x = 1, y = 2, z = 3, p = 1, w = 2, r = 3,
               pitch = 1, yaw = 2, roll = 3 }

--- Un cran a la fois. C'est comme ca qu'on converge, pas en retapant trois
--- nombres a chaque essai.
concommand.Add("ark_recolte_calib_pas", function(_, _, args)
    local v = Courant() if not v then return end
    local champ, axe, delta = args[1], (args[2] or ""):lower(), tonumber(args[3]) or 1

    if champ == "echelle" then
        v.s = math.max(0.05, (v.s or 1) + delta)
        Journal("valeur   | %s | echelle = %.3f", calib.action, v.s)
        Dire("echelle = %.3f", v.s)
        return
    end

    local cles = CHAMPS[champ]
    if not cles then Dire("champ : pos, grip, ang ou echelle") return end

    local rang = RANG[axe]
    if not rang then
        Dire(champ == "ang" and "axe : p, w ou r" or "axe : x, y ou z")
        return
    end

    local k = cles[rang]
    v[k] = (v[k] or 0) + delta
    Journal("valeur   | %s | %s.%s = %g", calib.action, champ, axe, v[k])
    Dire("%s = %g %g %g", champ, v[cles[1]], v[cles[2]], v[cles[3]])
end)

--- LA SORTIE PRETE A RECOPIER. C'est le but de tout ce systeme : trouver
--- quelques nombres et les remettre dans `sh_recolte_res.lua`.
function ARK_RECOLTE.CalibImprimer(action)
    action = action or calib.action
    local v = Reveiller(action)
    if not v then return "" end
    local base = ARK_RECOLTE.Outil(action)

    local texte = string.format(
        "    %s = {\n"
     .. "        modele  = \"%s\",\n"
     .. "        pos     = Vector(%g, %g, %g),\n"
     .. "        ang     = Angle(%g, %g, %g),\n"
     .. "        grip    = Vector(%g, %g, %g),\n"
     .. "        echelle = %g,\n"
     .. "    },",
        action, base.modele,
        v.x, v.y, v.z,
        v.p, v.w, v.r,
        v.gx, v.gy, v.gz,
        tonumber(v.s) or 1)

    Dire("configuration de « %s » — a recopier dans sh_recolte_res.lua :", action)
    MsgC(Color(146, 160, 181), "\n" .. texte .. "\n\n")
    return texte
end

concommand.Add("ark_recolte_calib_voir", function()
    ARK_RECOLTE.CalibImprimer(calib.action)
end)

concommand.Add("ark_recolte_calib_reset", function()
    Reprendre(calib.action)
    Journal("reset    | %s revient a la configuration deployee", calib.action)
    Dire("« %s » est revenu a la configuration du serveur", calib.action)
end)

-- ── CE QUE L'EDITEUR VISUEL A BESOIN DE TOUCHER ─────────────────────────────
--
--  L'editeur vit dans son propre fichier, mais il doit ecrire dans CETTE table
--  et poser SON outil par ces fonctions-ci. On expose le strict necessaire,
--  plutot que de laisser un second fichier refaire sa propre mecanique.

function ARK_RECOLTE.CalibEtat()        return calib end
function ARK_RECOLTE.CalibReveiller(a)  return Reveiller(a) end
function ARK_RECOLTE.CalibReprendre(a)  return Reprendre(a) end
function ARK_RECOLTE.CalibDire(m, ...)  Dire(m, ...) end
function ARK_RECOLTE.CalibJournal(m, ...) Journal(m, ...) end

--- Pose ou retire l'outil de calibration sur un joueur.
function ARK_RECOLTE.CalibTenir(ply, action, tenir)
    if not IsValid(ply) then return false end

    if not tenir then
        if portes[ply] and portes[ply].calibration then
            Retirer(ply, "apercu arrete")
        end
        return false
    end

    Poser(ply, action or calib.action)
    if portes[ply] then portes[ply].calibration = true end
    return ARK_RECOLTE.OutilPorte(ply) ~= nil
end

--- L'outil tenu par la reglette est-il en place ?
function ARK_RECOLTE.CalibTientOutil(ply)
    local t = portes[ply]
    return (t and t.calibration) and true or false
end

--- Retire uniquement les outils de calibration.
function ARK_RECOLTE.CalibNettoyer(pourquoi)
    return RetirerCalibration(pourquoi or "nettoyage")
end

