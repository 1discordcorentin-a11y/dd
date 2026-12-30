-- oink.industries
-- lua source: addons/ark_boutique/lua/autorun/client/cl_ark_boutique.lua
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

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(255, 255, 255), Color(255, 205, 60), Color(255, 255, 255, 120), Color(0, 0, 0, 150),
    Color(100, 255, 100), Color(255, 100, 100), Color(120, 30, 30, 180), Color(30, 30, 30, 255),
    Color(20, 20, 20, 180) }

if SERVER then return end
include("ark_boutique/cl_boutique_design.lua")

ArkBoutique = ArkBoutique or {}
ArkBoutique.Unlocks = ArkBoutique.Unlocks or {}
ArkBoutique.CachedGems = nil
ArkBoutique.CachedGemsJaunes = nil

-- Bleues (achetees). C'est le solde « de reference » : les prix sont en bleues.
function ArkBoutique.GetGems()
    return ArkBoutique.CachedGems or LocalPlayer():GetNWInt("ark_gems", 0)
end

-- Jaunes (gratuites). Tout coute le double avec elles.
function ArkBoutique.GetGemsJaunes()
    return ArkBoutique.CachedGemsJaunes or LocalPlayer():GetNWInt("ark_gems_jaunes", 0)
end

net.Receive("ArkBoutique_SyncGems", function()
    ArkBoutique.CachedGems = net.ReadUInt(32)
    ArkBoutique.CachedGemsJaunes = net.ReadUInt(32)
end)

net.Receive("ArkBoutique_SendUnlocks", function()
    ArkBoutique.Unlocks = net.ReadTable()
    ArkBoutique.CatalogRevision = (ArkBoutique.CatalogRevision or 0) + 1
end)

net.Receive("ArkBoutique_Close", function()
    if IsValid(ArkBoutique.Frame) then
        ArkBoutique.Frame:Close()
    end
end)

-- LES OBJETS LIES AU PERSONNAGE JOUE. Envoyes par le serveur a la selection du
-- personnage et a chaque achat recupere (sv_boutique_liaison.lua), avec le mode
-- de la regle : `actif` faux en observation, ou le serveur ne refuse rien. Lu
-- par ArkInventoryUtils.EstLieLocal pour griser les memes gestes que le serveur.
ArkBoutique.LiensLocaux = ArkBoutique.LiensLocaux or { actif = false, items = {} }

net.Receive("ArkBoutique_Liens", function()
    local actif = net.ReadBool()
    local n = net.ReadUInt(12)
    local items = {}
    for _ = 1, n do
        local id = net.ReadString()
        if id ~= "" then items[id] = true end
    end
    ArkBoutique.LiensLocaux = { actif = actif, items = items }
end)

ARK_BIGNET.Receive("ArkShop_SendBoutiqueItems", function(items)
    ArkBoutique.CatalogRevision = (ArkBoutique.CatalogRevision or 0) + 1
    -- L'exclusivite gemmes se repose a chaque synchro : un article repasse chez
    -- un PNJ ne doit pas rester grise jusqu'a la deconnexion.
    if ArkItemConfig then
        for _, cfg in pairs(ArkItemConfig) do
            if istable(cfg) and cfg.lieParNature then cfg.lieParNature = nil end
        end
    end
    for _, item in ipairs(items or {}) do
        local id = item.id
        local price = tonumber(item.price) or 0
        local name = item.name
        local skinCount = tonumber(item.skinCount) or 0

        if item.lie and ArkItemConfig and ArkItemConfig[id] then
            ArkItemConfig[id].lieParNature = true
        end

        -- Exclusivite du site, hors boutique en jeu : marquee, jamais rangee
        -- parmi les articles achetables ici.
        if item.hors then continue end

        if ArkItemConfig and ArkItemConfig[id] then
            ArkItemConfig[id].price = price
            if name then ArkItemConfig[id].name = name end
            -- Tous les items envoyes sont boutique par construction (filtre serveur).
            ArkItemConfig[id].boutique = true

            if skinCount > 1 then
                local base = ArkItemConfig[id]
                for skinIdx = 1, skinCount - 1 do
                    local newId = id .. "_s" .. skinIdx
                    if not ArkItemConfig[newId] then
                        ArkItemConfig[newId] = {
                            name        = (name or base.name or id) .. " - Variante " .. skinIdx,
                            description = base.description or "",
                            weight      = base.weight or 1.0,
                            rarity      = base.rarity or "commun",
                            equipable   = base.equipable,
                            stackable   = base.stackable,
                            consommable = base.consommable,
                            model       = base.model,
                            skin        = skinIdx,
                            boutique    = false,
                            stats       = base.stats or {},
                            isV3        = base.isV3,
                            _skinVariant = true,
                        }
                    end
                    -- Refresh des champs volatiles derives de la base a chaque resync
                    -- (avant : create-once -> variante figee si la base changeait de
                    -- nom/model/equipable). or-semantics sur price : ne clobbe jamais un
                    -- prix deja pose. Doit rester DANS la boucle for (skinIdx/newId
                    -- sinon nil -> crash du receiver).
                    local v = ArkItemConfig[newId]
                    v.model     = base.model
                    v.equipable = base.equipable
                    v.name      = (name or base.name or id) .. " - Variante " .. skinIdx
                    v.price     = v.price or base.price
                end
            end
        end
    end
end)

local BOUTIQUE_FAVORITES_FILE = "ark_boutique_favorites.txt"
local BoutiqueFavorites = {}

local function LoadBoutiqueFavorites()
    if not file.Exists(BOUTIQUE_FAVORITES_FILE, "DATA") then
        file.Write(BOUTIQUE_FAVORITES_FILE, "[]")
    end
    local json = file.Read(BOUTIQUE_FAVORITES_FILE, "DATA") or "[]"
    local data = util.JSONToTable(json) or {}
    BoutiqueFavorites = {}
    for _, key in ipairs(data) do
        BoutiqueFavorites[key] = true
    end
end

local function SaveBoutiqueFavorites()
    local list = {}
    for key, fav in pairs(BoutiqueFavorites) do
        if fav then table.insert(list, key) end
    end
    file.Write(BOUTIQUE_FAVORITES_FILE, util.TableToJSON(list, true))
end

hook.Add("InitPostEntity", "ARK_Boutique_LoadFavoritesOnInit", function()
    LoadBoutiqueFavorites()
end)

if IsValid(LocalPlayer()) then
    LoadBoutiqueFavorites()
end

local function RX(x) return x * (ScrW() / 1920) end
local function RY(y) return y * (ScrH() / 1080) end

-- ═══════════════════════════════════════════════════════════════════════════
-- BUDGET DE CREATION DES APERCUS 3D
-- ═══════════════════════════════════════════════════════════════════════════
--
-- Un DModelPanel cree un ClientsideModel, qui charge son .mdl de facon
-- SYNCHRONE : le thread de rendu attend le disque, la memoire monte d'un bloc.
--
-- Les passes de visibilite creaient tous les apercus visibles dans la MEME
-- frame. Sur l'onglet Vetements — des corps entiers, bien plus lourds qu'un
-- masque ou un katana — cela chargeait 15 a 30 modeles d'un coup et faisait
-- CRASHER les clients a l'ouverture de la categorie.
--
-- Ici : une file d'attente drainee a raison de MODELES_PAR_FRAME par frame,
-- plus un plafond dur d'apercus vivants. Le remplissage reste immediat a l'oeil
-- (~60 modeles par seconde) mais AUCUNE frame ne charge plus d'un modele, donc
-- ni pic memoire ni gel — quel que soit le nombre d'articles de la categorie.
--
-- Le plafond protege le cas ou la fenetre de visibilite est enorme (petit
-- ecran, beaucoup de colonnes) : au-dela, les apercus les plus anciennement
-- demandes sont relaches, la grille reste utilisable.

local MODELES_PAR_FRAME = 1

-- Plafond volontairement AU-DESSUS d'une fenetre de grille pleine (~8 par
-- rangee x 4 rangees visibles, plus la marge d'une rangee au-dessus et en
-- dessous). Un plafond trop bas ferait faire du yo-yo aux apercus pendant le
-- defilement : le modele du haut serait relache pour equiper celui du bas, puis
-- rechargé des qu'on remonte — du travail permanent pour rien.
-- Ce n'est PAS lui qui corrige le crash (c'est l'etalement a un modele par
-- frame) : c'est un garde-fou memoire pour les petites configurations.
-- Reglable sans patch si une config manque de memoire.
local cvMaxApercus = CreateClientConVar("ark_boutique_max_previews", "40", true, false,
    "Nombre max d'apercus 3D vivants dans la boutique (garde-fou memoire)", 8, 128)

local function MaxApercus() return cvMaxApercus:GetInt() end

-- FIFO a deux index. Pas de table.remove(t, 1) (O(n)), et surtout PAS de `#`
-- pour la fin : on met les elements consommes a nil, ce qui troue la table, et
-- l'operateur `#` sur une table trouee a un resultat INDEFINI en Lua — la file
-- se serait vidée ou bouclée au hasard.
local FileApercus   = {}
local TeteFile      = 1    -- prochain a consommer
local QueueFile     = 0    -- dernier insere
local ApercusVivants = {}  -- [slot] = ordre de creation
local NbVivants     = 0
local OrdreApercu   = 0

-- Demande un apercu pour ce slot. `creer` et `detruire` sont les fonctions
-- locales du panneau concerne : la file ne connait pas leur contenu.
local function DemanderApercu(slot, creer, detruire)
    if not IsValid(slot) then return end
    if slot._arkApercuVivant or slot._arkApercuEnFile then return end
    slot._arkApercuEnFile = true
    slot._arkCreerApercu   = creer
    slot._arkDetruireApercu = detruire
    QueueFile = QueueFile + 1
    FileApercus[QueueFile] = slot
end

local function RelacherApercu(slot, detruire)
    if not IsValid(slot) then return end
    slot._arkApercuEnFile = nil
    if slot._arkApercuVivant then
        slot._arkApercuVivant = nil
        if ApercusVivants[slot] then
            ApercusVivants[slot] = nil
            NbVivants = NbVivants - 1
        end
    end
    if detruire then detruire(slot) end
end

-- Purge les slots detruits entre-temps et RECOMPTE.
--
-- Indispensable : changer d'onglet ou fermer la boutique detruit les slots sans
-- passer par RelacherApercu, et leurs entrees resteraient comptees comme
-- vivantes. Le compteur derivait alors vers le haut jusqu'a bloquer toute
-- creation — la grille serait restee vide au bout de quelques allers-retours.
-- On recompte plutot que de decrementer, pour ne dependre d'aucun appariement.
local function PurgerApercusMorts()
    local n = 0
    for slot in pairs(ApercusVivants) do
        if IsValid(slot) then
            n = n + 1
        else
            ApercusVivants[slot] = nil
        end
    end
    NbVivants = n
end

-- Relache l'apercu le plus anciennement cree. Sert uniquement a tenir le
-- plafond quand la fenetre visible depasse le maximum configure.
local function RelacherLePlusAncien()
    local vieuxSlot, vieilOrdre
    for slot, ordre in pairs(ApercusVivants) do
        if IsValid(slot) and (not vieilOrdre or ordre < vieilOrdre) then
            vieuxSlot, vieilOrdre = slot, ordre
        end
    end
    if vieuxSlot then RelacherApercu(vieuxSlot, vieuxSlot._arkDetruireApercu) end
end

-- Hook permanent, mais son cout au repos est une comparaison d'entiers :
-- la file est vide 99,9 % du temps (regle du hook permanent a cout nul).
hook.Add("Think", "ArkBoutique_DrainApercus", function()
    if TeteFile > QueueFile then
        -- File drainee : on repart d'une table neuve pour ne pas garder les
        -- trous ni les references aux slots consommes.
        if QueueFile > 0 then FileApercus, TeteFile, QueueFile = {}, 1, 0 end
        return
    end

    local crees = 0
    while crees < MODELES_PAR_FRAME and TeteFile <= QueueFile do
        local slot = FileApercus[TeteFile]
        FileApercus[TeteFile] = nil
        TeteFile = TeteFile + 1

        if IsValid(slot) and slot._arkApercuEnFile then
            slot._arkApercuEnFile = nil

            -- Le slot a pu sortir de l'ecran pendant son attente : on ne charge
            -- pas un modele que plus personne ne regarde.
            if slot._arkApercuVoulu ~= false then
                -- Purge AVANT de juger le plafond : sinon des slots detruits au
                -- changement d'onglet le feraient atteindre a vide.
                if NbVivants >= MaxApercus() then
                    PurgerApercusMorts()
                    if NbVivants >= MaxApercus() then RelacherLePlusAncien() end
                end

                slot._arkCreerApercu(slot)
                slot._arkApercuVivant = true
                OrdreApercu = OrdreApercu + 1
                ApercusVivants[slot] = OrdreApercu
                NbVivants = NbVivants + 1
                crees = crees + 1
            end
        end
    end
end)

