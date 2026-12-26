-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_precache.lua
--[[ LimuleLib v2 — précache progressif (anti-pic CPU).
     Déclare des modèles via LimuleLib.Precache.Add(liste | string).
     Petite barre de progression côté client. La liste de modèles est de la
     DONNÉE de jeu : elle est fournie par les addons, pas codée ici. ]]

LimuleLib = LimuleLib or {}
LimuleLib.Precache = LimuleLib.Precache or {}
LimuleLib.Precache.Queue = LimuleLib.Precache.Queue or {}

function LimuleLib.Precache.Add(models)
    if isstring(models) then models = { models } end
    if not istable(models) then return end
    for _, mdl in ipairs(models) do
        if isstring(mdl) and mdl ~= "" then
            LimuleLib.Precache.Queue[#LimuleLib.Precache.Queue + 1] = mdl
        end
    end
end

local total, current, active, alpha = 0, 0, false, 0

if CLIENT then
    -- Fallback si la toolkit UI n'est pas (encore) chargée
    local function sw(v) return LimuleLib.UI and LimuleLib.UI.ScaleW(v) or v end
    local function sh(v) return LimuleLib.UI and LimuleLib.UI.ScaleH(v) or v end

    hook.Add("HUDPaint", "LimuleLib.Precache.HUD", function()
        alpha = Lerp(FrameTime() * 4, alpha, active and 1 or 0)
        if alpha <= 0.01 then return end

        local w, h = sw(350), sh(10)
        local x = (ScrW() - w) / 2
        local y = ScrH() - sh(40)

        draw.RoundedBox(0, x, y, w, h, Color(20, 20, 25, 200 * alpha))
        surface.SetDrawColor(150, 120, 80, 50 * alpha)
        surface.DrawOutlinedRect(x, y, w, h, 1)

        local pct = total > 0 and (current / total) or 0
        draw.RoundedBox(0, x + 1, y + 1, (w - 2) * pct, h - 2, Color(180, 150, 60, 255 * alpha))

        local font = LimuleLib.UI and "LimuleLib_Font_Tiny" or "DermaDefault"
        draw.SimpleText("CHARGEMENT DES RESSOURCES (" .. current .. "/" .. total .. ")", font,
            ScrW() / 2, y - sh(10), Color(200, 200, 200, 200 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end)
end

local function run()
    local queue = LimuleLib.Precache.Queue
    total = #queue
    if total == 0 then return end

    local i, batch = 1, 3 -- 3 modèles/seconde pour lisser la charge
    if CLIENT then current, active = 0, true end

    timer.Create("LimuleLib.Precache.Timer", 1, 0, function()
        for _ = 1, batch do
            if i > total then
                if CLIENT then active = false end
                timer.Remove("LimuleLib.Precache.Timer")
                return
            end
            util.PrecacheModel(queue[i])
            if CLIENT then current = i end
            i = i + 1
        end
    end)
end

-- Délai après la connexion pour laisser le jeu respirer.
hook.Add("InitPostEntity", "LimuleLib.Precache.Run", function()
    timer.Simple(5, run)
end)

