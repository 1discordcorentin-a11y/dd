-- oink.industries
-- lua source: lua/scp_2521/capture/cl_timeline.lua
-- Valeurs de rendu dérivées de la chronologie d'un enlèvement (opacités, couverture de l'écran).
SCP_2521 = SCP_2521 or {}
SCP_2521.Capture = SCP_2521.Capture or {}

--- Opacité de SCP-2521 : fondu d'apparition, opaque pendant la saisie, fondu de disparition.
-- @param elapsed number : secondes écoulées depuis le début de l'enlèvement
-- @return number : opacité entre 0 et 1
function SCP_2521.Capture.GetEntityAlpha(elapsed)
    local C = SCP_2521.Capture
    local phase, fraction = C.GetPhase(elapsed)

    if phase == C.PHASE_APPEAR then return fraction end
    if phase == C.PHASE_LEAVE then return 1 - fraction end
    if phase == C.PHASE_DONE then return 0 end

    return 1
end

--- Opacité de la cible : opaque jusqu'à la fin de la saisie, puis fondu de disparition.
-- @param elapsed number : secondes écoulées depuis le début de l'enlèvement
-- @return number : opacité entre 0 et 1
function SCP_2521.Capture.GetTargetAlpha(elapsed)
    local C = SCP_2521.Capture
    local phase, fraction = C.GetPhase(elapsed)

    if phase == C.PHASE_APPEAR or phase == C.PHASE_GRAB then return 1 end
    if phase == C.PHASE_VANISH then return 1 - fraction end

    return 0
end

--- Couverture de l'écran de la victime : de 0 au début de l'enlèvement à 1 (noir complet) à la fin de sa disparition.
-- @param elapsed number : secondes écoulées depuis le début de l'enlèvement
-- @return number : couverture entre 0 et 1
function SCP_2521.Capture.GetScreenCoverage(elapsed)
    return math.Clamp(elapsed / SCP_2521.Capture.GetTimeline().vanishEnd, 0, 1)
end

