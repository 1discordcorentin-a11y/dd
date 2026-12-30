-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_inventory_view.lua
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

--
ArkInventory = ArkInventory or {}

ArkInventory.ViewMode = ArkInventory.ViewMode or false
ArkInventory.ViewData = ArkInventory.ViewData or nil
ArkInventory.ViewInfo = ArkInventory.ViewInfo or nil
ArkInventory.ViewCanEdit = ArkInventory.ViewCanEdit or false
ArkInventory.ViewBodyEnt = ArkInventory.ViewBodyEnt or nil
ArkInventory.ViewHeadEnt = ArkInventory.ViewHeadEnt or nil

-- Charte ARK_UI. RNDX directement : ark_ui se charge apres ark_inventory, la
-- globale ARK_UI n'existe donc pas quand ce fichier est lu.
local RNDX = include("rndx.lua")

-- La fenetre de don met TOUTE sa geometrie a l'echelle par
-- math.min(ScrW() / 1920, ScrH() / 1080) : rayons et polices suivent ce meme
-- facteur. Sur ScrH() / 1080 seul, ils gonfleraient des que l'ecran n'est pas
-- en 16:9 (1600x1200 : +33 %).
local function Facteur() return math.min(ScrW() / 1920, ScrH() / 1080) end
local function S(v) return math.max(1, math.floor(v * Facteur())) end

function ArkInventory.CleanupViewModel()
    if IsValid(ArkInventory.ViewHeadEnt) then ArkInventory.ViewHeadEnt:Remove() end
    if IsValid(ArkInventory.ViewBodyEnt) then ArkInventory.ViewBodyEnt:Remove() end
    ArkInventory.ViewHeadEnt = nil
    ArkInventory.ViewBodyEnt = nil
end

function ArkInventory.ExitViewMode()
    ArkInventory.CleanupViewModel()
    if IsValid(ArkInventory.GiveItemFrame) then ArkInventory.GiveItemFrame:Remove() end
    ArkInventory.GiveItemFrame = nil
    ArkInventory.ViewMode = false
    ArkInventory.ViewData = nil
    ArkInventory.ViewInfo = nil
    ArkInventory.ViewCanEdit = false
end

local function BuildViewModel(appearance)
    ArkInventory.CleanupViewModel()
    if not istable(appearance) then return end

    local bodyModel = appearance.body_model or ""
    local headModel = appearance.head_model or ""
    if bodyModel == "" or headModel == "" then return end

    if ArkInventory.ForceLoadModel then
        ArkInventory.ForceLoadModel(bodyModel)
        ArkInventory.ForceLoadModel(headModel)
    end

    local body = ClientsideModel(bodyModel, RENDERGROUP_OPAQUE)
    if not IsValid(body) then return end
    body:SetNoDraw(true)
    body:ResetSequence("walk_all")
    if (tonumber(appearance.body_skin) or 0) > 0 then
        body:SetSkin(tonumber(appearance.body_skin))
    end

    local head = ClientsideModel(headModel, RENDERGROUP_OPAQUE)
    if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
    if not IsValid(head) then body:Remove() return end
    head:SetNoDraw(true)
    head:SetParent(body)
    head:AddEffects(EF_BONEMERGE)

    if ArkRender and ArkRender.ApplyVisuals then
        ArkRender.ApplyVisuals(body, head,
            appearance.hair_bodygroup,
            appearance.flex,
            appearance.subMats,
            appearance.skin)
    end

    ArkInventory.ViewBodyEnt = body
    ArkInventory.ViewHeadEnt = head
end

net.Receive("ARK_InvView_Open", function()
    local payload = net.ReadTable()
    if not istable(payload) then return end

    if ArkInventory.ViewMode and IsValid(ArkInventory.frame) then
        ArkInventory.frame:Remove()
    end
    ArkInventory.ExitViewMode()

    ArkInventory.ViewData = {
        bag       = istable(payload.bag) and payload.bag or {},
        main      = payload.main,
        equipment = istable(payload.equipment) and payload.equipment or {},
        money     = tonumber(payload.money) or 0,
        maxWeight = tonumber(payload.maxWeight) or 50,
    }

    ArkInventory.ViewInfo = {
        charId  = tonumber(payload.charId) or 0,
        name    = payload.name or "Inconnu",
        steamid = payload.steamid or "",
    }

    ArkInventory.ViewCanEdit = payload.canEdit == true

    BuildViewModel(payload.appearance)

    ArkInventory.ViewMode = true

    if not ArkInventory.OpenMenu then
        chat.AddText(Color(255, 80, 80), "[ARK] Menu d'inventaire indisponible.")
        ArkInventory.ExitViewMode()
        return
    end

    ArkInventory.OpenMenu()

    if not IsValid(ArkInventory.frame) then
        ArkInventory.ExitViewMode()
        chat.AddText(Color(255, 200, 80), "[ARK] Ferme d'abord ton menu en cours pour visualiser l'inventaire.")
    end
end)

