-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_style.lua
-- ═══════════════════════════════════════════════════════════════
--  LE STYLE A DEUX LAMES — la lame de la main gauche
-- ═══════════════════════════════════════════════════════════════
--
-- Un joueur a deux lames (K.Expert.Actif) tient un second katana en main
-- gauche : le meme modele et le meme skin que la lame droite, pose sur l'os
-- de la main gauche avec les decalages de la droite pris en miroir.
--
-- LE MIROIR. Les os des deux mains ont leur axe z oppose : la lame gauche
-- reprend le decalage de la droite en inversant z, et son angle en inversant
-- le tangage, puis en retournant la lame sur elle-meme (roulis 180 - r) pour
-- que le fil regarde du bon cote. Meme regle que la pointe du tranchant
-- (cl_melee.lua).
--
-- LE COUT. Le hook sort tout de suite pour qui n'est pas a deux lames (une
-- lecture de table par passage, la question etant retenue par image). Le
-- modele client est cree une fois par joueur, jamais plus d'un par image, et
-- reutilise ensuite ; il part a la mort, au rangement, a la sortie de la voie
-- ou du katana, au changement de modele de lame. Pas de dessin dans le reflet
-- de l'eau (ARK_PasseRefraction), une fois par vue (ARK_UneFoisParVue).
-- Le repartiteur de cl_ark_dessin_joueur.lua peut le reprendre : condition
-- ARK_KenExpertLameGauche.

if not CLIENT then return end
local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert
if X.RetirerLamesGauches then X.RetirerLamesGauches() end

local DEFAULT_MODEL = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl"
local OS_GAUCHE = "ValveBiped.Bip01_L_Hand"
local OS_GAUCHE_MIN = string.lower(OS_GAUCHE)

-- joueur -> { mdl, chemin, corps, os, skin, taille }
local lames = setmetatable({}, { __mode = "k" })
local vu = setmetatable({}, { __mode = "k" })
-- source des decalages (table de reglage, skin, ou defaut) -> matrice miroir
local matrices = setmetatable({}, { __mode = "k" })
-- Scratchs de construction (une fois par jeu de decalages, pas par image).
local MIROIR_POS = Vector(0, 0, 0)
local MIROIR_ANG = Angle(0, 0, 0)
local MAT_EDITION = Matrix()
local VIDE = {}
local derniereCreation = -1

local function Retirer(ply)
    local l = lames[ply]
    if not l then return end
    if IsValid(l.mdl) then l.mdl:Remove() end
    lames[ply] = nil
end

function X.RetirerLamesGauches()
    for ply in pairs(lames) do Retirer(ply) end
end

--- Le repartiteur du dessin des joueurs l'appelle une fois par image : vrai
--- des que le hook ferait quelque chose (dessiner, ou retirer un reste).
function ARK_KenExpertLameGauche(ply)
    return lames[ply] ~= nil or X.ActifCetteImage(ply)
end
X.LameGaucheConcernee = ARK_KenExpertLameGauche

--- Pose la matrice locale miroir d'un decalage de main droite.
local function Miroir(m, x, y, z, p, yw, r)
    MIROIR_POS:SetUnpacked(x, y, -z)
    MIROIR_ANG:SetUnpacked(-p, yw, 180 - r)
    m:SetAngles(MIROIR_ANG)
    m:SetTranslation(MIROIR_POS)
    return m
end

-- LA GAUCHE PEUT AVOIR SES PROPRES REGLAGES (cle `hand2`).
--
-- Le miroir ci-dessus est une DEDUCTION : il suppose que la bonne place de la
-- lame gauche se lit dans celle de la droite. Les deux os de main n'ont ni les
-- memes axes ni la meme pose selon l'animation, et il n'existait aucun moyen de
-- corriger le resultat — l'editeur ne connaissait que « main » et « dos », donc
-- bouger la droite emmenait la gauche avec elle, jamais ailleurs.
--
-- Desormais : si le joueur a regle sa lame gauche, on POSE son reglage tel
-- quel, sans rien deduire. Sinon le miroir reste, a l'identique. Personne ne
-- voit son katana bouger tant qu'il n'a pas ouvert l'editeur.
local function Direct(m, x, y, z, p, yw, r)
    MIROIR_POS:SetUnpacked(x, y, z)
    MIROIR_ANG:SetUnpacked(p, yw, r)
    m:SetAngles(MIROIR_ANG)
    m:SetTranslation(MIROIR_POS)
    return m
end

