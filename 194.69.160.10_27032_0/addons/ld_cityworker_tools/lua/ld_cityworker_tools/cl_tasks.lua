-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/ld_cityworker_tools/cl_tasks.lua
local config = LDCityWorkerTools
local task
local progress = 0
local detailDistance = 120
local accent = Color(196, 168, 140)
local metal = Color(53, 58, 61)
local steel = Color(106, 113, 118)
local dark = Color(33, 36, 39)
local water = Color(88, 132, 155, 175)
local oil = Color(58, 46, 34, 215)
local dust = Color(152, 138, 116, 165)
local residue = Color(120, 139, 94, 195)
local fault = Color(194, 59, 59)

net.Receive("LDCityWorkerTools.Task", function()
    progress = 0
    task = nil
    if not net.ReadBool() then return end

    local kind = net.ReadString()
    local pos = net.ReadVector()
    local normal = net.ReadNormal()
    local definition = config.Catalog[kind]
    if not definition then return end

    local angles = normal:Angle()
    angles:RotateAroundAxis(angles:Right(), -90)
    task = {
        kind = kind,
        definition = definition,
        pos = pos,
        surface = pos + normal * 0.8,
        angles = angles,
    }
end)

net.Receive("LDCityWorkerTools.Progress", function()
    progress = net.ReadUInt(7) / 100
end)

-- Dessine le détail du poste mural dans le repère 3D2D de la surface.
local function drawWallDefect(kind)
    if kind == "bride" or kind == "fissure" then
        draw.RoundedBox(6, -38, -12, 76, 24, metal)
        if kind == "bride" then
            draw.RoundedBox(4, -12, -20, 24, 40, steel)
            draw.RoundedBox(2, -15, -3, 30, 6, dark)
        else
            draw.RoundedBox(1, -8, -8, 16, 5, dark)
            draw.RoundedBox(1, -2, -4, 12, 5, dark)
        end
        draw.RoundedBox(3, -3, 6, 6, 21, water)
        draw.RoundedBox(3, -3, 30, 6, 10, water)
    elseif kind == "boulon" or kind == "charniere" then
        local tall = kind == "charniere"
        draw.RoundedBox(5, -15, tall and -24 or -15, 30, tall and 48 or 30, steel)
        draw.RoundedBox(4, -6, -6, 12, 12, dark)
        draw.RoundedBox(1, -4, -2, 8, 4, fault)
    else
        draw.RoundedBox(5, -28, -22, 56, 44, metal)
        draw.RoundedBox(3, -23, -17, 46, 34, dark)
        if kind == "grille" then
            for y = -14, 14, 7 do
                draw.RoundedBox(1, -19, y, 38, 3, steel)
            end
        elseif kind == "support" then
            draw.RoundedBox(3, -19, -13, 37, 7, steel)
            draw.RoundedBox(3, -19, -13, 8, 28, steel)
        elseif kind == "joint" then
            draw.RoundedBox(2, -19, -13, 38, 4, steel)
            draw.RoundedBox(2, -19, 9, 29, 4, steel)
        elseif kind == "capot" then
            draw.RoundedBox(3, -16, -12, 38, 28, steel)
        else
            draw.RoundedBox(1, -19, -12, 38, 4, steel)
            draw.RoundedBox(1, -19, 9, 26, 4, steel)
        end
        draw.RoundedBox(2, -3, -3, 6, 6, fault)
    end
end

-- Dessine le défaut sur la surface visée du poste, côté joueur assigné.
hook.Add("PostDrawTranslucentRenderables", "LDCityWorkerTools.Defect", function(depth, sky, sky3D)
    if depth or sky or sky3D or not task or EyePos():DistToSqr(task.pos) > 400 * 400 then return end

    cam.Start3D2D(task.surface, task.angles, 0.15)
    if task.kind == "decombres" then
        draw.RoundedBox(4, -52, -15, 41, 32, metal)
        draw.RoundedBox(5, -12, -32, 62, 42, steel)
        draw.RoundedBox(3, -23, 12, 34, 30, dark)
        draw.RoundedBox(3, 29, 15, 24, 21, metal)
    elseif task.definition.floor then
        local tint = water
        if task.kind == "huile" then tint = oil end
        if task.kind == "traces" then tint = residue end
        if task.kind == "poussiere" then tint = dust end
        local size = 1 - progress * 0.8
        draw.RoundedBox(20, -88 * size, -50 * size, 176 * size, 100 * size, tint)
        draw.RoundedBox(14, -33 * size, 28 * size, 100 * size, 48 * size, tint)
    else
        drawWallDefect(task.kind)
    end
    cam.End3D2D()
end)

-- Affiche la destination, l'outil requis et la progression validée par le serveur.
hook.Add("HUDPaint", "LDCityWorkerTools.Task", function()
    local ui = _G.LDUI
    if not task or not ui or not ui.S or not ui.PaintBevel then return end

    local scale, colors = ui.S, ui.C
    local distanceSqr = EyePos():DistToSqr(task.pos)
    if distanceSqr <= detailDistance * detailDistance then
        local width, height = scale(370), scale(65)
        local x, y = (ScrW() - width) / 2, ScrH() * 0.77
        ui.PaintBevel(x, y, width, height, scale(7), colors.surface, colors.border)
        draw.SimpleText(task.definition.label, "LD.Body", x + scale(13), y + scale(9), colors.text)
        draw.SimpleText(task.definition.toolName .. " · Maintenir le clic gauche", "LD.Small",
            x + scale(13), y + scale(29), colors.text)
        draw.RoundedBox(0, x + scale(13), y + scale(52), width - scale(26), scale(3), colors.border)
        draw.RoundedBox(0, x + scale(13), y + scale(52), (width - scale(26)) * progress, scale(3), accent)
    end

    local marker = task.surface:ToScreen()
    if not marker.visible or marker.x < scale(18) or marker.x > ScrW() - scale(18)
        or marker.y < scale(18) or marker.y > ScrH() - scale(24) then return end

    local distance = math.floor(math.sqrt(distanceSqr) * 0.0254 + 0.5)
    local size = scale(9)
    ui.PaintBevel(marker.x - size / 2, marker.y - size / 2, size, size, scale(2), accent)
    if distance > 1 then
        draw.SimpleText(distance .. " m", "LD.Small", marker.x, marker.y + size, colors.text, TEXT_ALIGN_CENTER)
    end
end)