net.Receive("ARK_InvView_Refresh", function()
    local payload = net.ReadTable()
    if not istable(payload) then return end
    if not ArkInventory.ViewMode or not ArkInventory.ViewData then return end

    local info = ArkInventory.ViewInfo or {}
    if (tonumber(payload.charId) or -1) ~= (info.charId or -2) then return end

    ArkInventory.ViewData.bag       = istable(payload.bag) and payload.bag or {}
    ArkInventory.ViewData.main      = payload.main
    ArkInventory.ViewData.equipment = istable(payload.equipment) and payload.equipment or {}
    ArkInventory.ViewData.maxWeight = tonumber(payload.maxWeight) or ArkInventory.ViewData.maxWeight

    if IsValid(ArkInventory.frame) and ArkInventory.RefreshUI then
        ArkInventory.AutoSelectedOnce = true 
        ArkInventory.RefreshUI()
    end
end)

local RARITY_COLOR = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
}

local COL_FOND      = Color(19, 24, 33, 252)
local COL_ENTETE    = Color(26, 33, 45, 255)
local COL_ROW       = Color(26, 33, 45, 255)
local COL_ROW_HOV   = Color(34, 43, 58, 255)
local COL_SAISIE    = Color(13, 17, 24, 255)
local COL_BORD      = Color(44, 55, 74)
local COL_GRIP      = Color(60, 75, 99, 200)
local COL_NAME      = Color(232, 238, 246)
local COL_ID        = Color(146, 160, 181)
local COL_DIM       = Color(97, 110, 131)
local COL_GIVE      = Color(76, 189, 118)
local COL_DANGER    = Color(226, 84, 84)
local COL_OR        = Color(232, 168, 72)
local COL_INFO      = Color(86, 152, 230)
local COL_EMPTY     = Color(146, 160, 181)

-- couleurs de travail : aucun Paint n'alloue (OPTIMISATION.md)
local sc1, sc2 = Color(0, 0, 0), Color(0, 0, 0)
-- t est borné : Lerp(FrameTime() * 14, ...) dépasse 1 sous 14 fps, et les
-- canaux partiraient au-dessus de 255.
local function Mix(sc, a, b, t)
    t = math.Clamp(t, 0, 1)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end
