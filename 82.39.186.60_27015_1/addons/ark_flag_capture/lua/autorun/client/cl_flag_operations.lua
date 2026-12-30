-- oink.industries
-- lua source: addons/ark_flag_capture/lua/autorun/client/cl_flag_operations.lua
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
--  OPÉRATIONS DE DRAPEAU — côté joueur
--
--    · la carte de suivi en haut à gauche, dans le verre flouté de la carte
--      des territoires : phase, chrono en anneau, ce qu'il faut faire
--      MAINTENANT selon son rôle, bascule entre les deux villages, et les
--      quatre étapes (préparation, capture, coffre, livraison) ;
--    · les grandes annonces sur la feuille de la cloche du village ;
--    · la carte de récompense à la livraison ;
--    · le repère vers le drapeau pour les participants (par la bonne
--      frontière quand il est sur un autre niveau de la carte) ;
--    · le coffre de guerre : son bandeau (au sol, porté, par qui, temps
--      restant), le repère vers lui, et pour le porteur le chemin vers son
--      trésorier ;
--    · les annonces de fin (opération, livraison) ;
--    · l'état vu de la cloche de guerre, que la carte des territoires
--      (cl_strategy.lua) utilise pour lancer ou contester ;
--    · les panneaux flottants de la cloche, du coffre et du trésorier.
--
--  Les textes sont préparés à la réception : le HUD ne fait que dessiner.
-- ============================================================================

local RNDX = include("rndx.lua")
include("ark_flag_capture/sh_operations.lua")

local O = ARK_FLAGOPS
local PHASE, ETAT, ISSUE, ROLE, COFFRE, FIN_COFFRE = O.PHASE, O.ETAT, O.ISSUE, O.ROLE, O.COFFRE, O.FIN_COFFRE

local function S(v) return math.max(1, math.floor(v * ScrH() / 1080 + 0.5)) end

-- Charte : le verre flouté de la carte des territoires (cl_strategy), pour que
-- tout le système parle la même langue. ark_ui se charge après cet addon :
-- valeurs recopiées, polices ArkUI_* citées par leur nom (résolues au dessin).
local C_VERRE, C_LIGNE = Color(17, 25, 30, 180), Color(232, 238, 246, 28)
local C_TEXT, C_MUTED, C_DIM = Color(232, 238, 246), Color(168, 182, 194), Color(105, 117, 133)
local C_GOLD, C_DANGER, C_SUCCESS, C_WARN = Color(232, 168, 72), Color(226, 84, 84),
    Color(76, 189, 118), Color(246, 145, 96)
local C_BLACK = Color(0, 0, 0)
local C_COFFRE = Color(90, 230, 130)

-- les mêmes couleurs de village que la carte des territoires
local COUL_VILLAGE = { Konoha = Color(231, 121, 105), Kiri = Color(106, 193, 224), Suna = Color(230, 195, 113) }
local function CouleurVillage(v) return COUL_VILLAGE[v] or C_MUTED end

-- deux couleurs de travail : un appel de dessin peut en vouloir deux à la fois
local scratch, scratch2 = Color(0, 0, 0), Color(0, 0, 0)
local function A(col, a)
    scratch.r, scratch.g, scratch.b, scratch.a = col.r, col.g, col.b, (col.a or 255) * a
    return scratch
end
local function A2(col, a)
    scratch2.r, scratch2.g, scratch2.b, scratch2.a = col.r, col.g, col.b, (col.a or 255) * a
    return scratch2
end

local function MonVillage()
    -- mode essai du staff : le village qu'il joue (panneau de diagnostic)
    if O.VillageEssai and CurTime() - (O.DebugRecu or -100) < 3 then return O.VillageEssai end
    local lp = LocalPlayer()
    local c = IsValid(lp) and lp.Ark_CharacterData
    local v = c and c.ark_faction
    if (not v or v == "") and IsValid(lp) then v = lp:GetNWString("CharacterFaction", lp:GetNWString("Ark_Faction", "")) end
    return v or ""
end