-- 08/12 (chargement du jeu) : ces images (20 Mpx) etaient decodees par chaque joueur au chargement, avant meme
-- d'entrer en jeu. Chacune l'est maintenant a son premier dessin, quand la boutique s'ouvre.
local CHEMINS_MATERIALS = {
    Background = { "ark_boutique/ark_background.png", "smooth" },
    CrystalTop = { "ark_boutique/ark_crystal_haut.png", "smooth" },
    CrystalBot = { "ark_boutique/ark_crystal_bas.png", "smooth" },
    MainRect   = { "ark_boutique/ark_rectangle_millieu.png", "smooth" },
    PriceBadge = { "ark_boutique/ark_rectangleprix.png", "smooth" },
    Button     = { "ark_boutique/ark_bouton_v2.png", "smooth" },
    ArrowLeft  = { "ark_boutique/ark_fleche_gauche.png", "smooth" },
    ArrowRight = { "ark_boutique/ark_fleche_droite.png", "smooth" },
    CrateRect  = { "ark_boutique/ark_carre_basdroite.png", "smooth" },
    RerollRect = { "ark_boutique/ark_carre_basgauche.png", "smooth" },
    RightCol   = { "ark_boutique/ark_colonne_droite.png", "smooth" },
    ArrowIcon  = { "ark_boutique/ark_fleche_bas.png", "smooth" },
    VerifyIcon = { "ark_boutique/ark_verifier.png", "smooth" },
    LeaveIcon  = { "ark_boutique/ark_leave.png", "smooth" },

    BgBase        = { "ark_boutiquev2/ark_background_base.png", "smooth" },
    BgCosmetique  = { "ark_boutiquev2/ark_background_cosmetique.png", "smooth" },
    BgInventaire  = { "ark_boutiquev2/ark_background_inventaire.png", "smooth" },
    BgOffres      = { "ark_boutiquev2/ark_background_offres.png", "smooth" },
    BgReroll      = { "ark_boutiquev2/ark_background_reroll.png", "smooth" },
    CardCosmetique = { "ark_boutiquev2/ark_cosmetique.png", "smooth" },
    CardInventaire = { "ark_boutiquev2/ark_inventaire.png", "smooth" },
    Logo           = { "ark_boutiquev2/ark_logo.png", "smooth" },
    CardOffres     = { "ark_boutiquev2/ark_offres.png", "smooth" },
    CardReroll     = { "ark_boutiquev2/ark_reroll.png", "smooth" },

    RerollBg       = { "ark_boutiquev2/ark_reroll/ark_background.png", "smooth noclamp" },
    RerollBgKG     = { "ark_boutiquev2/ark_reroll/ark_back_kg.png", "smooth noclamp" },
    RerollBgPupils = { "ark_boutiquev2/ark_reroll/ark_back_pupils.png", "smooth noclamp" },
    RerollTitle    = { "ark_boutiquev2/ark_reroll/ark_inventaire.png", "smooth noclamp" },
    RerollCardKG   = { "ark_boutiquev2/ark_reroll/ark_kg.png", "smooth noclamp" },
    RerollCardPupil = { "ark_boutiquev2/ark_reroll/ark_pupille.png", "smooth noclamp" },
    RerollGemBg    = { "ark_boutiquev2/ark_reroll/ark_back_gemme.png", "smooth noclamp" },
    RerollGemPlus  = { "ark_boutiquev2/ark_reroll/ark_plus_gemme.png", "smooth noclamp" },
    RerollBack     = { "ark_boutiquev2/ark_reroll/ark_retour.png", "smooth noclamp" },

    CosmeticsBg    = { "ark_boutiquev2/ark_cosmetics/ark_background.png", "smooth noclamp" },
    CosmeticsAnimaux = { "ark_boutiquev2/ark_cosmetics/ark_animaux.png", "smooth noclamp" },
    CosmeticsMasques = { "ark_boutiquev2/ark_cosmetics/ark_masques.png", "smooth noclamp" },
    CosmeticsKatanas = { "ark_boutiquev2/ark_cosmetics/ark_katanas.png", "smooth noclamp" },
    CosmeticsVetement = { "ark_boutiquev2/ark_cosmetics/ark_vetement.png", "smooth noclamp" },
    CosmeticsSlot  = { "ark_boutiquev2/ark_cosmetics/ark_slot.png", "smooth noclamp" },
    CosmeticsBouton = { "ark_boutiquev2/ark_cosmetics/ark_bouton.png", "smooth noclamp" },
    InventaireTitle = { "ark_boutiquev2/ark_iventaire/ark_inventaire.png", "smooth noclamp" },
}
local Materials = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_MATERIALS[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })

local fonts = {
    { name = "ArkBoutiqueTitleBig", size = 48, weight = 1000 },
    { name = "ArkBoutiqueTitle",    size = 32, weight = 1000 },
    { name = "ArkBoutiqueSubtitle", size = 20, weight = 800 },
    { name = "ArkBoutiquePrice",    size = 18, weight = 800 },
    { name = "ArkBoutiqueButton",   size = 18, weight = 800 },
    { name = "ArkBoutiqueSmall",    size = 14, weight = 800 },
    { name = "ArkBoutiqueItem",     size = 16, weight = 600 },
}

for _, f in ipairs(fonts) do
    surface.CreateFont(f.name, {
        font = "Poppins",
        size = RX(f.size),
        weight = f.weight,
        antialias = true,
    })
end

-- Couleurs du bouton d'action (charte ARK_UI). Hoistees : elles etaient
-- construites a CHAQUE frame dans le Paint du bouton.
local BTN_ACT      = Color(196, 138, 54)     -- equiper / recuperer
local BTN_ACT_H    = Color(232, 168, 72)
local BTN_RETIRE   = Color(178, 62, 62)      -- desequiper
local BTN_RETIRE_H = Color(226, 84, 84)
local BTN_ACHAT    = Color(58, 150, 92)      -- acheter
local BTN_ACHAT_H  = Color(76, 189, 118)
local BTN_INDISPO  = Color(64, 52, 52)
local BTN_INDISPO_H= Color(88, 68, 68)
local BTN_ENCRE    = Color(20, 17, 11)       -- texte sur l'or : encre sombre
local BTN_ENCRE_CL = Color(240, 240, 245)    -- texte sur rouge / vert

