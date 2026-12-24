-- oink.industries
-- lua source: lua/scp_2521/capture/cl_fade.lua
-- Fondu de disparition des cibles enlevées, visible par tous les joueurs proches.
-- Les cibles sont des joueurs ou des entités tierces : on ne modifie pas leur code, on encadre leur rendu.
SCP_2521 = SCP_2521 or {}

local NW_START = SCP_2521.Capture.NW_START
local fading = {}       -- [Entity cible] = CurTime() du début de l'enlèvement
local fadedWeapons = {} -- [Player] = arme tenue au moment de l'enlèvement

--- Calcule l'opacité courante d'une cible.
-- @param start number : CurTime() du début de l'enlèvement
-- @return number : opacité entre 0 et 1
local function TargetAlpha(start)
    return SCP_2521.Capture.GetTargetAlpha(CurTime() - start)
end

--- Encadre le rendu d'une entité tierce pour lui appliquer le fondu, en conservant son éventuel RenderOverride.
-- @param ent Entity : entité à estomper
-- @param start number : CurTime() du début de l'enlèvement
-- @return nil
local function ApplyFade(ent, start)
    ent.Scp2521PreviousRenderOverride = ent.RenderOverride
    ent.RenderOverride = function(self, flags)
        local alpha = TargetAlpha(start)
        if alpha <= 0 then return end

        render.SetBlend(alpha)
        local previous = self.Scp2521PreviousRenderOverride
        if previous then previous(self, flags) else self:DrawModel(flags) end
        render.SetBlend(1)
    end
end

--- Rend à une entité son rendu d'origine.
-- @param ent Entity : entité estompée
-- @return nil
local function RemoveFade(ent)
    ent.RenderOverride = ent.Scp2521PreviousRenderOverride
    ent.Scp2521PreviousRenderOverride = nil
end

--- Démarre le fondu d'une cible (et de l'arme tenue s'il s'agit d'un joueur).
-- @param ent Entity : cible de l'enlèvement
-- @param start number : CurTime() du début de l'enlèvement
-- @return nil
local function StartFade(ent, start)
    if fading[ent] then return end
    fading[ent] = start

    if not ent:IsPlayer() then
        ApplyFade(ent, start)
        return
    end

    local weapon = ent:GetActiveWeapon()
    if IsValid(weapon) then
        ApplyFade(weapon, start)
        fadedWeapons[ent] = weapon
    end
end

--- Arrête le fondu d'une cible (fin ou annulation de l'enlèvement).
-- @param ent Entity : cible de l'enlèvement
-- @return nil
local function StopFade(ent)
    if not fading[ent] then return end
    fading[ent] = nil

    if not ent:IsPlayer() then
        RemoveFade(ent)
        return
    end

    local weapon = fadedWeapons[ent]
    fadedWeapons[ent] = nil
    if IsValid(weapon) then RemoveFade(weapon) end
end

hook.Add("EntityNetworkedVarChanged", "scp_2521_fade_track", function(ent, name, oldValue, newValue)
    if name ~= NW_START then return end

    if isnumber(newValue) and newValue > 0 then
        StartFade(ent, newValue)
    else
        StopFade(ent)
    end
end)

hook.Add("EntityRemoved", "scp_2521_fade_cleanup", function(ent)
    fading[ent] = nil
    fadedWeapons[ent] = nil
end)

hook.Add("PrePlayerDraw", "scp_2521_fade_player_begin", function(ply)
    local start = fading[ply]
    if not start then return end

    local alpha = TargetAlpha(start)
    if alpha <= 0 then return true end -- totalement estompé : le joueur n'est plus dessiné

    render.SetBlend(alpha)
end)

hook.Add("PostPlayerDraw", "scp_2521_fade_player_end", function(ply)
    if fading[ply] then render.SetBlend(1) end
end)