--- La matrice d'une source de decalages, construite une fois. `miroir` dit si
--- la source decrit la main DROITE (a retourner) ou la gauche (a poser telle
--- quelle). Les deux tables etant distinctes, elles ne se marchent pas dessus
--- dans le cache.
local function MatriceDe(source, miroir, x, y, z, p, yw, r)
    local m = matrices[source]
    if not m then
        m = (miroir and Miroir or Direct)(Matrix(), x, y, z, p, yw, r)
        matrices[source] = m
    end
    return m
end

local function MatriceMiroir(source, x, y, z, p, yw, r)
    return MatriceDe(source, true, x, y, z, p, yw, r)
end

--- Les decalages de la lame droite du joueur, tels que l'arme les resout
--- (reglage perso du modele tenu, sinon celui du skin, sinon le defaut), en
--- miroir ; la taille reglee ; les donnees du skin.
local function Decalages(ply, w)
    local skinData = w.GetSkinData and w:GetSkinData() or nil
    local S = ArkKatanaSkins
    if ArkKatanaEditing and ply == LocalPlayer() then
        -- Editeur ouvert : la gauche suit le reglage en direct. Son propre
        -- mode (`hand2`) prime ; sans lui elle reste le miroir de la droite,
        -- donc ouvrir l'editeur ne deplace jamais la lame a l'ecran.
        local g = ArkKatanaEditing.hand2
        if g then
            return Direct(MAT_EDITION, g.x or 0, g.y or 0, g.z or 0, g.p or 0, g.w or 0, g.r or 0),
                tonumber(g.s) or 1, skinData
        end
        local h = ArkKatanaEditing.hand or VIDE
        return Miroir(MAT_EDITION, h.x or 0, h.y or 0, h.z or 0, h.p or 0, h.w or 0, h.r or 0),
            tonumber(h.s) or 1, skinData
    end
    if S then
        local sid = ply.ArkSID64
        if not sid then sid = ply:SteamID64(); if sid ~= "0" then ply.ArkSID64 = sid end end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
        local po = sid and S.PlayerOffsets and S.PlayerOffsets[sid]
        local entry = po and (po[S:GetModelKey(skinData)] or po._legacy)
        local g = entry and entry.hand2
        if g then
            return MatriceDe(g, false, g.x or 0, g.y or 0, g.z or 0, g.p or 0, g.w or 0, g.r or 0),
                tonumber(g.s) or 1, skinData
        end
        -- Pas de reglage perso pour la gauche : le DEFAUT de la lame gauche,
        -- pose tel quel. C'est une vraie place, reglee a l'oeil, pas un miroir
        -- calcule de la droite — le miroir tombait a cote et faisait flotter la
        -- lame. Le miroir ne sert plus que si le defaut manque.
        if S.GetHand2Offsets then
            local p2, a2 = S:GetHand2Offsets(skinData)
            if p2 and a2 then
                -- la taille suit la place : celle de la référence de la skin
                local s2 = S.GetReferenceScale and S:GetReferenceScale(skinData, "hand2") or 1
                return MatriceDe(p2, false, p2.x, p2.y, p2.z, a2.p, a2.y, a2.r), s2, skinData
            end
        end
        local h = entry and entry.hand
        if h then
            return MatriceMiroir(h, h.x or 0, h.y or 0, h.z or 0, h.p or 0, h.w or 0, h.r or 0),
                tonumber(h.s) or 1, skinData
        end
        local pos, ang = S:GetHandOffsets(skinData)
        local s1 = S.GetReferenceScale and S:GetReferenceScale(skinData, "hand") or 1
        return MatriceMiroir(skinData or S, pos.x, pos.y, pos.z, ang.p, ang.y, ang.r), s1, skinData
    end
    return MatriceMiroir(X, 3, 1, 0, 0, 0, 0), 1, skinData
end

--- L'os de la main gauche, verifie par son nom (un modele en cours de
--- chargement peut repondre sur un modele provisoire) ; false si le modele
--- charge ne l'a pas, nil s'il faut redemander.
local function OsGauche(ply)
    local id = ply:LookupBone(OS_GAUCHE)
    if id then
        local nom = ply:GetBoneName(id)
        if isstring(nom) and string.lower(nom) == OS_GAUCHE_MIN then return id end
        return nil
    end
    if ply:GetBoneCount() > 1 then return false end
    return nil
end