--- Coupe un texte à `maxW` pixels (avec « … »). Appelé à la réception, jamais
--- dans le dessin.
local function Couper(txt, police, maxW)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= maxW then return txt end
    while #txt > 1 and surface.GetTextSize(txt .. "…") > maxW do
        txt = string.sub(txt, 1, (utf8.offset(txt, -1) or #txt) - 1)
    end
    return txt .. "…"
end

-- string.upper ignore les accents (« FORêT ») : on les relève à la main.
local MAJ = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["û"] = "Û", ["ù"] = "Ù", ["ü"] = "Ü", ["ç"] = "Ç" }
local function Majuscules(txt)
    txt = string.upper(txt)
    for k, v in pairs(MAJ) do txt = string.gsub(txt, k, v) end
    return txt
end

local function Largeur(txt, police)
    surface.SetFont(police)
    return (surface.GetTextSize(txt))
end

-- ── Les étapes, et ce que chacun doit faire ─────────────────────────────────
-- La carte de suivi dit toujours, en une ligne, ce que le joueur doit faire
-- MAINTENANT selon son rôle : c'est elle qui rend le déroulé compréhensible.
local ETAPES = { "Préparation", "Capture", "Coffre", "Livraison" }
local W_CARTE = 430

-- La position de chaque étape, espacée selon la largeur réelle de son nom ;
-- recalculée seulement quand la taille de l'écran change.
local etapesX, etapesPour = {}, -1
local function EtapesX()
    if etapesPour == ScrH() then return etapesX end
    etapesPour = ScrH()
    local larg, total = {}, 0
    for i = 1, 4 do larg[i] = S(14) + Largeur(ETAPES[i], "ArkUI_Tiny") total = total + larg[i] end
    local ecart = (S(W_CARTE) - S(40) - total) / 3
    local x = 0
    for i = 1, 4 do etapesX[i] = x x = x + larg[i] + ecart end
    return etapesX
end

local function Textes(e)
    local def = e.def ~= "" and e.def or nil
    local defenseur = def or (O.VILLAGES[e.proprio] and e.proprio or nil)
    local moi = MonVillage()
    local att, defe = e.role == ROLE.ATTAQUANT, e.role == ROLE.DEFENSEUR
    e.kicker = "OPÉRATION  ·  " .. Majuscules(e.att)
    e.titre = e.phase == PHASE.PREPARATION and "PRÉPARATION" or "CAPTURE"
    e.etape = e.phase == PHASE.PREPARATION and 1 or 2
    e.colTrait = CouleurVillage(e.att)
    if e.phase == PHASE.PREPARATION then
        if att then e.objectif = "Rejoignez le drapeau"
        elseif defe then e.objectif = "Allez défendre le drapeau"
        elseif moi == e.att then e.objectif = "Votre village prépare une capture"
        elseif O.VILLAGES[moi] and (moi == e.proprio or not O.VILLAGES[e.proprio]) then
            e.objectif = "Contestez à la carte du village"
        else e.objectif = e.att .. " prépare une capture" end
        -- le temps de rejoindre le drapeau, ou de s'entendre avec l'adversaire
        e.etatTxt, e.etatCol = "Négociation possible", C_MUTED
    else
        if att then
            e.objectif = (e.etat == ETAT.ATTAQUE and "Restez dans la zone")
                or (e.etat == ETAT.DEFENSE and "Reprenez la zone !")
                or (e.etat == ETAT.CONTESTE and "Chassez les défenseurs")
                or "Entrez dans la zone"
        elseif defe then
            e.objectif = (e.etat == ETAT.ATTAQUE and "Chassez-les de la zone !")
                or (e.etat == ETAT.DEFENSE and "Tenez la zone")
                or (e.etat == ETAT.CONTESTE and "Ne lâchez pas la zone")
                or "Gardez la zone"
        else
            e.objectif = moi == e.att and "Votre village capture" or (e.att .. " capture le drapeau")
        end
        if e.etat == ETAT.ATTAQUE then e.etatTxt, e.etatCol = "Capture en cours", CouleurVillage(e.att)
        elseif e.etat == ETAT.DEFENSE then e.etatTxt, e.etatCol = "La défense reprend", CouleurVillage(defenseur)
        elseif e.etat == ETAT.CONTESTE then e.etatTxt, e.etatCol = "Zone contestée", C_WARN
        else e.etatTxt, e.etatCol = "Zone vide", C_MUTED end
        e.pct = e.progress .. " %"
    end
    local maxObj = S(W_CARTE) - S(58)
    e.objectif = Couper(e.objectif, "ArkUI_BodyB", maxObj)
    e.drapeau = Couper(Majuscules(e.nom), "ArkUI_Small", S(W_CARTE) - S(130))
    e.drapeauX = Largeur("Drapeau", "ArkUI_Small") + S(10)
    e.gauche = ("%s  %d/%d"):format(e.att, e.nA, e.nAtt)
    e.droite = def and ("%d/%d  %s"):format(e.nD, e.nDef, def) or (defenseur and (defenseur .. " · sans contestation")) or "Sans défense"
    e.colAtt, e.colDef = CouleurVillage(e.att), defenseur and CouleurVillage(defenseur) or C_DIM
end

local function TextesCoffre(c)
    local moi = MonVillage()
    c.kicker = "COFFRE DE GUERRE  ·  " .. Majuscules(c.village)
    c.titre = c.etat == COFFRE.PORTE and "LIVRAISON" or "COFFRE"
    c.etape = c.etat == COFFRE.PORTE and 4 or 3
    if c.moi then
        c.objectif = c.cible and "Livrez-le au trésorier" or "Aucun trésorier posé"
        c.detail = "Vous le portez  ·  E pour le poser"
    elseif c.etat == COFFRE.PORTE then
        c.objectif = c.porteurVillage == moi and ("Escortez " .. c.porteur)
            or ("Interceptez " .. c.porteur .. " !")
        c.detail = "Porté par " .. c.porteur .. " (" .. c.porteurVillage .. ")"
    else
        c.objectif = moi == c.village and "Récupérez le coffre (E)" or "Volez le coffre (E) !"
        c.detail = "Au sol, près du drapeau"
    end
    c.objectif = Couper(c.objectif, "ArkUI_BodyB", S(W_CARTE) - S(58))
    c.detail = Couper(c.detail, "ArkUI_Small", S(W_CARTE) - S(40))
    c.drapeau = Couper(Majuscules(c.nom), "ArkUI_Small", S(W_CARTE) - S(130))
    c.drapeauX = Largeur("Drapeau", "ArkUI_Small") + S(10)
    c.colTrait = CouleurVillage(c.etat == COFFRE.PORTE and c.porteurVillage or c.village)
end

-- ── État de l'opération suivie ──────────────────────────────────────────────
local etat       -- dernier état reçu (nil = rien à suivre)
local etatSortie -- la carte qui s'efface
local banniere   -- repli si la feuille d'annonce manque

net.Receive("ARK_FlagOp_Etat", function()
    local e = etat or {}
    local id = net.ReadUInt(8)
    if etat and etat.flagId ~= id then e = {} end
    local avant = e.phase
    e.flagId = id
    e.nom = net.ReadString()
    e.att = net.ReadString()
    e.def = net.ReadString()
    e.proprio = net.ReadString()
    e.phase = net.ReadUInt(2)
    e.fin = CurTime() + net.ReadUInt(12)
    e.progress = net.ReadUInt(7)
    e.etat = net.ReadUInt(2)
    e.nA = net.ReadUInt(4)
    e.nAtt = net.ReadUInt(4)
    e.nD = net.ReadUInt(4)
    e.nDef = net.ReadUInt(4)
    e.role = net.ReadUInt(2)
    e.pos = net.ReadVector()
    e.recu = CurTime()
    if not e.vu then
        e.vu, e.affiche, e.duree = RealTime(), e.progress, math.max(1, e.fin - CurTime())
        surface.PlaySound("buttons/blip1.wav")
    elseif avant ~= e.phase then
        -- nouvelle phase : la carte flashe, le chrono repart plein
        e.flash, e.duree = RealTime(), math.max(1, e.fin - CurTime())
        surface.PlaySound("buttons/blip1.wav")
    end
    Textes(e)
    etat = e
    etatSortie = nil
end)

--- L'opération que suit le joueur sur le drapeau `nom`, si l'état est frais
--- (le serveur l'envoie au moins chaque seconde). Le HUD 3D du drapeau s'en
--- sert : il montre ainsi l'essai du testeur, que le vrai drapeau ignore.
function O.EtatPour(nom)
    local e = etat
    if e and e.nom == nom and (e.phase or 0) > 0 and CurTime() - (e.recu or 0) < 3 then return e end
    return nil
end

local FIN_TEXTE = {
    [ISSUE.TEMPS] = "Capture échouée : temps écoulé",
    [ISSUE.ELIMINES] = "Capture échouée : escouade éliminée",
    [ISSUE.INCOMPLETE] = "Opération annulée : escouade incomplète",
    [ISSUE.ANNULEE] = "Opération annulée par le staff",
    [ISSUE.RENONCEE] = "Opération abandonnée : le chef a renoncé",
}

local function Annoncer(texte, col, son)
    banniere = { texte = texte, col = col, fin = CurTime() + 6 }
    if son then surface.PlaySound(son) end
end

net.Receive("ARK_FlagOp_Fin", function()
    local id = net.ReadUInt(8)
    local issue = net.ReadUInt(3)
    local nom = net.ReadString()
    local att = net.ReadString()
    if etat and etat.flagId == id then
        etat.sortie = RealTime()
        etatSortie = etat
        etat = nil
    end
    -- l'annonce elle-même arrive par la feuille (ARK_FlagOp_Annonce) ; repli
    -- texte seulement si la feuille n'est pas chargée
    if ARK_ANNONCE and ARK_ANNONCE.Push then return end
    if issue == ISSUE.SUCCES then
        Annoncer(MonVillage() == att and (nom .. " est à nous : ramenez le coffre !") or (nom .. " est tombé aux mains de " .. att),
            MonVillage() == att and C_SUCCESS or C_DANGER, "buttons/bell1.wav")
    else
        Annoncer(FIN_TEXTE[issue] or "Opération terminée", C_MUTED, "buttons/button10.wav")
    end
end)

-- ── Les grandes annonces : la feuille de la cloche du village ───────────────
-- Lancement, contestation, drapeau pris, échec, coffre livré ou perdu : tout le
-- monde l'apprend par la feuille d'annonce du village (ark_faction_bell), en
-- rouge quand la nouvelle est mauvaise pour soi.
local function ContreMoi(vise)
    if vise == "" then return false end
    local m = MonVillage()
    if string.sub(vise, 1, 1) == "*" then return O.VILLAGES[m] == true and m ~= string.sub(vise, 2) end
    return vise == m
end

net.Receive("ARK_FlagOp_Annonce", function()
    local _genre = net.ReadUInt(3)
    local id = net.ReadUInt(8)
    local titre, sous, msg, vise = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadString()
    local contre = ContreMoi(vise)
    if ARK_ANNONCE and ARK_ANNONCE.Push then
        ARK_ANNONCE.Push({ title = titre, subtitle = sous, message = msg, key = "flagop:" .. id, duration = 7,
            theme = contre and ARK_ANNONCE.THEME_ALERTE or ARK_ANNONCE.THEME_PARCHEMIN })
    else
        Annoncer(titre .. "  ·  " .. sous, contre and C_DANGER or C_GOLD, "buttons/bell1.wav")
    end
end)

-- ── Coffre de guerre ────────────────────────────────────────────────────────
local coffres = {}   -- [flagId] = dernier état reçu (périmé au bout de 3 s)

net.Receive("ARK_FlagOp_Coffre", function()
    local id = net.ReadUInt(8)
    local c = coffres[id] or {}
    local avant = c.etat
    c.flagId = id
    c.nom = net.ReadString()
    c.village = net.ReadString()
    c.etat = net.ReadUInt(1)
    c.porteur = net.ReadString()
    c.porteurVillage = net.ReadString()
    c.fin = CurTime() + net.ReadUInt(12)
    c.pos = net.ReadVector()
    c.moi = net.ReadBool()
    c.cible = nil
    if c.moi and net.ReadBool() then c.cible = net.ReadVector() end
    c.recu = CurTime()
    c.rep = c.rep or {}   -- cache du repère (chemin, distance)
    -- SANS SON : chaque ramassage ou dépose bipait chez tous les joueurs des
    -- deux villages, jusqu'en pleine scène RP (reports du 06/10). La carte
    -- flashe, c'est tout.
    if not c.vu then
        c.vu, c.duree = RealTime(), math.max(1, c.fin - CurTime())
    elseif avant ~= c.etat then
        c.flash = RealTime()
    end
    TextesCoffre(c)
    coffres[id] = c
end)

net.Receive("ARK_FlagOp_CoffreFin", function()
    local id = net.ReadUInt(8)
    local issue = net.ReadUInt(2)
    local nom = net.ReadString()
    local livreur = net.ReadString()
    local _village = net.ReadString()
    coffres[id] = nil
    if ARK_ANNONCE and ARK_ANNONCE.Push then return end
    if issue == FIN_COFFRE.LIVRE then
        Annoncer(livreur == MonVillage() and ("Coffre de " .. nom .. " livré au trésorier !") or (livreur .. " a livré le coffre de " .. nom),
            livreur == MonVillage() and C_SUCCESS or C_DANGER)
    elseif issue == FIN_COFFRE.PERDU then
        Annoncer("Le coffre de " .. nom .. " s'est perdu", C_MUTED)
    else
        Annoncer("Coffre de " .. nom .. " retiré par le staff", C_MUTED)
    end
end)

--- Vrai si le joueur local porte un coffre de guerre (panneau du trésorier).
function O.JePorteUnCoffre()
    for _, c in pairs(coffres) do
        if c.moi and CurTime() - c.recu < 3 then return true end
    end
    return false
end

-- ── La récompense, à la livraison ───────────────────────────────────────────
local recompense

net.Receive("ARK_FlagOp_Recompense", function()
    local r = { nom = net.ReadString(), ryos = net.ReadUInt(32), vu = RealTime() }
    r.puces = {}
    if r.ryos > 0 then r.puces[1] = { txt = "+" .. string.Comma(r.ryos, " ") .. " ryos", col = C_GOLD } end
    for _ = 1, net.ReadUInt(4) do
        local objet, qte = net.ReadString(), net.ReadUInt(16)
        local cfg = ArkItemConfig and ArkItemConfig[objet]
        r.puces[#r.puces + 1] = { txt = qte .. " × " .. ((cfg and cfg.name) or objet), col = C_TEXT,
            icone = ArkInventory_GetItemIconMaterial and ArkInventory_GetItemIconMaterial(objet) or nil }
    end
    r.parts = net.ReadUInt(4)
    r.essai = net.ReadBool()
    r.titre = r.essai and "BUTIN DU COFFRE  ·  ESSAI" or "BUTIN DU COFFRE"
    -- tout le coffre est au livreur : il sait pour combien il partage
    r.sous = Majuscules(r.nom) .. (r.parts > 1 and ("  ·  %d PARTS, À PARTAGER"):format(r.parts) or "")
    -- les puces passent à la ligne au-delà de la largeur max ; positions
    -- calculées ici, le dessin ne fait que les lire
    local maxW = math.min(ScrW() - S(80), S(900))
    local rangs, rang, lw = {}, {}, 0
    for _, p in ipairs(r.puces) do
        p.w = Largeur(p.txt, "ArkUI_BodyB") + S(28) + (p.icone and S(30) or 0)
        local ajout = (#rang > 0 and S(10) or 0) + p.w
        if #rang > 0 and lw + ajout > maxW - S(48) then
            rangs[#rangs + 1] = { puces = rang, w = lw }
            rang, lw, ajout = {}, 0, p.w
        end
        rang[#rang + 1] = p
        lw = lw + ajout
    end
    if #rang > 0 then rangs[#rangs + 1] = { puces = rang, w = lw } end
    local wMax = 0
    for i, rg in ipairs(rangs) do
        wMax = math.max(wMax, rg.w)
        local px = -rg.w / 2
        for _, p in ipairs(rg.puces) do
            p.dx, p.dy = px, (i - 1) * S(42)
            px = px + p.w + S(10)
        end
    end
    r.nRangs = math.max(1, #rangs)
    r.w = math.max(S(420), wMax + S(48), Largeur(r.titre, "ArkUI_H1") + S(48), Largeur(r.sous, "ArkUI_Tiny") + S(48))
    r.h = S(128) + (r.nRangs - 1) * S(42)
    recompense = r
    surface.PlaySound("buttons/bell1.wav")
end)

-- ── Dessin ──────────────────────────────────────────────────────────────────
--- « mm:ss », refait une fois par seconde par `cache` (une table par chrono).
local function Chrono(fin, cache)
    local s = math.max(0, math.ceil(fin - CurTime()))
    if s ~= cache.pour then
        cache.pour = s
        cache.txt = string.format("%02d:%02d", math.floor(s / 60), s % 60)
    end
    return cache.txt
end

local function EaseOut(t) local u = 1 - t return 1 - u * u * u end

-- L'anneau du chrono : 48 segments posés une fois, le reste se dessine sans
-- rien allouer.
local SEG = 48
local SEG_C, SEG_S, SEG_D = {}, {}, {}
for i = 0, SEG - 1 do
    local a = -math.pi / 2 + (i + 0.5) / SEG * math.pi * 2
    SEG_C[i], SEG_S[i], SEG_D[i] = math.cos(a), math.sin(a), -math.deg(a) - 90
end

local function Anneau(cx, cy, r, frac, col, a)
    draw.NoTexture()
    local long = 2 * math.pi * r / SEG + 1
    local n = math.floor(math.Clamp(frac, 0, 1) * SEG + 0.5)
    for i = 0, SEG - 1 do
        surface.SetDrawColor(i < n and A(col, a) or A(C_LIGNE, a * 1.6))
        surface.DrawTexturedRectRotated(cx + SEG_C[i] * r, cy + SEG_S[i] * r, long, S(3), SEG_D[i])
    end
end

local function Losange(x, y, t, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated(x, y, t, t, 45)
end

--- La carte de suivi (opération ou coffre). Rend sa hauteur.
local function Carte(d, x, y, alphaSortie)
    local w = S(W_CARTE)
    local avecBarre = d.etape == 2
    local h = avecBarre and S(206) or (d.detail and S(190) or S(172))
    local t = math.Clamp((RealTime() - (d.vu or 0)) / 0.35, 0, 1)
    local a = EaseOut(t) * (alphaSortie or 1)
    if a <= 0.01 then return h end
    x = x - S(26) * (1 - EaseOut(t))

    -- le verre flouté de la carte des territoires
    if a > 0.6 then RNDX.DrawBlur(x, y, w, h, nil, S(16), S(16), S(16), S(16)) end
    RNDX.Draw(S(16), x, y, w, h, A(C_VERRE, a))
    RNDX.DrawOutlined(S(16), x, y, w, h, A(C_LIGNE, a), 1)
    local fl = d.flash and (RealTime() - d.flash) or 9
    if fl < 0.5 then RNDX.DrawOutlined(S(16), x, y, w, h, A(C_GOLD, a * (1 - fl / 0.5)), 2) end
    RNDX.Draw(S(2), x, y + S(20), S(3), h - S(40), A(d.colTrait, a))

    -- en-tête : de quoi il s'agit, la phase, le temps
    draw.SimpleText(d.kicker, "ArkUI_Tiny", x + S(20), y + S(14), A(C_MUTED, a))
    draw.SimpleText(d.titre, "ArkUI_H1", x + S(20), y + S(30), A(C_TEXT, a))
    local cx, cy, r = x + w - S(40), y + S(40), S(19)
    Anneau(cx, cy, r, (d.fin - CurTime()) / (d.duree or 1), d.colTrait, a)
    d.chrono = d.chrono or {}
    draw.SimpleText(Chrono(d.fin, d.chrono), "ArkUI_BodyB", cx - r - S(12), cy, A(C_TEXT, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- le drapeau
    draw.SimpleText("Drapeau", "ArkUI_Small", x + S(20), y + S(68), A(C_MUTED, a))
    draw.SimpleText(d.drapeau, "ArkUI_Small", x + S(20) + (d.drapeauX or S(80)), y + S(68), A(C_GOLD, a))
    RNDX.Draw(0, x + S(20), y + S(94), w - S(40), 1, A(C_LIGNE, a))

    -- ce qu'il faut faire, maintenant
    Losange(x + S(26), y + S(112), S(8), A(C_GOLD, a))
    draw.SimpleText(d.objectif, "ArkUI_BodyB", x + S(40), y + S(112), A(C_TEXT, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local yEtapes
    if avecBarre then
        -- la bascule : l'attaque remplit depuis la gauche, la défense tient le reste
        d.affiche = (d.affiche or d.progress) + (d.progress - (d.affiche or d.progress)) * math.min(1, FrameTime() * 6)
        local bx, by, bw, bh = x + S(20), y + S(134), w - S(40) - S(58), S(10)
        RNDX.Draw(bh / 2, bx, by, bw, bh, A(d.colDef, a * 0.32))
        if d.affiche > 0.5 then RNDX.Draw(bh / 2, bx, by, math.max(bh, bw * d.affiche / 100), bh, A(d.colAtt, a)) end
        if d.etat == ETAT.CONTESTE then
            RNDX.DrawOutlined(bh / 2, bx - 2, by - 2, bw + 4, bh + 4, A(C_WARN, a * (0.5 + 0.5 * math.sin(RealTime() * 6))), 1)
        end
        draw.SimpleText(d.pct or "", "ArkUI_BodyB", x + w - S(20), by + bh / 2, A(C_TEXT, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local ly, mid = by + S(22), x + w / 2
        draw.SimpleText(d.gauche, "ArkUI_Tiny", bx, ly, A(d.colAtt, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(d.etatTxt, "ArkUI_Tiny", mid, ly, A(d.etatCol, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(d.droite, "ArkUI_Tiny", x + w - S(20), ly, A(d.colDef, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        yEtapes = y + S(178)
    else
        if d.detail then draw.SimpleText(d.detail, "ArkUI_Small", x + S(40), y + S(136), A(C_MUTED, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        yEtapes = d.detail and y + S(162) or y + S(144)
    end

    -- les quatre étapes du déroulé
    local pos = EtapesX()
    for i = 1, 4 do
        local ex = x + S(20) + pos[i]
        local col = (i == d.etape and C_GOLD) or (i < d.etape and C_MUTED) or C_DIM
        if i == d.etape then
            RNDX.DrawCircle(ex + S(4), yEtapes + S(4), S(8), A(C_GOLD, a))
        elseif i < d.etape then
            RNDX.DrawCircle(ex + S(4), yEtapes + S(4), S(7), A(C_MUTED, a))
        else
            RNDX.DrawCircleOutlined(ex + S(4), yEtapes + S(4), S(7), A(C_DIM, a), 1)
        end
        draw.SimpleText(ETAPES[i], "ArkUI_Tiny", ex + S(14), yEtapes + S(4), A(col, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return h
end

local function CarteRecompense(r)
    local age = RealTime() - r.vu
    if age > 9 then recompense = nil return end
    local a = EaseOut(math.Clamp(age / 0.35, 0, 1)) * math.Clamp((9 - age) / 0.5, 0, 1)
    local w, h = r.w, r.h
    local x = math.floor(ScrW() / 2 - w / 2)
    local y = math.floor(ScrH() * 0.62 + S(20) * (1 - a))
    if a > 0.6 then RNDX.DrawBlur(x, y, w, h, nil, S(16), S(16), S(16), S(16)) end
    RNDX.Draw(S(16), x, y, w, h, A(C_VERRE, a))
    RNDX.DrawOutlined(S(16), x, y, w, h, A(C_GOLD, a * 0.6), 1)
    draw.SimpleText(r.titre, "ArkUI_H1", x + w / 2, y + S(30), A(C_GOLD, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(r.sous, "ArkUI_Tiny", x + w / 2, y + S(58), A(C_MUTED, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local cx = x + w / 2
    local py0 = y + S(78)
    for i, p in ipairs(r.puces) do
        -- les puces arrivent l'une après l'autre
        local ap = a * EaseOut(math.Clamp((age - 0.15 - i * 0.08) / 0.25, 0, 1))
        local px, py = cx + p.dx, py0 + p.dy
        RNDX.Draw(S(10), px, py, p.w, S(34), A(C_BLACK, ap * 0.35))
        local tx = px + S(14)
        if p.icone then
            surface.SetMaterial(p.icone)
            surface.SetDrawColor(255, 255, 255, 255 * ap)
            surface.DrawTexturedRect(tx, py + S(5), S(24), S(24))
            tx = tx + S(30)
        end
        draw.SimpleText(p.txt, "ArkUI_BodyB", tx, py + S(17), A(p.col, ap), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

-- Un repère vers `pos`, ou vers le passage qui y mène s'il est sur un autre
-- niveau de la carte (même logique que les missions). Le chemin et la
-- distance se recalculent 4 fois par seconde, dans `cache`.
local function Repere(cache, pos, libelle, col)
    local lp = LocalPlayer()
    if not IsValid(lp) or not pos then return end
    local now = RealTime()
    if now >= (cache.distPour or 0) or cache.pourPos ~= pos then
        cache.distPour, cache.pourPos = now + 0.25, pos
        local cible, texte = pos, libelle
        local SEC = ARK_MISSIONS and ARK_MISSIONS.Secteurs
        if SEC and SEC.Prochain then
            local p = SEC.Prochain(lp:GetPos(), pos)
            if p and p.entree then cible, texte = p.entree, "Passage vers " .. libelle end
        end
        local d2 = lp:GetPos():DistToSqr(cible)
        cache.cible = cible
        cache.proche = (cible == pos) and d2 < 300 * 300
        local d = math.sqrt(d2)
        cache.txt = texte .. "  ·  " .. ((ARK_SQUAD_PING and ARK_SQUAD_PING.Distance) and ARK_SQUAD_PING.Distance(d)
            or (math.floor(d * 0.01905) .. " m"))
        cache.w = Largeur(cache.txt, "ArkUI_Small") + S(24)
    end
    if not cache.cible or cache.proche then return end
    local sp = cache.cible:ToScreen()
    if not sp.visible then return end
    Losange(sp.x, sp.y, S(14), col)
    RNDX.Draw(S(8), sp.x - cache.w / 2, sp.y + S(10), cache.w, S(26), A(C_VERRE, 1))
    draw.SimpleText(cache.txt, "ArkUI_Small", sp.x, sp.y + S(23), C_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local repereOp = {}
local function CoffreSuivi()
    local choisi
    for id, c in pairs(coffres) do
        if CurTime() - c.recu > 3 then
            coffres[id] = nil
        elseif c.moi or not choisi then
            choisi = c
        end
    end
    return choisi
end

hook.Add("HUDPaint", "ARK_FlagOps_HUD", function()
    local x, y = S(22), S(22)
    local e = etat
    if e and CurTime() - e.recu > 3 then
        -- état diffusé : sans nouvelle depuis 3 s, il n'est plus sûr
        e.sortie = RealTime()
        etatSortie = e
        etat = nil
        e = nil
    end
    if e then
        y = y + Carte(e, x, y) + S(12)
        if e.role ~= ROLE.VILLAGE then
            Repere(repereOp, e.pos, e.nom, CouleurVillage(e.role == ROLE.ATTAQUANT and e.att or e.def))
        end
    elseif etatSortie then
        local f = (RealTime() - etatSortie.sortie) / 0.3
        if f >= 1 then etatSortie = nil else y = y + Carte(etatSortie, x, y, 1 - f) + S(12) end
    end
    local c = next(coffres) ~= nil and CoffreSuivi()
    if c then
        Carte(c, x, y)
        if c.moi then
            Repere(c.rep, c.cible, "Trésorier", C_GOLD)
        else
            Repere(c.rep, c.pos, "Coffre de guerre", C_COFFRE)
        end
    end
    if recompense then CarteRecompense(recompense) end
    -- mode essai du staff : tout l'état utile pour valider seul
    local dl = O.DebugLignes
    if dl and CurTime() - (O.DebugRecu or -100) < 2 then
        local dx, dy, lh = ScrW() - (O.DebugLargeur or S(560)) - S(22), S(380), S(20)
        local h = (#dl + 1) * lh + S(12)
        RNDX.Draw(S(12), dx, dy, O.DebugLargeur or S(560), h, A(C_VERRE, 1))
        RNDX.DrawOutlined(S(12), dx, dy, O.DebugLargeur or S(560), h, A(C_LIGNE, 1), 1)
        draw.SimpleText(dl[1], "ArkUI_Small", dx + S(12), dy + S(6), C_GOLD)
        for i = 2, #dl do
            draw.SimpleText(dl[i], "ArkUI_Tiny", dx + S(12), dy + S(8) + i * lh - lh / 2, C_TEXT)
        end
    end
    local b = banniere
    if b then
        if CurTime() > b.fin then banniere = nil return end
        local a = math.Clamp((b.fin - CurTime()) / 0.6, 0, 1)
        local by = S(80)
        draw.SimpleText(b.texte, "ArkUI_H1", ScrW() / 2 + 2, by + 2, A(C_BLACK, 0.8 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(b.texte, "ArkUI_H1", ScrW() / 2, by, A2(b.col, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

-- ── Panneaux flottants (carte, coffre, trésorier) ───────────────────────────
-- Tournés vers la caméra (orientation rafraîchie à 10 Hz), sans allocation.
-- Les entités les DEMANDENT pendant leur rendu (O.Panneau) ; ils sont tous
-- dessinés une fois par image après le décor, sans test de profondeur : un
-- mât, un prop ou un PNJ devant ne les cache plus.
-- Polices FIXES (pas mises à l'échelle de l'écran) : le panneau garde la même
-- taille dans le monde quelle que soit la résolution.
surface.CreateFont("ArkFlagOps.PanneauTitre", { font = "Chinese Rocks Rg", size = 74, weight = 500, extended = true, antialias = true })
surface.CreateFont("ArkFlagOps.PanneauSous", { font = "Poppins", size = 36, weight = 700, extended = true, antialias = true })

local PAN_POS, PAN_ANG = Vector(0, 0, 0), Angle(0, 0, 90)
local PAN_FOND = Color(12, 18, 23, 215)
local PAN_TITRE, PAN_SOUS = Color(232, 168, 72), Color(214, 224, 234)
local PAN_LIGNE = Color(232, 238, 246, 30)
local PAN_DEGRADE = Material("vgui/gradient-d")
local panCap, panCapPour = 0, 0

local PAN_MAX = 12
local PAN_FILE = {}
for i = 1, PAN_MAX do PAN_FILE[i] = { ent = false, h = 0, titre = "", sous = "" } end
local panN, panImage = 0, -1

--- Demande le panneau de `ent` pour cette image (une fois par entité).
function O.Panneau(ent, hauteur, titre, sous)
    local f = FrameNumber()
    if f ~= panImage then panImage, panN = f, 0 end
    local s
    for i = 1, panN do
        if PAN_FILE[i].ent == ent then s = PAN_FILE[i] break end
    end
    if not s then
        if panN >= PAN_MAX then return end
        panN = panN + 1
        s = PAN_FILE[panN]
    end
    s.ent, s.h, s.titre, s.sous = ent, hauteur, titre, sous
end

local function Dessiner(ent, hauteur, titre, sous)
    PAN_POS:Set(ent:GetPos())
    PAN_POS.z = PAN_POS.z + hauteur
    surface.SetFont("ArkFlagOps.PanneauTitre")
    local w1 = surface.GetTextSize(titre)
    surface.SetFont("ArkFlagOps.PanneauSous")
    local w2 = surface.GetTextSize(sous)
    local w = math.max(w1, w2) + 90
    -- le panneau est posé AU-DESSUS du point donné (sa base y est), pour ne
    -- jamais entrer dans une tête
    cam.Start3D2D(PAN_POS, PAN_ANG, 0.08)
        surface.SetDrawColor(PAN_FOND)
        surface.DrawRect(-w / 2, -150, w, 150)
        surface.SetMaterial(PAN_DEGRADE)
        surface.SetDrawColor(0, 0, 0, 120)
        surface.DrawTexturedRect(-w / 2, -150, w, 150)
        surface.SetDrawColor(PAN_LIGNE)
        surface.DrawOutlinedRect(-w / 2, -150, w, 150, 2)
        surface.SetDrawColor(PAN_TITRE)
        surface.DrawRect(-w / 2 + 30, -8, w - 60, 5)
        draw.SimpleText(titre, "ArkFlagOps.PanneauTitre", 0, -98, PAN_TITRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sous, "ArkFlagOps.PanneauSous", 0, -42, PAN_SOUS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- Le 3e argument (ciel 3D) seulement : le 2e n'est pas fiable sur notre carte.
hook.Add("PostDrawTranslucentRenderables", "ARK_FlagOps_Panneaux", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or panN == 0 or panImage ~= FrameNumber() then return end
    local now = RealTime()
    if now >= panCapPour then
        panCapPour = now + 0.1
        panCap = EyeAngles().y - 90
    end
    PAN_ANG.y = panCap
    cam.IgnoreZ(true)
    for i = 1, panN do
        local s = PAN_FILE[i]
        if IsValid(s.ent) then Dessiner(s.ent, s.h, s.titre, s.sous) end
    end
    cam.IgnoreZ(false)
    -- dessinés pour cette vue : une seconde vue de la même image les redemande
    panN = 0
end)

-- Le cercle au sol autour de la carte des territoires : il montre où se
-- placer pour l'ouvrir. Posé au sol sous l'objet, sans allocation.
local CER_POS, CER_ANG = Vector(0, 0, 0), Angle(0, 0, 0)
local CER_COUL, CER_COUL2 = Color(240, 244, 250, 170), Color(240, 244, 250, 70)
function O.Cercle(ent)
    CER_POS:Set(ent:GetPos())
    CER_POS.z = CER_POS.z + ent:OBBMins().z + 1
    local r = 30 + math.sin(RealTime() * 2) * 3
    cam.Start3D2D(CER_POS, CER_ANG, 1)
        surface.DrawCircle(0, 0, r, CER_COUL.r, CER_COUL.g, CER_COUL.b, CER_COUL.a)
        surface.DrawCircle(0, 0, r + 8, CER_COUL2.r, CER_COUL2.g, CER_COUL2.b, CER_COUL2.a)
    cam.End3D2D()
end

-- ── La cloche de guerre ─────────────────────────────────────────────────────
-- Frapper la cloche envoie l'état de chaque drapeau vu par le village du
-- joueur (statut, délai, opération en cours) et le jugement de son escouade.
-- La carte des territoires s'ouvre et s'en sert pour proposer LANCER ou
-- CONTESTER. Hors de portée d'une cloche, la carte reste consultable mais les
-- opérations n'y sont pas proposées.
O.Table = nil

net.Receive("ARK_FlagOp_Table", function()
    local ouvrir = net.ReadBool()
    local d = { flags = {}, byId = {}, recu = CurTime() }
    d.village = net.ReadString()
    d.escOk = net.ReadBool()
    d.escMsg = net.ReadString()
    for i = 1, net.ReadUInt(6) do
        local fl = {}
        fl.id = net.ReadUInt(8)
        fl.nom = net.ReadString()
        fl.owner = net.ReadString()
        fl.statut = net.ReadUInt(3)
        fl.reste = net.ReadUInt(16)
        fl.fin = CurTime() + fl.reste
        fl.secteur = net.ReadString()
        fl.capturedAt = net.ReadUInt(32)
        if net.ReadBool() then
            fl.op = {}
            fl.op.att = net.ReadString()
            fl.op.phase = net.ReadUInt(2)
            fl.op.def = net.ReadString()
            fl.op.nAtt = net.ReadUInt(4)
        end
        d.flags[i] = fl
        d.byId[fl.id] = fl
    end
    O.Table = d
    local M = ARK_STRATEGY
    if ouvrir and M and M.OuvrirDepuisCloche then
        M.OuvrirDepuisCloche()
    elseif M and IsValid(M.Frame) and M.Frame.RefreshFlags then
        M.Frame:RefreshFlags()
    end
end)

--- L'état de la cloche est-il encore valable (reçu il y a moins de 30 s) ?
function O.TableFraiche()
    return O.Table ~= nil and CurTime() - O.Table.recu < 30
end

function O.EnvoyerAction(action, flagId)
    net.Start("ARK_FlagOp_Action")
        net.WriteUInt(action, 3)
        net.WriteUInt(flagId, 8)
    net.SendToServer()
end

--- Lancer ou contester, après confirmation.
function O.Confirmer(action, fl)
    if not fl then return end
    local titre, texte, bouton
    if action == O.ACTION.LANCER then
        titre, bouton = "LANCER UNE OPÉRATION", "LANCER"
        texte = ("Lancer la capture de %s ? Votre escouade est figée, la préparation commence et l'adversaire est prévenu."):format(fl.nom)
    else
        titre, bouton = "CONTESTER", "CONTESTER"
        texte = ("Contester la capture de %s ? Votre escouade ne peut pas dépasser %d ninjas."):format(fl.nom, fl.op and fl.op.nAtt or 0)
    end
    local envoyer = function() O.EnvoyerAction(action, fl.id) end
    if ARK_UI and ARK_UI.Confirm then
        ARK_UI.Confirm{ title = titre, text = texte, confirm = bouton, danger = action ~= O.ACTION.LANCER, onConfirm = envoyer }
    else
        Derma_Query(texte, titre, bouton, envoyer, "Annuler")
    end
end

-- E sur le drapeau de son opération, en chef de l'attaque : renoncer, après
-- confirmation (accord trouvé avec l'adversaire, ou retraite).
net.Receive("ARK_FlagOp_Renoncer", function()
    local id, nom = net.ReadUInt(8), net.ReadString()
    local texte = ("Renoncer à la capture de %s ? L'opération s'arrête pour toute l'escouade et le délai commence."):format(nom)
    local envoyer = function() O.EnvoyerAction(O.ACTION.RENONCER, id) end
    if ARK_UI and ARK_UI.Confirm then
        ARK_UI.Confirm{ title = "RENONCER", text = texte, confirm = "RENONCER", danger = true, onConfirm = envoyer }
    else
        Derma_Query(texte, "RENONCER", "RENONCER", envoyer, "Annuler")
    end
end)

-- ── Mode essai du staff : le panneau de diagnostic ──────────────────────────
-- Le serveur l'envoie deux fois par seconde au staff en essai (flag_essai) :
-- village joué, verdict réel de l'escouade, opérations (essai et réelles),
-- délais, coffres, cloches et trésoriers posés. La largeur se calcule à la
-- réception : le HUD ne fait que dessiner.
net.Receive("ARK_FlagOp_Debug", function()
    local v = net.ReadString()
    local n = net.ReadUInt(5)
    local l = {}
    for i = 1, n do l[i] = net.ReadString() end
    O.VillageEssai = v ~= "" and v or nil
    O.DebugLignes = l
    O.DebugRecu = CurTime()
    local w = 0
    surface.SetFont("ArkUI_Small")
    if l[1] then w = surface.GetTextSize(l[1]) end
    surface.SetFont("ArkUI_Tiny")
    for i = 2, n do w = math.max(w, (surface.GetTextSize(l[i]))) end
    O.DebugLargeur = w + S(24)
end)

