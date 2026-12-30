-- oink.industries
-- lua source: addons/ark_boss/lua/ark_boss/cl_boss_hud.lua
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

-- Barre de vie du boss (en haut) et retour d'impact quand il frappe.
--
-- Aucun message réseau : tout est lu dans les DTVars de l'entité, qui sont déjà
-- répliquées et filtrées par le PVS. Le HUD ne coûte donc rien tant que le boss
-- dort ou qu'on est loin.

if not CLIENT then return end

local C = ARK_BOSS.CONFIG

surface.CreateFont("ArkBoss_Name", { font = "Chinese Rocks Rg", size = 34, weight = 500, antialias = true })
surface.CreateFont("ArkBoss_Sub",  { font = "Poppins",          size = 15, weight = 500, antialias = true })

local COL_BG      = Color(12, 12, 14, 220)
local COL_BORDER  = Color(0, 0, 0, 220)
local COL_FILL    = Color(168, 42, 38)
local COL_ENRAGE  = Color(228, 78, 32)
local COL_CHIP    = Color(236, 196, 120, 160)   -- vie récemment perdue
local COL_TEXT    = Color(228, 224, 216)

-- Cache d'entité : une recherche par seconde, pas une par frame.
local boss, nextFind = nil, 0
-- Le parcours de toutes les entites n'est fait que si un boss a pu apparaitre depuis la derniere recherche vide
-- (19/12/2026) : le drapeau tombe quand une recherche ne trouve aucune entite de la classe, et le ENT:Initialize
-- client du boss le releve (cl_init.lua). La recherche garde sa cadence : le boss est vu au meme moment qu'avant.
ARK_BOSS.PeutExister = true
local shown, chip, chipAt = 0, 1, 0
local alpha = 0

local function FindBoss()
    local t = CurTime()
    if t < nextFind then return boss end
    nextFind = t + 1
    boss = nil
    if not ARK_BOSS.PeutExister then return nil end
    local trouves = ents.FindByClass("ark_boss_bear")
    if trouves[1] == nil then ARK_BOSS.PeutExister = false return nil end
    for _, e in ipairs(trouves) do
        if IsValid(e) then boss = e break end
    end
    return boss
end

-- Distance au-delà de laquelle on n'affiche rien, même si le boss est éveillé.
local VIEW_DIST = 3200