-- Le dessin de la lame gauche, nomme et expose (X.DessinerLameGauche) : le corps de remplacement d'ark_toshi
-- l'appelle directement. Le repartiteur de cl_ark_dessin_joueur.lua RETIRE ce hook de la table des hooks
-- (ark_dessin_regroupe 1, le defaut) : le chercher dans hook.GetTable() ne trouvait rien, et la lame gauche
-- disparaissait pendant tout le combat d'ark_toshi (16/11/2026, « aucun des deux katanas »).
local function DessinerLameGauche(ply, flags)
    -- Reflet de l'eau : ce passage ne montre que les jambes.
    if ARK_PasseRefraction then return end
    -- Combat d'ark_toshi (16/11/2026) : pendant un geste, le joueur est cache et son corps de remplacement redessine
    -- la lame gauche sur SA main (sh_ark_toshi_anim.lua) ; le dessin sur le joueur cache s'abstient.
    if ply.Ark_Toshi_LameGaucheParProxy and not ply.Ark_Toshi_DessinLameGauche then return end
    if not X.ActifCetteImage(ply) then
        if lames[ply] then Retirer(ply) end
        return
    end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(vu, ply, flags) then return end
    if ply:GetNoDraw() then return end
    -- Excalibur : l'epee de chakra remplace les deux lames le temps du coup.
    local EX = X.ExcaliburVisuel
    if EX and EX.LamesCachees and EX.LamesCachees(ply) then return end
    -- Degainage et rangement : la gauche parait et disparait avec la droite.
    local at = ply:GetNWFloat("ArkClassicSwordSwapAt", 0)
    if at > 0 then
        local drawing = ply:GetNWBool("ArkClassicSwordDrawing", true)
        if (drawing and CurTime() < at) or (not drawing and CurTime() >= at) then return end
    end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) then return end
    local chemin = (w.GetSkinModel and w:GetSkinModel()) or DEFAULT_MODEL
    local l = lames[ply]
    if not l or l.chemin ~= chemin or not IsValid(l.mdl) then
        -- Un modele cree par image au plus : le fichier se charge d'un bloc.
        local image = FrameNumber()
        if derniereCreation == image then return end
        derniereCreation = image
        Retirer(ply)
        local mdl = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(mdl) then return end
        mdl:SetNoDraw(true)
        l = { mdl = mdl, chemin = chemin }
        lames[ply] = l
    end
    local corps = ply:GetModel()
    if l.corps ~= corps then l.corps = corps; l.os = nil end
    local idOs = l.os
    if idOs == nil then idOs = OsGauche(ply); l.os = idOs end
    if not idOs then return end
    local m = ply:GetBoneMatrix(idOs)
    if not m then return end
    local locale, taille, skinData = Decalages(ply, w)
    -- La matrice de l'os est une copie : on y compose la pose locale.
    m:Mul(locale)
    l.mdl:SetPos(m:GetTranslation())
    l.mdl:SetAngles(m:GetAngles())
    local skin = (skinData and skinData.skin) or 0
    if l.skin ~= skin then l.mdl:SetSkin(skin); l.skin = skin end
    if l.taille ~= taille then l.mdl:SetModelScale(taille, 0); l.taille = taille end
    l.mdl:SetupBones()
    -- Marque de dessin de la lame gauche (catalyseurs, 12/12/2026) : l'effet se pose aussi sur elle.
    if w.ArkMarquerDessinGauche then w:ArkMarquerDessinGauche(l.mdl) end
    ArkKatanaSkins:DessinerPlace(l.mdl, skinData, "hand2", ply)
    -- diagnostic d'ark_toshi (ark_toshi_diag_lames) : image du dernier dessin, et sur quel corps
    ply.Ark_KenExpertGaucheImage = FrameNumber()
    ply.Ark_KenExpertGaucheSurProxy = ply.Ark_Toshi_DessinLameGauche == true
end
X.DessinerLameGauche = DessinerLameGauche
hook.Add("PostPlayerDraw", "ArkaiaKenExpertLameGauche", DessinerLameGauche)

-- Le menage, quatre fois par seconde et seulement s'il y a des lames : mort,
-- rangement, perte de la voie ou du katana, joueur disparu.
local prochainMenage = 0
hook.Add("Think", "ArkaiaKenExpertLameGaucheMenage", function()
    if not next(lames) then return end
    local now = CurTime()
    if now < prochainMenage then return end
    prochainMenage = now + .25
    for ply in pairs(lames) do
        if not IsValid(ply) or not ply:Alive() or not X.ActifCetteImage(ply) then Retirer(ply) end
    end
end)
hook.Add("EntityRemoved", "ArkaiaKenExpertLameGauche", function(ent, pleine)
    if pleine then return end
    if lames[ent] then Retirer(ent) end
end)
hook.Add("ShutDown", "ArkaiaKenExpertLameGauche", X.RetirerLamesGauches)
hook.Add("PostCleanupMap", "ArkaiaKenExpertLameGauche", X.RetirerLamesGauches)

