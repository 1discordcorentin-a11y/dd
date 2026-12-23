-- oink.industries
-- lua source: addons/ld_amnesiques/lua/ld_amnesiques/cl_patient.lua
local A = LDAmnesiques
local LDUI = _G.LDUI
local periods = {}
local notice
local reaction
-- Profils visuels adaptés de medinjector et du flou du spray source.
local reactions = {
    A = {duration = 5, desaturation = 0.45, blur = 0.58, darkness = 0.04, peripheral = 0.28},
    B = {duration = 8, desaturation = 0.74, blur = 0.76, darkness = 0.09, peripheral = 0.48},
    C = {duration = 7, desaturation = 0.48, blur = 0.66, darkness = 0.06, sharpen = 1.5},
    D = {duration = 9, desaturation = 0.87, blur = 0.83, darkness = 0.13, peripheral = 0.65},
    E = {duration = 7, desaturation = 0.94, blur = 0.28, darkness = 0.05},
    F = {duration = 10, sedative = true},
    G = {duration = 7, desaturation = 0.10, blur = 0.77, darkness = 0.02, drift = 0.10, sharpen = 1.1},
    H = {duration = 8, desaturation = 0.52, blur = 0.80, darkness = 0.06, peripheral = 0.55, drift = 0.04},
    I = {duration = 9, desaturation = 0.92, blur = 0.70, darkness = 0.15, peripheral = 0.45},
}
local colorModify = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local exposure = {
    injecteur = "Vous venez de recevoir une injection amnésique.",
    spray = "Vous venez d’être exposé à un spray amnésique.",
    lanceur = "Vous venez d’être touché par une capsule amnésique.",
}

-- Carte privée non modale. Le chat garde la consigne pour une relecture après le bandeau.
local function display(id, title, text, context)
    if IsValid(notice) then notice:Remove() end
    local S, C = LDUI.S, LDUI.C
    local p = vgui.Create("DPanel")
    notice = p
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    local width = math.min(S(620), math.floor(ScrW() * 0.60))
    local maxHeight = math.floor(ScrH() * 0.24)
    p:SetSize(width, S(100))
    p:SetPos((ScrW() - width) / 2, ScrH() * 0.15)
    local color = A.Protocols[id].color
    p.Paint = function(_, w, h)
        LDUI.PaintBevel(0, 0, w, h, S(9), C.surface, C.border)
        surface.SetDrawColor(color)
        surface.DrawRect(0, S(12), S(4), h - S(24))
    end
    local y = S(12)
    local function line(value, font, tint, maxLineHeight)
        local label = vgui.Create("DLabel", p)
        label:SetPos(S(18), y)
        label:SetWide(width - S(40))
        label:SetFont(font)
        label:SetTextColor(tint)
        label:SetText(value)
        label:SetWrap(true)
        label:SetContentAlignment(7)
        label:SizeToContentsY()
        label:SetTall(math.min(label:GetTall(), S(maxLineHeight), math.max(0, maxHeight - y - S(10))))
        y = y + label:GetTall() + S(5)
    end
    line(title, "LD.Subhead", color, 42)
    line(text, "LD.Body", C.text, 84)
    if context ~= "" then line(context, "LD.Body", C.muted, 72) end
    p:SetTall(math.min(y + S(8), maxHeight))
    timer.Simple(18, function() if IsValid(p) then p:Remove() end end)
    chat.AddText(color, title .. " · ", color_white, text .. (context ~= "" and (" " .. context) or ""))
end

net.Receive("LDAmn.Patient", function()
    local event, id = net.ReadString(), net.ReadString()
    local device, context, seconds = net.ReadString(), net.ReadString(), net.ReadFloat()
    if event == "reset" then
        periods = {}
        reaction = nil
        if IsValid(notice) then notice:Remove() end
        return
    end
    local protocol = A.Protocols[id]
    if not protocol then return end
    if event == "fin" then
        periods[id] = nil
        display(id, "Fin de l’effet · Classe " .. id, protocol.ending, "")
        return
    end
    if seconds > 0 then periods[id] = CurTime() + seconds end
    reaction = {profile = reactions[id], start = CurTime()}
    if protocol.field then context = protocol.field .. " · " .. context end
    local eventText = exposure[device] or "Vous venez de subir une exposition amnésique."
    display(id, "Classe " .. id .. " · " .. protocol.name, eventText .. " " .. A.Instruction(id), context)
end)

