-- oink.industries
-- lua source: addons/lbdh_reco/lua/lbdh_reco/cl_marks.lua
LBDH_Reco = LBDH_Reco or {}

local C = LBDH_Reco.Config

-- [id] = {id, kind, pos, expire, label, scout}
LBDH_Reco.Marks = LBDH_Reco.Marks or {}

surface.CreateFont("LBDH_Reco_Marker", { font = "Roboto", size = 17, weight = 600 })
surface.CreateFont("LBDH_Reco_Small",  { font = "Roboto", size = 14, weight = 400 })
surface.CreateFont("LBDH_Reco_Hint",   { font = "Roboto", size = 19, weight = 600 })

local color_shadow = Color(0, 0, 0, 230)

--[[---------------------------------------------------------------------------
    Réception
-----------------------------------------------------------------------------]]

local function ReadMark()
    local m = {}
    m.id     = net.ReadUInt(16)
    m.kind   = net.ReadString()
    m.pos    = net.ReadVector()
    m.expire = CurTime() + net.ReadFloat()
    m.label  = net.ReadString()
    m.scout  = net.ReadString()
    m.ent    = net.ReadEntity() -- peut être NULL : cible hors PVS, ou déjà détruite
    return m
end

net.Receive("LBDH_Reco_Add", function()
    local m = ReadMark()
    local ping = net.ReadBool()

    LBDH_Reco.Marks[m.id] = m

    if ping and C.PingSound and C.PingSound ~= "" then
        surface.PlaySound(C.PingSound)
    end
end)

net.Receive("LBDH_Reco_Full", function()
    LBDH_Reco.Marks = {}

    for _ = 1, net.ReadUInt(8) do
        local m = ReadMark()
        LBDH_Reco.Marks[m.id] = m
    end
end)

net.Receive("LBDH_Reco_Remove", function()
    LBDH_Reco.Marks[net.ReadUInt(16)] = nil
end)

