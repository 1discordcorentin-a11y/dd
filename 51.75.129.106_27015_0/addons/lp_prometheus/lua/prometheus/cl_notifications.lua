-- oink.industries
-- lua source: addons/lp_prometheus/lua/prometheus/cl_notifications.lua
-- Les annonces de la boutique ont leur propre emplacement, indépendant
-- de la capsule de lp_hud. Une seule annonce est visible à la fois.
local C = Prometheus.Theme
local queue = Prometheus.Notifications
local current
local font, titleFont = "LPShopNotice", "LPShopNoticeTitle"
local scale

local function px(n)
    return math.floor(n * scale + 0.5)
end

local function setupFonts()
    scale = math.Clamp(ScrH() / 1080, 0.9, 1.6)
    surface.CreateFont(font, {font = C.font, size = px(15), weight = 600, extended = true})
    surface.CreateFont(titleFont, {font = C.font, size = px(15), weight = 800, extended = true})
end

-- Ne couper les mots que si un nom de pack dépasse toute la ligne.
local function wrap(text, limit)
    local lines, line = {}, ""
    for word in text:gmatch("%S+") do
        local nextLine = line == "" and word or line .. " " .. word
        if surface.GetTextSize(nextLine) <= limit then
            line = nextLine
        else
            if line ~= "" then table.insert(lines, line) end
            line = ""
            for _, code in utf8.codes(word) do
                local char = utf8.char(code)
                if line ~= "" and surface.GetTextSize(line .. char) > limit then
                    table.insert(lines, line)
                    line = ""
                end
                line = line .. char
            end
        end
    end
    if line ~= "" then table.insert(lines, line) end
    return lines
end

local function layout(entry)
    surface.SetFont(titleFont)
    local offset = px(48) + surface.GetTextSize(Prometheus.Notify.Header)
    surface.SetFont(font)
    local limit = math.min(px(840), ScrW() - px(36)) - offset - px(18)
    entry.lines = wrap(entry.text, math.max(px(80), limit))
    local width = 0
    for _, line in ipairs(entry.lines) do
        width = math.max(width, (surface.GetTextSize(line)))
    end
    entry.offset = offset
    entry.width = offset + width + px(18)
    entry.height = px(18) + #entry.lines * px(20)
end

setupFonts()
hook.Add("OnScreenSizeChanged", "LPShopNoticeResize", function()
    setupFonts()
    if current then layout(current) end
end)

function Prometheus.ShowNotification(text, isPurchase)
    text = utf8.force(text)
    if not text:find("%S") then return end
    table.insert(queue, {text = text, isPurchase = isPurchase, duration = math.max(1, Prometheus.Notify.ShowTime)})
end

hook.Add("HUDPaint", "LPShopNotice", function()
    local now = RealTime()
    if current and now >= current.finish then current = nil end
    if not current then
        if #queue == 0 then return end
        current = table.remove(queue, 1)
        layout(current)
        current.start = now
        current.finish = now + current.duration
        if current.isPurchase then
            surface.PlaySound("lp_prometheus/paiement.wav")
        end
    end

    local w, h = current.width, current.height
    local fade = math.min(1, (now - current.start) / 0.16, (current.finish - now) / 0.22)
    local x = math.floor((ScrW() - w) / 2)
    local y = px(26) - math.floor((1 - fade) * px(8))
    local cy = y + px(19)
    local radius = px(19)
    local previous = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(previous * fade)
    draw.RoundedBox(radius, x, y, w, h, C.noticeBorder)
    draw.RoundedBox(radius - 1, x + 1, y + 1, w - 2, h - 2, C.noticeBG)
    draw.RoundedBox(px(4), x + px(15), cy - px(4), px(8), px(8), C.gold)
    draw.SimpleText(Prometheus.Notify.Header, titleFont, x + px(31), cy, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("·", font, x + current.offset - px(9), cy, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    for i, line in ipairs(current.lines) do
        draw.SimpleText(line, font, x + current.offset, cy + (i - 1) * px(20), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    surface.SetAlphaMultiplier(previous)
end)

net.Receive("PrometheusNotification", function()
    local text = net.ReadString()
    Prometheus.ShowNotification(text, net.ReadBool())
end)

