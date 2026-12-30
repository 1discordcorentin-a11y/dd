-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_9_combo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : L'OR REPOND A L'OR (client). Quand deux techniques se combinent, l'or brille plus fort la ou elles se
-- rejoignent, avec le scintillement et le grondement du kit. Commun a tous les combos.

if SERVER then return end

local OR = SAKIN_OR
local M = OR.M
local Lisse, Acc, GrainMat = OR.Lisse, OR.Acc, OR.GrainMat
local Rand, cos, sin, TAU = math.Rand, math.cos, math.sin, math.pi * 2
local VIE = 1.1
local ECLATS = {}
local pT, vT, COL = Vector(), Vector(), Color(255, 214, 130, 255)

SAKIN_COMBO = SAKIN_COMBO or {}
function SAKIN_COMBO.Briller(pos)
    if pos:DistToSqr(EyePos()) > OR.DIST_MAX2 * 2 then return end
    if #ECLATS >= 4 then ECLATS[1].em:Finish() table.remove(ECLATS, 1) end
    ECLATS[#ECLATS + 1] = { pos = pos, t0 = CurTime(), acc = {}, em = ParticleEmitter(pos, false) }
    OR.Son(SAKIN_CERCUEIL_ECLATE and SAKIN_CERCUEIL_ECLATE(pos) and "combo_dette" or "combo_signe", pos)
    util.ScreenShake(pos, 3, 10, 0.5, 1100)
    OR.Reveiller()
end

net.Receive("Ark_Sakin_Combo", function() SAKIN_COMBO.Briller(net.ReadVector()) end)

OR.Module("combo", {
    maj = function(now, dt)
        for i = #ECLATS, 1, -1 do
            local e = ECLATS[i]
            local k = (now - e.t0) / VIE
            if k > 1 then
                e.em:Finish()
                table.remove(ECLATS, i)
            else
                -- les grains d'or convergent, puis montent
                for _ = 1, Acc(e, "g", 170 * (1 - k), dt) do
                    local a, r = Rand(0, TAU), Rand(90, 190)
                    pT:SetUnpacked(e.pos.x + cos(a) * r, e.pos.y + sin(a) * r, e.pos.z + Rand(-40, 60))
                    vT:SetUnpacked(-cos(a) * r * 1.6, -sin(a) * r * 1.6, Rand(80, 260))
                    GrainMat(e.em, pT, vT, Rand(0.5, 0.9), Rand(1.8, 4.5), Rand(0.7, 1))
                end
                local dl = DynamicLight(36250 + i)
                if dl then
                    dl.pos = e.pos dl.r, dl.g, dl.b = 255, 196, 96
                    dl.brightness = 3.5 * (1 - Lisse(k)) dl.size = 620 dl.decay = 1200 dl.dietime = now + 0.1
                end
            end
        end
        return #ECLATS > 0
    end,
    lumiere = function(now)
        if #ECLATS == 0 or not M.etoile then return end
        render.SetMaterial(M.etoile)
        for _, e in ipairs(ECLATS) do
            local k = (now - e.t0) / VIE
            local f = Lisse(k / 0.15) * (1 - Lisse((k - 0.15) / 0.85))
            COL.a = 200 * f
            render.DrawSprite(e.pos, 150 + 260 * f, 150 + 260 * f, COL)
        end
    end,
})

