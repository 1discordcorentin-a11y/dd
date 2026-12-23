-- oink.industries
-- lua source: lua/scp_2521/capture/sh_capture.lua
-- Définitions partagées d'un enlèvement : nom de la variable réseau et chronologie des phases.
SCP_2521 = SCP_2521 or {}
SCP_2521.Capture = SCP_2521.Capture or {}

-- Variable NW2 posée sur la cible (joueur ou entité tierce) : CurTime() du début de l'enlèvement, 0 sinon.
SCP_2521.Capture.NW_START = "scp_2521_capture_start"

-- Message serveur → client, sans charge utile : le destinataire voit SCP-2521 apparaître à proximité.
SCP_2521.Capture.NET_WITNESS = "scp_2521_capture_witness"

SCP_2521.Capture.PHASE_APPEAR = "appear"
SCP_2521.Capture.PHASE_GRAB = "grab"
SCP_2521.Capture.PHASE_VANISH = "vanish"
SCP_2521.Capture.PHASE_LEAVE = "leave"
SCP_2521.Capture.PHASE_DONE = "done"

--- Retourne l'instant de fin de chaque phase, relatif au début de l'enlèvement.
-- @return table : { appearEnd = number, grabEnd = number, vanishEnd = number, leaveEnd = number } en secondes
function SCP_2521.Capture.GetTimeline()
    local d = SCP_2521.Config.Durations
    local appearEnd = d.Appear
    local grabEnd = appearEnd + d.Grab
    local vanishEnd = grabEnd + d.Vanish

    return { appearEnd = appearEnd, grabEnd = grabEnd, vanishEnd = vanishEnd, leaveEnd = vanishEnd + d.Leave }
end

--- Détermine la phase en cours et son avancement.
-- @param elapsed number : secondes écoulées depuis le début de l'enlèvement
-- @return string, number : identifiant de phase (SCP_2521.Capture.PHASE_*), avancement dans la phase entre 0 et 1
function SCP_2521.Capture.GetPhase(elapsed)
    local tl = SCP_2521.Capture.GetTimeline()
    local C = SCP_2521.Capture

    if elapsed < tl.appearEnd then
        return C.PHASE_APPEAR, math.Clamp(elapsed / tl.appearEnd, 0, 1)
    elseif elapsed < tl.grabEnd then
        return C.PHASE_GRAB, (elapsed - tl.appearEnd) / (tl.grabEnd - tl.appearEnd)
    elseif elapsed < tl.vanishEnd then
        return C.PHASE_VANISH, (elapsed - tl.grabEnd) / (tl.vanishEnd - tl.grabEnd)
    elseif elapsed < tl.leaveEnd then
        return C.PHASE_LEAVE, (elapsed - tl.vanishEnd) / (tl.leaveEnd - tl.vanishEnd)
    end

    return C.PHASE_DONE, 1
end