-- Le traitement de l’image précède le HUD, qui reste net et lisible.
hook.Add("RenderScreenspaceEffects", "LDAmnesiques.Exposition", function()
    if not reaction then return end
    local elapsed = CurTime() - reaction.start
    local profile = reaction.profile
    if elapsed >= profile.duration then
        reaction = nil
        return
    end
    if profile.sedative then
        -- Paupières du sédatif de medinjector, avec un réveil à la fin de l’effet.
        local progress = math.min(elapsed / 8, 1)
        local smooth = progress * progress * (3 - 2 * progress)
        local resistance = (1 - progress * progress) * math.min(elapsed / 0.4, 1)
        local rhythm = math.sin(elapsed * (1.5 - 0.9 * progress))
        local opening = math.max(0, rhythm) * resistance * 0.7
        local tremble = math.sin(elapsed * 9) * 0.014 * resistance
        local recovery = math.min((profile.duration - elapsed) / 0.7, 1)
        local drowsiness = math.Clamp(elapsed / profile.duration, 0, 1) * recovery
        colorModify["$pp_colour_addr"] = 0
        colorModify["$pp_colour_addg"] = 0
        colorModify["$pp_colour_addb"] = 0
        colorModify["$pp_colour_brightness"] = -0.35 * drowsiness
        colorModify["$pp_colour_contrast"] = 1 - 0.3 * drowsiness
        colorModify["$pp_colour_colour"] = 1 - 0.8 * drowsiness
        DrawColorModify(colorModify)
        DrawMotionBlur(0.5 + 0.3 * drowsiness, 0.9 * math.min(elapsed / 0.6, 1) * recovery, 0.02)
        local w, h = ScrW(), ScrH()
        local closed = math.Clamp(smooth * smooth - opening - tremble, 0, 1) * recovery
        local edge = math.floor(h * 0.5 * closed)
        if edge <= 0 then return end
        cam.Start2D()
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, edge)
        surface.DrawRect(0, h - edge, w, edge)
        for offset = 1, 8 do
            surface.SetDrawColor(0, 0, 0, 200 - offset * 24)
            surface.DrawRect(0, edge + offset - 1, w, 1)
            surface.DrawRect(0, h - edge - offset, w, 1)
        end
        cam.End2D()
        return
    end
    local strength = math.min(elapsed / 0.3, (profile.duration - elapsed) / 2, 1)
    -- Teinte oscillante et contours durcis du désorientant, flou périphérique du vertige.
    local drift = (profile.drift or 0) * strength
    local swing = math.sin(elapsed * 1.4)
    colorModify["$pp_colour_addr"] = -drift * swing
    colorModify["$pp_colour_addg"] = drift * 0.45
    colorModify["$pp_colour_addb"] = drift * swing
    colorModify["$pp_colour_brightness"] = -profile.darkness * strength
    colorModify["$pp_colour_contrast"] = 1 - profile.darkness * strength
    colorModify["$pp_colour_colour"] = 1 - profile.desaturation * strength
    DrawColorModify(colorModify)
    DrawMotionBlur(0.22, profile.blur * strength, 0.012)
    if profile.peripheral then
        DrawToyTown(2, ScrH() * profile.peripheral * strength * (0.86 + 0.14 * math.sin(elapsed * 2)))
    end
    if profile.sharpen then DrawSharpen(profile.sharpen * strength, 1.6) end
end)

-- Affiche indépendamment H et I si les deux périodes sont actives.
hook.Add("HUDPaint", "LDAmnesiques.Periodes", function()
    if not next(periods) then return end
    local y = ScrH() * 0.075
    for _, id in ipairs({"H", "I"}) do
        if periods[id] then
            local t = math.max(0, math.ceil(periods[id] - CurTime()))
            local label = string.format("%s · %d min %02d s", A.Protocols[id].name, math.floor(t/60), t%60)
            draw.SimpleTextOutlined(label, "LD.Subhead", ScrW()/2, y, A.Protocols[id].color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
            y = y + LDUI.S(22)
        end
    end
end)

