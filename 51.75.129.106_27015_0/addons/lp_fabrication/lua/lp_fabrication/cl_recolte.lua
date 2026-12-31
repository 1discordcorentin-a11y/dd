-- oink.industries
-- lua source: addons/lp_fabrication/lua/lp_fabrication/cl_recolte.lua
--[[-------------------------------------------------------------------------
    lp_fabrication : affichage de la mine côté joueur (0.1.4), sans toucher aux fichiers de Mining.
      - seuls les minerais de Recolte.MineraisAffiches sont montrés (inventaire et tableau de bord de l'addon) ;
      - l'affichage à l'écran de Mining (liste fixe des 9 minerais) est remplacé par une petite carte à la charte du serveur.
    Les réglages du joueur dans le menu de la mine (Options : afficher ou non, positions) restent pris en compte.
---------------------------------------------------------------------------]]
local F = LPFab
local R = F.Config.Recolte

local function affiches()
    local l = R.MineraisAffiches
    return istable(l) and #l > 0 and l or nil
end

-- retire d'une table { [minerai] = ... } tout ce qui n'est pas affiché
function F.FiltrerMinerais(t)
    local l = affiches()
    if not l or not istable(t) then return t end
    local garde = {}
    for _, m in ipairs(l) do garde[m] = true end
    for k in pairs(t) do
        if not garde[k] then t[k] = nil end
    end
    return t
end

---------------------------------------------------------------- carte à l'écran
local K = { Encre = Color(14, 17, 22, 215), Bord = Color(40, 44, 52, 230), Ivoire = Color(244, 241, 234), Gris = Color(150, 156, 165),
    Or = Color(216, 178, 110), Tuile = Color(32, 36, 44, 255) }
surface.CreateFont("LPFab.Mine", { font = "Manrope", size = 17, weight = 700, extended = true, antialias = true })
surface.CreateFont("LPFab.MineP", { font = "Manrope", size = 14, weight = 600, extended = true, antialias = true })

local function visible(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    local c = CH_Mining.Config
    if c.HUDShowTime then
        return ply.CH_Mining_ShowHUD ~= nil and ply.CH_Mining_ShowHUD >= CurTime()
    end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) then return false end
    local cl = w:GetClass()
    return cl == "ch_mining_pickaxe" or cl == "ch_mining_pickaxe_afk" or cl == "ch_mining_jackhammer"
end

local cvInv, cvNiv, cvIX, cvIY, cvNX, cvNY
local function dessiner()
    local ply = LocalPlayer()
    if not CH_Mining or not visible(ply) then return end
    cvInv = cvInv or GetConVar("CH_Mining_DrawMiningInventory")
    cvNiv = cvNiv or GetConVar("CH_Mining_DrawMiningLevel")
    cvIX, cvIY = cvIX or GetConVar("CH_Mining_InventoryHUD_X"), cvIY or GetConVar("CH_Mining_InventoryHUD_Y")
    cvNX, cvNY = cvNX or GetConVar("CH_Mining_LevelHUD_X"), cvNY or GetConVar("CH_Mining_LevelHUD_Y")
    local sw, sh = ScrW(), ScrH()

    -- minerais
    local inv = ply.CH_Mining_Inventory
    local l = affiches() or F.Minerais
    if istable(inv) and l and (not cvInv or cvInv:GetBool()) then
        local w, hl = 190, 30
        local h = 12 + #l * hl
        local x = math.Clamp(math.floor(sw * (cvIX and cvIX:GetFloat() or 0.885)), 0, sw - w - 8)
        local y = math.Clamp(math.floor(sh * (cvIY and cvIY:GetFloat() or 0.27)), 0, sh - h - 8)
        draw.RoundedBox(10, x, y, w, h, K.Bord)
        draw.RoundedBox(9, x + 1, y + 1, w - 2, h - 2, K.Encre)
        for i, m in ipairs(l) do
            local ly = y + 6 + (i - 1) * hl
            local roche = CH_Mining.Rocks and CH_Mining.Rocks[m]
            draw.RoundedBox(4, x + 12, ly + 11, 8, 8, roche and roche.Color or K.Gris)
            draw.SimpleText(CH_Mining.LangString(m), "LPFab.Mine", x + 30, ly + hl / 2, K.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.Comma(tonumber(inv[m]) or 0), "LPFab.Mine", x + w - 12, ly + hl / 2, K.Or, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- niveau
    if (not cvNiv or cvNiv:GetBool()) and ply.CH_Mining_GetXP and ply.CH_Mining_XPRequiredForLevel then
        local xp, besoin = tonumber(ply:CH_Mining_GetXP()) or 0, tonumber(ply:CH_Mining_XPRequiredForLevel()) or 1
        local w, h = 260, 40
        local x = math.Clamp(math.floor(sw * (cvNX and cvNX:GetFloat() or 0.5) - w / 2), 8, sw - w - 8)
        local y = math.Clamp(math.floor(sh * (cvNY and cvNY:GetFloat() or 0.10)), 0, sh - h - 8)
        draw.RoundedBox(10, x, y, w, h, K.Bord)
        draw.RoundedBox(9, x + 1, y + 1, w - 2, h - 2, K.Encre)
        draw.SimpleText("Mineur · niveau " .. tostring(ply:CH_Mining_GetLevel()), "LPFab.MineP", x + 12, y + 12, K.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(xp .. " / " .. besoin .. " XP", "LPFab.MineP", x + w - 12, y + 12, K.Gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.RoundedBox(2, x + 12, y + 26, w - 24, 5, K.Tuile)
        draw.RoundedBox(2, x + 12, y + 26, math.floor((w - 24) * math.Clamp(xp / math.max(1, besoin), 0, 1)), 5, K.Or)
    end
end

---------------------------------------------------------------- branchement (appelé par F.ReglerRecolte, après le chargement de Mining)
function F.ReglerAffichageMine()
    if not CH_Mining or F.AffichageMinePret then return end
    F.AffichageMinePret = true
    if not affiches() then return end          -- false : affichage d'origine de l'addon, rien n'est remplacé

    -- 1. messages reçus : on laisse l'addon faire, puis on retire les minerais non affichés
    local function apres(nom, f)
        local orig = net.Receivers[nom]
        if not isfunction(orig) then return end
        net.Receivers[nom] = function(len, ply)
            orig(len, ply)
            f()
        end
    end
    apres("ch_mining_net_playerinventory", function()
        local p = LocalPlayer()
        if IsValid(p) then F.FiltrerMinerais(p.CH_Mining_Inventory) end
    end)
    apres("ch_mining_net_mineralprices", function() F.FiltrerMinerais(CH_Mining.MineralPrices) end)
    local p = LocalPlayer()
    if IsValid(p) then F.FiltrerMinerais(p.CH_Mining_Inventory) end
    F.FiltrerMinerais(CH_Mining.MineralPrices)

    -- 2. tableau de bord : il tire 4 minerais au hasard (avec doublons) ; on lui donne ceux affichés, dans l'ordre
    if isfunction(CH_Mining.DashboardMenu) then
        local origMenu = CH_Mining.DashboardMenu
        CH_Mining.DashboardMenu = function(...)
            local hasard, i, liste = table.Random, 0, {}
            for _, m in ipairs(affiches() or {}) do
                if CH_Mining.MineralPrices[m] then liste[#liste + 1] = CH_Mining.MineralPrices[m] end
            end
            table.Random = function(t)
                if t == CH_Mining.MineralPrices and #liste > 0 then
                    i = i + 1
                    return liste[(i - 1) % #liste + 1]
                end
                return hasard(t)
            end
            local ok, err = pcall(origMenu, ...)
            table.Random = hasard
            if not ok then ErrorNoHalt("[lp_fabrication] tableau de bord de Mining : " .. tostring(err) .. "\n") end
        end
    end

    -- 3. affichage à l'écran : même nom de hook que l'addon, donc le sien est remplacé
    hook.Add("HUDPaint", "CH_Mining.DrawMiningHUD", dessiner)
end

