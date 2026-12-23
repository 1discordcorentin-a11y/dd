-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/client/cl_ld_voice_distances.lua
local hookID = "LD.Misc.VoiceDistances"
local shortRange, freeRange, eyeHeightLimit = 160, 550, 64
local shortColor = Color(240, 186, 98)
local freeColor = Color(120, 195, 235)
local origin, eyeZ

-- Retire les repères et les hooks de rendu locaux.
local function stopPreview()
    origin = nil
    hook.Remove("PostDrawTranslucentRenderables", hookID)
    hook.Remove("HUDPaint", hookID)
end

-- Dessine les deux rayons 3D autour du point de départ, y compris derrière une cloison.
local function drawRanges(depth, skybox)
    if depth or skybox then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsAdmin() then
        stopPreview()
        return
    end
    render.DrawWireframeSphere(origin, shortRange, 24, 12, shortColor, true)
    render.DrawWireframeSphere(origin, freeRange, 32, 16, freeColor, true)
end

-- Affiche la distance 3D depuis le repère et l'écart de hauteur entre les yeux.
local function drawReadings()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsAdmin() then
        stopPreview()
        return
    end
    local x, y = ScrW() / 2, ScrH() * 0.19
    local distance = ply:GetPos():Distance(origin)
    local height = math.abs(ply:EyePos().z - eyeZ)
    draw.SimpleTextOutlined("Test voix   ·   Portée courte 160   /   Portée libre 550",
        "LD.Subhead", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
    draw.SimpleTextOutlined(string.format("Distance %.1f u   ·   Écart vertical des yeux %.1f / %d u",
        distance, height, eyeHeightLimit), "LD.Subhead", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
end

-- La commande fixe le départ à la position de l'admin, puis éteint l'outil au second appel.
stopPreview()
concommand.Add("ld_voice_distances", function()
    if origin then
        stopPreview()
        return
    end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsAdmin() then return end
    origin, eyeZ = ply:GetPos(), ply:EyePos().z
    hook.Add("PostDrawTranslucentRenderables", hookID, drawRanges)
    hook.Add("HUDPaint", hookID, drawReadings)
end)

