-- oink.industries
-- lua source: addons/ark_auction/lua/ark_auction/cl_auction_theme.lua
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

ARK_AUCTION = ARK_AUCTION or {}

-- Palette alignée sur l'UI Forge (accent or, verre sombre).
ARK_AUCTION.Col = {
    bg          = Color(13, 17, 24, 250),
    panel       = Color(19, 24, 33, 245),
    card        = Color(26, 33, 45, 255),
    card_hover  = Color(34, 43, 58, 255),
    card_sel    = Color(44, 55, 74, 255),
    accent      = Color(232, 168, 72),
    accent_dim  = Color(232, 168, 72, 40),
    accent_hov  = Color(244, 190, 112),
    border      = Color(232, 168, 72, 40),
    text        = Color(232, 238, 246),
    text_dim    = Color(146, 160, 181),
    text_dark   = Color(97, 110, 131),
    success     = Color(76, 189, 118),
    success_dim = Color(76, 189, 118, 45),
    danger      = Color(226, 84, 84),
    danger_dim  = Color(226, 84, 84, 45),
    overlay     = Color(9, 12, 18, 230),
}

ARK_AUCTION.Rarity = {
    commun     = Color(180, 180, 180),
    rare       = Color(70, 130, 255),
    epique     = Color(180, 70, 255),
    legendaire = Color(255, 200, 0),
}

local S = math.max(0.7, (ScrH() / 1080) * 1.0)

local function F(name, size, font, weight)
    surface.CreateFont(name, {
        font = font or "Poppins SemiBold",
        size = math.Round(size * S),
        weight = weight or 600,
        antialias = true,
    })
end

F("ArkAuction_Title",   30, "Poppins SemiBold", 800)
F("ArkAuction_Sub",     20, "Poppins SemiBold", 700)
F("ArkAuction_ItemName",24, "Poppins SemiBold", 700)
F("ArkAuction_Big",     46, "Poppins SemiBold", 800)
F("ArkAuction_Bid",     34, "Poppins SemiBold", 800)
F("ArkAuction_Label",   16, "Poppins",          500)
F("ArkAuction_Body",    18, "Poppins",          500)
F("ArkAuction_Button",  21, "Poppins SemiBold", 800)
F("ArkAuction_Small",   14, "Poppins",          500)
F("ArkAuction_Clock",   40, "Poppins SemiBold", 800)

ARK_AUCTION.FontScale = S

-- charID du joueur local. `ply.ark_char_id` est SERVEUR-only ; côté client le
-- charID est répliqué via le NWInt "CharacterId". (Sinon le propriétaire d'un
-- tableau serait vu comme non-propriétaire.)
function ARK_AUCTION.LocalCharID()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:GetNWInt("CharacterId", 0) or 0
end

-- Centre monde du tableau 3D2D (= centre de la boîte de collision serveur).
function ARK_AUCTION.BoardCenter(board)
    local sc = board:GetModelScale()
    if not sc or sc <= 0 then sc = 1 end
    return board:GetPos() + Vector(0, 0, (ARK_AUCTION.Config.HITBOX_HALF_H or 40) * sc), sc
end

-- Le joueur vise-t-il le board ? Basé sur l'angle (pas l'eye-trace, car la
-- boîte de collision serveur n'est pas la hull cliente) → le cône s'élargit
-- avec la taille du tableau. Sert au prompt [E].
function ARK_AUCTION.IsAimingAt(board)
    local lp = LocalPlayer()
    if not IsValid(lp) or not IsValid(board) then return false end

    local promptDist = ARK_AUCTION.Config.PROMPT_DISTANCE or 320
    local center, sc = ARK_AUCTION.BoardCenter(board)
    local to = center - lp:EyePos()
    local dist = to:Length()
    if dist > promptDist then return false end

    to:Normalize()
    -- Demi-largeur monde du board réel (suit le titre) → le cône couvre toute
    -- la largeur visible.
    local bw = board:GetBoardWidth()
    if not bw or bw <= 0 then bw = ARK_AUCTION.ComputeBoardWidth(board:GetTitle()) end
    local halfW = math.max(bw * 0.05, ARK_AUCTION.Config.HITBOX_HALF_W or 52) * sc
    local coneRad = math.atan(halfW / math.max(dist, 1)) + math.rad(5)
    return lp:EyeAngles():Forward():Dot(to) >= math.cos(coneRad)
end

-- Couleur de rareté d'un objet.
function ARK_AUCTION.RarityColor(itemID)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local r = cfg and cfg.rarity
    return (r and ARK_AUCTION.Rarity[r]) or ARK_AUCTION.Rarity.commun
end

local MAT_CACHE = setmetatable({}, { __mode = "v" })

-- Icône d'objet : modèle 3D tournant si dispo, sinon matériau vmt/png.
function ARK_AUCTION.CreateIcon(parent, itemID, size)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if not cfg then return end

    local container = vgui.Create("DPanel", parent)
    container:SetSize(size, size)
    container.Paint = nil

    if cfg.model then
        local model = vgui.Create("DModelPanel", container)
        model:Dock(FILL)
        model:SetModel(cfg.model)
        model:SetMouseInputEnabled(false)
        local ent = model:GetEntity()
        if IsValid(ent) then
            local mn, mx = ent:GetRenderBounds()
            local center = (mn + mx) * 0.5
            local radius = math.max(8, mn:Distance(mx) * 0.5)
            local dist   = radius / math.tan(math.rad(22))
            model:SetFOV(44)
            model:SetCamPos(center + Vector(dist, dist * 0.35, dist * 0.45))
            model:SetLookAt(center)
        else
            model:SetFOV(55)
            model:SetCamPos(Vector(45, 20, 25))
            model:SetLookAt(Vector(0, 0, 15))
        end
        function model:LayoutEntity(e)
            e:SetAngles(Angle(0, CurTime() * 30 % 360, 0))
        end
    else
        local img = vgui.Create("DImage", container)
        img:Dock(FILL)
        if ArkInventory_SetItemIcon then
            ArkInventory_SetItemIcon(img, itemID)
        else
            local stem = (cfg.icon and cfg.icon ~= "") and cfg.icon or ("ark_entities/" .. itemID)
            local m = MAT_CACHE[stem] or Material(stem .. ".png", "smooth")
            MAT_CACHE[stem] = m
            if not m:IsError() then img:SetMaterial(m) end
        end
    end

    return container
end

-- Petit helper : DrawRoundedBox thème.
function ARK_AUCTION.Rounded(r, x, y, w, h, col)
    draw.RoundedBox(r, x, y, w, h, col)
end

