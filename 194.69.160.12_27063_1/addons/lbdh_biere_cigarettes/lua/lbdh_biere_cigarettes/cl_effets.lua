-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/lbdh_biere_cigarettes/cl_effets.lua
--[[---------------------------------------------------------------------------
    LBDH · Bière et cigarettes · effets côté client
    ---------------------------------------------------------------------------
    - Ivresse : léger flou de mouvement qui monte avec les gorgées et retombe.
    - Bouffée : brume légère quelques secondes après avoir recraché la fumée.
    - Fumée qui monte du bout de la cigarette, en vue subjective.
    Rien de tout ça ne touche aux PV.
-----------------------------------------------------------------------------]]

local BC = LBDH_BC

BC.Ivresse = BC.Ivresse or { force = 0, fin = 0 }
BC.Brume = BC.Brume or { fin = 0 }

local IVRESSE_DUREE = 20     -- secondes après la dernière gorgée
local IVRESSE_RETOMBEE = 6   -- l'effet s'efface sur les dernières secondes
local BRUME_DUREE = 4

function BC.Gorgee()
    local iv = BC.Ivresse
    local base = iv.fin > CurTime() and iv.force or 0
    iv.force = math.min(1, base + 0.34)
    iv.fin = CurTime() + IVRESSE_DUREE
end

function BC.Bouffee()
    BC.Brume.fin = CurTime() + BRUME_DUREE
end

local flou = Material("pp/blurscreen")

hook.Add("RenderScreenspaceEffects", "lbdh_biere_cigarettes", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local t = CurTime()
    if not ply:Alive() then
        BC.Ivresse.fin, BC.Brume.fin = 0, 0
        return
    end

    local iv = BC.Ivresse
    if iv.fin > t then
        local f = iv.force * math.Clamp((iv.fin - t) / IVRESSE_RETOMBEE, 0, 1)
        DrawMotionBlur(0.15, 0.5 * f, 0.01)
    end

    local reste = BC.Brume.fin - t
    if reste > 0 then
        flou:SetFloat("$blur", 1.2 * math.Clamp(reste / BRUME_DUREE, 0, 1))
        flou:Recompute()
        render.UpdateScreenEffectTexture()
        surface.SetMaterial(flou)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
    end
end)

--[[---------------------------------------------------------------------------
    Fumée du bout de la cigarette (vue subjective) : un ruban de points qui
    montent, partant de l'attache 1 du modèle de vue. Les décalages viennent
    de l'addon d'origine, calés sur v_cig.mdl.
-----------------------------------------------------------------------------]]

local matFumee = Material("trails/smoke")
local points = {}
local prochainPoint = 0

local function ajouterPoint(wep, vm)
    local att = vm:GetAttachment(1)
    if not att then return end
    local a = att.Ang
    local pos = att.Pos + a:Right() * -5.92 + a:Up() * -2.61
    if wep.AllumageEnCours then pos = pos + a:Up() * -1.2 + a:Forward() * -2 end
    if wep.BouffeeEnCours then pos = pos + a:Up() * 2.15 + a:Right() * 0.9 + a:Forward() * -0.13 end
    if wep:GetRecue() then pos = pos + a:Right() * -0.9 end
    points[#points + 1] = { pos = pos, vel = a:Right() * 2, debut = CurTime() }
end

hook.Add("PostDrawOpaqueRenderables", "lbdh_cigarettes_fumee", function(profondeur, ciel)
    if profondeur or ciel then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local wep = ply:GetActiveWeapon()
    if not (IsValid(wep) and wep.LBDH_Cigarette and wep:GetAllumee()) or not ply:Alive()
        or ply:InVehicle() or ply:WaterLevel() > 2 or ply:GetViewEntity() ~= ply then
        if #points > 0 then points = {} end
        return
    end
    local vm = ply:GetViewModel()
    if not IsValid(vm) then return end

    local t = CurTime()
    if t > prochainPoint then
        ajouterPoint(wep, vm)
        prochainPoint = t + 0.1
    end
    local dt = FrameTime()
    for i = #points, 1, -1 do
        local p = points[i]
        if t > p.debut + 1 then
            table.remove(points, i)
        else
            p.pos = p.pos + p.vel * dt
            p.vel = p.vel + Vector(math.Rand(-4, 4), math.Rand(-4, 4), 10) * 0.005
        end
    end

    local n = #points
    if n < 2 then return end
    render.SetMaterial(matFumee)
    render.StartBeam(n)
    for i, p in ipairs(points) do
        render.AddBeam(p.pos, 2 * (1 - i / n), i / n, Color(255, 255, 255, math.max(0, 1 - (t - p.debut)) * 64))
    end
    render.EndBeam()
end)