local function OpenArkBoutique()
    if ArkBoutique.Design and ArkBoutique.Design.Ready() then
        local start = ArkBoutique._openKatanaSkins and "katana" or nil
        ArkBoutique._openKatanaSkins = nil
        return ArkBoutique.Design.Open(start)
    end

    if GetGlobalBool("ArkaiaDB_Maintenance", false) then
        if ARK_ShowLocalNotification then
            ARK_ShowLocalNotification("BOUTIQUE", "Service temporairement indisponible.", "error")
        else
            LocalPlayer():ChatPrint("[BOUTIQUE] Service temporairement indisponible (maintenance).")
        end
        return
    end

    if IsValid(ArkBoutique.Frame) then
        ArkBoutique.Frame:Remove()
        return
    end
    surface.PlaySound("slayn/arkaia/arkaia_x/ui_luckdraw_003.wav")

    net.Start("ArkShop_RequestBoutiqueSync")
    net.SendToServer()

    local frame = vgui.Create("DFrame")
    ArkBoutique.Frame = frame
    frame:SetSize(ScrW(), ScrH())
    frame:Center()
    frame:SetTitle("")
    frame:MakePopup()
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)

    -- CachedGems = snapshot du NWInt serveur (ArkBoutique_SyncGems), jamais invalide.
    -- Une modif de gemmes poussee via NWInt seul (recompense Discord, retrait staff)
    -- restait masquee par le cache. On le vide a la fermeture -> GetGems retombe sur le
    -- NWInt live (autoritaire). Ancre sur frame.OnRemove (ferme via Remove()/ESC) et non
    -- sur ArkBoutique_Close qui ne fire que sur fermeture forcee serveur.
    frame.OnRemove = function()
        ArkBoutique.CachedGems = nil
    end

    if ARK_MENU and ARK_MENU.Set then
        if not ARK_MENU:Set(frame) then
            frame:Remove()
            return
        end
    else

        frame:SetAlpha(0)
        frame:AlphaTo(255, 0.3, 0)
    end

    local function SetupHoverAnim(pnl, liftAmount)
        pnl.hoverLerp = 0
        pnl.IsHovering = function(self)
            return self:IsHovered()
        end
    end

    local function PlayHoverSound(state)
        if state then
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end
    end

    local hoveredCategory = nil
    local bgAlpha = { offres = 0, reroll = 0, cosmetique = 0, inventaire = 0 }

    frame.Paint = function(self, w, h)
        local ft = FrameTime()

        for key, _ in pairs(bgAlpha) do
            bgAlpha[key] = Lerp(ft * 8, bgAlpha[key], hoveredCategory == key and 255 or 0)
        end

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(Materials.BgBase)
        surface.DrawTexturedRect(0, 0, w, h)

        local bgMap = {
            offres     = Materials.BgOffres,
            reroll     = Materials.BgReroll,
            cosmetique = Materials.BgCosmetique,
            inventaire = Materials.BgInventaire,
        }
        for key, mat in pairs(bgMap) do
            if bgAlpha[key] > 1 then
                surface.SetDrawColor(255, 255, 255, bgAlpha[key])
                surface.SetMaterial(mat)
                surface.DrawTexturedRect(0, 0, w, h)
            end
        end

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(Materials.Logo)
        surface.DrawTexturedRect(RX(768), RY(348), RX(384), RY(384))
    end

    local OpenClothingShop
    local OpenMaskShop
    local OpenKatanaShop
    local OpenRerollKGShop = function()
        if ARK_REROLL and ARK_REROLL.OpenUI then
            ARK_REROLL.OpenUI(ArkBoutique.Frame)
        else
            LocalPlayer():ChatPrint("❌ Système de Reroll non chargé.")
        end
    end

    local function OpenRerollSelection()
        local hubPanel = vgui.Create("DPanel", frame)
        hubPanel:SetSize(ScrW(), ScrH())
        hubPanel:MakePopup()
        hubPanel:SetAlpha(0)
        hubPanel:AlphaTo(255, 0.3)

        local rerollHovered = nil
        local rerollBgAlpha = { kg = 0, pupil = 0 }

        hubPanel.Paint = function(self, w, h)
            local ft = FrameTime()

            rerollBgAlpha.kg = Lerp(ft * 8, rerollBgAlpha.kg, rerollHovered == "kg" and 255 or 0)
            rerollBgAlpha.pupil = Lerp(ft * 8, rerollBgAlpha.pupil, rerollHovered == "pupil" and 255 or 0)

            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.RerollBg)
            surface.DrawTexturedRect(0, 0, w, h)

            if rerollBgAlpha.kg > 1 then
                surface.SetDrawColor(255, 255, 255, rerollBgAlpha.kg)
                surface.SetMaterial(Materials.RerollBgKG)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            if rerollBgAlpha.pupil > 1 then
                surface.SetDrawColor(255, 255, 255, rerollBgAlpha.pupil)
                surface.SetMaterial(Materials.RerollBgPupils)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.RerollTitle)
            surface.DrawTexturedRect(RX(776), RY(46), RX(365), RY(97))
        end

        local gemPnl = vgui.Create("DPanel", hubPanel)
        gemPnl:SetSize(RX(240), RY(45))
        gemPnl:SetPos(RX(1552), RY(65))
        gemPnl.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.RerollGemBg)
            surface.DrawTexturedRect(0, 0, w, h)

            local gems = ArkBoutique.GetGems()
            draw.SimpleText(string.Comma(gems), "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.34, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.Comma(ArkBoutique.GetGemsJaunes()) .. " jaunes", "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.72, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local plusBtn = vgui.Create("DButton", hubPanel)
        plusBtn:SetSize(RX(30), RY(30))
        plusBtn:SetPos(RX(1750), RY(71))
        plusBtn:SetText("")
        plusBtn.lerp = 0
        plusBtn.Paint = function(self, w, h)
            self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1.15 or 1)
            local scale = self.lerp
            local sw, sh = w * scale, h * scale
            local ox, oy = (sw - w) / 2, (sh - h) / 2
            surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
            surface.SetMaterial(Materials.RerollGemPlus)
            surface.DrawTexturedRect(-ox, -oy, sw, sh)
        end
        plusBtn.DoClick = function()

            local vipItems = ArkBoutique.Config and ArkBoutique.Config.VIPItems or {}
            if #vipItems > 0 and vipItems[1].link then
                gui.OpenURL(vipItems[1].link)
            end
        end

        local function CreateRerollCard(catKey, mat, pos, size, callback)
            local pnl = vgui.Create("DPanel", hubPanel)
            pnl:SetSize(size.w, size.h)
            pnl:SetPos(pos.x, pos.y)
            SetupHoverAnim(pnl)

            pnl.Paint = function(self, w, h)
                local hovered = self:IsHovered()
                local ft = FrameTime()
                self.hoverLerp = Lerp(ft * 10, self.hoverLerp, hovered and 1 or 0)

                if hovered then
                    rerollHovered = catKey
                elseif rerollHovered == catKey then
                    rerollHovered = nil
                end

                local scale = 1 + 0.03 * self.hoverLerp
                local scaledW = w * scale
                local scaledH = h * scale
                local offX = (scaledW - w) / 2
                local offY = (scaledH - h) / 2

                DisableClipping(true)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(mat)
                surface.DrawTexturedRect(-offX, -offY, scaledW, scaledH)
                DisableClipping(false)
            end

            pnl.OnMousePressed = function(self)
                if callback then
                    LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                    callback()
                end
            end

            pnl.OnCursorEntered = function(self)
                PlayHoverSound(true)
            end

            return pnl
        end

        CreateRerollCard("kg", Materials.RerollCardKG,
            { x = RX(457), y = RY(380) }, { w = RX(452), h = RY(324) },
            function()
                OpenRerollKGShop()
            end
        )

        CreateRerollCard("pupil", Materials.RerollCardPupil,
            { x = RX(1014), y = RY(380) }, { w = RX(452), h = RY(324) },
            function()
                if ARK_REROLL_PUPILS and ARK_REROLL_PUPILS.OpenUI then
                    ARK_REROLL_PUPILS.OpenUI(ArkBoutique.Frame)
                else
                    LocalPlayer():ChatPrint("[REROLL] Système de reroll de pupilles non chargé.")
                end
            end
        )

        local backBtn = vgui.Create("DButton", hubPanel)
        backBtn:SetSize(RX(120), RY(40))
        backBtn:SetPos(RX(43), RY(999))
        backBtn:SetText("")
        backBtn.lerp = 0
        backBtn.Paint = function(self, w, h)
            local hovered = self:IsHovered()
            self.lerp = Lerp(FrameTime() * 10, self.lerp, hovered and 1 or 0)
            local alpha = 150 + 105 * self.lerp

            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(Materials.RerollBack)
            surface.DrawTexturedRect(0, (h - RY(23)) / 2, RX(26), RY(23))

            draw.SimpleText("Retour", "ArkBoutiqueSubtitle", RX(35), h / 2, Color(255, 255, 255, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        backBtn.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            hubPanel:AlphaTo(0, 0.3, 0, function() hubPanel:Remove() end)
        end
    end

    local function OpenCosmeticsSelection()
        local cosPanel = vgui.Create("DPanel", frame)
        cosPanel:SetSize(ScrW(), ScrH())
        cosPanel:MakePopup()
        cosPanel:SetAlpha(0)
        cosPanel:AlphaTo(255, 0.3)

        local selectedItem = nil
        local activeTab = "masque"
        local maskPreview, weaponPreview, animalPreview

        cosPanel.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.CosmeticsBg)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        local gemsPanel = vgui.Create("DPanel", cosPanel)
        gemsPanel:SetSize(RX(240), RY(45))
        gemsPanel:SetPos(RX(1552), RY(65))
        gemsPanel.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.RerollGemBg)
            surface.DrawTexturedRect(0, 0, w, h)
            local gems = ArkBoutique.GetGems()
            draw.SimpleText(string.Comma(gems), "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.34, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.Comma(ArkBoutique.GetGemsJaunes()) .. " jaunes", "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.72, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local gemsPlusBtn = vgui.Create("DButton", cosPanel)
        gemsPlusBtn:SetSize(RX(30), RY(30))
        gemsPlusBtn:SetPos(RX(1750), RY(71))
        gemsPlusBtn:SetText("")
        gemsPlusBtn.lerp = 0
        gemsPlusBtn.Paint = function(self, w, h)
            self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1.15 or 1)
            local scale = self.lerp
            local sw, sh = w * scale, h * scale
            local ox, oy = (sw - w) / 2, (sh - h) / 2
            surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
            surface.SetMaterial(Materials.RerollGemPlus)
            surface.DrawTexturedRect(-ox, -oy, sw, sh)
        end
        gemsPlusBtn.DoClick = function()
            local vipItems = ArkBoutique.Config and ArkBoutique.Config.VIPItems or {}
            if #vipItems > 0 and vipItems[1].link then
                gui.OpenURL(vipItems[1].link)
            end
        end

        local body = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
        body:SetNoDraw(true)

        local head
        local ply = LocalPlayer()
        local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]

        if data and data.body and data.head then
            body:SetModel(data.body)
            head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
            if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)

            -- Coiffure (meme bodygroup « headgear » sur la tete ET le corps)
            -- et teinte de peau : la porte unique s'en charge.
            ARK_HabillerTete(head, body, {
                hairBG = tonumber(data.hairBG) or 0,
                skin   = data.skin,
                owner  = ply,
            })
        else
            head = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)
        end

        local function ApplyHeadVisuals(headEnt, visualData)
            if not IsValid(headEnt) or not visualData then return end

            -- Une seule porte pour habiller la tete : yeux (pupilles speciales
            -- du porteur, puis iris regle), cheveux, bandeau, cicatrices et
            -- teinte de peau tete + corps. Toute nouveaute de la fiche arrive
            -- ici sans avoir a retoucher chaque apercu du depot.
            -- La coiffure reste hors de l'appel : elle est posee a l'ouverture,
            -- et cet apercu rechange le modele du corps a chaque essayage.
            ARK_HabillerTete(headEnt, IsValid(body) and body or nil, {
                subMats = visualData.subMats or {},
                skin    = visualData.skin,
                owner   = ply,
            })

            if visualData.bodygroups then
                for k, v in pairs(visualData.bodygroups) do
                    if isnumber(k) then
                        headEnt:SetBodygroup(k, v)
                    elseif isstring(k) then
                        local id = headEnt:FindBodygroupByName(k)
                        if id and id >= 0 then
                            headEnt:SetBodygroup(id, v)
                        end
                    end
                end
            end
        end

        ApplyHeadVisuals(head, data)

        local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
        if seq and seq > 0 then
            body:ResetSequence(seq)
            body:SetCycle(0)
            body:SetPlaybackRate(1)
        end

        local camDist, camYaw, camPitch = 55, 180, 5
        local dragging, lastX = false, 0

        local renderPanel = vgui.Create("DPanel", cosPanel)
        renderPanel:SetPos(RX(880), RY(120))
        renderPanel:SetSize(RX(550), RY(700))

        renderPanel.OnMousePressed = function(self, mc)
            if mc == MOUSE_LEFT then dragging = true lastX = gui.MouseX() self:MouseCapture(true) end
        end
        renderPanel.OnMouseReleased = function(self, mc)
            dragging = false self:MouseCapture(false)
        end
        renderPanel.Think = function(self)
            if dragging then
                local mx = gui.MouseX()
                camYaw = camYaw - (mx - lastX) * 0.5
                lastX = mx
            end
            if IsValid(body) then body:FrameAdvance(FrameTime()) end
            if IsValid(animalPreview) then animalPreview:FrameAdvance(FrameTime()) end
        end

        renderPanel.Paint = function(self, w, h)

            if IsValid(animalPreview) then
                local mn, mx = animalPreview:GetRenderBounds()
                local center = (mn + mx) * 0.5
                local size = math.max(math.abs(mn.x) + math.abs(mx.x), math.abs(mn.y) + math.abs(mx.y), math.abs(mn.z) + math.abs(mx.z))
                local dist = size * 1.8

                local forward = Angle(0, camYaw, 0):Forward()
                local camPos = center - forward * dist
                camPos.z = camPos.z + size * 0.3

                local x, y = self:LocalToScreen(0, 0)
                cam.Start3D(camPos, (center - camPos):Angle(), 45, x, y, w, h, 5, 4096)
                    render.SuppressEngineLighting(true)
                    render.SetColorModulation(1, 1, 1)
                    render.SetBlend(1)
                    render.SetAmbientLight(0.3, 0.3, 0.3)
                    render.SetModelLighting(BOX_TOP, 1, 1, 1)
                    render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
                    animalPreview:DrawModel()
                    render.SuppressEngineLighting(false)
                cam.End3D()
                return
            end

            if not IsValid(body) then return end

            local targetPos = Vector(0, 0, 48)
            local forward = Angle(0, camYaw, 0):Forward()
            local camPos = targetPos - forward * camDist
            camPos.z = camPos.z + camPitch
            local x, y = self:LocalToScreen(0, 0)

            cam.Start3D(camPos, (targetPos - camPos):Angle(), 45, x, y, w, h, 5, 4096)
                render.SuppressEngineLighting(true)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)
                render.SetAmbientLight(0.3, 0.3, 0.3)
                render.SetModelLighting(BOX_TOP, 1, 1, 1)
                render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
                render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
                render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

                if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(body, LocalPlayer()) end
                body:DrawModel()
                if IsValid(head) then
                    if head.ARK_Flexes then
                        for flexName, weight in pairs(head.ARK_Flexes) do
                            local id = head:GetFlexIDByName(flexName)
                            if id and id >= 0 then head:SetFlexWeight(id, weight) end
                        end
                    end
                    head:DrawModel()
                    if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
                end

                if IsValid(maskPreview) and IsValid(body) then
                    render.SetColorModulation(1, 1, 1)
                    local bone = body:LookupBone("ValveBiped.Bip01_Head1") or body:LookupBone("Head")
                    if bone then
                        local pos, ang = body:GetBonePosition(bone)
                        ang:RotateAroundAxis(ang:Right(), -90)
                        ang:RotateAroundAxis(ang:Up(), 270)
                        pos = pos + ang:Forward() * 3.2 + ang:Up() * 1.5
                        maskPreview:SetPos(pos)
                        maskPreview:SetAngles(ang)
                        maskPreview:DrawModel()
                    end
                end

                if IsValid(weaponPreview) and IsValid(body) then
                    render.SetColorModulation(1, 1, 1)
                    local bone = body:LookupBone("ValveBiped.Bip01_Spine2") or body:LookupBone("Chest") or body:LookupBone("Spine")
                    if bone then
                        local pos, ang = body:GetBonePosition(bone)
                        local SHOP_KATANA_POS = Vector(3, -5, 0)
                        local SHOP_KATANA_ANG = Angle(30, 190, 70)
                        local newPos, newAng = LocalToWorld(SHOP_KATANA_POS, SHOP_KATANA_ANG, pos, ang)
                        weaponPreview:SetPos(newPos)
                        weaponPreview:SetAngles(newAng)
                        weaponPreview:DrawModel()
                    end
                end

                render.SuppressEngineLighting(false)
            cam.End3D()
        end

        local infoLabel = vgui.Create("DLabel", cosPanel)
        infoLabel:SetPos(RX(950), RY(840))
        infoLabel:SetSize(RX(400), RY(40))
        infoLabel:SetFont("ArkBoutiqueTitle")
        infoLabel:SetText("")
        infoLabel:SetContentAlignment(5)

        local buyBtn = vgui.Create("DButton", cosPanel)
        buyBtn:SetPos(RX(1301), RY(859))
        buyBtn:SetSize(RX(299), RY(60))
        buyBtn:SetText("")
        buyBtn:SetVisible(false)

        buyBtn.Paint = function(self, w, h)
            if not selectedItem then return end
            local unlocked = ArkBoutique.Unlocks and ArkBoutique.Unlocks[selectedItem.id]
            local alpha = self:IsHovered() and 255 or 200
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(Materials.CosmeticsBouton)
            surface.DrawTexturedRect(0, 0, w, h)

            local text
            local isKSkin = ARK_IsKatanaCosmetic(selectedItem.id or "")
            if unlocked then
                if isKSkin then
                    local equippedSkin = LocalPlayer():GetNWString("Ark_KatanaSkinID", "")
                    text = (equippedSkin == selectedItem.id) and "Déséquiper" or "Équiper"
                else
                    text = "Récupérer"
                end
            elseif selectedItem.unavailable then
                text = "Non disponible"
            else
                text = selectedItem.equipable ~= "animal" and "Voir sur la boutique web" or ("Acheter (" .. (selectedItem.price or 0) .. " / " .. ARK_GEMS.Prix(selectedItem.price or 0, "jaune") .. " j)")
            end
            draw.SimpleText(text, "ArkBoutiqueSubtitle", w / 2, h / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        buyBtn.DoClick = function()
            if not selectedItem then return end
            if selectedItem.unavailable then return end
            local unlocked = ArkBoutique.Unlocks and ArkBoutique.Unlocks[selectedItem.id]
            if not unlocked and selectedItem.equipable ~= "animal" then
                gui.OpenURL("https://arkaia-community.com/")
                return
            end

            if unlocked then
                local isKSkin = ARK_IsKatanaCosmetic(selectedItem.id or "")
                if isKSkin then
                    local equippedSkin = LocalPlayer():GetNWString("Ark_KatanaSkinID", "")
                    if equippedSkin == selectedItem.id then
                        net.Start("ARK_Katana_UnequipSkin")
                        net.SendToServer()
                    else
                        net.Start("ARK_Katana_EquipSkin")
                            net.WriteString(selectedItem.id)
                        net.SendToServer()
                    end
                else
                    net.Start("ArkBoutique_ClaimItem")
                        net.WriteString(selectedItem.id)
                    net.SendToServer()
                end
                cosPanel:AlphaTo(0, 0.3, 0, function() cosPanel:Remove() end)
            else
                -- Le joueur choisit ses gemmes ; la devise part avec l'achat.
                local id = selectedItem.id
                ARK_GEMS.Demander{
                    titre = "Confirmation d'achat Boutique",
                    texte = "Voulez-vous vraiment débloquer " .. (selectedItem.name or "cet objet") .. " ?",
                    prix = selectedItem.price or 0,
                    onChoix = function(devise)
                        net.Start("ArkBoutique_BuyClothing")
                            net.WriteString(id)
                            ARK_GEMS.EcrireDevise(devise)
                        net.SendToServer()
                        if IsValid(cosPanel) then
                            cosPanel:AlphaTo(0, 0.3, 0, function() cosPanel:Remove() end)
                        end
                    end,
                }
            end
        end

        local gridScroll = vgui.Create("DScrollPanel", cosPanel)
        gridScroll:SetPos(RX(185), RY(184))
        gridScroll:SetSize(RX(720), RY(780))

        local sbar = gridScroll:GetVBar()
        sbar:SetWide(RX(6))
        sbar.Paint = function() end
        sbar.btnUp.Paint = function() end
        sbar.btnDown.Paint = function() end
        sbar.btnGrip.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, _CP[3])
        end

        local grid = vgui.Create("DIconLayout", gridScroll)
        grid:SetSize(RX(710), 0)
        grid:Dock(TOP)
        grid:SetSpaceX(RX(10))
        grid:SetSpaceY(RY(10))

        local function SelectItem(item)
            selectedItem = item

            if IsValid(animalPreview) then animalPreview:Remove() animalPreview = nil end

            if item.equipable == "masque" then
                if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

                if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
                if data and data.body then body:SetModel(data.body) else body:SetModel("models/Humans/Group01/male_07.mdl") end

                if not IsValid(maskPreview) then
                    maskPreview = ClientsideModel(item.model, RENDERGROUP_OPAQUE)
                    maskPreview:SetNoDraw(true)
                else
                    maskPreview:SetModel(item.model)
                end

                ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

            elseif item.equipable == "arme" then
                if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end

                if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
                if data and data.body then body:SetModel(data.body) else body:SetModel("models/Humans/Group01/male_07.mdl") end
                ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                local modelPath = item.backModel or item.model
                if not IsValid(weaponPreview) then
                    weaponPreview = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
                    weaponPreview:SetNoDraw(true)
                else
                    weaponPreview:SetModel(modelPath)
                end

            elseif item.equipable == "animal" or item.equipable == "chapeau" or item.equipable == "sac_a_dos" or item.equipable == "accessoire" then
                if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
                if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

                animalPreview = ClientsideModel(item.model, RENDERGROUP_OPAQUE)
                animalPreview:SetNoDraw(true)
                if item.skin then animalPreview:SetSkin(item.skin) end

                local animSeq = animalPreview:LookupSequence("idle") or animalPreview:LookupSequence("idle_all") or 0
                if animSeq > 0 then
                    animalPreview:ResetSequence(animSeq)
                    animalPreview:SetCycle(0)
                    animalPreview:SetPlaybackRate(1)
                end

            else
                if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
                if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

                if IsValid(body) then

                    for i = 0, 7 do body:SetSubMaterial(i, "") end
                    body:SetModel(item.model)
                end

                if IsValid(head) then
                    head:SetParent(body)
                    head:AddEffects(EF_BONEMERGE)
                    ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                    -- Couleur de PEAU = celle du PERSO (data.skin). JAMAIS item.skin (index SetSkin).
                    local col = ARK_ToVector(data and data.skin)
                    ARK_ApplyBodySkinColor(body, col)
                end
            end

            local isStandalone = (item.equipable == "animal" or item.equipable == "chapeau" or item.equipable == "sac_a_dos" or item.equipable == "accessoire")
            if IsValid(body) and not isStandalone then
                local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
                if seq and seq > 0 then
                    body:ResetSequence(seq)
                    body:SetCycle(0)
                end
            end

            infoLabel:SetText(item.name or "")
            buyBtn:SetVisible(true)
            surface.PlaySound("ui/buttonclick.wav")
        end

        local currentHookName = nil
        local currentVisHookName = nil

        local function PopulateGrid(tabKey)
            activeTab = tabKey
            selectedItem = nil
            buyBtn:SetVisible(false)
            infoLabel:SetText("")

            if IsValid(animalPreview) then animalPreview:Remove() animalPreview = nil end
            if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
            if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

            if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
            if data and data.body then body:SetModel(data.body) else body:SetModel("models/Humans/Group01/male_07.mdl") end
            ApplyHeadVisuals(head, data)
            if IsValid(head) then
                head:SetParent(body)
                head:AddEffects(EF_BONEMERGE)
            end

            if currentHookName then hook.Remove("Think", currentHookName) end
            if currentVisHookName then hook.Remove("Think", currentVisHookName) end
            grid:Clear()

            local items = {}
            for id, itemData in pairs(ArkItemConfig or {}) do
                local include = false

                if tabKey == "animal" then
                    include = (itemData.equipable == "animal")
                elseif tabKey == "accessoire" then
                    include = (itemData.equipable == "chapeau" or itemData.equipable == "sac_a_dos" or itemData.equipable == "accessoire")
                elseif tabKey == "arme" then
                    local isKatanaSkin = ARK_IsKatanaCosmetic(id)
                    include = (itemData.boutique == true and itemData.equipable == "arme") or (itemData.equipable == "arme" and isKatanaSkin)
                    if isKatanaSkin and not itemData.price then itemData.price = 5000 end
                else
                    include = (itemData.boutique == true and itemData.equipable == tabKey)
                end

                if itemData.webCollection then include = itemData.equipable == tabKey and ArkBoutique.Unlocks[id] == true or (tabKey == 'accessoire' and include and ArkBoutique.Unlocks[id] == true) end
                if include then
                    local copy = table.Copy(itemData)
                    copy.id = id
                    table.insert(items, copy)
                end
            end

            table.sort(items, function(a, b)
                local favA = BoutiqueFavorites[a.id] and 1 or 0
                local favB = BoutiqueFavorites[b.id] and 1 or 0
                if favA ~= favB then return favA > favB end
                return (a.name or "") < (b.name or "")
            end)

            local idx = 1
            local total = #items
            local allSlots = {}
            currentHookName = "ArkCosmetics_Load_" .. tostring(CurTime())

            local function CreateModelForSlot(slot)
                if slot._modelCreated then return end
                slot._modelCreated = true
                local item = slot._itemData

                local modelIcon = vgui.Create("DModelPanel", slot)
                modelIcon:SetPos(RX(15), RY(28))
                modelIcon:SetSize(RX(137), RY(105))
                modelIcon:SetModel(item.model or "")
                modelIcon:SetMouseInputEnabled(false)
                slot._modelIcon = modelIcon

                if item.skin and IsValid(modelIcon.Entity) then
                    modelIcon.Entity:SetSkin(item.skin)
                end

                if item.equipable == "masque" or item.equipable == "arme" then
                    function modelIcon:LayoutEntity(ent) return end
                end

                if IsValid(modelIcon.Entity) then
                    local mn, mx = modelIcon.Entity:GetRenderBounds()
                    local size = math.max(
                        math.abs(mn.x) + math.abs(mx.x),
                        math.abs(mn.y) + math.abs(mx.y),
                        math.abs(mn.z) + math.abs(mx.z)
                    )
                    modelIcon:SetFOV(45)
                    modelIcon:SetCamPos(Vector(size, size, size))
                    modelIcon:SetLookAt((mn + mx) * 0.5)
                end
            end

            local function DestroyModelForSlot(slot)
                if not slot._modelCreated then return end
                if IsValid(slot._modelIcon) then slot._modelIcon:Remove() end
                slot._modelIcon = nil
                slot._modelCreated = false
            end

            hook.Add("Think", currentHookName, function()
                if not IsValid(cosPanel) or not IsValid(grid) then
                    hook.Remove("Think", currentHookName)
                    return
                end

                for i = 1, 4 do
                    if idx > total then
                        hook.Remove("Think", currentHookName)
                        return
                    end

                    local item = items[idx]
                    local slot = grid:Add("DButton")
                    slot:SetSize(RX(167), RY(167))
                    slot:SetText("")
                    slot._itemData = item

                    local favStar = vgui.Create("DButton", slot)
                    favStar:SetSize(RX(22), RY(22))
                    favStar:SetPos(RX(4), RY(4))
                    favStar:SetText(BoutiqueFavorites[item.id] and "★" or "☆")
                    favStar:SetFont("ArkBoutiqueSmall")
                    favStar:SetTextColor(Color(255, 215, 0))
                    favStar:SetZPos(10)
                    favStar.Paint = function(self, w, h)
                        draw.RoundedBox(h / 2, 0, 0, w, h, _CP[4])
                    end
                    favStar.DoClick = function(self)
                        local isNowFav = not BoutiqueFavorites[item.id]
                        BoutiqueFavorites[item.id] = isNowFav or nil
                        SaveBoutiqueFavorites()
                        self:SetText(isNowFav and "★" or "☆")
                        surface.PlaySound("ui/buttonclick.wav")
                        -- Etoile deja flippee en place (ligne au-dessus). Pas de rebuild
                        -- complet de la grille au clic favori (teardown + reload + reset
                        -- scroll + perte selection = "pas reactif"). Le re-tri
                        -- favoris-en-tete s'applique au prochain rebuild naturel
                        -- (changement d'onglet / de tri / reouverture).
                    end

                    slot.Paint = function(self, w, h)
                        local alpha = self:IsHovered() and 255 or 220
                        surface.SetDrawColor(255, 255, 255, alpha)
                        surface.SetMaterial(Materials.CosmeticsSlot)
                        surface.DrawTexturedRect(0, 0, w, h)

                        local unlocked = ArkBoutique.Unlocks and ArkBoutique.Unlocks[item.id]
                        if unlocked then
                            surface.SetDrawColor(255, 255, 255, 255)
                            surface.SetMaterial(Materials.VerifyIcon)
                            surface.DrawTexturedRect(w - RX(22), RY(4), RX(18), RY(18))
                        end

                        draw.SimpleText(string.Left(item.name or "", 16), "ArkBoutiqueSmall", w / 2, RY(14), _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                        if unlocked then
                            draw.SimpleText("Possédé", "ArkBoutiqueSmall", w / 2, h - RY(14), _CP[5], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        elseif item.unavailable then
                            draw.SimpleText("Non disponible", "ArkBoutiqueSmall", w / 2, h - RY(14), _CP[6], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        else
                            draw.SimpleText(tostring(item.price or 0), "ArkBoutiquePrice", w / 2, h - RY(14), _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                    end

                    slot.DoClick = function()
                        SelectItem(item)
                    end

                    table.insert(allSlots, slot)
                    idx = idx + 1
                end
            end)

            currentVisHookName = "ArkCosmetics_Visibility_" .. tostring(CurTime())
            local visibilityHookName = currentVisHookName
            local lastCheck = 0

            hook.Add("Think", visibilityHookName, function()
                if not IsValid(cosPanel) or not IsValid(gridScroll) then
                    hook.Remove("Think", visibilityHookName)
                    return
                end

                local now = RealTime()
                if now - lastCheck < 0.15 then return end
                lastCheck = now

                local scrollY = gridScroll:GetVBar():GetScroll()
                local viewH = gridScroll:GetTall()
                local margin = RY(200)

                for _, slot in ipairs(allSlots) do
                    if IsValid(slot) then
                        local _, slotY = slot:GetPos()
                        local slotH = slot:GetTall()
                        local visible = (slotY + slotH > scrollY - margin) and (slotY < scrollY + viewH + margin)

                        -- Passage par la file : la creation est etalee a un
                        -- modele par frame au lieu de tout charger dans cette
                        -- passe (cf. BUDGET DE CREATION DES APERCUS 3D).
                        slot._arkApercuVoulu = visible
                        if visible then
                            DemanderApercu(slot, CreateModelForSlot, DestroyModelForSlot)
                        else
                            RelacherApercu(slot, DestroyModelForSlot)
                        end
                    end
                end
            end)
        end

        local tabDefs = {
            { key = "animal",      mat = Materials.CosmeticsAnimaux,   x = 430,  y = 40, w = 150, h = 61 },
            { key = "accessoire",  mat = nil,                          x = 600,  y = 40, w = 170, h = 61 },
            { key = "masque",      mat = Materials.CosmeticsMasques,   x = 790,  y = 40, w = 155, h = 61 },
            { key = "arme",        mat = Materials.CosmeticsKatanas,   x = 965,  y = 40, w = 140, h = 61 },
            { key = "vetement",    mat = Materials.CosmeticsVetement,  x = 1125, y = 40, w = 190, h = 62 },
        }

        surface.CreateFont("ArkBoutique_TabText", {
            font = "Montserrat",
            size = math.Round(18 * (ScrH() / 1080)),
            weight = 700,
            antialias = true,
        })

        for _, tabDef in ipairs(tabDefs) do

            if tabDef.key == "accessoire" then
                local ply = LocalPlayer()
                local group = string.lower(ply:GetUserGroup() or "user")
                if group ~= "superadmin" and group ~= "fondateur" then
                    continue
                end
            end

            local btn = vgui.Create("DButton", cosPanel)
            btn:SetPos(RX(tabDef.x), RY(tabDef.y))
            btn:SetSize(RX(tabDef.w), RY(tabDef.h))
            btn:SetText("")
            btn.tabKey = tabDef.key

            if tabDef.mat then
                btn.Paint = function(self, w, h)
                    local isActive = (activeTab == self.tabKey)
                    local alpha = isActive and 255 or (self:IsHovered() and 200 or 130)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.SetMaterial(tabDef.mat)
                    surface.DrawTexturedRect(0, 0, w, h)
                end
            else
                btn.Paint = function(self, w, h)
                    local isActive = (activeTab == self.tabKey)
                    local alpha = isActive and 255 or (self:IsHovered() and 200 or 130)
                    local bgAlpha = isActive and 80 or (self:IsHovered() and 50 or 30)
                    draw.RoundedBox(6, 0, 0, w, h, Color(255, 255, 255, bgAlpha))
                    draw.SimpleText("ACCESSOIRES", "ArkBoutique_TabText", w / 2, h / 2, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            btn.DoClick = function(self)
                if activeTab ~= self.tabKey then
                    LocalPlayer():EmitSound("ark_sound/ark_click.wav")
                    PopulateGrid(self.tabKey)
                end
            end

            btn.OnCursorEntered = function(self)
                PlayHoverSound(true)
            end
        end

        local backBtn = vgui.Create("DButton", cosPanel)
        backBtn:SetPos(RX(30), ScrH() - RY(60))
        backBtn:SetSize(RX(50), RY(50))
        backBtn:SetText("")
        backBtn.Paint = function(self, w, h)
            local alpha = self:IsHovered() and 255 or 180
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(Materials.RerollBack)
            surface.DrawTexturedRect(0, 0, w, h)
        end
        backBtn.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            cosPanel:AlphaTo(0, 0.3, 0, function() cosPanel:Remove() end)
        end

        cosPanel.OnRemove = function()
            if currentHookName then hook.Remove("Think", currentHookName) end
            if currentVisHookName then hook.Remove("Think", currentVisHookName) end
            if IsValid(body) then body:Remove() end
            if IsValid(head) then head:Remove() end
            if IsValid(maskPreview) then maskPreview:Remove() end
            if IsValid(weaponPreview) then weaponPreview:Remove() end
            if IsValid(animalPreview) then animalPreview:Remove() end
        end

        if ArkBoutique._openKatanaSkins then
            ArkBoutique._openKatanaSkins = false
            PopulateGrid("arme")
        else
            PopulateGrid("masque")
        end
    end

    local function OpenGenericShop(title, targetType)
        local clothingPanel = vgui.Create("DPanel", frame)
        clothingPanel:SetSize(ScrW(), ScrH())
        clothingPanel:MakePopup()
        clothingPanel:SetAlpha(0)
        clothingPanel:AlphaTo(255, 0.3)

        clothingPanel.Paint = function(self, w, h)

            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            surface.SetDrawColor(0, 0, 0, 200)
            surface.DrawRect(0, 0, w, h)

            draw.SimpleText(title, "ArkBoutiqueTitleBig", w/2, RY(50), _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local gemsPanel = vgui.Create("DPanel", clothingPanel)
        gemsPanel:SetSize(RX(240), RY(45))
        gemsPanel:SetPos(RX(1552), RY(65))
        gemsPanel.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.RerollGemBg)
            surface.DrawTexturedRect(0, 0, w, h)
            local gems = ArkBoutique.GetGems()
            draw.SimpleText(string.Comma(gems), "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.34, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.Comma(ArkBoutique.GetGemsJaunes()) .. " jaunes", "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.72, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local gemsPlusBtn = vgui.Create("DButton", clothingPanel)
        gemsPlusBtn:SetSize(RX(30), RY(30))
        gemsPlusBtn:SetPos(RX(1750), RY(71))
        gemsPlusBtn:SetText("")
        gemsPlusBtn.lerp = 0
        gemsPlusBtn.Paint = function(self, w, h)
            self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1.15 or 1)
            local scale = self.lerp
            local sw, sh = w * scale, h * scale
            local ox, oy = (sw - w) / 2, (sh - h) / 2
            surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
            surface.SetMaterial(Materials.RerollGemPlus)
            surface.DrawTexturedRect(-ox, -oy, sw, sh)
        end
        gemsPlusBtn.DoClick = function()
            local vipItems = ArkBoutique.Config and ArkBoutique.Config.VIPItems or {}
            if #vipItems > 0 and vipItems[1].link then
                gui.OpenURL(vipItems[1].link)
            end
        end

        local closeBtn = vgui.Create("DButton", clothingPanel)
        closeBtn:SetSize(RX(40), RY(40))
        closeBtn:SetPos(ScrW() - RX(60), RY(20))
        closeBtn:SetText("")
        closeBtn.Paint = function(self, w, h)
            local col = self:IsHovered() and Color(255, 50, 50) or Color(200, 200, 200)
            draw.SimpleText("X", "ArkBoutiqueTitle", w/2, h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        closeBtn.DoClick = function()
            clothingPanel:AlphaTo(0, 0.3, 0, function() clothingPanel:Remove() end)
        end

        local gridContainer = vgui.Create("DScrollPanel", clothingPanel)
        gridContainer:SetSize(RX(800), RY(800))
        gridContainer:SetPos(RX(100), RY(150))

        local sbar = gridContainer:GetVBar()
        sbar:SetWide(0)

        local layout = vgui.Create("DIconLayout", gridContainer)
        layout:SetSize(RX(800), RY(800))
        layout:SetSpaceX(RX(10))
        layout:SetSpaceY(RY(10))

        local renderPanel = vgui.Create("DPanel", clothingPanel)
        renderPanel:SetSize(RX(600), RY(800))
        renderPanel:SetPos(RX(1000), RY(150))

        local body = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
        body:SetNoDraw(true)

        local head
        local maskPreview
        local weaponPreview
        local ply = LocalPlayer()
        local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]

        if data and data.body and data.head then
            body:SetModel(data.body)
            head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
            if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)

            -- Coiffure (meme bodygroup « headgear » sur la tete ET le corps)
            -- et teinte de peau : la porte unique s'en charge.
            ARK_HabillerTete(head, body, {
                hairBG = tonumber(data.hairBG) or 0,
                skin   = data.skin,
                owner  = ply,
            })
        else

            head = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)
        end

        local function ApplyHeadVisuals(headEnt, visualData)
            if not IsValid(headEnt) or not visualData then return end

            -- Une seule porte pour habiller la tete : yeux (pupilles speciales
            -- du porteur, puis iris regle), cheveux, bandeau, cicatrices et
            -- teinte de peau tete + corps. Toute nouveaute de la fiche arrive
            -- ici sans avoir a retoucher chaque apercu du depot.
            -- La coiffure reste hors de l'appel : elle est posee a l'ouverture,
            -- et cet apercu rechange le modele du corps a chaque essayage.
            ARK_HabillerTete(headEnt, IsValid(body) and body or nil, {
                subMats = visualData.subMats or {},
                skin    = visualData.skin,
                owner   = ply,
            })

            if visualData.bodygroups then
                for k, v in pairs(visualData.bodygroups) do
                    if isnumber(k) then
                        headEnt:SetBodygroup(k, v)
                    elseif isstring(k) then
                        local id = headEnt:FindBodygroupByName(k)
                        if id and id >= 0 then
                            headEnt:SetBodygroup(id, v)
                        end
                    end
                end
            end
        end

        ApplyHeadVisuals(head, data)

        local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
        if seq and seq > 0 then
            body:ResetSequence(seq)
            body:SetCycle(0)
            body:SetPlaybackRate(1)
        end

        local startYaw = (targetType == "arme") and 0 or 180
        local camDist, camYaw, camPitch = 55, startYaw, 5
        local camTargetOverride = nil
        local dragging, lastX = false, 0

        renderPanel.OnMousePressed = function(self, mc)
            if mc == MOUSE_LEFT then dragging = true lastX = gui.MouseX() self:MouseCapture(true) end
        end
        renderPanel.OnMouseReleased = function(self, mc)
            dragging = false self:MouseCapture(false)
        end
        renderPanel.Think = function(self)
             if dragging then
                local mx = gui.MouseX()
                camYaw = camYaw - (mx - lastX) * 0.5
                lastX = mx
            end
            if IsValid(body) then body:FrameAdvance(FrameTime()) end
        end

        renderPanel.Paint = function(self, w, h)
            if not IsValid(body) then return end

            local targetPos = camTargetOverride or Vector(0, 0, 48)
            local forward = Angle(0, camYaw, 0):Forward()
            local camPos = targetPos - forward * camDist
            camPos.z = camPos.z + camPitch
            local x, y = self:LocalToScreen(0, 0)

            cam.Start3D(camPos, (targetPos - camPos):Angle(), 45, x, y, w, h, 5, 4096)
                render.SuppressEngineLighting(true)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)

                render.SetAmbientLight(0.3, 0.3, 0.3)
                render.SetModelLighting(BOX_TOP, 1, 1, 1)
                render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
                render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
                render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

                if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(body, LocalPlayer()) end
                body:DrawModel()
                if IsValid(head) then
                     if head.ARK_Flexes then
                        for flexName, weight in pairs(head.ARK_Flexes) do
                            local id = head:GetFlexIDByName(flexName)
                            if id and id >= 0 then head:SetFlexWeight(id, weight) end
                        end
                    end
                    head:DrawModel()
                    if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
                end

                if IsValid(maskPreview) and IsValid(body) then

                     render.SetColorModulation(1, 1, 1)

                     local bone = body:LookupBone("ValveBiped.Bip01_Head1") or body:LookupBone("Head")
                     if bone then
                        local pos, ang = body:GetBonePosition(bone)

                        ang:RotateAroundAxis(ang:Right(), -90)
                        ang:RotateAroundAxis(ang:Up(), 270)

                        pos = pos + ang:Forward() * 3.2 + ang:Up() * 1.5

                        maskPreview:SetPos(pos)
                        maskPreview:SetAngles(ang)
                        maskPreview:DrawModel()
                     else

                        local pos = body:GetPos()
                        pos.z = pos.z + 64

                        maskPreview:SetPos(pos)
                        maskPreview:SetAngles(body:GetAngles())
                        maskPreview:DrawModel()
                     end
                end

                if IsValid(weaponPreview) and IsValid(body) then
                     render.SetColorModulation(1, 1, 1)
                     local bone = body:LookupBone("ValveBiped.Bip01_Spine2") or body:LookupBone("Chest") or body:LookupBone("Spine")
                     if bone then
                        local pos, ang = body:GetBonePosition(bone)

                        local SHOP_KATANA_POS = Vector(3, -5, 0)
                        local SHOP_KATANA_ANG = Angle(30, 190, 70)

                        local newPos, newAng = LocalToWorld(SHOP_KATANA_POS, SHOP_KATANA_ANG, pos, ang)

                        weaponPreview:SetPos(newPos)
                        weaponPreview:SetAngles(newAng)
                        weaponPreview:DrawModel()
                     end
                end

                render.SuppressEngineLighting(false)
            cam.End3D()
        end

        clothingPanel.OnRemove = function()
             ArkBoutique.RefreshGrid = nil
             if currentHookName then hook.Remove("Think", currentHookName) end
             if currentVisHookName2 then hook.Remove("Think", currentVisHookName2) end
             if IsValid(body) then body:Remove() end
             if IsValid(head) then head:Remove() end
             if IsValid(maskPreview) then maskPreview:Remove() end
             if IsValid(weaponPreview) then weaponPreview:Remove() end
        end
        local infoLabel = vgui.Create("DLabel", clothingPanel)
         infoLabel:SetPos(RX(1000), RY(850))
        infoLabel:SetSize(RX(600), RY(100))
        infoLabel:SetFont("ArkBoutiqueTitle")
        infoLabel:SetText("Sélectionnez une tenue")
        infoLabel:SetContentAlignment(5)

        local buyBtn = vgui.Create("DButton", clothingPanel)
        buyBtn:SetSize(RX(300), RY(60))
        buyBtn:SetPos(RX(1150), RY(950))
        buyBtn:SetText("")
        buyBtn:SetVisible(false)

        buyBtn.Paint = function(self, w, h)
            if not selectedItem then return end

            local unlocked = ArkBoutique.Unlocks and ArkBoutique.Unlocks[selectedItem.id]

            local hover = self:IsHovered()
            local col
            local text
            local isKSkin = ARK_IsKatanaCosmetic(selectedItem.id or "")

            local ink = BTN_ENCRE_CL

            if unlocked then
                 if isKSkin then
                     local equippedSkin = LocalPlayer():GetNWString("Ark_KatanaSkinID", "")
                     if equippedSkin == selectedItem.id then
                         col = hover and BTN_RETIRE_H or BTN_RETIRE
                         text = "Déséquiper"
                     else
                         col = hover and BTN_ACT_H or BTN_ACT
                         ink = BTN_ENCRE
                         text = "Équiper"
                     end
                 else
                     col = hover and BTN_ACT_H or BTN_ACT
                     ink = BTN_ENCRE
                     text = "Récupérer"
                 end
            elseif selectedItem.unavailable then
                 col = hover and BTN_INDISPO_H or BTN_INDISPO
                 text = "Non disponible"
            else
                 col = hover and BTN_ACHAT_H or BTN_ACHAT
                 text = selectedItem.equipable ~= "animal" and "Voir sur la boutique web" or ("Acheter (" .. selectedItem.price .. " / " .. ARK_GEMS.Prix(selectedItem.price, "jaune") .. " j)")
            end

            draw.RoundedBox(8, 0, 0, w, h, col)
            draw.SimpleText(text, "ArkBoutiqueTitle", w/2, h/2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        buyBtn.DoClick = function()
            if not selectedItem then return end
            if selectedItem.unavailable then return end

            local unlocked = ArkBoutique.Unlocks and ArkBoutique.Unlocks[selectedItem.id]
            if not unlocked and selectedItem.equipable ~= "animal" then
                gui.OpenURL("https://arkaia-community.com/")
                return
            end

            if unlocked then
                 local isKSkin = ARK_IsKatanaCosmetic(selectedItem.id or "")
                 if isKSkin then
                     local equippedSkin = LocalPlayer():GetNWString("Ark_KatanaSkinID", "")
                     if equippedSkin == selectedItem.id then
                         net.Start("ARK_Katana_UnequipSkin")
                         net.SendToServer()
                     else
                         net.Start("ARK_Katana_EquipSkin")
                             net.WriteString(selectedItem.id)
                         net.SendToServer()
                     end
                 else
                     net.Start("ArkBoutique_ClaimItem")
                         net.WriteString(selectedItem.id)
                     net.SendToServer()
                 end
                 clothingPanel:AlphaTo(0, 0.3, 0, function() clothingPanel:Remove() end)
            else

                 -- Le joueur choisit ses gemmes ; la devise part avec l'achat.
                 local id = selectedItem.id
                 ARK_GEMS.Demander{
                    titre = "Confirmation d'achat Boutique",
                    texte = "Voulez-vous vraiment débloquer " .. (selectedItem.name or "cet objet") .. " ?",
                    prix = selectedItem.price or 0,
                    onChoix = function(devise)
                        net.Start("ArkBoutique_BuyClothing")
                            net.WriteString(id)
                            ARK_GEMS.EcrireDevise(devise)
                        net.SendToServer()

                        if IsValid(clothingPanel) then
                            clothingPanel:AlphaTo(0, 0.3, 0, function() clothingPanel:Remove() end)
                        end
                    end,
                 }
            end
        end

        local sortBtn = vgui.Create("DButton", clothingPanel)
        sortBtn:SetPos(RX(100), RY(110))
        sortBtn:SetSize(RX(220), RY(35))
        sortBtn:SetText("Trier par : Nom (A-Z)")
        sortBtn:SetFont("ArkBoutiqueSmall")
        sortBtn:SetTextColor(Color(255, 255, 255))

        sortBtn.Paint = function(self, w, h)
            local col = self:IsHovered() and Color(50, 50, 50, 255) or Color(30, 30, 30, 255)
            draw.RoundedBox(8, 0, 0, w, h, col)

            draw.NoTexture()
            surface.SetDrawColor(255, 255, 255, 150)
            local triSize = 5
            local triX, triY = w - 20, h/2
            surface.DrawPoly({
                { x = triX - triSize, y = triY - triSize/2 },
                { x = triX + triSize, y = triY - triSize/2 },
                { x = triX, y = triY + triSize/2 }
            })
        end

        local loadingLabel = vgui.Create("DLabel", clothingPanel)
        loadingLabel:SetPos(RX(340), RY(110))
        loadingLabel:SetSize(RX(300), RY(35))
        loadingLabel:SetFont("ArkBoutiqueSmall")
        loadingLabel:SetText("")
        loadingLabel:SetColor(Color(200, 200, 200))
        loadingLabel:SetContentAlignment(4)

        local currentHookName = nil
        local currentVisHookName2 = nil
        local allGenericSlots = {}

        local function CreateModelForGenericSlot(slot)
            if slot._modelCreated then return end
            slot._modelCreated = true
            local item = slot._itemData

            local modelIcon = vgui.Create("DModelPanel", slot)
            modelIcon:SetSize(slot:GetWide(), slot:GetTall())
            modelIcon:SetModel(item.model or "")
            modelIcon:SetMouseInputEnabled(false)
            slot._modelIcon = modelIcon

            if item.equipable == "masque" or item.equipable == "arme" then
                function modelIcon:LayoutEntity(ent) return end
            end

            if IsValid(modelIcon.Entity) then
                local mn, mx = modelIcon.Entity:GetRenderBounds()
                local size = 0
                size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                modelIcon:SetFOV(45)
                modelIcon:SetCamPos(Vector(size, size, size))
                modelIcon:SetLookAt((mn + mx) * 0.5)
            end
        end

        local function DestroyModelForGenericSlot(slot)
            if not slot._modelCreated then return end
            if IsValid(slot._modelIcon) then slot._modelIcon:Remove() end
            slot._modelIcon = nil
            slot._modelCreated = false
        end

        local function RefreshGrid(sortMode)

            ArkBoutique.RefreshGrid = RefreshGrid

            if currentHookName then hook.Remove("Think", currentHookName) end
            if currentVisHookName2 then hook.Remove("Think", currentVisHookName2) end
            allGenericSlots = {}

            layout:Clear()

            local clothingItems = {}
            for id, data in pairs(ArkItemConfig or {}) do

                local isKatanaSkin = (targetType == "arme" and ARK_IsKatanaCosmetic(id))
                if isKatanaSkin then
                     data.price = data.price or 5000
                end

                if (data.webCollection and ArkBoutique.Unlocks[id] == true or (not data.webCollection and (data.boutique == true or isKatanaSkin))) and data.equipable == targetType then
                    data.id = id
                    table.insert(clothingItems, data)
                end
            end

            table.sort(clothingItems, function(a, b)
                local favA = BoutiqueFavorites[a.id] and 1 or 0
                local favB = BoutiqueFavorites[b.id] and 1 or 0

                if favA ~= favB then
                    return favA > favB
                end

                if sortMode == "price_asc" then
                    return (a.price or 0) < (b.price or 0)
                elseif sortMode == "price_desc" then
                    return (a.price or 0) > (b.price or 0)
                else
                    return (a.name or "") < (b.name or "")
                end
            end)

            local itemsPerTick = 2
            local currentIndex = 1
            local totalItems = #clothingItems

            if IsValid(loadingLabel) then
                loadingLabel:SetText("Chargement... 0%")
                loadingLabel:SetVisible(true)
            end

            currentHookName = "ArkBoutique_LoadItems_" .. tostring(CurTime())

            hook.Add("Think", currentHookName, function()
                if not IsValid(clothingPanel) or not IsValid(layout) then
                    hook.Remove("Think", currentHookName)
                    return
                end

                for i = 1, itemsPerTick do
                    if currentIndex > totalItems then
                        if IsValid(loadingLabel) then loadingLabel:SetVisible(false) end
                        hook.Remove("Think", currentHookName)
                        return
                    end

                    local item = clothingItems[currentIndex]
                    local pnl = layout:Add("DButton")
                    pnl:SetSize(RX(190), RY(190))
                    pnl:SetText("")

                    local favStar = vgui.Create("DButton", pnl)
                    favStar:SetSize(RX(24), RY(24))
                    favStar:SetPos(RX(5), RY(5))
                    favStar:SetText(BoutiqueFavorites[item.id] and "★" or "☆")
                    favStar:SetFont("ArkBoutiqueSubtitle")
                    favStar:SetTextColor(Color(255, 215, 0))
                    favStar:SetZPos(10)
                    favStar.Paint = function(self, w, h)
                        draw.RoundedBox(h/2, 0, 0, w, h, _CP[4])
                    end

                    favStar.DoClick = function(self)
                        local isNowFav = not BoutiqueFavorites[item.id]
                        BoutiqueFavorites[item.id] = isNowFav or nil
                        SaveBoutiqueFavorites()
                        self:SetText(isNowFav and "★" or "☆")
                        surface.PlaySound("ui/buttonclick.wav")
                        -- Etoile deja flippee en place. Pas de RefreshGrid complet au
                        -- clic favori (teardown + reload + reset scroll). Le re-tri
                        -- favoris-en-tete s'applique au prochain rebuild naturel.
                    end

                    pnl._itemData = item

                    pnl.Paint = function(self, w, h)
                        local col = self:IsHovered() and Color(60, 60, 60, 200) or Color(40, 40, 40, 200)

                        local unlocked = ArkBoutique.Unlocks and ArkBoutique.Unlocks[item.id]
                        if unlocked then
                             col = self:IsHovered() and Color(60, 80, 100, 200) or Color(40, 60, 80, 200)
                        end

                        draw.RoundedBox(4, 0, 0, w, h, col)

                        if unlocked then

                            surface.SetDrawColor(255, 255, 255, 255)
                            surface.SetMaterial(Materials.VerifyIcon)
                            surface.DrawTexturedRect(w - 30, 5, 25, 25)
                        elseif item.unavailable then
                            draw.RoundedBox(4, 5, 5, w-10, 25, _CP[7])
                            draw.SimpleText("Non disponible", "ArkBoutiqueSmall", w/2, 17, _CP[6], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        else
                            draw.RoundedBox(4, 5, 5, w-10, 25, _CP[4])
                            draw.SimpleText(item.price, "ArkBoutiquePrice", w/2, 17, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end

                        draw.RoundedBox(4, 5, h-30, w-10, 25, _CP[4])
                        draw.SimpleText(string.Left(item.name or "", 18), "ArkBoutiqueSmall", w/2, h-17, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end

                    pnl.DoClick = function()
                        selectedItem = item

                        if item.equipable == "masque" then
                            if IsValid(weaponPreview) then weaponPreview:Remove() end

                            if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
                            if data and data.body then
                                body:SetModel(data.body)
                            else
                                body:SetModel("models/Humans/Group01/male_07.mdl")
                            end

                            if not IsValid(maskPreview) then
                                maskPreview = ClientsideModel(item.model, RENDERGROUP_OPAQUE)
                                maskPreview:SetNoDraw(true)
                            else
                                maskPreview:SetModel(item.model)
                            end

                            ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                            camTargetOverride = nil
                            camDist = 55
                            camPitch = 5

                        elseif item.equipable == "arme" then
                            if IsValid(maskPreview) then maskPreview:Remove() end

                            if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
                            if data and data.body then
                                body:SetModel(data.body)
                            else
                                body:SetModel("models/Humans/Group01/male_07.mdl")
                            end
                            ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                            local modelPath = item.backModel or item.model
                            if not IsValid(weaponPreview) then
                                weaponPreview = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
                                weaponPreview:SetNoDraw(true)
                            else
                                weaponPreview:SetModel(modelPath)
                            end

                            camTargetOverride = nil
                            camDist = 55
                            camPitch = 5

                        else

                            if IsValid(maskPreview) then maskPreview:Remove() end
                            if IsValid(weaponPreview) then weaponPreview:Remove() end

                            if IsValid(body) then
                                for i = 0, 7 do body:SetSubMaterial(i, "") end
                                body:SetModel(item.model)
                            end

                            if item.equipable == "animal" then

                                if IsValid(head) then head:SetNoDraw(true) end

                                timer.Simple(0, function()
                                    if not IsValid(body) then return end
                                    local mn, mx = body:GetRenderBounds()
                                    local center = (mn + mx) * 0.5
                                    local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)
                                    camTargetOverride = center
                                    camDist = math.max(size * 1.5, 20)
                                    camPitch = 0
                                end)
                            else

                                if IsValid(head) then
                                    head:SetNoDraw(false)
                                    head:SetParent(body)
                                    head:AddEffects(EF_BONEMERGE)
                                    ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                                    -- Couleur de PEAU = celle du PERSO (data.skin), pas item.skin (index).
                                    local col = ARK_ToVector(data and data.skin)
                                    ARK_ApplyBodySkinColor(body, col)
                                end

                                camTargetOverride = nil
                                camDist = 55
                                camPitch = 5
                            end
                        end

                        if IsValid(body) then
                            local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
                            if seq and seq > 0 then
                                body:ResetSequence(seq)
                                body:SetCycle(0)
                            end
                        end

                        infoLabel:SetText(item.name or "")
                        buyBtn:SetVisible(true)
                        surface.PlaySound("ui/buttonclick.wav")
                    end

                    table.insert(allGenericSlots, pnl)
                    currentIndex = currentIndex + 1
                end

                local pct = math.Round((currentIndex / totalItems) * 100)
                if IsValid(loadingLabel) then
                    loadingLabel:SetText("Chargement... " .. pct .. "%")
                end
            end)

            currentVisHookName2 = "ArkBoutique_Visibility_" .. tostring(CurTime())
            local lastCheck2 = 0

            hook.Add("Think", currentVisHookName2, function()
                if not IsValid(clothingPanel) or not IsValid(gridContainer) then
                    hook.Remove("Think", currentVisHookName2)
                    return
                end

                local now = RealTime()
                if now - lastCheck2 < 0.15 then return end
                lastCheck2 = now

                local scrollY = gridContainer:GetVBar():GetScroll()
                local viewH = gridContainer:GetTall()
                local margin = RY(200)

                for _, slot in ipairs(allGenericSlots) do
                    if IsValid(slot) then
                        local _, slotY = slot:GetPos()
                        local slotH = slot:GetTall()
                        local visible = (slotY + slotH > scrollY - margin) and (slotY < scrollY + viewH + margin)

                        -- Meme file que les cosmetiques : c'est CET onglet qui
                        -- faisait crasher (corps entiers, 15-30 charges en une
                        -- seule frame a l'ouverture).
                        slot._arkApercuVoulu = visible
                        if visible then
                            DemanderApercu(slot, CreateModelForGenericSlot, DestroyModelForGenericSlot)
                        else
                            RelacherApercu(slot, DestroyModelForGenericSlot)
                        end
                    end
                end
            end)
        end

        sortBtn.DoClick = function(self)
            local menu = DermaMenu()

            local options = {
                { label = "Nom (A-Z)", data = "name_asc" },
                { label = "Prix (Croissant)", data = "price_asc" },
                { label = "Prix (Décroissant)", data = "price_desc" }
            }

            for _, opt in ipairs(options) do
                local pnl = menu:AddOption(opt.label, function()
                    self:SetText("Trier par : " .. opt.label)
                    RefreshGrid(opt.data)
                end)
                pnl:SetFont("ArkBoutiqueSmall")
                pnl:SetTextColor(Color(255, 255, 255))
                pnl.Paint = function(self, w, h)
                    local col = self:IsHovered() and Color(60, 60, 60, 255) or Color(40, 40, 40, 255)
                    draw.RoundedBox(0, 0, 0, w, h, col)
                end
            end

            menu.Paint = function(self, w, h)
                draw.RoundedBox(8, 0, 0, w, h, _CP[8])
            end

            local x, y = self:LocalToScreen(0, self:GetTall())
            menu:Open(x, y)
        end

        RefreshGrid("name_asc")
    end

    OpenClothingShop = function() OpenGenericShop("Boutique de Vêtements", "vetement") end
    OpenMaskShop = function() OpenGenericShop("Boutique de Masques", "masque") end
    OpenKatanaShop = function() OpenGenericShop("Boutique de Katanas", "arme") end

    local function OpenInventoryShop()
        local invPanel = vgui.Create("DPanel", frame)
        invPanel:SetSize(ScrW(), ScrH())
        invPanel:MakePopup()
        invPanel:SetAlpha(0)
        invPanel:AlphaTo(255, 0.3)

        local selectedItem = nil
        local maskPreview, weaponPreview, animalPreview

        invPanel.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.CosmeticsBg)
            surface.DrawTexturedRect(0, 0, w, h)

            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.InventaireTitle)
            surface.DrawTexturedRect(RX(772), RY(46), RX(385), RY(98))
        end

        local gemsPanel = vgui.Create("DPanel", invPanel)
        gemsPanel:SetSize(RX(240), RY(45))
        gemsPanel:SetPos(RX(1552), RY(65))
        gemsPanel.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Materials.RerollGemBg)
            surface.DrawTexturedRect(0, 0, w, h)
            local gems = ArkBoutique.GetGems()
            draw.SimpleText(string.Comma(gems), "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.34, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.Comma(ArkBoutique.GetGemsJaunes()) .. " jaunes", "ArkBoutiqueSmall", w / 2 - RX(5), h * 0.72, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local gemsPlusBtn = vgui.Create("DButton", invPanel)
        gemsPlusBtn:SetSize(RX(30), RY(30))
        gemsPlusBtn:SetPos(RX(1750), RY(71))
        gemsPlusBtn:SetText("")
        gemsPlusBtn.lerp = 0
        gemsPlusBtn.Paint = function(self, w, h)
            self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1.15 or 1)
            local scale = self.lerp
            local sw, sh = w * scale, h * scale
            local ox, oy = (sw - w) / 2, (sh - h) / 2
            surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
            surface.SetMaterial(Materials.RerollGemPlus)
            surface.DrawTexturedRect(-ox, -oy, sw, sh)
        end
        gemsPlusBtn.DoClick = function()
            local vipItems = ArkBoutique.Config and ArkBoutique.Config.VIPItems or {}
            if #vipItems > 0 and vipItems[1].link then
                gui.OpenURL(vipItems[1].link)
            end
        end

        local body = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
        body:SetNoDraw(true)

        local head
        local ply = LocalPlayer()
        local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]

        if data and data.body and data.head then
            body:SetModel(data.body)
            head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
            if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)

            -- Peau livree en MATERIAU (un chemin, pas un triplet r,g,b) : ce
            -- menu peint en plus les sous-materiaux du corps, ce que la
            -- fonction commune ne fait pas.
            if data.skin and isstring(data.skin) and not string.match(data.skin, "^[%d%.]+,[%d%.]+,[%d%.]+$") then
                body:SetSubMaterial(1, data.skin)
                body:SetSubMaterial(3, data.skin)
                body:SetSubMaterial(4, data.skin)
                body:SetSubMaterial(5, data.skin)
            end

            -- Coiffure (meme bodygroup « headgear » sur la tete ET le corps)
            -- et teinte de peau : la porte unique s'en charge.
            ARK_HabillerTete(head, body, {
                hairBG = tonumber(data.hairBG) or 0,
                skin   = data.skin,
                owner  = ply,
            })
        else
            head = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)
        end

        local function ApplyHeadVisuals(headEnt, visualData)
            if not IsValid(headEnt) or not visualData then return end

            -- Une seule porte pour habiller la tete : yeux (pupilles speciales
            -- du porteur, puis iris regle), cheveux, bandeau, cicatrices et
            -- teinte de peau tete + corps. Toute nouveaute de la fiche arrive
            -- ici sans avoir a retoucher chaque apercu du depot.
            -- La coiffure reste hors de l'appel : elle est posee a l'ouverture,
            -- et cet apercu rechange le modele du corps a chaque essayage.
            ARK_HabillerTete(headEnt, IsValid(body) and body or nil, {
                subMats = visualData.subMats or {},
                skin    = visualData.skin,
                owner   = ply,
            })

            if visualData.bodygroups then
                for k, v in pairs(visualData.bodygroups) do
                    if isnumber(k) then
                        headEnt:SetBodygroup(k, v)
                    elseif isstring(k) then
                        local id = headEnt:FindBodygroupByName(k)
                        if id and id >= 0 then
                            headEnt:SetBodygroup(id, v)
                        end
                    end
                end
            end
        end

        ApplyHeadVisuals(head, data)

        local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
        if seq and seq > 0 then
            body:ResetSequence(seq)
            body:SetCycle(0)
            body:SetPlaybackRate(1)
        end

        local camDist, camYaw, camPitch = 55, 180, 5
        local dragging, lastX = false, 0

        local renderPanel = vgui.Create("DPanel", invPanel)
        renderPanel:SetPos(RX(880), RY(120))
        renderPanel:SetSize(RX(550), RY(700))

        renderPanel.OnMousePressed = function(self, mc)
            if mc == MOUSE_LEFT then dragging = true lastX = gui.MouseX() self:MouseCapture(true) end
        end
        renderPanel.OnMouseReleased = function(self, mc)
            dragging = false self:MouseCapture(false)
        end
        renderPanel.Think = function(self)
            if dragging then
                local mx = gui.MouseX()
                camYaw = camYaw - (mx - lastX) * 0.5
                lastX = mx
            end
            if IsValid(body) then body:FrameAdvance(FrameTime()) end
            if IsValid(animalPreview) then animalPreview:FrameAdvance(FrameTime()) end
        end

        renderPanel.Paint = function(self, w, h)

            if IsValid(animalPreview) then
                local mn, mx = animalPreview:GetRenderBounds()
                local center = (mn + mx) * 0.5
                local size = math.max(math.abs(mn.x) + math.abs(mx.x), math.abs(mn.y) + math.abs(mx.y), math.abs(mn.z) + math.abs(mx.z))
                local dist = size * 1.8

                local forward = Angle(0, camYaw, 0):Forward()
                local camPos = center - forward * dist
                camPos.z = camPos.z + size * 0.3

                local x, y = self:LocalToScreen(0, 0)
                cam.Start3D(camPos, (center - camPos):Angle(), 45, x, y, w, h, 5, 4096)
                    render.SuppressEngineLighting(true)
                    render.SetColorModulation(1, 1, 1)
                    render.SetBlend(1)
                    render.SetAmbientLight(0.3, 0.3, 0.3)
                    render.SetModelLighting(BOX_TOP, 1, 1, 1)
                    render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
                    animalPreview:DrawModel()
                    render.SuppressEngineLighting(false)
                cam.End3D()
                return
            end

            if not IsValid(body) then return end

            local targetPos = Vector(0, 0, 48)
            local forward = Angle(0, camYaw, 0):Forward()
            local camPos = targetPos - forward * camDist
            camPos.z = camPos.z + camPitch
            local x, y = self:LocalToScreen(0, 0)

            cam.Start3D(camPos, (targetPos - camPos):Angle(), 45, x, y, w, h, 5, 4096)
                render.SuppressEngineLighting(true)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)
                render.SetAmbientLight(0.3, 0.3, 0.3)
                render.SetModelLighting(BOX_TOP, 1, 1, 1)
                render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
                render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
                render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

                if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(body, LocalPlayer()) end
                body:DrawModel()
                if IsValid(head) then
                    if head.ARK_Flexes then
                        for flexName, weight in pairs(head.ARK_Flexes) do
                            local id = head:GetFlexIDByName(flexName)
                            if id and id >= 0 then head:SetFlexWeight(id, weight) end
                        end
                    end
                    head:DrawModel()
                    if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
                end

                if IsValid(maskPreview) and IsValid(body) then
                    render.SetColorModulation(1, 1, 1)
                    local bone = body:LookupBone("ValveBiped.Bip01_Head1") or body:LookupBone("Head")
                    if bone then
                        local pos, ang = body:GetBonePosition(bone)
                        ang:RotateAroundAxis(ang:Right(), -90)
                        ang:RotateAroundAxis(ang:Up(), 270)
                        pos = pos + ang:Forward() * 3.2 + ang:Up() * 1.5
                        maskPreview:SetPos(pos)
                        maskPreview:SetAngles(ang)
                        maskPreview:DrawModel()
                    end
                end

                if IsValid(weaponPreview) and IsValid(body) then
                    render.SetColorModulation(1, 1, 1)
                    local bone = body:LookupBone("ValveBiped.Bip01_Spine2") or body:LookupBone("Chest") or body:LookupBone("Spine")
                    if bone then
                        local pos, ang = body:GetBonePosition(bone)
                        local SHOP_KATANA_POS = Vector(3, -5, 0)
                        local SHOP_KATANA_ANG = Angle(30, 190, 70)
                        local newPos, newAng = LocalToWorld(SHOP_KATANA_POS, SHOP_KATANA_ANG, pos, ang)
                        weaponPreview:SetPos(newPos)
                        weaponPreview:SetAngles(newAng)
                        weaponPreview:DrawModel()
                    end
                end

                render.SuppressEngineLighting(false)
            cam.End3D()
        end

        local infoLabel = vgui.Create("DLabel", invPanel)
        infoLabel:SetPos(RX(950), RY(840))
        infoLabel:SetSize(RX(400), RY(40))
        infoLabel:SetFont("ArkBoutiqueTitle")
        infoLabel:SetText("")
        infoLabel:SetContentAlignment(5)

        local buyBtn = vgui.Create("DButton", invPanel)
        buyBtn:SetPos(RX(1301), RY(859))
        buyBtn:SetSize(RX(299), RY(60))
        buyBtn:SetText("")
        buyBtn:SetVisible(false)

        buyBtn.Paint = function(self, w, h)
            if not selectedItem then return end
            local alpha = self:IsHovered() and 255 or 200
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(Materials.CosmeticsBouton)
            surface.DrawTexturedRect(0, 0, w, h)

            local text = "Récupérer"
            local isKSkin = ARK_IsKatanaCosmetic(selectedItem.id or "")
            if isKSkin then
                local equippedSkin = LocalPlayer():GetNWString("Ark_KatanaSkinID", "")
                text = (equippedSkin == selectedItem.id) and "Déséquiper" or "Équiper"
            end
            draw.SimpleText(text, "ArkBoutiqueSubtitle", w / 2, h / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        buyBtn.DoClick = function()
            if not selectedItem then return end
            local isKSkin = ARK_IsKatanaCosmetic(selectedItem.id or "")
            if isKSkin then
                local equippedSkin = LocalPlayer():GetNWString("Ark_KatanaSkinID", "")
                if equippedSkin == selectedItem.id then
                    net.Start("ARK_Katana_UnequipSkin")
                    net.SendToServer()
                else
                    net.Start("ARK_Katana_EquipSkin")
                        net.WriteString(selectedItem.id)
                    net.SendToServer()
                end
            else
                net.Start("ArkBoutique_ClaimItem")
                    net.WriteString(selectedItem.id)
                net.SendToServer()
            end
            invPanel:AlphaTo(0, 0.3, 0, function() invPanel:Remove() end)
        end

        local gridScroll = vgui.Create("DScrollPanel", invPanel)
        gridScroll:SetPos(RX(185), RY(184))
        gridScroll:SetSize(RX(720), RY(780))

        local sbar = gridScroll:GetVBar()
        sbar:SetWide(RX(6))
        sbar.Paint = function() end
        sbar.btnUp.Paint = function() end
        sbar.btnDown.Paint = function() end
        sbar.btnGrip.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, _CP[3])
        end

        local grid = vgui.Create("DIconLayout", gridScroll)
        grid:SetSize(RX(710), 0)
        grid:Dock(TOP)
        grid:SetSpaceX(RX(10))
        grid:SetSpaceY(RY(10))

        local function SelectItem(item)
            selectedItem = item

            if IsValid(animalPreview) then animalPreview:Remove() animalPreview = nil end

            if item.equipable == "masque" then
                if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end
                if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
                if data and data.body then body:SetModel(data.body) else body:SetModel("models/Humans/Group01/male_07.mdl") end

                if not IsValid(maskPreview) then
                    maskPreview = ClientsideModel(item.model, RENDERGROUP_OPAQUE)
                    maskPreview:SetNoDraw(true)
                else
                    maskPreview:SetModel(item.model)
                end
                ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

            elseif item.equipable == "arme" then
                if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
                if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
                if data and data.body then body:SetModel(data.body) else body:SetModel("models/Humans/Group01/male_07.mdl") end
                ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                local modelPath = item.backModel or item.model
                if not IsValid(weaponPreview) then
                    weaponPreview = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
                    weaponPreview:SetNoDraw(true)
                else
                    weaponPreview:SetModel(modelPath)
                end

            elseif item.equipable == "animal" or item.equipable == "chapeau" or item.equipable == "sac_a_dos" or item.equipable == "accessoire" then
                if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
                if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

                animalPreview = ClientsideModel(item.model, RENDERGROUP_OPAQUE)
                animalPreview:SetNoDraw(true)
                if item.skin then animalPreview:SetSkin(item.skin) end

                local animSeq = animalPreview:LookupSequence("idle") or animalPreview:LookupSequence("idle_all") or 0
                if animSeq > 0 then
                    animalPreview:ResetSequence(animSeq)
                    animalPreview:SetCycle(0)
                    animalPreview:SetPlaybackRate(1)
                end

            else
                if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
                if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

                if IsValid(body) then
                    for i = 0, 7 do body:SetSubMaterial(i, "") end
                    body:SetModel(item.model)
                end
                if IsValid(head) then
                    head:SetParent(body)
                    head:AddEffects(EF_BONEMERGE)
                    ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])
                    -- Couleur de PEAU = celle du PERSO (data.skin). JAMAIS item.skin (index SetSkin).
                    local col = ARK_ToVector(data and data.skin)
                    ARK_ApplyBodySkinColor(body, col)
                end
            end

            local isStandalone = (item.equipable == "animal" or item.equipable == "chapeau" or item.equipable == "sac_a_dos" or item.equipable == "accessoire")
            if IsValid(body) and not isStandalone then
                local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
                if seq and seq > 0 then
                    body:ResetSequence(seq)
                    body:SetCycle(0)
                end
            end

            infoLabel:SetText(item.name or "")
            buyBtn:SetVisible(true)
            surface.PlaySound("ui/buttonclick.wav")
        end

        local currentHookName = nil

        local function RefreshGrid()
            selectedItem = nil
            buyBtn:SetVisible(false)
            infoLabel:SetText("")

            if IsValid(animalPreview) then animalPreview:Remove() animalPreview = nil end
            if IsValid(maskPreview) then maskPreview:Remove() maskPreview = nil end
            if IsValid(weaponPreview) then weaponPreview:Remove() weaponPreview = nil end

            if IsValid(body) then for i = 0, 7 do body:SetSubMaterial(i, "") end end
            if data and data.body then body:SetModel(data.body) else body:SetModel("models/Humans/Group01/male_07.mdl") end
            ApplyHeadVisuals(head, data)
            if IsValid(head) then
                head:SetParent(body)
                head:AddEffects(EF_BONEMERGE)
            end

            if currentHookName then hook.Remove("Think", currentHookName) end
            grid:Clear()

            local items = {}
            for id, itemData in pairs(ArkItemConfig or {}) do
                if ArkBoutique.Unlocks and ArkBoutique.Unlocks[id] then
                    local copy = table.Copy(itemData)
                    copy.id = id
                    table.insert(items, copy)
                end
            end

            table.sort(items, function(a, b)
                local favA = BoutiqueFavorites[a.id] and 1 or 0
                local favB = BoutiqueFavorites[b.id] and 1 or 0
                if favA ~= favB then return favA > favB end
                return (a.name or "") < (b.name or "")
            end)

            local idx = 1
            local total = #items
            currentHookName = "ArkInventory_Load_" .. tostring(CurTime())

            hook.Add("Think", currentHookName, function()
                if not IsValid(invPanel) or not IsValid(grid) then
                    hook.Remove("Think", currentHookName)
                    return
                end

                for i = 1, 2 do
                    if idx > total then
                        hook.Remove("Think", currentHookName)
                        return
                    end

                    local item = items[idx]
                    local slot = grid:Add("DButton")
                    slot:SetSize(RX(167), RY(167))
                    slot:SetText("")

                    local favStar = vgui.Create("DButton", slot)
                    favStar:SetSize(RX(22), RY(22))
                    favStar:SetPos(RX(4), RY(4))
                    favStar:SetText(BoutiqueFavorites[item.id] and "★" or "☆")
                    favStar:SetFont("ArkBoutiqueSmall")
                    favStar:SetTextColor(Color(255, 215, 0))
                    favStar:SetZPos(10)
                    favStar.Paint = function(self, w, h)
                        draw.RoundedBox(h / 2, 0, 0, w, h, _CP[4])
                    end
                    favStar.DoClick = function(self)
                        local isNowFav = not BoutiqueFavorites[item.id]
                        BoutiqueFavorites[item.id] = isNowFav or nil
                        SaveBoutiqueFavorites()
                        self:SetText(isNowFav and "★" or "☆")
                        surface.PlaySound("ui/buttonclick.wav")
                        -- Etoile deja flippee en place. Pas de RefreshGrid complet au
                        -- clic favori (teardown + reload + reset scroll). Le re-tri
                        -- favoris-en-tete s'applique au prochain rebuild naturel.
                    end

                    local modelIcon = vgui.Create("DModelPanel", slot)
                    modelIcon:SetPos(RX(15), RY(28))
                    modelIcon:SetSize(RX(137), RY(105))
                    modelIcon:SetModel(item.model or "")
                    modelIcon:SetMouseInputEnabled(false)

                    if item.skin and IsValid(modelIcon.Entity) then
                        modelIcon.Entity:SetSkin(item.skin)
                    end

                    if item.equipable == "masque" or item.equipable == "arme" then
                        function modelIcon:LayoutEntity(ent) return end
                    end

                    if IsValid(modelIcon.Entity) then
                        local mn, mx = modelIcon.Entity:GetRenderBounds()
                        local size = math.max(
                            math.abs(mn.x) + math.abs(mx.x),
                            math.abs(mn.y) + math.abs(mx.y),
                            math.abs(mn.z) + math.abs(mx.z)
                        )
                        modelIcon:SetFOV(45)
                        modelIcon:SetCamPos(Vector(size, size, size))
                        modelIcon:SetLookAt((mn + mx) * 0.5)
                    end

                    slot.Paint = function(self, w, h)
                        local alpha = self:IsHovered() and 255 or 220
                        surface.SetDrawColor(255, 255, 255, alpha)
                        surface.SetMaterial(Materials.CosmeticsSlot)
                        surface.DrawTexturedRect(0, 0, w, h)

                        surface.SetDrawColor(255, 255, 255, 255)
                        surface.SetMaterial(Materials.VerifyIcon)
                        surface.DrawTexturedRect(w - RX(22), RY(4), RX(18), RY(18))

                        draw.SimpleText(string.Left(item.name or "", 16), "ArkBoutiqueSmall", w / 2, RY(14), _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                        draw.SimpleText("Possédé", "ArkBoutiqueSmall", w / 2, h - RY(14), _CP[5], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end

                    slot.DoClick = function()
                        SelectItem(item)
                    end

                    idx = idx + 1
                end
            end)
        end

        local backBtn = vgui.Create("DButton", invPanel)
        backBtn:SetPos(RX(30), ScrH() - RY(60))
        backBtn:SetSize(RX(50), RY(50))
        backBtn:SetText("")
        backBtn.Paint = function(self, w, h)
            local alpha = self:IsHovered() and 255 or 180
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(Materials.RerollBack)
            surface.DrawTexturedRect(0, 0, w, h)
        end
        backBtn.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            invPanel:AlphaTo(0, 0.3, 0, function() invPanel:Remove() end)
        end

        invPanel.OnRemove = function()
            if currentHookName then hook.Remove("Think", currentHookName) end
            if IsValid(body) then body:Remove() end
            if IsValid(head) then head:Remove() end
            if IsValid(maskPreview) then maskPreview:Remove() end
            if IsValid(weaponPreview) then weaponPreview:Remove() end
            if IsValid(animalPreview) then animalPreview:Remove() end
        end

        RefreshGrid()
    end

    local function CreateHubCard(catKey, mat, pos, size, callback)
        local pnl = vgui.Create("DPanel", frame)
        pnl:SetSize(size.w, size.h)
        pnl:SetPos(pos.x, pos.y)
        SetupHoverAnim(pnl)

        pnl.Paint = function(self, w, h)
            local hovered = self:IsHovered()
            local ft = FrameTime()
            self.hoverLerp = Lerp(ft * 10, self.hoverLerp, hovered and 1 or 0)

            if hovered then
                hoveredCategory = catKey
            elseif hoveredCategory == catKey then
                hoveredCategory = nil
            end

            local scale = 1 + 0.02 * self.hoverLerp
            local scaledW = w * scale
            local scaledH = h * scale
            local offX = (scaledW - w) / 2
            local offY = (scaledH - h) / 2

            DisableClipping(true)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(-offX, -offY, scaledW, scaledH)
            DisableClipping(false)
        end

        pnl.OnMousePressed = function(self)
            if callback then
                LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                callback()
            end
        end

        pnl.OnCursorEntered = function(self)
            PlayHoverSound(true)
        end

        return pnl
    end

    CreateHubCard("offres", Materials.CardOffres,
        { x = RX(155), y = RY(87) }, { w = RX(881), h = RY(433) },
        function()

            local vipItems = ArkBoutique.Config.VIPItems or {}
            if #vipItems > 0 and vipItems[1].link then
                gui.OpenURL(vipItems[1].link)
            end
        end
    )

    CreateHubCard("reroll", Materials.CardReroll,
        { x = RX(995), y = RY(71) }, { w = RX(839), h = RY(449) },
        function() OpenRerollSelection() end
    )

    CreateHubCard("cosmetique", Materials.CardCosmetique,
        { x = RX(155), y = RY(546) }, { w = RX(770), h = RY(379) },
        function() OpenCosmeticsSelection() end
    )

    CreateHubCard("inventaire", Materials.CardInventaire,
        { x = RX(995), y = RY(560) }, { w = RX(819), h = RY(365) },
        function() OpenInventoryShop() end
    )

    local gemsPanel = vgui.Create("DPanel", frame)
    gemsPanel:SetSize(RX(250), RY(70))
    gemsPanel:SetPos(ScrW() - RX(320), RY(25))
    gemsPanel.Paint = function(self, w, h)

        draw.RoundedBox(4, RX(35), RY(10), RX(140), RY(28), _CP[9])

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(Materials.ArrowIcon)
        surface.DrawTexturedRect(RX(10), RY(14), RX(20), RY(20))

        local gems = ArkBoutique.GetGems()
        draw.SimpleText(string.Comma(gems) .. " · " .. string.Comma(ArkBoutique.GetGemsJaunes()) .. " j", "ArkBoutiqueSmall", RX(35) + RX(140)/2, RY(10) + RY(28)/2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local backBtn = vgui.Create("DButton", frame)
    backBtn:SetSize(RX(160), RY(40))
    backBtn:SetPos(RX(30), ScrH() - RY(60))
    backBtn:SetText("")
    backBtn.Paint = function(self, w, h)
        local hovered = self:IsHovered()
        local col = hovered and Color(255, 255, 255, 255) or Color(200, 200, 200, 200)
        draw.SimpleText("< Retour", "ArkBoutiqueSubtitle", RX(10), h/2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    backBtn.DoClick = function()
        frame:Close()
    end

    if ArkBoutique._openKatanaSkins then
        OpenCosmeticsSelection()
    end

end

concommand.Add("ark_boutique_open", OpenArkBoutique)

concommand.Add("ark_boutique_open_katana_skins", function()
    -- Les skins s'equipent dans l'inventaire (onglet Skins) ; la boutique reste
    -- le repli si l'ecran d'inventaire n'est pas charge.
    if ARK_INV and ARK_INV.OuvrirSkins and ARK_INV.OuvrirSkins() then return end
    ArkBoutique = ArkBoutique or {}
    ArkBoutique._openKatanaSkins = true
    RunConsoleCommand("ark_boutique_open")
end)