hook.Add("HUDPaint", "ARK_BOSS_HealthBar", function()
    local b = FindBoss()
    local lp = LocalPlayer()

    -- L'entite arrive chez le client AVANT ses variables reseau : pendant ces
    -- quelques images, GetBossMaxHealth n'existe pas encore. On est dans
    -- HUDPaint, donc l'erreur repartait a CHAQUE image tant que le boss
    -- n'etait pas completement arrive — d'ou le deluge a chaque apparition.
    local pret = IsValid(b)
        and isfunction(b.GetBossMaxHealth)
        and isfunction(b.GetBossHealth)

    local visible = false
    if pret and IsValid(lp) and b.IsAwake and b:IsAwake() then
        visible = lp:GetPos():DistToSqr(b:GetPos()) < VIEW_DIST * VIEW_DIST
    end

    alpha = Lerp(FrameTime() * 5, alpha, visible and 1 or 0)
    -- Pas encore prete : la barre s'efface au lieu de se dessiner a vide.
    if alpha < 0.01 or not pret then return end

    local maxHP = math.max(1, b:GetBossMaxHealth() or 1)
    local frac  = math.Clamp((b:GetBossHealth() or 0) / maxHP, 0, 1)

    -- La barre descend en douceur, et une traînée claire marque ce qui vient
    -- d'être enlevé : le groupe voit l'effet de sa salve.
    if frac < shown then
        if chip < shown then chip = shown end
        chipAt = CurTime()
    end
    shown = Lerp(FrameTime() * 8, shown, frac)
    if CurTime() - chipAt > 0.5 then
        chip = Lerp(FrameTime() * 3, chip, shown)
    end

    local sw, sh = ScrW(), ScrH()
    local w, h = math.min(sw * 0.46, 900), 20
    -- En HAUT de l'ecran : le bas est deja pris par le HUD de combat, et un
    -- boss se lit mieux au-dessus de l'action.
    local x, y = (sw - w) * 0.5, math.floor(sh * 0.075)

    local a = math.floor(255 * alpha)
    local function col(c, mul)
        return Color(c.r, c.g, c.b, math.floor((c.a or 255) * alpha * (mul or 1)))
    end

    -- Cadre
    surface.SetDrawColor(col(COL_BORDER))
    surface.DrawRect(x - 3, y - 3, w + 6, h + 6)
    surface.SetDrawColor(col(COL_BG))
    surface.DrawRect(x, y, w, h)

    -- Traînée puis remplissage
    if chip > shown then
        surface.SetDrawColor(col(COL_CHIP))
        surface.DrawRect(x, y, w * chip, h)
    end
    surface.SetDrawColor(col(b and b:GetEnraged() and COL_ENRAGE or COL_FILL))
    surface.DrawRect(x, y, w * shown, h)

    -- Liseré haut, pour donner du relief sans image
    surface.SetDrawColor(255, 255, 255, math.floor(28 * alpha))
    surface.DrawRect(x, y, w * shown, 3)

    draw.SimpleText("OURS", "ArkBoss_Name", sw * 0.5, y - 8,
        Color(COL_TEXT.r, COL_TEXT.g, COL_TEXT.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

    local hp = b and b:GetBossHealth() or 0
    local sub = string.format("%d / %d", hp, maxHP)
    if b and b:GetEnraged() then sub = sub .. "   ·   ENRAGÉ" end
    draw.SimpleText(sub, "ArkBoss_Sub", sw * 0.5, y + h + 5,
        Color(COL_TEXT.r, COL_TEXT.g, COL_TEXT.b, math.floor(a * 0.75)),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

-- ── Retour d'impact : ce qu'on ressent quand il touche ──────────────────────
-- Trois couches dosees sur les degats recus : un voile rouge dans le sens du
-- coup, un flou de mouvement, et une secousse de vue. Tout s'eteint tout seul,
-- et rien ne tourne quand on n'est pas touche.
local hitAt, hitPower, hitDir = 0, 0, Vector(0, 0, 0)
local HS = ARK_BOSS.CONFIG.HitScreen

net.Receive("ARK_BossHitScreen", function()
    local dmg  = net.ReadUInt(10)
    local from = net.ReadVector()

    hitAt    = CurTime()
    -- 90 degats = pic. En dessous l'effet reste proportionnel.
    hitPower = math.Clamp(dmg / 90, 0.25, 1)

    local lp = LocalPlayer()
    if IsValid(lp) then
        local d = lp:GetPos() - from
        d.z = 0
        hitDir = d:GetNormalized()

        -- Secousse de vue vers l'arriere, comme un vrai encaissement.
        local punch = HS.punchMax * hitPower
        lp:SetViewPunchAngles(Angle(-punch, math.Rand(-punch, punch) * 0.4, 0))
    end
end)

hook.Add("HUDPaint", "ARK_BOSS_HitFlash", function()
    if not HS.enabled then return end
    local t = CurTime() - hitAt
    if t < 0 or t > HS.duration then return end

    -- Montee tres rapide, disparition douce.
    local f = 1 - (t / HS.duration)
    f = f * f

    local a = math.floor(HS.maxAlpha * f * hitPower)
    if a <= 1 then return end

    -- Voile plein, puis renforce du cote d'ou vient le coup : on sait
    -- instinctivement ou est l'ours sans avoir a le chercher.
    surface.SetDrawColor(HS.color.r, HS.color.g, HS.color.b, math.floor(a * 0.45))
    surface.DrawRect(0, 0, ScrW(), ScrH())

    local lp = LocalPlayer()
    if IsValid(lp) then
        local right = lp:EyeAngles():Right()
        local side  = hitDir:Dot(right)      -- >0 : le coup vient de la droite
        local bandW = ScrW() * 0.28
        surface.SetDrawColor(HS.color.r, HS.color.g, HS.color.b, math.floor(a * 0.8))
        if side < -0.2 then
            surface.DrawRect(ScrW() - bandW, 0, bandW, ScrH())
        elseif side > 0.2 then
            surface.DrawRect(0, 0, bandW, ScrH())
        end
    end
end)

hook.Add("RenderScreenspaceEffects", "ARK_BOSS_HitBlur", function()
    if not HS.enabled then return end
    local t = CurTime() - hitAt
    if t < 0 or t > HS.duration then return end

    local f = 1 - (t / HS.duration)
    DrawMotionBlur(0.4, math.Clamp(HS.blurMax * f * hitPower * 0.3, 0, 0.9), 0.01)
end)