local function Alpha(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, math.Clamp(a, 0, 255)
    return sc
end

-- Familles et tailles de la charte, mais polices locales : elles suivent le
-- facteur de la fenêtre de don (voir Facteur), pas celui des ArkUI_*.
local F_TITRE = "ArkInvGive_Titre"   -- Chinese Rocks : titre de la fenêtre
local F_ITEM  = "ArkInvGive_Item"    -- Poppins : nom d'objet, saisie
local F_PETIT = "ArkInvGive_Petit"   -- Poppins : identifiant, légendes

local function CreerPolicesDon()
    local s = Facteur()
    surface.CreateFont(F_TITRE, { font = "Chinese Rocks Rg", size = math.max(1, math.floor(30 * s)), weight = 500, antialias = true, extended = true })
    surface.CreateFont(F_ITEM,  { font = "Poppins",          size = math.max(1, math.floor(21 * s)), weight = 500, antialias = true, extended = true })
    surface.CreateFont(F_PETIT, { font = "Poppins",          size = math.max(1, math.floor(15 * s)), weight = 500, antialias = true, extended = true })
end

CreerPolicesDon()
hook.Add("OnScreenSizeChanged", "ArkInvGive_Polices", CreerPolicesDon)

-- ── LA LISTE DE « Donner un item » ─────────────────────────────────────────
--
--  ELLE SE RECONSTRUIT QUAND LE REGISTRE BOUGE, et c'est tout le correctif.
--
--  `ArkItemConfig` n'est PAS complet au chargement du client. Trois addons y
--  ajoutent leurs objets plus tard, chacun a son rythme :
--
--      ark_craft    ses cent et quelques ressources, potions et equipements
--      ark_medical  les dix-huit produits de la pharmacie, cinq secondes apres
--      ark_shop     ce que la boutique declare
--
--  La liste etait mise en cache au PREMIER appel et plus jamais relue : ouvrir
--  le selecteur une fois tot dans la session le figeait sans ces objets, pour
--  toute la session. On ne voyait donc jamais une potion, une fiole ni un
--  katana d'artisanat — non parce qu'ils manquaient au registre, mais parce
--  qu'on regardait une photo prise avant leur arrivee.
--
--  ON COMPTE LES ENTREES PLUTOT QUE D'ECOUTER UN SIGNAL. Un hook n'aurait
--  rattrape que l'addon qui pense a l'emettre ; le compte rattrape tout le
--  monde, y compris le prochain. Le selecteur s'ouvre a la main, quelques fois
--  par session : parcourir un millier de cles a ce moment-la ne coute rien.
--- D'ou vient cet objet, en un mot.
---
--- LE SELECTEUR MELANGE DEUX MONDES. Les equipements, tenues et accessoires
--- viennent d'`ark_items` ; les ressources, potions et poisons viennent du pont
--- d'artisanat. Rien ne les distinguait dans la liste : un katana de forge et
--- un katana de boutique s'y ressemblaient trait pour trait.
---
--- ON LIT LA SOURCE, PAS UNE LISTE ECRITE A LA MAIN. `ARK_CRAFT.OBJETS_F4` dit
--- ce que l'artisanat a pose, `RES_VERS_F4` ce qu'il REUTILISE sans le
--- redeclarer — les sept repris, dont `ark_ressource_fer`. Un objet que
--- l'artisanat ne connait ni de l'une ni de l'autre facon vient d'ailleurs.
local REPRIS
local function Origine(id, cfg)
    if istable(ARK_CRAFT) then
        if istable(ARK_CRAFT.OBJETS_F4) and ARK_CRAFT.OBJETS_F4[id] then
            return "artisanat"
        end

        if REPRIS == nil then
            REPRIS = {}
            for _, f4 in pairs(ARK_CRAFT.RES_VERS_F4 or {}) do REPRIS[f4] = true end
        end
        if REPRIS[id] then return "artisanat" end
    end

    if cfg.medicament then return "pharmacie" end
    if cfg.equipable or cfg.isSword or cfg.isCanne then return "équipement" end
    return nil
end

local ALL_ITEMS, ALL_ITEMS_N
local function GetAllItems()
    local n = 0
    for _ in pairs(ArkItemConfig or {}) do n = n + 1 end
    if ALL_ITEMS and ALL_ITEMS_N == n then return ALL_ITEMS end

    ALL_ITEMS_N = n
    ALL_ITEMS = {}
    for id, cfg in pairs(ArkItemConfig or {}) do
        if istable(cfg) then
            local name = cfg.name or id
            local orig = Origine(id, cfg)
            ALL_ITEMS[#ALL_ITEMS + 1] = {
                id        = id,
                name      = name,
                lname     = string.lower(name),
                lid       = string.lower(id),
                rarCol    = RARITY_COLOR[cfg.rarity or "commun"] or RARITY_COLOR.commun,
                stackable = cfg.stackable and true or false,
                -- D'OU VIENT L'OBJET, pour le distinguer d'un coup d'oeil.
                origine   = orig,
                lorigine  = orig and string.lower(orig) or nil,
            }
        end
    end
    table.sort(ALL_ITEMS, function(a, b) return a.name < b.name end)
    return ALL_ITEMS
end

local ICON_CACHE = {}
local FALLBACK_ICON = Material("ark_inventory/ark_bag/ark_rempli_slot.png", "smooth noclamp")
local function GetItemIconMat(itemID)
    local cached = ICON_CACHE[itemID]
    if cached then return cached end

    local stem
    if ArkItem_GetIconStem then
        stem = ArkItem_GetIconStem(itemID)
    else
        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        stem = (cfg and isstring(cfg.icon) and cfg.icon ~= "") and cfg.icon or ("ark_entities/" .. tostring(itemID))
    end

    local m = Material(stem .. ".vmt", "smooth mips noclamp")
    if m:IsError() then m = Material(stem .. ".png", "smooth mips noclamp") end
    if m:IsError() then m = FALLBACK_ICON end

    ICON_CACHE[itemID] = m
    return m
end

local function SendGive(charId, itemID, qty)
    net.Start("ARK_InvView_GiveItem")
        net.WriteUInt(charId or 0, 32)
        net.WriteString(itemID)
        net.WriteUInt(math.Clamp(math.floor(qty or 1), 1, 9999), 16)
    net.SendToServer()
end

function ArkInventory.OpenGiveItemPicker(charId)
    if not ArkInventory.ViewCanEdit then return end
    if IsValid(ArkInventory.GiveItemFrame) then ArkInventory.GiveItemFrame:Remove() end

    local s      = Facteur()
    local fw     = math.floor(640 * s)
    local fh     = math.floor(720 * s)
    local rowH   = math.floor(50 * s)
    local pad    = math.floor(10 * s)
    local iconSz = rowH - math.floor(12 * s)

    local frame = vgui.Create("DFrame")
    frame:SetSize(fw, fh)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:DockPadding(0, math.floor(54 * s), 0, math.floor(14 * s))
    ArkInventory.GiveItemFrame = frame

    frame.Paint = function(self, w, h)
        RNDX.Draw(S(16), 0, 0, w, h, COL_FOND)
        RNDX.Draw(S(16), 0, 0, w, math.floor(46 * s), COL_ENTETE, RNDX.NO_BL + RNDX.NO_BR)
        RNDX.DrawOutlined(S(16), 0, 0, w, h, COL_BORD, 1)
        draw.SimpleText("Donner un item", F_TITRE, math.floor(16 * s), math.floor(23 * s),
            COL_NAME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local info = ArkInventory.ViewInfo or {}
        draw.SimpleText("vers " .. (info.name or "?"), F_PETIT, w - math.floor(16 * s), math.floor(23 * s),
            COL_ID, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetText("")
    closeBtn:SetSize(math.floor(30 * s), math.floor(30 * s))
    closeBtn:SetPos(fw - math.floor(38 * s), math.floor(8 * s))
    closeBtn._hov = 0
    closeBtn.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        RNDX.Draw(S(8), 0, 0, w, h, Mix(sc1, COL_ROW_HOV, COL_DANGER, self._hov))
        draw.SimpleText("X", F_ITEM, w / 2, h / 2 - 1, COL_NAME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Remove() end

    local filtered = GetAllItems()

    local search = vgui.Create("DTextEntry", frame)
    search:Dock(TOP)
    search:DockMargin(math.floor(14 * s), 0, math.floor(14 * s), math.floor(10 * s))
    search:SetTall(math.floor(38 * s))
    search:SetFont(F_ITEM)
    search:SetPaintBackground(false)
    search:SetTextColor(COL_NAME)
    search:SetCursorColor(COL_NAME)
    search.Paint = function(self, w, h)
        RNDX.Draw(S(10), 0, 0, w, h, COL_SAISIE)
        -- anneau de focus a l'accent, bordure sourde au repos
        RNDX.DrawOutlined(S(10), 0, 0, w, h,
            self:HasFocus() and Alpha(sc1, COL_OR, 180) or Alpha(sc2, COL_BORD, 160), 1)
        if self:GetText() == "" and not self:HasFocus() then
            draw.SimpleText("Rechercher un item...", F_PETIT, math.floor(12 * s), h / 2,
                COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        self:DrawTextEntryText(COL_NAME, COL_INFO, COL_NAME)
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    scroll:DockMargin(pad, 0, math.floor(6 * s), 0)
    local vbar = scroll:GetVBar()
    vbar:SetWide(math.floor(6 * s))
    vbar.Paint = function() end
    vbar.btnUp.Paint = function() end
    vbar.btnDown.Paint = function() end
    vbar.btnGrip.Paint = function(self, w, h) RNDX.Draw(S(6), 0, 0, w, h, COL_GRIP) end

    local canvas = vgui.Create("DPanel", scroll)
    canvas:Dock(TOP)
    canvas:SetMouseInputEnabled(true)
    canvas:SetPaintBackground(false)
    canvas.hoverIdx = nil
    canvas._hovIdx  = nil
    canvas._hov     = 0

    canvas.Think = function(self)
        if not self:IsHovered() then
            self.hoverIdx = nil
            return
        end
        local _, my = self:CursorPos()
        self.hoverIdx = math.floor(my / rowH) + 1
    end

    local lineH    = rowH - math.floor(6 * s)
    local barW     = math.floor(3 * s)
    local iconPad  = math.floor(8 * s)
    local iconY    = math.floor(3 * s)
    local textX    = rowH + math.floor(4 * s)
    local nameDY   = math.floor(11 * s)
    -- 9 et non 7 : le nom est en Poppins 21, ses jambages descendaient sur
    -- l'identifiant qui ne passait qu'à 18 px de centre à centre.
    local idDY     = math.floor(9 * s)
    local giveX    = math.floor(14 * s)
    local giveDY   = math.floor(3 * s)
    local rowW     = math.floor(4 * s)

    canvas.Paint = function(self, w, h)
        local count = #filtered
        if count == 0 then
            draw.SimpleText("Aucun item trouvé.", F_PETIT, w / 2, math.floor(20 * s),
                COL_EMPTY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end

        local scrollY = scroll:GetVBar():GetScroll() or 0
        local viewH   = scroll:GetTall()
        local first   = math.max(1, math.floor(scrollY / rowH))
        local last    = math.min(count, math.ceil((scrollY + viewH) / rowH) + 1)

        local hov = self:IsHovered() and self.hoverIdx or nil


        for i = first, last do
            local entry = filtered[i]
            if entry then
                local y = (i - 1) * rowH
                local isHov = (hov == i)

                -- Survol franc, comme avant la conversion : dans une liste, un
                -- fondu par ligne ne peut pas s'eteindre proprement quand la
                -- souris passe a la suivante (il n'y a qu'un seul etat pour
                -- toute la liste).
                RNDX.Draw(S(8), 0, y, w - rowW, lineH, isHov and COL_ROW_HOV or COL_ROW)
                RNDX.Draw(S(8), 0, y, barW, lineH, entry.rarCol)

                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(GetItemIconMat(entry.id))
                surface.DrawTexturedRect(iconPad, y + iconY, iconSz, iconSz)

                draw.SimpleText(entry.name, F_ITEM, textX, y + rowH / 2 - nameDY,
                    COL_NAME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(entry.id, F_PETIT, textX, y + rowH / 2 + idDY,
                    COL_ID, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- L'ORIGINE, A DROITE ET SOURDE. Elle cede la place a
                -- « Donner » au survol : deux textes au meme endroit se
                -- chevaucheraient, et c'est l'action qui compte a ce moment-la.
                if isHov then
                    draw.SimpleText("Donner", F_PETIT, w - giveX, y + rowH / 2 - giveDY,
                        COL_GIVE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                elseif entry.origine then
                    draw.SimpleText(entry.origine, F_PETIT, w - giveX, y + rowH / 2 - giveDY,
                        COL_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end

    canvas.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local _, my = self:CursorPos()
        local idx = math.floor(my / rowH) + 1
        local entry = filtered[idx]
        if not entry then return end

        local info = ArkInventory.ViewInfo or {}
        local cid = info.charId or 0

        if entry.stackable then
            Derma_StringRequest("Donner : " .. entry.name, "Quantité à donner :", "1", function(txt)
                local q = tonumber(txt)
                if not q then return end
                SendGive(cid, entry.id, q)
                surface.PlaySound("ark_sound/ark_click.wav")
            end)
        else
            SendGive(cid, entry.id, 1)
            surface.PlaySound("ark_sound/ark_click.wav")
        end
    end

    local function applyFilter(q)
        q = string.lower(string.Trim(q or ""))
        if q == "" then
            filtered = GetAllItems()
        else
            local all = GetAllItems()
            local out = {}
            for i = 1, #all do
                local e = all[i]
                -- L'ORIGINE EST CHERCHABLE. Taper « artisanat » sort tout ce
                -- que l'alchimie, la forge et l'atelier produisent : c'est ce
                -- qui rend l'etiquette utile plutot que decorative.
                if string.find(e.lname, q, 1, true)
                   or string.find(e.lid, q, 1, true)
                   or (e.lorigine and string.find(e.lorigine, q, 1, true)) then
                    out[#out + 1] = e
                end
            end
            filtered = out
        end
        canvas.hoverIdx = nil
        canvas:SetTall(math.max(#filtered * rowH, math.floor(40 * s)))
        scroll:GetVBar():SetScroll(0)
    end

    search.OnValueChange = function(self, val) applyFilter(val) end
    search.OnChange = function(self) applyFilter(self:GetValue()) end

    applyFilter("")
end