-- Les marquages expirent d'eux-mêmes côté client : le serveur n'a pas à
-- diffuser un message réseau par repère éteint.
function LBDH_Reco.ActiveMarks()
    local now = CurTime()
    local out = {}

    for id, m in pairs(LBDH_Reco.Marks) do
        if m.expire <= now then
            LBDH_Reco.Marks[id] = nil
        else
            out[#out + 1] = m
        end
    end

    return out
end

--[[---------------------------------------------------------------------------
    Dessin des repères
-----------------------------------------------------------------------------]]

function LBDH_Reco.KindData(kind)
    return LBDH_Reco.Kinds[kind] or LBDH_Reco.Kinds.infantry
end

-- Compte à rebours restant, formaté court ("1:05", "42s").
function LBDH_Reco.Countdown(m)
    local left = math.max(math.ceil(m.expire - CurTime()), 0)
    if left >= 60 then
        return string.format("%d:%02d", math.floor(left / 60), left % 60)
    end
    return left .. "s"
end

-- Les 5 dernières secondes, le repère clignote pour annoncer sa disparition.
function LBDH_Reco.MarkAlpha(m)
    local left = m.expire - CurTime()
    if left > 5 then return 255 end
    return 90 + math.abs(math.sin(CurTime() * 5)) * 165
end

local function DrawIcon(kind, x, y, size, alpha)
    local col = LBDH_Reco.KindData(kind).color

    draw.NoTexture()

    if kind == "vehicle" then
        -- Blindé : hexagone allongé, lisible même petit.
        local w, h = size * 1.25, size * 0.8
        local function hexagon(s)
            return {
                { x = x - w - s,     y = y },
                { x = x - w * 0.5,   y = y - h - s },
                { x = x + w * 0.5,   y = y - h - s },
                { x = x + w + s,     y = y },
                { x = x + w * 0.5,   y = y + h + s },
                { x = x - w * 0.5,   y = y + h + s },
            }
        end

        surface.SetDrawColor(0, 0, 0, alpha)
        surface.DrawPoly(hexagon(2))

        surface.SetDrawColor(col.r, col.g, col.b, alpha)
        surface.DrawPoly(hexagon(0))
    else
        -- Infanterie : losange.
        local function diamond(s)
            return {
                { x = x,         y = y - size - s },
                { x = x + size + s, y = y },
                { x = x,         y = y + size + s },
                { x = x - size - s, y = y },
            }
        end

        surface.SetDrawColor(0, 0, 0, alpha)
        surface.DrawPoly(diamond(2))

        surface.SetDrawColor(col.r, col.g, col.b, alpha)
        surface.DrawPoly(diamond(0))
    end
end

LBDH_Reco.DrawIcon = DrawIcon

--[[---------------------------------------------------------------------------
    Repères 3D en jeu
-----------------------------------------------------------------------------]]

if C.WorldMarkers then
    local maxDistSqr = C.WorldMarkerMaxDist ^ 2

    hook.Add("HUDPaint", "LBDH_Reco_WorldMarkers", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local eyes = ply:EyePos()

        for _, m in ipairs(LBDH_Reco.ActiveMarks()) do
            local pos = m.pos + Vector(0, 0, 60)

            local distSqr = eyes:DistToSqr(pos)
            if distSqr > maxDistSqr then continue end

            local scr = pos:ToScreen()
            if not scr.visible then continue end

            local alpha = LBDH_Reco.MarkAlpha(m)
            local col   = LBDH_Reco.KindData(m.kind).color

            DrawIcon(m.kind, scr.x, scr.y, 7, alpha)

            -- Même facteur unités -> mètres que le télémètre des jumelles
            -- d'origine, pour que les deux distances concordent.
            local dist = math.Round(math.sqrt(distSqr) * 0.024)
            draw.SimpleTextOutlined(m.label, "LBDH_Reco_Marker", scr.x, scr.y + 16,
                Color(col.r, col.g, col.b, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_shadow)
            draw.SimpleTextOutlined(dist .. " m  ·  " .. LBDH_Reco.Countdown(m), "LBDH_Reco_Small", scr.x, scr.y + 31,
                Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_shadow)
        end
    end)
end

--[[---------------------------------------------------------------------------
    Liserés

    Rouge : la cible que le prochain [R] marquerait. Vert : une cible déjà
    marquée. Les deux ne s'affichent qu'à la lunette des jumelles reco.
-----------------------------------------------------------------------------]]

-- Les jumelles reco actuellement à la lunette, sinon nil.
local function ZoomedRecoWeapon(ply)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or not wep.LBDH_Reco or not wep.Zoom_InZoom then return nil end
    return wep
end

LBDH_Reco.ZoomedRecoWeapon = ZoomedRecoWeapon

if C.HaloTarget or C.HaloMarked then
    local col_target = Color(255, 60, 60)
    local col_marked = Color(60, 255, 90)

    -- FindTarget fait une trace + une recherche en sphère : inutile de la
    -- refaire à chaque frame, la visée ne bouge pas à cette vitesse.
    local cachedTarget, cachedAt = NULL, 0

    local function CurrentTarget(ply)
        if CurTime() - cachedAt < 0.1 then return cachedTarget end

        cachedAt = CurTime()
        cachedTarget = LBDH_Reco.FindTarget(ply) or NULL

        return cachedTarget
    end

    hook.Add("PreDrawHalos", "LBDH_Reco_Halos", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ZoomedRecoWeapon(ply) then return end

        -- Même condition que le serveur : un liseré sur un job non-reco
        -- annoncerait un marquage que TryMark refusera.
        if not LBDH_Reco.CanMark(ply) then return end

        local isMarked = {}

        if C.HaloMarked then
            local marked = {}

            for _, m in ipairs(LBDH_Reco.ActiveMarks()) do
                if IsValid(m.ent) then
                    marked[#marked + 1] = m.ent
                    isMarked[m.ent] = true
                end
            end

            if #marked > 0 then
                halo.Add(marked, col_marked, 2, 2, 1, true, false)
            end
        end

        if C.HaloTarget then
            local target = CurrentTarget(ply)

            -- Une cible déjà marquée reste verte : le rouge annonce ce qui
            -- n'est pas encore repéré.
            if IsValid(target) and not isMarked[target] then
                halo.Add({ target }, col_target, 2, 2, 1, true, false)
            end
        end
    end)
end

--[[---------------------------------------------------------------------------
    Surcouche des jumelles de reconnaissance

    Appelée depuis le DrawHUD de chaque SWEP reco, par-dessus l'overlay
    d'origine : réticule de désignation + rappel de la touche.
-----------------------------------------------------------------------------]]

function LBDH_Reco.DrawBinocularOverlay(swep)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local w, h = ScrW(), ScrH()
    local cx, cy = w * 0.5, h * 0.5

    local canMark = LBDH_Reco.CanMark(ply)
    local col = canMark and Color(255, 225, 130, 200) or Color(190, 190, 190, 120)

    -- Réticule de désignation : quatre équerres autour du centre.
    surface.SetDrawColor(col)
    local gap, len, thick = 14, 9, 2
    surface.DrawRect(cx - gap - len, cy - thick * 0.5, len, thick)
    surface.DrawRect(cx + gap,       cy - thick * 0.5, len, thick)
    surface.DrawRect(cx - thick * 0.5, cy - gap - len, thick, len)
    surface.DrawRect(cx - thick * 0.5, cy + gap,       thick, len)

    -- Ne jamais rester muet : sans ce message, un job non-reco voit un réticule
    -- sans explication et conclut à une panne.
    if not canMark then
        draw.SimpleTextOutlined("Repérage réservé à la reconnaissance", "LBDH_Reco_Hint",
            cx, h * 0.5 + 90, Color(190, 190, 190),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_shadow)
        return
    end

    local ready = (swep.LBDH_NextMarkHint or 0) <= CurTime()
    local text  = ready and "[R]  Marquer la cible" or "Rechargement du repérage..."

    draw.SimpleTextOutlined(text, "LBDH_Reco_Hint", cx, h * 0.5 + 90,
        ready and Color(255, 225, 130) or Color(160, 160, 160),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_shadow)
end

