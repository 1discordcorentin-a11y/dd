-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_inuzuka_contrainte_infinie.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--[[ CONTRAINTE INFINIE : le rendu (client). Logique : autorun/sub_inuzuka_contrainte_infinie.lua.
LA MINI-MUTATION (Slayn 04/12 : « une transformation complete en loup-garou modelise, c'est pas du tout OK… plutot des
modifications sur le personnage, une sorte de mini-mutation » ; le client : « un bail comme le Juugo, juste l'oeil en
violet et une sorte de sceau qui parcourt le corps avec un numero 3 ») : le personnage reste LUI-MEME (son modele, ses
gestes, joues par le serveur avec ARK_ANIM). Pendant la forme :
  - un sceau « 3 » violet entre les omoplates (deux decalques : encre + lueur ; Slayn 04/12 : les marques posees
    partout sur le corps « faisaient bugge ») et, a l'eveil, des veines de chakra du sceau vers les mains et l'oeil ;
  - l'oeil gauche devient violet (l'oeil « marque maudite » du jeu, iris violet lumineux) ;
  - (07/12, R00GH : « peau en noir mais pas sur tout le corps, comme sur l'image » de Jugo) la moitie gauche du visage
    vire au gris-noir en blocs dechiquetes, du dessous de l'oreille vers l'oeil (PeauTete : un calque de la tete qui n'en dessine que la peau) ;
  - trois griffes de chakra violettes au bout des doigts de chaque main, une aura violette legere ;
  - il se deplace en bete (anims de Nezuko, C.Locomotion dans le fichier partage et sh_movement_anims).
Effets : griffures rouges, sang arrache a la cible qui rejoint la bouche du lanceur, trainee du bond, prise, explosion
ecarlate (textures du Tigre du Zenith deja en ligne, article 5). Le lanceur a sa camera de cinema (eveil, prise) et le
titre japonais (police Yuji Syuku, comme le Tigre).
]]
local C = ARK_CONTRAINTE
local JID = C.JID
local Num = C.Num
local HAUT = Vector(0, 0, 1)

local cvCamera = CreateClientConVar("ark_contrainte_camera", "1", true, false,
    "Contrainte Infinie : camera de cinema a la transformation et pendant la predation (0 = camera de jeu)")

local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function Fenetre(t, a, b) return Lisse((t - a) / math.max(b - a, 0.001)) end

local CFG
local function Cfg()
    if not CFG then CFG = C.Config(1) or {} end
    return CFG
end
hook.Add("ARK_EQ_Updated", "ArkCI_Cfg", function() CFG = nil end)

-- ── materiaux (Tigre du Zenith, article 5 : deja chez tout le monde) ─────────────────────────────────────────────
local DOSSIER = "slayn/arkaia/arkaia_tigre_zenith/"
local mats = {}
local function Mat(nom)
    local m = mats[nom]
    if not m then
        m = Material(string.find(nom, "/", 1, true) and nom or (DOSSIER .. nom))
        mats[nom] = m
    end
    return m
end
local NUAGES = { "nuage_cel_1", "nuage_cel_2", "nuage_cel_3", "nuage_cel_4" }

-- couleurs (le visuel du client : violet ; le sang et l'explosion : ecarlate)
local VIOLET = Color(176, 70, 255)
-- (banc c1) teinte des volutes de l'aura sur la texture grise des nuages cel : assez saturee pour rester violette
local VIOLET_SOMBRE = Color(110, 40, 170)
local ROUGE = Color(235, 22, 40)
local ROUGE_SOMBRE = Color(92, 6, 14)

-- ── sons ────────────────────────────────────────────────────────────────────────────────────────────────────────
local function SonSur(ent, cle, niveau, pitch, vol)
    local s = Cfg()[cle]
    if istable(s) then s = s[math.random(#s)] end
    if not isstring(s) or s == "" or not IsValid(ent) then return end
    ent:EmitSound(s, niveau or 80, pitch or 100, vol or 1)
end
local function SonA(pos, cle, niveau, pitch, vol)
    local s = Cfg()[cle]
    if istable(s) then s = s[math.random(#s)] end
    if not isstring(s) or s == "" then return end
    sound.Play(s, pos, niveau or 80, pitch or 100, vol or 1)
end

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- LA MUTATION (marques, sceau, oeil) SUR LE PERSONNAGE
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
C.etats = C.etats or {}      -- [ply] = e
local etats = C.etats
local actifs = {}           -- ARK_FxScan

local M_REL = "slayn/arkaia/arkaia_contrainte_infinie/arkaia_contrainte_infinie_"
local OEIL = M_REL .. "oeil"
local DEC_BASE = { sceau = 51.2 }   -- taille d'un decalque a l'echelle 1 (texture x $decalscale)
local decalques = {}
local function MatDecal(nom)
    local m = decalques[nom]
    if not m then m = Material(M_REL .. nom) decalques[nom] = m end
    return m
end

-- (04/12, Slayn : les marques posees sur le corps « font bugge » ; « le 3, mieux dans le dos ») une seule marque : le
-- sceau « 3 » entre les omoplates. Le « sceau qui parcourt le corps » est une LUEUR (VEINES, plus bas), pas une
-- texture sur les habits. { os, decalque, taille (u), direction dans le repere du corps (x avant, y gauche, z haut),
-- avance le long de l'os (u), delai (s), sur la tete }
local PLACES = {
    { "dos", "sceau", 11, nil, 0, 0.0 },
}
-- les veines de chakra : du sceau (dos) vers chaque main (les griffes s'y allument) et vers l'oeil gauche
local VEINES = {
    { "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_L_UpperArm",
        "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand" },
    { "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_R_Clavicle", "ValveBiped.Bip01_R_UpperArm",
        "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand" },
    { "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1", "oeil" },
}
-- le sceau = deux decalques au meme endroit : l'encre (alpha teste) puis sa lueur violette (additive, lumineuse)
-- (banc s1/s2 du 04/12 : translucide = encre noire sans lueur ; additif seul = invisible sur un habit blanc)
local COUCHES = { "", "_lueur" }

local function PosOs(ply, nom)
    local b = ply:LookupBone(nom)
    if not b or b < 0 then return end
    local m = ply:GetBoneMatrix(b)
    if not m then return end
    return m:GetTranslation(), m
end

--- le haut du dos pris sur les os (vaut debout comme a quatre pattes) : centre entre les omoplates, normale du dos
--- (banc s1 du 04/12 : avec le lacet du joueur, le sceau tombait sur l'omoplate des que le buste tournait)
local function RepereDos(ply)
    local s2 = PosOs(ply, "ValveBiped.Bip01_Spine2")
    local s4 = PosOs(ply, "ValveBiped.Bip01_Spine4")
    local bg = PosOs(ply, "ValveBiped.Bip01_L_UpperArm")
    local bd = PosOs(ply, "ValveBiped.Bip01_R_UpperArm")
    if not (s2 and s4 and bg and bd) then return end
    local dos = (s4 - s2):GetNormalized():Cross((bg - bd):GetNormalized())
    if dos:LengthSqr() < 0.01 then return end
    dos:Normalize()
    return s4 + (s2 - s4) * 0.3, dos
end

--- pose la i-eme marque sur le personnage (ou sa tete) ; rend vrai si elle est posee. Le sceau du dos attend que le
--- dos soit droit : un decalque de modele traverse tout ce qui est derriere (banc s2 : penche a quatre pattes, il
--- tombait aussi sur les cuisses)
local function PoserMarque(ply, i)
    local P = PLACES[i]
    local pos, dir
    if P[1] == "dos" then
        pos, dir = RepereDos(ply)
        if not pos or math.abs(dir.z) > 0.55 then return false end
    else
        local m
        pos, m = PosOs(ply, P[1])
        if not pos then return false end
        local Y = Angle(0, ply:GetAngles().y, 0)
        dir = Y:Forward() * P[4].x - Y:Right() * P[4].y + HAUT * P[4].z
        dir:Normalize()
        pos = pos + m:GetForward() * P[5]
    end
    local ent = ply
    if P[7] and IsValid(ply.ARKHead) then ent = ply.ARKHead end
    local p = pos + dir * 4
    local k = P[3] / (DEC_BASE[P[2]] or 100)
    for _, suf in ipairs(COUCHES) do
        util.DecalEx(MatDecal(P[2] .. suf), ent, p, dir, color_white, k, k)
    end
    return true
end

local function RetirerMarques(ply)
    if not IsValid(ply) then return end
    ply:RemoveAllDecals()
    if IsValid(ply.ARKHead) then ply.ARKHead:RemoveAllDecals() end
end

--- l'oeil gauche violet (sous-materiau 0 de la tete montee a part) ; le personnage le reprend s'il recharge la tete
local function Oeil(ply, e, oui)
    local h = ply.ARKHead
    if oui then
        if not IsValid(h) then return end
        if e.oeilTete ~= h then e.oeilTete, e.oeilOrig = h, h:GetSubMaterial(0) end
        if h:GetSubMaterial(0) ~= OEIL then h:SetSubMaterial(0, OEIL) end
    elseif IsValid(e.oeilTete) then
        e.oeilTete:SetSubMaterial(0, e.oeilOrig or "")
        e.oeilTete = nil
    end
end

-- LA PEAU DE JUGO (Slayn 07/12 : « il veut vraiment un rendu comme ca de moitie de corps mute » ; R00GH : « le sceau
-- sur la peau etc, peau en noir mais pas sur tout le corps, comme sur l'image ») : la moitie GAUCHE du visage (cote de
-- l'oeil violet) devient gris-noir, en blocs, bord dechiquete. Ce n'est PAS un decalque (le 04/12 « ca fait bugge ») :
-- un calque (clone de la tete, meme squelette, memes expressions) n'en dessine que la peau, avec un masque cuit sur le maillage de
-- la tete (labo contrainte_lab/jugo/peau.py). Le masque couvre la seule fenetre de l'ilot du visage dans la plaque ;
-- son alpha dit l'ordre d'arrivee des blocs (1 = sous l'oreille gauche, la ou la veine du sceau arrive). PEAU_N
-- materiaux au seuil d'alpha descendant font avancer la marque : aucune texture de plus, rien d'envoye sur le reseau.
local PEAU = M_REL .. "peau"
local PEAU_N = 16
local PEAU_FEN = { 0.6857907, 0.1791987, 0.8366703, 0.3300783 }     -- u0, v0, u1, v1 (jugo/sorties/peau_fenetre.json)
local VISAGE_RAMPE, VISAGE_NORMALE = "arkaia/slayn/553/lightwarptexture2", "arkaia/slayn/1/normal"
local peauMats, peauRien
local function MatsPeau()
    if peauMats then return peauMats end
    local ref = Material(PEAU)
    local tex = ref and not ref:IsError() and ref:GetTexture("$basetexture")
    if not tex or tex:IsError() then return end
    local u0, v0, u1, v1 = PEAU_FEN[1], PEAU_FEN[2], PEAU_FEN[3], PEAU_FEN[4]
    local su, sv = 1 / (u1 - u0), 1 / (v1 - v0)
    local tr = string.format("center 0 0 scale %.6f %.6f rotate 0 translate %.6f %.6f", su, sv, -u0 * su, -v0 * sv)
    local liste = {}
    for k = 1, PEAU_N do
        -- le seuil d'alpha fait partie de l'etat fige du materiau : un materiau par seuil, jamais un seuil qu'on change
        local m = CreateMaterial("ArkCI_Peau_" .. k, "VertexLitGeneric", {
            ["$basetexture"] = tex:GetName(),
            ["$basetexturetransform"] = tr,
            ["$bumpmap"] = VISAGE_NORMALE,
            ["$lightwarptexture"] = VISAGE_RAMPE,
            ["$alphatest"] = "1",
            ["$alphatestreference"] = string.format("%.4f", 1 - 0.5 * k / PEAU_N),
            ["$halflambert"] = "1",
            ["$nocull"] = "1",
            ["$decal"] = "1",
        })
        m:SetTexture("$basetexture", tex)
        m:SetTexture("$bumpmap", VISAGE_NORMALE)
        m:SetTexture("$lightwarptexture", VISAGE_RAMPE)
        liste[k] = m
    end
    peauRien = CreateMaterial("ArkCI_PeauRien", "VertexLitGeneric", { ["$basetexture"] = "vgui/white", ["$no_draw"] = "1" })
    peauMats = liste
    return liste
end

--- LE CALQUE : un clone de la tete, colle au meme squelette, dont on ne dessine que la peau (tout le reste $no_draw).
--- (banc 07/12) redessiner la tete elle-meme ne marche pas : ses sous-materiaux passent devant
--- render.MaterialOverrideByIndex (rien ne change), et ils ne se relisent pas (GetSubMaterial rend "" sur la tete :
--- les poser le temps du dessin puis les « remettre » effacait cheveux, bandeau et teinte de peau).
local function Calque(e, h)
    local c = e.peauCalque
    if IsValid(c) and c.ArkCI_Tete == h and c:GetModel() == h:GetModel() then return c end
    if IsValid(c) then c:Remove() end
    e.peauCalque = nil
    if not MatsPeau() then return end
    c = ClientsideModel(h:GetModel(), RENDERGROUP_OPAQUE)
    if not IsValid(c) then return end
    c:SetNoDraw(true)
    c:SetParent(e.ply)
    c:AddEffects(EF_BONEMERGE)
    c:AddEffects(EF_BONEMERGE_FASTCULL)
    for i = 0, #(c:GetMaterials() or {}) - 1 do c:SetSubMaterial(i, "!ArkCI_PeauRien") end
    c.ArkCI_Tete = h
    e.peauCalque = c
    return c
end

local DessinerTeteMutee
--- la tete, puis le calque de sa peau mutee, avec les memes expressions (flex) et la meme echelle
DessinerTeteMutee = function(self, flags)
    local orig = self.ArkCI_Orig
    if orig then orig(self, flags) else self:DrawModel() end
    local k = self.ArkCI_PeauK
    local c = self.ArkCI_Calque
    if not k or k < 1 or not IsValid(c) or ARK_OutlinePass then return end
    if ARK_HorsRefraction and ARK_HorsRefraction(self:GetParent()) then return end
    k = math.min(k, PEAU_N)
    if c.ArkCI_K ~= k then c.ArkCI_K = k c:SetSubMaterial(2, "!ArkCI_Peau_" .. k) end
    for i = 0, self:GetFlexNum() - 1 do c:SetFlexWeight(i, self:GetFlexWeight(i)) end
    local fs = self:GetFlexScale()
    if c:GetFlexScale() ~= fs then c:SetFlexScale(fs) end
    local s = self:GetModelScale()
    if c:GetModelScale() ~= s then c:SetModelScale(s, 0) end
    c:DrawModel()
end

local function RetirerPeau(e)
    local h = e.peauTete
    e.peauTete = nil
    if IsValid(e.peauCalque) then e.peauCalque:Remove() end
    e.peauCalque = nil
    if not IsValid(h) then return end
    h.ArkCI_Calque = nil
    h.ArkCI_PeauK = nil
    if h.RenderOverride == DessinerTeteMutee or h.RenderOverride == h.ArkCI_Enveloppe then
        h.RenderOverride = h.ArkCI_Orig
    end
    h.ArkCI_Orig, h.ArkCI_Enveloppe = nil, nil
end

--- k = nombre de seuils franchis (0 = rien, PEAU_N = la marque entiere). La tete est remontee par le personnage
--- (respawn, tenue, coiffure) et son dessin est repose par cl_characters_ui au rechargement : on re-enveloppe.
local function PeauTete(ply, e, k)
    local h = ply.ARKHead
    if e.peauTete and e.peauTete ~= h then RetirerPeau(e) end
    if not IsValid(h) then return end
    if h.RenderOverride ~= DessinerTeteMutee then
        -- une ancienne enveloppe (fichier recharge) n'est jamais prise pour l'original : elle s'appellerait elle-meme
        if not (h.ArkCI_Enveloppe and h.RenderOverride == h.ArkCI_Enveloppe) then h.ArkCI_Orig = h.RenderOverride end
        h.RenderOverride = DessinerTeteMutee
        h.ArkCI_Enveloppe = DessinerTeteMutee
    end
    h.ArkCI_PeauK = k
    e.peauTete = h
    if k >= 1 or IsValid(e.peauCalque) then h.ArkCI_Calque = Calque(e, h) end
end

--- un point du personnage : bouche (le sang aspire y entre), poitrine, oeil
local function Point(e, nom, defaut)
    local ply = e.ply
    if not IsValid(ply) then return vector_origin end
    if nom == "gueule" or nom == "oeil" then
        local id = ply:LookupAttachment("eyes")
        local a = id and id > 0 and ply:GetAttachment(id)
        if a then
            if nom == "gueule" then return a.Pos - HAUT * 4.5 + a.Ang:Forward() * 1.5 end
            return a.Pos + a.Ang:Right() * -1.35
        end
    elseif nom == "poitrine" then
        local p = PosOs(ply, "ValveBiped.Bip01_Spine4")
        if p then return p end
    elseif nom == "sceau" then
        -- entre les omoplates (le decalque du sceau), a fleur du dos
        local c, dos = RepereDos(ply)
        if c then return c + dos * 6 end
    end
    return ply:GetPos() + HAUT * (defaut or 50)
end
C.Point = Point

--- les os qui portent l'aura (tronc, bras, jambes, tete) pour ce modele
local OS_AURA = { "Spine", "Clavicle", "UpperArm", "Forearm", "Neck", "Head", "Thigh", "Calf" }
local function OsAura(ply, e)
    local mdl = ply:GetModel()
    if e.osModele == mdl and e.os then return e.os end
    local liste = {}
    for i = 0, ply:GetBoneCount() - 1 do
        local n = ply:GetBoneName(i) or ""
        for _, k in ipairs(OS_AURA) do
            if string.find(n, k, 1, true) then liste[#liste + 1] = i break end
        end
    end
    e.os, e.osModele = liste, mdl
    return liste
end

local function NouvelEtat(ply)
    return { ply = ply, intens = 0, marquesI = 0, yeux = {}, trainee = {}, prochainGrogne = CurTime() + 6,
        em = ParticleEmitter(ply:GetPos(), false) }
end

local function Liberer(ply)
    local e = etats[ply]
    etats[ply] = nil
    if e then
        if e.em then e.em:Finish() e.em = nil end
        RetirerPeau(e)
        if IsValid(ply) then
            Oeil(ply, e, false)
            RetirerMarques(ply)
        end
    end
end

local function Ajout(ply)
    if etats[ply] then return etats[ply] end
    local e = NouvelEtat(ply)
    etats[ply] = e
    -- arrivee en cours de forme (joueur qui entre dans la zone, reconnexion) : la mutation est la d'emblee
    e.marchePret = 0
    return e
end
local function Retrait(ply)
    -- le drapeau tombe souvent AVANT le message de fin : on laisse au message 0,3 s pour jouer la sortie (Think)
    local e = etats[ply]
    if e and not e.perdu then e.perdu = CurTime() end
end

if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool(C.NW, actifs, Ajout, Retrait)
end

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- EFFETS (particules du moteur pour les volutes, maillages et sprites a la main pour le reste)
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
C.monde = C.monde or {}   -- effets poses dans le monde : { tipe, t0, vie, ... }
local monde = C.monde

local function Bouffee(em, pos, vel, coul, a, taille, vie, grav)
    if not em then return end
    local p = em:Add(Mat(NUAGES[math.random(#NUAGES)]), pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(a)
    p:SetEndAlpha(0)
    p:SetStartSize(taille * 0.55)
    p:SetEndSize(taille)
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-1.2, 1.2))
    p:SetColor(coul.r, coul.g, coul.b)
    p:SetAirResistance(70)
    p:SetGravity(grav or Vector(0, 0, 30))
    p:SetLighting(false)
end

local function Lueur(em, pos, vel, coul, a, taille, vie)
    if not em then return end
    local p = em:Add(Mat("chakra_add"), pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(a)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(taille * 0.2)
    p:SetColor(coul.r, coul.g, coul.b)
    p:SetAirResistance(40)
    p:SetGravity(Vector(0, 0, 20))
    p:SetLighting(false)
end

local function Goutte(em, pos, vel, coul, taille, vie)
    if not em then return end
    local p = em:Add(Mat("goutte"), pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(taille * 0.6)
    p:SetRoll(math.Rand(0, 360))
    p:SetColor(coul.r, coul.g, coul.b)
    p:SetGravity(Vector(0, 0, -600))
    p:SetCollide(true)
    p:SetBounce(0.1)
    p:SetLighting(false)
end

local function Eclat(em, pos, vel, coul, taille, vie)
    if not em then return end
    local p = em:Add(Mat("eclats_encre"), pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(taille * 0.4)
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-6, 6))
    p:SetColor(coul.r, coul.g, coul.b)
    p:SetAirResistance(120)
    p:SetGravity(Vector(0, 0, -300))
    p:SetLighting(false)
end

--- la couleur de l'aura et des yeux selon la vie (passif : violet -> ecarlate sous 50 %, plein rouge sous 25 %)
local cAura, cAuraS, cOeil = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function Rage(ply)
    local maxi = math.max(ply:GetNWInt("Ark_MaxHP", 100), 1)
    local hp = ply:GetNWInt("Ark_HP", maxi)
    local f = math.Clamp(hp / maxi, 0, 1)
    local cfg = Cfg()
    local mi, bas = Num(cfg.seuil_mi, 0.5), Num(cfg.seuil_bas, 0.25)
    return 1 - Lisse((f - bas) / math.max(mi - bas, 0.01)), f
end
local function Teinte(rage, dest, clair, sombre)
    local a, b = clair and VIOLET or VIOLET_SOMBRE, clair and ROUGE or ROUGE_SOMBRE
    dest.r = Lerp(rage, a.r, b.r)
    dest.g = Lerp(rage, a.g, b.g)
    dest.b = Lerp(rage, a.b, b.b)
    return dest
end

-- une griffure (3 traits courbes paralleles) ou une morsure, posee face a la camera au point touche
local function Marque(e, pos, genre, rouge)
    local vue = (pos - EyePos()):GetNormalized()
    local r = vue:Cross(HAUT)
    if r:LengthSqr() < 0.01 then r = Vector(1, 0, 0) end
    r:Normalize()
    local u = r:Cross(vue)
    local a = math.Rand(-0.9, 0.9) + (genre == 2 and math.pi or 0)
    local dir = r * math.cos(a) + u * math.sin(a)
    local cote = dir:Cross(vue)
    monde[#monde + 1] = { tipe = genre == 3 and "morsure" or "griffe", t0 = CurTime(), vie = 0.42, pos = pos - vue * 14,
        dir = dir, cote = cote, rouge = rouge ~= false }
end

--- du sang arrache a la cible rejoint le loup (des gouttes lumineuses sur une courbe)
local function Flux(e, de, n, duree, gros)
    monde[#monde + 1] = { tipe = "flux", t0 = CurTime(), vie = duree + 0.25, duree = duree, de = de, e = e,
        n = n or 9, gros = gros or 1, graines = {} }
    local f = monde[#monde]
    for i = 1, f.n do
        f.graines[i] = { d = math.Rand(0, 0.35), x = math.Rand(-1, 1), y = math.Rand(-1, 1), t = math.Rand(0.6, 1.1) }
    end
end

local function Onde(pos, coul, r1, vie, epais)
    monde[#monde + 1] = { tipe = "onde", t0 = CurTime(), vie = vie or 0.6, pos = pos + HAUT * 3, coul = coul,
        r1 = r1 or 300, epais = epais or 40 }
end

local function Tache(pos, coul, r1, vie)
    monde[#monde + 1] = { tipe = "tache", t0 = CurTime(), vie = vie or 3, pos = pos + HAUT * 1.5, coul = coul,
        r1 = r1 or 120, rot = math.Rand(0, 360) }
end

local function Eclair(pos, coul, taille, vie)
    monde[#monde + 1] = { tipe = "eclair", t0 = CurTime(), vie = vie or 0.25, pos = pos, coul = coul, taille = taille }
end

local function MurOnde(pos, coul, r1, haut, vie)
    monde[#monde + 1] = { tipe = "mur", t0 = CurTime(), vie = vie or 1.1, pos = pos, coul = coul, r1 = r1, haut = haut }
end

local function Lumiere(pos, coul, taille, vie, idx)
    local d = DynamicLight(idx or math.random(30000, 39999))
    if not d then return end
    d.pos = pos
    d.r, d.g, d.b = coul.r, coul.g, coul.b
    d.brightness = 3
    d.decay = taille * 2 / math.max(vie, 0.05)
    d.size = taille
    d.dietime = CurTime() + vie
end

-- ── les grosses pieces : eveil, explosion, sortie ───────────────────────────────────────────────────────────────
local function Sol(pos)
    local tr = util.TraceLine({ start = pos + HAUT * 30, endpos = pos - HAUT * 200, mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

-- (banc p1 02/12) des volutes de 55-95 u, opaques et lentes, faisaient des « paquets » qui couvraient l'ecran : des
-- bouffees plus petites qui partent vite vers l'exterieur et s'effacent tot, en partant du sol
local function ExplosionEncre(e, pos, coul, n, rayon, monte)
    for i = 1, n do
        local a = math.Rand(0, math.pi * 2)
        local d = Vector(math.cos(a), math.sin(a), math.Rand(0.05, 0.5))
        Bouffee(e.em, pos + d * math.Rand(10, rayon * 0.35) + HAUT * math.Rand(5, 40), d * math.Rand(220, 420) + HAUT * (monte or 40),
            coul, math.random(150, 200), math.Rand(24, 44), math.Rand(0.4, 0.7), Vector(0, 0, 15))
    end
end

function C.Explosion(e, P)
    local s = Sol(P)
    Eclair(P + HAUT * 30, ROUGE, 520, 0.35)
    Onde(s, ROUGE, 340, 0.7, 60)
    Onde(s, Color(255, 120, 120), 200, 0.45, 25)
    Tache(s, ROUGE_SOMBRE, 150, 4)
    Lumiere(P + HAUT * 40, ROUGE, 520, 0.6)
    for i = 1, 36 do
        local d = VectorRand()
        d.z = math.abs(d.z) * 0.8 + 0.2
        Goutte(e.em, P + HAUT * 25, d * math.Rand(160, 520), ROUGE_SOMBRE, math.Rand(3, 7), math.Rand(0.8, 1.4))
    end
    for i = 1, 14 do
        local d = VectorRand()
        d.z = math.abs(d.z)
        Eclat(e.em, P + HAUT * 25, d * math.Rand(200, 480), ROUGE_SOMBRE, math.Rand(10, 22), math.Rand(0.5, 0.9))
        Lueur(e.em, P + HAUT * 30, d * math.Rand(80, 300), ROUGE, 230, math.Rand(10, 26), math.Rand(0.3, 0.7))
    end
    -- une brume de sang ecarlate (translucide : elle porte la forme sur la neige) et quelques volutes sombres
    ExplosionEncre(e, P, Color(200, 28, 40), 14, 120, 80)
    ExplosionEncre(e, P, Color(70, 6, 14), 6, 80, 40)
end


-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- MESSAGES DU SERVEUR (les gestes du personnage sont joues par le serveur : ARK_ANIM)
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
local Installer, Desinstaller, JouerCinema

net.Receive(C.NET, function()
    local phase = net.ReadUInt(C.BITS)
    local ply = net.ReadEntity()
    local now = CurTime()
    if phase == C.EVEIL then
        local t0, total = net.ReadFloat(), net.ReadFloat()
        net.ReadUInt(4)
        if not IsValid(ply) then return end
        local e = etats[ply] or Ajout(ply)
        e.t0, e.sortie, e.finForme, e.fait = t0, nil, t0 + total, {}
        e.yaw0 = ply:EyeAngles().y
        -- la marche des marques commence avec les convulsions (et pas d'un coup comme a une arrivee en cours de forme)
        -- le sceau s'imprime des le debut (le dos est encore droit ; la bete se courbe ensuite), les veines suivent
        e.marquesI, e.marchePret = 0, t0
        RetirerMarques(ply)
        SonSur(ply, "son_eveil", 80, 100, 0.9)
        timer.Simple(0.1, function() if IsValid(ply) then SonSur(ply, "son_convulsion", 75, 85, 1) end end)
        JouerCinema(e, "eveil")
        Installer()
    elseif phase == C.GRIFFE then
        net.ReadUInt(2)
        local e = IsValid(ply) and etats[ply]
        if not e then return end
        e.griffeT = now
        SonSur(ply, "son_elan", 72, math.random(88, 100), 0.8)
        if math.random() < 0.3 then SonSur(ply, "son_grogne", 68, math.random(105, 118), 0.45) end
    elseif phase == C.TOUCHE then
        local pas = net.ReadUInt(2)
        local n = net.ReadUInt(4)
        local cibles = {}
        for i = 1, n do cibles[i] = net.ReadEntity() end
        net.ReadUInt(16)
        local e = IsValid(ply) and etats[ply]
        if not e then return end
        for _, v in ipairs(cibles) do
            if IsValid(v) then
                local c = v:WorldSpaceCenter() + HAUT * 8
                Marque(e, c, pas == 3 and 1 or pas, true)
                if pas == 3 then Marque(e, c + HAUT * 6, 2, true) end
                for i = 1, 8 do
                    local d = VectorRand()
                    Goutte(e.em, c, d * math.Rand(60, 200) + HAUT * 80, ROUGE_SOMBRE, math.Rand(2, 4), math.Rand(0.5, 0.9))
                end
                Flux(e, v, 7, 0.4, 0.8)
                SonA(c, "son_griffe", 72, math.random(95, 108), 0.9)
                SonA(c, "son_chair", 70, math.random(95, 105), 0.6)
            end
        end
    elseif phase == C.BOND then
        local t, T0, D = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        local A, B, H = net.ReadVector(), net.ReadVector(), net.ReadFloat()
        local e = IsValid(ply) and etats[ply]
        if not e then return end
        e.bond = { t = t, T0 = T0, D = D, A = A, B = B, H = H }
        e.trainee = {}
        e.prise, e.finPrise, e.rate = nil, nil, nil
        SonSur(ply, "son_grogne", 82, math.random(95, 105), 1)
        timer.Simple(math.max(T0 - CurTime(), 0), function()
            if not IsValid(ply) or etats[ply] ~= e then return end
            SonSur(ply, "son_bond", 85, 100, 0.9)
            local s = Sol(A)
            for i = 1, 6 do
                local a = math.Rand(0, math.pi * 2)
                Bouffee(e.em, s + Vector(math.cos(a), math.sin(a), 0) * 20, Vector(math.cos(a), math.sin(a), 0.2) * 120,
                    Color(110, 100, 110), 160, math.Rand(26, 42), 0.55)
            end
        end)
    elseif phase == C.PRISE then
        local v = net.ReadEntity()
        local P, W = net.ReadVector(), net.ReadVector()
        local t0, duree, N = net.ReadFloat(), net.ReadFloat(), net.ReadUInt(5)
        local e = IsValid(ply) and etats[ply]
        if not e then return end
        e.bond = nil
        e.prise = { v = v, P = P, W = W, t0 = t0, duree = duree, N = N, n = 0 }
        local s = Sol(P)
        Onde(s, ROUGE, 220, 0.45, 40)
        ExplosionEncre(e, s, Color(70, 14, 24), 5, 80, 20)
        for i = 1, 10 do
            local dd = VectorRand()
            dd.z = math.abs(dd.z)
            Eclat(e.em, P + HAUT * 20, dd * math.Rand(150, 330), Color(30, 6, 12), math.Rand(10, 18), 0.6)
        end
        SonA(P, "son_chair", 80, 90, 1)
        if duree > 0 then
            SonA(P, "son_aspire", 70, 85, 0.6)
            JouerCinema(e, "prise")
            if v == LocalPlayer() then C.victime = { t0 = now, fin = now + duree, P = P } end
        end
        Installer()
    elseif phase == C.TIC then
        local n = net.ReadUInt(5)
        local touche = net.ReadBool()
        net.ReadUInt(16)
        local e = IsValid(ply) and etats[ply]
        if not e or not e.prise then return end
        local Pr = e.prise
        Pr.n = n
        Pr.dernierTic = now
        local v = Pr.v
        local c = IsValid(v) and (v:WorldSpaceCenter() - HAUT * 14) or (Pr.P + HAUT * 14)
        local morsure = n % 2 == 0
        if touche then
            Marque(e, c, morsure and 3 or (n % 4 == 1 and 1 or 2), true)
            for i = 1, 6 do
                local d = VectorRand()
                d.z = math.abs(d.z)
                Goutte(e.em, c, d * math.Rand(80, 220), ROUGE_SOMBRE, math.Rand(2, 5), math.Rand(0.5, 0.9))
            end
            Flux(e, IsValid(v) and v or c, 10, Pr.duree / math.max(Pr.N, 1) * 1.6, 1.2)
        end
        SonA(c, morsure and "son_morsure" or "son_griffe", 75, math.random(92, 106), 0.9)
        SonA(c, "son_chair", 70, math.random(90, 110), 0.55)
        if v == LocalPlayer() then util.ScreenShake(EyePos(), 3, 25, 0.2, 100) end
    elseif phase == C.FIN_PRISE then
        local P = net.ReadVector()
        net.ReadUInt(16) net.ReadUInt(16)
        local explosion = net.ReadBool()
        local e = IsValid(ply) and etats[ply]
        if not e then
            -- le lanceur a deja quitte la forme (mort, depart) : l'explosion a lieu quand meme, emetteur jetable
            if explosion then
                local tmp = { em = ParticleEmitter(P, false) }
                C.Explosion(tmp, P)
                SonA(P, "son_explosion", 85, 100, 1)
                timer.Simple(2, function() if tmp.em then tmp.em:Finish() end end)
            end
            return
        end
        e.prise = nil
        e.finPrise = now
        if explosion then
            C.Explosion(e, P)
            SonA(P, "son_explosion", 88, 95, 1)
            SonA(P, "son_explosion_2", 90, 110, 0.7)
            timer.Simple(0.15, function() if IsValid(ply) and etats[ply] == e then SonSur(ply, "son_rugissement", 88, 112, 0.7) end end)
            e.intens = 1
        end
        if C.victime and LocalPlayer() ~= ply then C.victime.fin = math.min(C.victime.fin, now + 0.3) end
    elseif phase == C.RATE then
        local pos = net.ReadVector()
        local e = IsValid(ply) and etats[ply]
        if not e then return end
        e.bond = nil
        e.rate = now
        local s = Sol(pos)
        for i = 1, 8 do
            local a = math.Rand(0, math.pi * 2)
            Bouffee(e.em, s + Vector(math.cos(a), math.sin(a), 0) * 25, Vector(math.cos(a), math.sin(a), 0.15) * 150,
                Color(110, 100, 105), 160, math.Rand(28, 46), 0.7)
        end
        SonA(s, "son_chair", 65, 70, 0.3)
    elseif phase == C.FIN then
        net.ReadString()
        local e = IsValid(ply) and etats[ply]
        if not e then return end
        e.sortie = now
        e.prise, e.bond = nil, nil
        -- les marques se retirent dans une bouffee d'encre violette, l'oeil reprend sa couleur
        local P = IsValid(ply) and ply:GetPos() or vector_origin
        ExplosionEncre(e, P + HAUT * 20, VIOLET_SOMBRE, 8, 60, 50)
        SonSur(ply, "son_fin", 75, 110, 0.6)
    end
end)

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- CHAQUE IMAGE : marques, oeil, aura, souffle
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
local function Vivre(ply, e, t, dt)
    local cfg = Cfg()
    local rage, f = Rage(ply)
    e.rage = rage
    -- la marche des marques : du sceau vers le cou, le visage, le bras (pendant les convulsions de l'eveil), ou tout
    -- d'un coup (arrivee en cours de forme) ; reposee si le personnage change de modele (tenue)
    local mdl = ply:GetModel()
    if e.marquesModele ~= mdl then e.marquesModele, e.marquesI = mdl, 0 RetirerMarques(ply) end
    if e.marchePret and t >= e.marchePret then
        local a = t - e.marchePret
        while e.marquesI < #PLACES and (not e.t0 or a >= PLACES[e.marquesI + 1][6] * Num(cfg.marques_vitesse, 1)) do
            if not PoserMarque(ply, e.marquesI + 1) then break end   -- (dos penche) on reessaie a l'image suivante
            e.marquesI = e.marquesI + 1
            if e.t0 and t - e.t0 < Num(cfg.t_eveil, 3) then
                -- la marque qui s'allume : un eclat violet a sa place
                local p = Point(e, "sceau")
                if p then Lueur(e.em, p, VectorRand() * 20, VIOLET, 230, math.Rand(8, 14), 0.35) end
            end
        end
    end
    -- l'oeil violet : a l'eveil un peu avant le rugissement, d'emblee sinon
    local tOeil = e.t0 and (e.t0 + Num(cfg.t_rugit, 1.7) - 0.35) or 0
    if not e.sortie and t >= tOeil then Oeil(ply, e, true) end
    -- la peau de Jugo : a l'eveil, du dessous de l'oreille vers l'oeil, finie au rugissement (la veine du sceau arrive
    -- au cou vers 0,95 s) ; entiere d'emblee si on arrive en cours de forme ; elle se retire en 0,3 s a la sortie
    local pPeau = 1
    if e.sortie then
        pPeau = 1 - math.Clamp((t - e.sortie) / 0.3, 0, 1)
    elseif e.t0 and t - e.t0 < Num(cfg.t_eveil, 3) then
        pPeau = math.Clamp((t - e.t0 - Num(cfg.t_peau, 0.95)) / Num(cfg.peau_duree, 0.75), 0, 1)
    end
    PeauTete(ply, e, math.ceil(pPeau * PEAU_N))

    -- intensite : monte pendant la prise (a chaque coup), retombe doucement
    local cible = 0.2 + 0.45 * rage
    if e.prise then cible = 0.55 + 0.45 * math.Clamp((e.prise.n or 0) / math.max(e.prise.N, 1), 0, 1) end
    if e.t0 and t - e.t0 < Num(cfg.t_eveil, 3) then cible = 0.9 end
    e.intens = e.intens + (cible - e.intens) * math.min(1, dt * 3)
    if e.sortie then return end

    -- l'aura : lueurs violettes qui SUIVENT le corps ; les volutes seulement a l'eveil et pendant la prise (04/12, banc
    -- h1 : en continu, elles faisaient des taches violettes flottant au-dessus de la tete)
    local fumee = (e.t0 and t - e.t0 < Num(cfg.t_eveil, 3)) or e.prise ~= nil
    e.acc = (e.acc or 0) + dt * (fumee and (5 + 16 * e.intens) or (2.5 + 5 * e.intens))
    local vCorps = ply:GetVelocity() * 0.9
    local os = OsAura(ply, e)
    local coulS = Teinte(rage, cAuraS, false)
    local coulC = Teinte(rage, cAura, true)
    while e.acc >= 1 and #os > 0 do
        e.acc = e.acc - 1
        local mb = ply:GetBoneMatrix(os[math.random(#os)])
        local p = mb and mb:GetTranslation()
        if p then
            p = p + VectorRand() * 4
            if fumee then
                Bouffee(e.em, p, vCorps + VectorRand() * 8 + HAUT * math.Rand(30, 60), coulS, math.random(70, 115),
                    math.Rand(7, 13) * (0.85 + 0.3 * e.intens), math.Rand(0.28, 0.5), Vector(0, 0, 40))
            end
            if not fumee or math.random() < 0.6 then
                Lueur(e.em, p, vCorps + HAUT * math.Rand(30, 70), coulC, 200, math.Rand(3, 7), math.Rand(0.22, 0.45))
            end
        end
    end
    -- la trainee de l'oeil violet quand il bouge vite (course, bond)
    local po = Point(e, "oeil")
    if not e.yeux.t or t - e.yeux.t > 0.016 then
        table.insert(e.yeux, 1, po)
        if #e.yeux > 9 then e.yeux[#e.yeux] = nil end
        e.yeux.t = t
    end
    -- respiration et coeur (passif : sous le seuil bas, on l'entend)
    if f < Num(cfg.seuil_bas, 0.25) and t >= (e.prochainCoeur or 0) then
        e.prochainCoeur = t + 0.62
        local local_ = ply == (IsValid(C.VuePour) and C.VuePour or LocalPlayer())
        SonSur(ply, "son_coeur", local_ and 70 or 60, 100, local_ and 0.9 or 0.45)
        if local_ then e.pouls = t end
    end
    if t >= e.prochainGrogne then
        e.prochainGrogne = t + math.Rand(8, 14)
        SonSur(ply, "son_grogne", 60, math.random(108, 120), 0.25)
    end
end

hook.Add("Think", "ArkCI_Mutations", function()
    if next(etats) == nil then return end
    local t, dt = CurTime(), FrameTime()
    for ply, e in pairs(etats) do
        if not IsValid(ply) then
            Liberer(ply)
        elseif e.sortie and t - e.sortie > 0.3 then
            actifs[ply] = nil
            Liberer(ply)
        elseif not ply:Alive() or (not ply:GetNWBool(C.NW, false) and not e.sortie and not (e.t0 and t - e.t0 < 1)
            and e.perdu and t - e.perdu > 0.3) then
            actifs[ply] = nil
            Liberer(ply)
        elseif not ply:IsDormant() then
            if ply:GetNWBool(C.NW, false) then e.perdu = nil elseif not e.perdu then e.perdu = t end
            Vivre(ply, e, t, dt)
            if e.bond and t >= e.bond.T0 then
                table.insert(e.trainee, 1, { p = Point(e, "poitrine", 45), t = t })
                if #e.trainee > 14 then e.trainee[#e.trainee] = nil end
            elseif #e.trainee > 0 and t - e.trainee[1].t > 0.25 then
                e.trainee = {}
            end
        end
    end
end)

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- DESSIN 3D (apres les translucides du monde)
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
local cTmp = Color(255, 255, 255)
local function Coul(c, a) cTmp.r, cTmp.g, cTmp.b, cTmp.a = c.r, c.g, c.b, math.Clamp(a, 0, 255) return cTmp end

--- un ruban face a la camera le long d'une liste de points (mat nil : couleur pleine translucide, qui se lit sur la
--- neige comme sur l'herbe ; un additif seul disparait sur fond clair : erreur n° 12 du rework Inuzuka)
local function Ruban(points, mat, coul, largeur, alpha, pointe)
    local n = #points
    if n < 2 then return end
    if mat then render.SetMaterial(mat) else render.SetColorMaterial() end
    render.StartBeam(n)
    for i = 1, n do
        local k = (i - 1) / (n - 1)
        -- pointe : effile aux deux bouts (une griffure), sinon du gros au fin (une trainee)
        local w = pointe and math.sin(math.Clamp(k, 0.02, 0.98) * math.pi) ^ 0.6 or (1 - k * 0.85)
        render.AddBeam(points[i], largeur * w, k, Coul(coul, alpha * (pointe and 1 or (1 - k))))
    end
    render.EndBeam()
end

local function Bezier(a, b, c, t)
    local u = 1 - t
    return a * (u * u) + b * (2 * u * t) + c * (t * t)
end

local pts = {}
local ROUGE_VIF = Color(255, 70, 70)
local ENCRE = Color(18, 4, 8)
local BLANC_CHAUD = Color(255, 225, 215)
local function DessinerMarque(f, k)
    -- (banc g2 : traits de 10 u = « bananes » rouges pleines) griffures FINES de manga : trait d'encre effile, chair
    -- rouge, coeur presque blanc ; tracees en 0,06 s, elles tiennent un instant puis s'amincissent et s'effacent
    local trace = math.Clamp(k * f.vie / 0.06, 0, 1)
    local fond = Lisse((k - 0.35) / 0.65)
    local a = (1 - fond) * 255
    if a <= 1 then return end
    local ep = 1 - 0.5 * fond
    if f.tipe == "morsure" then
        -- deux rangees de crocs qui se referment sur la cible
        local ferme = Lisse(k * f.vie / 0.08)
        for s = -1, 1, 2 do
            for i = 1, 7 do
                local x = (i - 4) / 3
                pts[i] = f.pos + f.dir * (x * 18) + f.cote * (s * (12 - 8 * ferme) * (1 - 0.55 * x * x))
            end
            for i = 8, #pts do pts[i] = nil end
            Ruban(pts, nil, ENCRE, 5 * ep, a * 0.85, true)
            Ruban(pts, nil, ROUGE, 3 * ep, a, true)
            Ruban(pts, nil, BLANC_CHAUD, 1 * ep, a, true)
        end
        return
    end
    for j = -1, 1 do
        local n = 12
        local long = 74 - math.abs(j) * 14
        for i = 1, n do
            local x = (i - 1) / (n - 1) * trace
            local courbe = math.sin(x * math.pi) * 7
            pts[i] = f.pos + f.dir * ((x - 0.5) * long) + f.cote * (j * 8 + courbe)
        end
        for i = n + 1, #pts do pts[i] = nil end
        Ruban(pts, nil, ENCRE, 4.5 * ep, a * 0.85, true)
        Ruban(pts, nil, ROUGE, 2.6 * ep, a, true)
        Ruban(pts, nil, BLANC_CHAUD, 0.9 * ep, a, true)
        Ruban(pts, Mat("chakra_add"), ROUGE, 10, a * 0.35, true)
    end
end

local function DessinerFlux(f, age)
    local e = f.e
    if not e or not etats[e.ply] then return end
    local dest = Point(e, "gueule", 70)
    local de = isvector(f.de) and f.de or (IsValid(f.de) and f.de:WorldSpaceCenter())
    if not de then return end
    local milieu = (de + dest) * 0.5 + HAUT * 26
    -- les gouttes de sang (translucides : elles se lisent sur la neige), avec une petite lueur rouge
    for i = 1, f.n do
        local g = f.graines[i]
        local k = (age - g.d) / (f.duree * g.t)
        if k > 0 and k < 1 then
            local p = Bezier(de, milieu + Vector(g.x, g.y, 0) * 18, dest, Lisse(k))
            local taille = (6 + 6 * f.gros) * (1 - 0.55 * k)
            render.SetMaterial(Mat("goutte"))
            render.DrawSprite(p, taille, taille, Coul(ROUGE, 255))
            render.SetMaterial(Mat("chakra_add"))
            render.DrawSprite(p, taille * 2, taille * 2, Coul(ROUGE, 140))
        end
    end
    -- le filet de sang : un ruban plein, rouge sombre a coeur vif, qui coule de la cible au loup
    if age < f.duree then
        local n = 12
        local flot = age / f.duree
        for i = 1, n do
            local k = (i - 1) / (n - 1)
            pts[i] = Bezier(de, milieu, dest, math.min(k, flot * 1.6)) + VectorRand() * 0.5
        end
        for i = n + 1, #pts do pts[i] = nil end
        local a = 230 * (1 - Lisse((flot - 0.6) / 0.4))
        Ruban(pts, nil, ROUGE_SOMBRE, 5 * f.gros, a, true)
        Ruban(pts, nil, ROUGE_VIF, 1.6 * f.gros, a, true)
    end
end

local function DessinerOnde(f, k)
    local r = f.r1 * (1 - (1 - k) ^ 3)
    -- materiau additif SANS $vertexalpha : le fondu passe par la couleur elle-meme
    local a = 1 - k
    local mat = Mat("slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_impact_onde")
    render.SetMaterial(mat)
    cTmp.r, cTmp.g, cTmp.b, cTmp.a = f.coul.r * a, f.coul.g * a, f.coul.b * a, 255
    render.DrawQuadEasy(f.pos, HAUT, r * 2, r * 2, cTmp, 0)
end

local function DessinerTache(f, k)
    local r = f.r1 * Lisse(k / 0.12)
    local a = 235 * (1 - Lisse((k - 0.6) / 0.4))
    render.SetMaterial(Mat("sol_eclabousse"))
    render.DrawQuadEasy(f.pos, HAUT, r * 2, r * 2, Coul(f.coul, a), f.rot)
end

local function DessinerEclair(f, k)
    local a = 255 * (1 - k)
    local s = f.taille * (0.5 + 0.5 * k)
    render.SetMaterial(Mat("eclat_add"))
    render.DrawSprite(f.pos, s, s, Coul(f.coul, a))
    render.DrawSprite(f.pos, s * 0.4, s * 0.4, Coul(Color(255, 235, 235), a))
end

-- le mur de vent du rugissement : un anneau vertical strie qui s'eloigne
local SEG = 28
local function DessinerMur(f, k)
    local r = f.r1 * (1 - (1 - k) ^ 2.2)
    local a = 190 * (1 - Lisse((k - 0.25) / 0.75))
    if a <= 1 then return end
    render.SetMaterial(Mat("mur_vent"))
    local c = Coul(f.coul, a)
    mesh.Begin(MATERIAL_QUADS, SEG)
    for i = 0, SEG - 1 do
        local a1, a2 = i / SEG * math.pi * 2, (i + 1) / SEG * math.pi * 2
        local p1 = f.pos + Vector(math.cos(a1), math.sin(a1), 0) * r
        local p2 = f.pos + Vector(math.cos(a2), math.sin(a2), 0) * r
        local h = f.haut * (1 - 0.4 * k)
        local u1, u2 = i / SEG * 4 + k * 2, (i + 1) / SEG * 4 + k * 2
        mesh.Position(p1) mesh.TexCoord(0, u1, 1) mesh.Color(c.r, c.g, c.b, c.a) mesh.AdvanceVertex()
        mesh.Position(p2) mesh.TexCoord(0, u2, 1) mesh.Color(c.r, c.g, c.b, c.a) mesh.AdvanceVertex()
        mesh.Position(p2 + HAUT * h) mesh.TexCoord(0, u2, 0) mesh.Color(c.r, c.g, c.b, 0) mesh.AdvanceVertex()
        mesh.Position(p1 + HAUT * h) mesh.TexCoord(0, u1, 0) mesh.Color(c.r, c.g, c.b, 0) mesh.AdvanceVertex()
    end
    mesh.End()
end


-- les griffes de chakra : une lame violette au bout de l'index, du majeur et de l'annulaire de chaque main (le cote
-- loup, sans toucher au corps). Elles suivent les phalanges : la griffe prolonge la derniere phalange et continue la
-- courbure du doigt (04/12, banc m1 : accrochees a l'attache de la main, elles sortaient du dos de la main)
local GRIFFE_COEUR = Color(250, 230, 255)
local DOIGTS = { "1", "2", "3" }
local function OsPos(ply, nom)
    local b = ply:LookupBone(nom)
    if not b or b < 0 then return end
    local m = ply:GetBoneMatrix(b)
    return m and m:GetTranslation()
end
local function DessinerGriffe(base, d, courbe, L, cA, battement, attaque)
    for i = 1, 6 do
        local k = (i - 1) / 5
        pts[i] = base + d * (L * k) + courbe * (L * 0.32 * k * k)
    end
    for i = 7, #pts do pts[i] = nil end
    Ruban(pts, nil, VIOLET_SOMBRE, 1.5, 210 * battement, true)
    Ruban(pts, nil, GRIFFE_COEUR, 0.45, 235, true)
    Ruban(pts, Mat("chakra_add"), cA, 4.5, (100 + 120 * attaque) * battement, true)
end
local function DessinerGriffes(ply, e, t)
    local cA = Teinte(e.rage or 0, cAura, true)
    local battement = 0.85 + 0.15 * math.sin(t * 11)
    local attaque = e.griffeT and (1 - Fenetre(t - e.griffeT, 0.05, 0.45)) or 0
    local L = 8 + 3 * attaque
    for _, cote in ipairs({ "L", "R" }) do
        local pre = "ValveBiped.Bip01_" .. cote .. "_Finger"
        local main = OsPos(ply, "ValveBiped.Bip01_" .. cote .. "_Hand")
        for _, n in ipairs(DOIGTS) do
            local p0, p1, p2 = OsPos(ply, pre .. n), OsPos(ply, pre .. n .. "1"), OsPos(ply, pre .. n .. "2")
            if p1 and p2 then
                local d2 = p2 - p1
                local seg = d2:Length()
                if seg > 0.1 then
                    d2:Mul(1 / seg)
                    -- la courbure du doigt (2e phalange -> 3e) : la griffe la continue vers la paume
                    local courbe = vector_origin
                    if p0 then
                        local d1 = (p1 - p0):GetNormalized()
                        local c = d2 - d1
                        c = c - d2 * c:Dot(d2)
                        if c:LengthSqr() > 0.0004 then courbe = c:GetNormalized() end
                    end
                    DessinerGriffe(p2 + d2 * math.min(seg * 0.9, 1.6), d2, courbe, L, cA, battement, attaque)
                end
            elseif main and n == "2" then
                -- modele sans phalanges : une seule lame dans l'axe de la main
                local id = ply:LookupAttachment("anim_attachment_" .. cote .. "H")
                local a = id and id > 0 and ply:GetAttachment(id)
                if a then
                    local d = (a.Pos - main):GetNormalized()
                    DessinerGriffe(a.Pos + d * 2, d, vector_origin, L, cA, battement, attaque)
                end
            end
        end
    end
end

-- le sceau qui parcourt le corps : pendant l'eveil, une veine de chakra part du sceau (dos) et court jusqu'a chaque main
-- (les griffes s'allument a l'arrivee) et jusqu'a l'oeil gauche (il vire au violet) ; lueur vue a travers les habits
local chemin, morceau = {}, {}
local function CheminVeine(e, ply, V)
    for i = 1, #V do
        local p = V[i] == "oeil" and Point(e, "oeil") or PosOs(ply, V[i])
        if not p then return false end
        chemin[i] = p
    end
    for i = #V + 1, #chemin do chemin[i] = nil end
    chemin[1] = Point(e, "sceau")
    return true
end
local function DessinerVeines(ply, e, t)
    if not e.t0 then return end
    local cfg = Cfg()
    local t1 = e.t0 + Num(cfg.t_marques, 0.45)
    local t2 = e.t0 + Num(cfg.t_rugit, 1.7) - 0.35
    if t < t1 or t > t2 + 0.7 then return end
    local avance = Lisse(math.Clamp((t - t1) / math.max(t2 - t1, 0.05), 0, 1))
    local fondu = 1 - math.Clamp((t - t2) / 0.7, 0, 1)
    local cA = Teinte(e.rage or 0, cAura, true)
    cam.IgnoreZ(true)
    for _, V in ipairs(VEINES) do
        if CheminVeine(e, ply, V) then
            local total = 0
            for i = 2, #chemin do total = total + chemin[i]:Distance(chemin[i - 1]) end
            local but, fait, n = total * avance, 0, 1
            local tete = chemin[1]
            local parcours = { chemin[1] }
            for i = 2, #chemin do
                local L = chemin[i]:Distance(chemin[i - 1])
                if fait + L >= but then
                    tete = LerpVector((but - fait) / math.max(L, 0.01), chemin[i - 1], chemin[i])
                    n = n + 1 parcours[n] = tete
                    break
                end
                fait = fait + L
                n = n + 1 parcours[n] = chemin[i]
                tete = chemin[i]
            end
            -- la tete d'abord : le ruban est large et vif a la tete, fin et pale vers le sceau
            for i = 1, n do morceau[i] = parcours[n - i + 1] end
            for i = n + 1, #morceau do morceau[i] = nil end
            Ruban(morceau, Mat("chakra_add"), cA, 4, 190 * fondu)
            Ruban(morceau, Mat("chakra_add"), GRIFFE_COEUR, 1.1, 200 * fondu)
            if avance < 1 then
                render.SetMaterial(Mat("chakra_add"))
                render.DrawSprite(tete, 10, 10, Coul(cA, 230))
                render.DrawSprite(tete, 3.5, 3.5, Coul(GRIFFE_COEUR, 255))
            end
        end
    end
    cam.IgnoreZ(false)
end

local function DessinerJoueur(ply, e, t)
    if e.sortie or not IsValid(ply) or ply:IsDormant() then return end
    DessinerVeines(ply, e, t)
    local rage = e.rage or 0
    -- l'oeil violet (il rougit avec la vie : passif) : un eclat sur l'oeil, et sa trainee quand il bouge vite
    if not e.t0 or t >= e.t0 + Num(Cfg().t_rugit, 1.7) - 0.35 then
        local cO = Teinte(rage, cOeil, true)
        local po = Point(e, "oeil")
        render.SetMaterial(Mat("chakra_add"))
        local s = 4.5 + 2.5 * e.intens + math.sin(t * 9)
        render.DrawSprite(po, s, s, Coul(cO, 230))
        render.DrawSprite(po, s * 0.3, s * 0.3, Coul(Color(255, 240, 255), 255))
        local v2 = ply:GetVelocity():Length()
        local vite = math.Clamp((v2 - 220) / 380, 0, 1)
        if e.bond and t >= e.bond.T0 then vite = 1 end
        if vite > 0.05 and #e.yeux > 2 then Ruban(e.yeux, Mat("chakra_add"), cO, 3, 230 * vite) end
    end
    -- le sceau « 3 » respire (lueur sur l'epaule)
    if e.marquesI and e.marquesI >= 1 then
        local cA = Teinte(rage, cAura, true)
        local s = 7 + 4 * e.intens * (0.8 + 0.2 * math.sin(t * 5))
        render.SetMaterial(Mat("chakra_add"))
        render.DrawSprite(Point(e, "sceau"), s, s, Coul(cA, 40 + 60 * e.intens))
    end
    if not e.t0 or t >= e.t0 + Num(Cfg().t_rugit, 1.7) - 0.35 then DessinerGriffes(ply, e, t) end
    -- la trainee du bond (rouge et noire)
    if #e.trainee > 2 then
        local liste = {}
        for i, s in ipairs(e.trainee) do liste[i] = s.p end
        Ruban(liste, Mat("trainee"), Color(20, 4, 8), 34, 200)
        Ruban(liste, Mat("chakra_add"), ROUGE, 14, 190)
    end
end

local function Dessiner(prof, ciel)
    if prof or ciel then return end
    local t = CurTime()
    for ply, e in pairs(etats) do
        if IsValid(ply) then DessinerJoueur(ply, e, t) end
    end
    local i = 1
    while i <= #monde do
        local f = monde[i]
        local age = t - f.t0
        if age >= f.vie then
            table.remove(monde, i)
        else
            local k = age / f.vie
            if f.tipe == "griffe" or f.tipe == "morsure" then DessinerMarque(f, k)
            elseif f.tipe == "flux" then DessinerFlux(f, age)
            elseif f.tipe == "onde" then DessinerOnde(f, k)
            elseif f.tipe == "tache" then DessinerTache(f, k)
            elseif f.tipe == "eclair" then DessinerEclair(f, k)
            elseif f.tipe == "mur" then DessinerMur(f, k) end
            i = i + 1
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- L'EVEIL VU DE PRES (effets temporises sur l'horloge du serveur ; les gestes du personnage viennent du serveur)
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
local function TicEveil(ply, e, t)
    local cfg = Cfg()
    local a = t - e.t0
    local rugit = Num(cfg.t_rugit, 1.7)
    local P = ply:GetPos()
    -- a genoux : un cercle d'encre violette s'etend sous lui, une lueur bat sur le sceau
    if not e.fait.cercle then
        e.fait.cercle = true
        Tache(Sol(P), Color(46, 14, 70), 80, Num(cfg.t_eveil, 3) + 1.5)
    end
    if a < rugit then
        e.accEveil = (e.accEveil or 0) + FrameTime() * 26
        local ps = Point(e, "sceau")
        while e.accEveil >= 1 do
            e.accEveil = e.accEveil - 1
            Lueur(e.em, ps + VectorRand() * 5, VectorRand() * 25 + HAUT * 25, VIOLET, 220, math.Rand(3, 7), 0.35)
        end
    end
    -- le rugissement : l'oeil s'allume, l'onde part, la poussiere se souleve
    if a >= rugit - 0.12 and not e.fait.cri then
        e.fait.cri = true
        SonSur(ply, "son_rugissement", 95, 112, 1)
        SonSur(ply, "son_rugissement_2", 88, 96, 0.5)
    end
    if a >= rugit and not e.fait.onde then
        e.fait.onde = true
        local s = Sol(P)
        MurOnde(s, Color(190, 160, 220), 520, 90, 1.1)
        Onde(s, VIOLET, 420, 0.7, 50)
        Eclair(Point(e, "oeil"), VIOLET, 70, 0.3)
        Lumiere(P + HAUT * 50, VIOLET, 300, 0.5)
        for i = 1, 12 do
            local an = math.Rand(0, math.pi * 2)
            local d = Vector(math.cos(an), math.sin(an), 0)
            Bouffee(e.em, s + d * math.Rand(30, 70), d * math.Rand(240, 380) + HAUT * 20, Color(120, 112, 120), 140,
                math.Rand(30, 50), 0.9, Vector(0, 0, 10))
        end
    end
end

hook.Add("Think", "ArkCI_Eveils", function()
    if next(etats) == nil then return end
    local t = CurTime()
    for ply, e in pairs(etats) do
        if IsValid(ply) and e.t0 and e.fait and t - e.t0 < Num(Cfg().t_eveil, 3) + 0.2 then TicEveil(ply, e, t) end
    end
end)

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- CAMERA DU LANCEUR (eveil, prise) — ARK_CINE : part de la camera de jeu et y revient
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
--- la camera ne rentre jamais dans le decor : ramenee devant le premier obstacle entre le sujet et elle
local function Degage(depuis, org)
    local tr = util.TraceHull({ start = depuis, endpos = org, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6),
        mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then return tr.HitPos + tr.HitNormal * 6 end
    return org
end

--- le cote (1 = droite, -1 = gauche) ou l'orbite a le plus de place autour de P (mur, arbre, rocher)
local function CoteLibre(P, F, R, r, h)
    local best, frac = 1, -1
    for _, s in ipairs({ 1, -1 }) do
        local f = 0
        for _, an in ipairs({ 32, 90, 150 }) do
            local a = math.rad(an)
            local org = P + (F * math.cos(a) + R * (s * math.sin(a))) * r + HAUT * h
            f = f + util.TraceHull({ start = P + HAUT * 50, endpos = org, mins = Vector(-6, -6, -6),
                maxs = Vector(6, 6, 6), mask = MASK_SOLID_BRUSHONLY }).Fraction
        end
        if f > frac then best, frac = s, f end
    end
    return best
end

--- le plan : { D, entree, sortie, f(t) -> origine, point vise, champ } (t de 0 a 1)
local function PlanCinema(e, quoi)
    local cfg = Cfg()
    local ply = e.ply
    if quoi == "eveil" then
        local D = Num(cfg.t_eveil, 3) + 0.25
        local rugit = Num(cfg.t_rugit, 1.7) / D
        local Y = e.yaw0 or e.yaw
        local F, R = Angle(0, Y, 0):Forward(), Angle(0, Y, 0):Right()
        R = R * CoteLibre(IsValid(ply) and ply:GetPos() or vector_origin, F, R, 160, 50)
        local tH, hT = 0, 60
        return { D = D, entree = 0.45, sortie = 0.75, f = function(t)
            local P = IsValid(ply) and ply:GetPos() or vector_origin
            -- (04/12) la bete s'accroupit (anims de Nezuko) : hauteurs prises sur la vraie tete, lissees, et plus
            -- sur un personnage debout de 72 u (banc e3 : la camera visait au-dessus de sa tete)
            local now = CurTime()
            local cible = math.Clamp(Point(e, "oeil").z - P.z, 18, 70)
            hT = Lerp(math.Clamp((now - tH) * 5, 0, 1), hT, cible)
            tH = now
            -- orbite : de derriere-droite (150 deg) a devant-droite (32 deg), en descendant ; poussee au rugissement
            local o = Fenetre(t, 0.1, 0.55)
            local an = math.rad(Lerp(o, 150, 32))
            -- poussee vers le visage au rugissement (l'oeil violet)
            local cri = Fenetre(t, rugit - 0.04, rugit + 0.08) * (1 - Fenetre(t, 0.8, 1))
            local r = Lerp(o, 185, 150) - 60 * cri
            local h = Lerp(o, hT + 14, hT * 0.7) + 6 * cri
            local org = Degage(P + HAUT * math.max(hT * 0.7, 20), P + (F * math.cos(an) + R * math.sin(an)) * r + HAUT * h)
            return org, P + HAUT * Lerp(o, hT * 0.6, hT * (0.9 + 0.08 * cri)), 68 - 10 * cri
        end }
    elseif quoi == "prise" then
        local Pr = e.prise
        if not Pr then return end
        local D = Pr.duree + Num(cfg.prise_recul, 0.75) + 0.15
        local P, W = Pr.P, Pr.W
        local d = P - W
        d.z = 0
        if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
        d:Normalize()
        local cote = d:Cross(HAUT)
        cote = cote * CoteLibre(P, d, cote, 160, 50)
        return { D = D, entree = 0.25, sortie = 0.6, f = function(t)
            -- un quart de tour lent autour de la prise, bas ; recule a l'explosion
            local an = math.rad(Lerp(Lisse(t), 120, 50))
            local fin = Fenetre(t, Pr.duree / D - 0.02, Pr.duree / D + 0.12)
            local r = 150 + 55 * fin
            local org = Degage(P + HAUT * 40, P + (d * math.cos(an) + cote * math.sin(an)) * r + HAUT * (46 + 18 * fin))
            return org, (P + W) * 0.5 + HAUT * (26 + 10 * fin), 74 + 4 * fin
        end }
    end
end

JouerCinema = function(e, quoi)
    local p = PlanCinema(e, quoi)
    if not p then return end
    e.cine = { t0 = CurTime(), plan = p }
    if e.ply ~= LocalPlayer() or not cvCamera:GetBool() or not (ARK_CINE and ARK_CINE.Play) then return end
    ARK_CINE.Play({
        duration = p.D, blendIn = p.entree, blendOut = p.sortie,
        shot = function(_, t)
            local o, v, f = p.f(t)
            return o, (v - o):Angle(), f
        end,
    })
end

--- la vue de cinema en cours pour ce loup (le banc la filme : son lanceur est un bot) : origine, point vise, champ,
--- poids du plan (0 = camera de jeu, 1 = plan cadre ; memes fondus qu'ARK_CINE)
function C.VueCinema(ply)
    local e = etats[ply]
    local c = e and e.cine
    if not c then return end
    local P = c.plan
    local dt = CurTime() - c.t0
    if dt < 0 or dt > P.D then return end
    local w = 1
    if dt < P.entree then w = Lisse(dt / P.entree) elseif dt > P.D - P.sortie then w = Lisse((P.D - dt) / P.sortie) end
    local o, v, f = P.f(dt / P.D)
    return o, v, f, w
end

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- ECRAN : ambiance de l'eveil, de la prise, du passif ; titre japonais (lanceur seul)
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
--- le lanceur dont on voit l'ecran : le joueur local, ou (banc) le bot que la camera accompagne
local function Moi()
    if IsValid(C.VuePour) then return C.VuePour end
    return LocalPlayer()
end

local amb = { gris = 0, violet = 0, rouge = 0, bloom = 0, pouls = 0 }
local function Ambiance()
    local t = CurTime()
    local lp = Moi()
    amb.gris, amb.violet, amb.rouge, amb.bloom, amb.pouls = 0, 0, 0, 0, 0
    if not IsValid(lp) then return amb end
    local cfg = Cfg()
    local e = etats[lp]
    if e and e.t0 then
        local a = t - e.t0
        local D = Num(cfg.t_eveil, 3)
        local rugit = Num(cfg.t_rugit, 1.7)
        local k = Fenetre(a, 0.15, 0.6) * (1 - Fenetre(a, D - 0.5, D + 0.2))
        amb.gris = math.max(amb.gris, 0.55 * k)
        amb.violet = math.max(amb.violet, k)
        amb.bloom = math.max(amb.bloom, Fenetre(a, rugit - 0.05, rugit + 0.05) * (1 - Fenetre(a, rugit + 0.1, rugit + 0.9)))
    end
    if e and e.prise then
        local k = Fenetre(t - e.prise.t0, 0, 0.25)
        amb.gris = math.max(amb.gris, 0.35 * k)
        amb.rouge = math.max(amb.rouge, 0.5 * k + 0.5 * (1 - Fenetre(t - (e.prise.dernierTic or 0), 0, 0.2)))
    end
    if e and e.finPrise then
        amb.bloom = math.max(amb.bloom, 1 - Fenetre(t - e.finPrise, 0.05, 0.6))
    end
    if e and e.pouls then
        amb.pouls = 1 - Fenetre(t - e.pouls, 0, 0.45)
    end
    local V = C.victime
    if V then
        if t > V.fin + 0.6 then C.victime = nil
        else amb.rouge = math.max(amb.rouge, 0.8 * Fenetre(t - V.t0, 0, 0.2) * (1 - Fenetre(t, V.fin, V.fin + 0.6))) end
    end
    return amb
end

local cm = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local function EffetEcran()
    if ARK_KIRI_RENDU then return end
    local a = Ambiance()
    if a.bloom > 0.01 then DrawBloom(0.75, 1.1 * a.bloom, 6, 6, 2, 1.0, 0.85, 0.55, 1.0) end
    if a.gris <= 0.01 and a.violet <= 0.01 and a.rouge <= 0.01 then return end
    cm["$pp_colour_colour"] = math.max(1 - a.gris, 0)
    cm["$pp_colour_contrast"] = 1 + 0.12 * a.violet + 0.08 * a.rouge
    cm["$pp_colour_brightness"] = -0.06 * a.violet - 0.04 * a.rouge
    cm["$pp_colour_addr"] = 0.025 * a.violet + 0.05 * a.rouge
    cm["$pp_colour_addb"] = 0.05 * a.violet
    DrawColorModify(cm)
end

-- ── le titre : 無限拘束 (むげんこうそく), « CONTRAINTE INFINIE », a droite, en fondu (comme le Tigre) ─────────────────
local TITRE = { entree = 0.4, tenue = 1.1, sortie = 0.6, kanji = "無限拘束", lecture = "むげんこうそく",
    latin = "CONTRAINTE INFINIE" }
local YUJI = system.IsLinux() and "arkaia_yuji_syuku.ttf" or "Yuji Syuku"
local COLONNES = {
    { "kanji",   168, 60, 222, 196, 9, 3, YUJI, 1.448, true },
    { "lecture", 306, 70,  64,  48, 5, 1, YUJI, 1.448, true },
    { "latin",   414, 40,  52,  48, 5, 1, "Courier New", 1.133, false, 30 },
}
local polices = {}
local function Polices()
    local s = math.min(ScrH() * 0.76 / 1024, 255 / (COLONNES[1][5] * COLONNES[1][9]))
    for _, c in ipairs(COLONNES) do
        local taille = math.Clamp(math.floor(c[5] * c[9] * s), 8, 255)
        local poids = c[8] == "Courier New" and 800 or 500
        surface.CreateFont("ArkCITitre_" .. c[1], { font = c[8], size = taille, weight = poids, antialias = true,
            extended = true })
        surface.CreateFont("ArkCITitre_" .. c[1] .. "_halo", { font = c[8], size = taille, weight = poids,
            antialias = true, extended = true, blursize = math.Clamp(math.floor(14 * s), 2, 80) })
    end
    polices.s = s
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkCI_Polices", Polices)
local cTexte, cLisere, cHalo = Color(14, 10, 18), Color(250, 248, 255), Color(190, 90, 255)
local RONDE = {}
for i = 0, 11 do RONDE[#RONDE + 1] = { math.cos(i * math.pi / 6), math.sin(i * math.pi / 6) } end
local function Car(c, police, x, y, col) draw.SimpleText(c, police, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end

local function DessinerTitre(e, w, h)
    local x = CurTime() - e.t0 - Num(Cfg().t_rugit, 1.7) + 0.05
    local D = TITRE.entree + TITRE.tenue + TITRE.sortie
    if x < 0 or x > D then return end
    local a = Lisse(x / TITRE.entree) * (1 - Lisse((x - TITRE.entree - TITRE.tenue) / TITRE.sortie))
    local s = polices.s
    local ch = 1024 * s
    local x0, y0 = w - ch * 0.5 - w * 0.035, h * 0.5 - ch * 0.5
    cTexte.a, cLisere.a, cHalo.a = 255 * a, 255 * a, 255 * a
    local linux = system.IsLinux()
    for _, c in ipairs(COLONNES) do
        if not (linux and c[10]) then
            local police = "ArkCITitre_" .. c[1]
            local cx, y, pas = x0 + c[2] * s, y0 + c[3] * s, c[4] * s
            local rl, re = c[6] * s, c[7] * s
            for _, car in utf8.codes(TITRE[c[1]]) do
                local ch1 = utf8.char(car)
                if ch1 == " " then
                    y = y + (c[11] or 0) * s
                else
                    local cy = y + pas * 0.5
                    for k = 1, #RONDE, 2 do
                        Car(ch1, police .. "_halo", cx + RONDE[k][1] * rl, cy + RONDE[k][2] * rl, cHalo)
                    end
                    for _, o in ipairs(RONDE) do Car(ch1, police, cx + o[1] * rl, cy + o[2] * rl, cLisere) end
                    for k = 1, #RONDE, 3 do
                        Car(ch1, police, cx + RONDE[k][1] * re, cy + RONDE[k][2] * re, cTexte)
                    end
                    Car(ch1, police, cx, cy, cTexte)
                    y = y + pas
                end
            end
        end
    end
end

local GRAD = { "vgui/gradient-l", "vgui/gradient-r", "gui/gradient_down", "gui/gradient_up" }
local gradMats = {}
local function Vignette(w, h, r, g, b, a)
    if a <= 1 then return end
    local bw, bh = w * 0.3, h * 0.34
    surface.SetDrawColor(r, g, b, a)
    for i, n in ipairs(GRAD) do
        gradMats[i] = gradMats[i] or Material(n)
        surface.SetMaterial(gradMats[i])
        if i == 1 then surface.DrawTexturedRect(0, 0, bw, h)
        elseif i == 2 then surface.DrawTexturedRect(w - bw, 0, bw, h)
        elseif i == 3 then surface.DrawTexturedRect(0, 0, w, bh)
        else surface.DrawTexturedRect(0, h - bh, w, bh) end
    end
end

--- les dessins 2D (vignettes, titre, sortie maintenue) ; le banc l'appelle aussi a la capture (il coupe le HUD)
function C.Dessiner2DCorps()
    local w, h = ScrW(), ScrH()
    local a = Ambiance()
    Vignette(w, h, 30, 6, 52, 200 * a.violet)
    Vignette(w, h, 90, 0, 8, 200 * a.rouge)
    Vignette(w, h, 110, 0, 10, 120 * a.pouls)
    local moi = Moi()
    local em = IsValid(moi) and etats[moi]
    if em and em.t0 then DessinerTitre(em, w, h) end
    local lp = LocalPlayer()
    local e = IsValid(lp) and etats[lp]
    -- maintenir E pour reprendre forme humaine : un petit anneau qui se remplit sous le viseur
    if e and not e.sortie and input.IsKeyDown(input.GetKeyCode(input.LookupBinding("+use") or "e") or KEY_E) then
        e.eDepuis = e.eDepuis or CurTime()
        local k = math.Clamp((CurTime() - e.eDepuis) / Num(Cfg().sortie_maintien, 0.8), 0, 1)
        if k > 0.05 then
            local cx, cy, r = w * 0.5, h * 0.5 + 70, 16
            surface.SetDrawColor(20, 10, 30, 160)
            draw.NoTexture()
            local n = 32
            for i = 0, math.floor(n * k) - 1 do
                local a1, a2 = i / n * math.pi * 2 - math.pi / 2, (i + 1) / n * math.pi * 2 - math.pi / 2
                surface.SetDrawColor(VIOLET.r, VIOLET.g, VIOLET.b, 230)
                surface.DrawLine(cx + math.cos(a1) * r, cy + math.sin(a1) * r, cx + math.cos(a2) * r, cy + math.sin(a2) * r)
                surface.DrawLine(cx + math.cos(a1) * (r - 2), cy + math.sin(a1) * (r - 2), cx + math.cos(a2) * (r - 2), cy + math.sin(a2) * (r - 2))
            end
        end
    elseif e then
        e.eDepuis = nil
    end
end

function C.Dessiner2D()
    if next(etats) == nil and not C.victime then return end
    cam.Start2D()
    C.Dessiner2DCorps()
    cam.End2D()
end

-- ── crochets (poses tant qu'un loup existe) ─────────────────────────────────────────────────────────────────────
local installe = false
Installer = function()
    if installe then return end
    installe = true
    hook.Add("PostDrawTranslucentRenderables", "ArkCI_Dessin", Dessiner)
    hook.Add("RenderScreenspaceEffects", "ArkCI_Ecran", EffetEcran)
    hook.Add("HUDPaint", "ArkCI_2D", C.Dessiner2D)
end
Desinstaller = function()
    if not installe then return end
    installe = false
    hook.Remove("PostDrawTranslucentRenderables", "ArkCI_Dessin")
    hook.Remove("RenderScreenspaceEffects", "ArkCI_Ecran")
    hook.Remove("HUDPaint", "ArkCI_2D")
end
-- un loup apparu par le balayage (sans message d'eveil) installe aussi les crochets ; tout se retire quand plus rien
timer.Create("ArkCI_Crochets", 1, 0, function()
    if next(etats) ~= nil or #monde > 0 or C.victime then Installer() else Desinstaller() end
end)

hook.Add("ShutDown", "ArkCI_Fin", function()
    for ply in pairs(etats) do Liberer(ply) end
end)

