-- oink.industries
-- lua source: lua/scp_2521/capture/cl_witness_effect.lua
-- Effet d'écran des témoins : flou sombre à l'apparition de SCP-2521, qui s'estompe jusqu'à disparaître.
-- Les destinataires sont choisis par le serveur (sv_witness.lua) : la victime ne reçoit jamais ce message.
SCP_2521 = SCP_2521 or {}

local cfg = SCP_2521.Config.Witness
local BLUR = Material("pp/blurscreen")

local witnessStart -- CurTime() du début de l'effet, nil sinon

--- Calcule l'intensité courante de l'effet : maximale au début, puis fondu de disparition.
-- @param now number : CurTime() courant
-- @return number : intensité entre 0 et 1
local function ComputeIntensity(now)
    if not witnessStart then return 0 end

    local fraction = (now - witnessStart) / cfg.Duration
    if fraction >= 1 then return 0 end

    return 1 - math.ease.InQuad(math.max(fraction, 0))
end

--- Floute l'image affichée, en plusieurs passes d'intensité croissante.
-- @param intensity number : intensité entre 0 et 1
-- @param w number : largeur de l'écran
-- @param h number : hauteur de l'écran
-- @return nil
local function DrawBlur(intensity, w, h)
    surface.SetMaterial(BLUR)
    surface.SetDrawColor(255, 255, 255, 255)

    for pass = 1, cfg.BlurPasses do
        BLUR:SetFloat("$blur", cfg.Blur * intensity * pass / cfg.BlurPasses)
        BLUR:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, w, h)
    end
end

net.Receive(SCP_2521.Capture.NET_WITNESS, function()
    witnessStart = CurTime()
end)

hook.Add("HUDPaintBackground", "scp_2521_witness_blur", function()
    local intensity = ComputeIntensity(CurTime())
    if intensity <= 0 then
        witnessStart = nil
        return
    end

    local w, h = ScrW(), ScrH()
    DrawBlur(intensity, w, h)

    surface.SetDrawColor(0, 0, 0, 255 * cfg.Darkness * intensity)
    surface.DrawRect(0, 0, w, h)
end)

