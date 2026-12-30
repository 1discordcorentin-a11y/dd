-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/rita/cl_rita.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- RITA, CLIENT : l'aveuglement (voile de lumiere), l'Armure solaire (flammes d'or montantes, eclat d'invulnerabilite),
-- la Pression solaire (astre geant au-dessus de la zone, colonnes et anneaux qui ecrasent les cibles, sol dore),
-- Charge & Fire, la monture du Soleil ardent (camera, indications). Rendu du soleil : cl_rita_soleil.lua.
if SERVER then return end

local RT = ARK_RITA
local S = RT.Soleil
local Clamp, sin, cos, min, max = math.Clamp, math.sin, math.cos, math.min, math.max
local UP = Vector(0, 0, 1)
local CB = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local pa, pb = Vector(), Vector()
-- ── l'aveuglement : la lumiere a tout envahi ─────────────────────────────────────────────────────────────────
local CMB = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local aveugle = 0
hook.Add("RenderScreenspaceEffects", "ArkRita_Aveugle", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fin = lp:GetNWFloat("ArkRita_Aveugle", 0)
    local now = CurTime()
    local cible = fin > now and Clamp((fin - now) / 1.2, 0, 1) or 0
    aveugle = aveugle + (cible - aveugle) * min(1, FrameTime() * (cible > aveugle and 14 or 3))
    if aveugle < 0.01 then return end
    local k = aveugle * (0.92 + 0.08 * sin(now * 7))
    CMB["$pp_colour_brightness"] = 0.55 * k
    CMB["$pp_colour_contrast"] = 1 - 0.55 * k
    CMB["$pp_colour_colour"] = 1 - 0.6 * k
    CMB["$pp_colour_addr"] = 0.12 * k
    CMB["$pp_colour_addg"] = 0.09 * k
    DrawColorModify(CMB)
    DrawMotionBlur(0.25, 0.6 * k, 0.01)
end)
hook.Add("HUDPaintBackground", "ArkRita_Aveugle", function()
    if aveugle < 0.01 then return end
    surface.SetDrawColor(255, 246, 220, 170 * aveugle)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)

-- ── l'armure solaire : le feu epouse le corps ───────────────────────────────────────────────────────────────
-- Retour de Slayn (« on voit clairement les particules, c'est super moche ») : plus de cylindre ni de bulles. Un
-- contour de feu suit la silhouette (halo additif) et des langues de flammes animees montent des os du corps ;
-- invulnerable, le feu devient blanc-or et double.
local armures = {}
-- le feu de l'armure s'entend : une boucle de feu (enregistrement HL2) tant qu'elle brule
local sonsArmure = {}
timer.Create("ArkRita_ArmuresCl", 0.2, 0, function()
    table.Empty(armures)
    local now = CurTime()
    for _, p in ipairs(player.GetAll()) do
        local actif = p:GetNWFloat("ArkRita_Armure", 0) > now and p:Alive() and not p:IsDormant()
        if actif then armures[#armures + 1] = p end
        local s = sonsArmure[p]
        if actif and not s then
            s = CreateSound(p, "slayn/arkaia/arkaia_rita/armure_boucle.wav")
            s:SetSoundLevel(75)
            s:PlayEx(0, 100)
            s:ChangeVolume(0.7, 0.5)
            sonsArmure[p] = s
        elseif not actif and s then
            s:FadeOut(0.6)
            sonsArmure[p] = nil
        end
    end
    for p, s in pairs(sonsArmure) do
        if not IsValid(p) then s:Stop() sonsArmure[p] = nil end
    end
end)
local OS = { "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Head1",
    "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh",
    "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_R_Calf" }
local TAILLE_OS = { 1.0, 1.25, 1.2, 0.9, 0.8, 0.8, 0.7, 0.7, 0.6, 0.6, 0.9, 0.9, 0.75, 0.75 }
local pc, pd = Vector(), Vector()
local oeilA = Vector()
local function Quad(a, b, c, d, r, g, bl, al)
    mesh.Position(a) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
    mesh.Position(b) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
    mesh.Position(c) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
    mesh.Position(d) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
end
local defilA = Matrix()
local vdefA = Vector()
local function FlammesCorps(p, now, a, inv)
    local M = S.MAT_FLAMME
    if not M then return end
    vdefA:SetUnpacked(now * 0.07, now * 1.5, 0)
    defilA:Identity() defilA:SetTranslation(vdefA)
    M:SetMatrix("$detailtexturetransform", defilA)
    render.SetMaterial(M)
    oeilA:Set(EyePos())
    mesh.Begin(MATERIAL_QUADS, #OS * 2)
    for k, nom in ipairs(OS) do
        local b = p:LookupBone(nom)
        local m = b and p:GetBoneMatrix(b)
        local o = m and m:GetTranslation()
        if o then
            for j = 0, 1 do
                local dx, dy = oeilA.x - o.x, oeilA.y - o.y
                local l = math.sqrt(dx * dx + dy * dy) + 0.001
                local tx, ty = -dy / l, dx / l
                local f = 0.7 + 0.45 * sin(now * (6 + k) + k * 1.9 + j * 2.4)
                local h = (inv and 64 or 46) * TAILLE_OS[k] * f
                local w = (inv and 20 or 14) * TAILLE_OS[k]
                local ox = j == 0 and 0 or (sin(now * 3 + k) * 6)
                pa:SetUnpacked(o.x - tx * w * 0.5 + tx * ox, o.y - ty * w * 0.5 + ty * ox, o.z - h * 0.25)
                pb:SetUnpacked(o.x + tx * w * 0.5 + tx * ox, o.y + ty * w * 0.5 + ty * ox, o.z - h * 0.25)
                pc:SetUnpacked(o.x + tx * w * 0.1 + tx * ox, o.y + ty * w * 0.1 + ty * ox, o.z + h * 0.75)
                pd:SetUnpacked(o.x - tx * w * 0.1 + tx * ox, o.y - ty * w * 0.1 + ty * ox, o.z + h * 0.75)
                if inv then Quad(pa, pb, pc, pd, 255, j == 0 and 225 or 180, j == 0 and 150 or 80, (j == 0 and 170 or 140) * a)
                else Quad(pa, pb, pc, pd, 255, j == 0 and 170 or 120, j == 0 and 90 or 40, (j == 0 and 120 or 100) * a) end
            end
        else
            for _ = 0, 1 do Quad(vector_origin, vector_origin, vector_origin, vector_origin, 0, 0, 0, 0) end
        end
    end
    mesh.End()
end

-- le contour de feu (halo additif) : il suit la silhouette, quel que soit le geste
local HALO_OR, HALO_BLANC = Color(255, 110, 20), Color(255, 200, 110)
local halo1, halo2 = {}, {}
hook.Add("PreDrawHalos", "ArkRita_ContourFeu", function()
    if #armures == 0 then return end
    local now = CurTime()
    table.Empty(halo1) table.Empty(halo2)
    local oeil = EyePos()
    for _, p in ipairs(armures) do
        if IsValid(p) and not p:IsDormant() and p:GetPos():DistToSqr(oeil) < 2500 * 2500 then
            if p:GetNWFloat("ArkRita_Invuln", 0) > now then halo2[#halo2 + 1] = p else halo1[#halo1 + 1] = p end
        end
    end
    local pul = 4 + 2 * math.abs(math.sin(now * 3))
    if #halo1 > 0 then halo.Add(halo1, HALO_OR, pul, pul, 1, true, false) end
    if #halo2 > 0 then halo.Add(halo2, HALO_BLANC, pul + 3, pul + 3, 2, true, false) end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkRita_Armure", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or #armures == 0 then return end
    local now = CurTime()
    for _, p in ipairs(armures) do
        if IsValid(p) and not p:IsDormant() then
            local fin = p:GetNWFloat("ArkRita_Armure", 0)
            local a = Clamp((fin - now) / 0.6, 0, 1) * Clamp((now - (fin - RT.Num(RT.Tech("rita_armure_solaire"), "duree", 22))) / 0.4, 0, 1)
            local inv = p:GetNWFloat("ArkRita_Invuln", 0) > now
            FlammesCorps(p, now, a, inv)
            pa:Set(p:WorldSpaceCenter())
            if inv then
                render.SetMaterial(S.MAT_RAYONS)
                render.DrawQuadEasy(pa, (EyePos() - pa):GetNormalized(), 300, 300, Col(255, 236, 190, 150), now * 50)
            end
            local dl = DynamicLight(p:EntIndex() + 0x52497000)
            if dl then
                dl.pos = pa
                dl.r, dl.g, dl.b = 255, 160, 60
                dl.brightness = inv and 4 or 2.5
                dl.decay = 1200
                dl.size = inv and 560 or 360
                dl.nomodel = true   -- eclaire le sol et les murs, pas le porteur (sinon il devient tout blanc)
                dl.dietime = now + 0.1
            end
        end
    end
end)

-- ── la pression solaire ──────────────────────────────────────────────────────────────────────────────────────
local pressions = {}
net.Receive("ArkRita_Pression", function()
    local P = { ply = net.ReadEntity(), centre = net.ReadVector(), rayon = net.ReadFloat(), montee = net.ReadFloat(),
        duree = net.ReadFloat(), t0 = CurTime(), cibles = {} }
    for i = 1, net.ReadUInt(5) do P.cibles[i] = net.ReadEntity() end
    local tr = util.TraceLine({ start = P.centre + UP * 40, endpos = P.centre - UP * 300, mask = MASK_SOLID_BRUSHONLY })
    P.sol = Vector(tr.HitPos) P.sol.z = P.sol.z + 3
    P.astre = P.sol + UP * (P.rayon * 1.25)
    pressions[#pressions + 1] = P
end)
local function Astre(P, now)
    local x = (now - P.t0)
    local fin = P.montee + P.duree
    local vie = Clamp(x / P.montee, 0, 1) * Clamp((fin + 0.8 - x) / 0.8, 0, 1)
    return vie, P.rayon * 0.5 * (0.3 + 0.7 * vie)
end
hook.Add("PostDrawOpaqueRenderables", "ArkRita_PressionAstre", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or #pressions == 0 then return end
    local now = CurTime()
    for _, P in ipairs(pressions) do
        local vie, R = Astre(P, now)
        if vie > 0.01 then S.Corps(P.astre, R, now - P.t0, vie) end
    end
end)
hook.Add("PostDrawTranslucentRenderables", "ArkRita_Pression", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or #pressions == 0 then return end
    local now = CurTime()
    for i = #pressions, 1, -1 do
        local P = pressions[i]
        local x = now - P.t0
        local fin = P.montee + P.duree
        if x > fin + 1 then table.remove(pressions, i)
        else
            local vie, R = Astre(P, now)
            local e = vie
            -- le sol dore : aura et rayons qui tournent
            render.SetMaterial(S.MAT_COURONNE)
            render.DrawQuadEasy(P.sol, UP, P.rayon * 2.3, P.rayon * 2.3, Col(255, 170, 60, 38 * e), now * 8)
            render.SetMaterial(S.MAT_RAYONS)
            render.DrawQuadEasy(P.sol, UP, P.rayon * 2.6, P.rayon * 2.6, Col(255, 214, 140, 110 * e), -now * 12)
            render.SetMaterial(S.MAT_ONDE)
            local o = (x * 0.8) % 1
            render.DrawQuadEasy(P.sol, UP, P.rayon * 2 * (1 - o), P.rayon * 2 * (1 - o), Col(255, 200, 110, 220 * e * o), 0)
            -- l'astre
            if vie > 0.01 then
                S.Halo(P.astre, R, now - P.t0, vie, 3)
                S.Lumiere(0x7000 + i, P.astre, R, vie * 1.2)
                S.Ecran(P.astre, R, vie)
            end
            -- les colonnes et les anneaux qui ecrasent chaque cible
            if x >= P.montee * 0.6 then
                for _, c in ipairs(P.cibles) do
                    if IsValid(c) and not c:IsDormant() then
                        local cp = c:GetPos()
                        render.SetMaterial(S.MAT_RUBAN)
                        render.StartBeam(2)
                        render.AddBeam(P.astre, R * 0.25, now * 2, Col(255, 220, 150, 160 * e))
                        render.AddBeam(cp, 60, now * 2 + 1, Col(255, 200, 110, 230 * e))
                        render.EndBeam()
                        render.SetMaterial(S.MAT_ONDE)
                        for k = 0, 2 do
                            local f = ((now * 1.6 + k / 3) % 1)
                            pa:Set(cp) pa.z = pa.z + 140 * (1 - f) + 4
                            local s = 70 + 130 * (1 - f)
                            render.DrawQuadEasy(pa, UP, s, s, Col(255, 210, 130, 230 * e * f), now * 30)
                        end
                        render.SetMaterial(S.MAT_COURONNE)
                        render.DrawSprite(c:WorldSpaceCenter(), 120, 120, Col(255, 190, 90, 120 * e))
                    end
                end
            end
        end
    end
end)

-- ── Charge & Fire ────────────────────────────────────────────────────────────────────────────────────────────
local liberations = {}
net.Receive("ArkRita_Liberation", function()
    local L = { ply = net.ReadEntity(), centre = net.ReadVector(), rayon = net.ReadFloat(), t0 = CurTime() }
    local tr = util.TraceLine({ start = L.centre + UP * 40, endpos = L.centre - UP * 300, mask = MASK_SOLID_BRUSHONLY })
    L.sol = Vector(tr.HitPos) L.sol.z = L.sol.z + 3
    liberations[#liberations + 1] = L
    S.Braises(L.centre + UP * 40, 60, 900, 0.1, false)
end)
hook.Add("PostDrawTranslucentRenderables", "ArkRita_Liberation", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or #liberations == 0 then return end
    local now = CurTime()
    for i = #liberations, 1, -1 do
        local L = liberations[i]
        local x = now - L.t0
        if x > 1.2 then table.remove(liberations, i)
        else
            local f = Clamp(x / 0.6, 0, 1)
            render.SetMaterial(S.MAT_ONDE)
            local s = L.rayon * 2.2 * (0.2 + 0.8 * (1 - (1 - f) ^ 2))
            render.DrawQuadEasy(L.sol, UP, s, s, Col(255, 200, 110, 255 * (1 - f)), now * 20)
            if x < 0.35 then
                render.SetMaterial(S.MAT_COURONNE)
                local g = 1 - x / 0.35
                pa:Set(L.centre) pa.z = pa.z + 50
                render.DrawSprite(pa, L.rayon * 2.4 * g + 40, L.rayon * 2.4 * g + 40, Col(255, 236, 190, 255 * g))
            end
            local dl = DynamicLight(0x52498000 + i)
            if dl then
                dl.pos = L.centre + UP * 50
                dl.r, dl.g, dl.b = 255, 170, 70
                dl.brightness = 6 * (1 - x / 1.2)
                dl.decay = 2000
                dl.size = L.rayon * 3
                dl.dietime = now + 0.1
            end
        end
    end
end)

-- ── contacts (allumage de l'armure, invulnerabilite, riposte) ────────────────────────────────────────────────
net.Receive("ArkRita_Contact", function()
    local pos = net.ReadVector()
    local genre = net.ReadUInt(3)
    net.ReadUInt(8)
    S.Braises(pos, genre == 2 and 70 or 40, genre == 2 and 1500 or 700, 0.1, false)
    if genre == 2 then S.Ecran(pos, 80, 0.8) end
end)

-- ── la monture : camera du cavalier, indications ─────────────────────────────────────────────────────────────
local function Monture(ply)
    local s = IsValid(ply) and ply:GetNWEntity("ArkRita_Monture")
    if IsValid(s) then return s end
end
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.Rita = function(ply) return ply == LocalPlayer() and Monture(ply) ~= nil end
local camM, camOk = Vector(), false
local trC = { mask = MASK_SOLID_BRUSHONLY, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6) }
local resC = {}
trC.output = resC
local VUE = { origin = Vector(), angles = Angle(), fov = 80, drawviewer = true, znear = 3 }
hook.Add("CalcView", "ArkRita_Monture", function(ply, pos, ang, fov)
    local s = Monture(ply)
    if not s or ply ~= LocalPlayer() then camOk = false return end
    local R = s:GetRayon()
    local f = ang:Forward()
    pa:Set(ply:GetPos()) pa.z = pa.z + 60
    pb:Set(pa) pb:Sub(f * (R * 2.1 + 160)) pb.z = pb.z + R * 0.55
    trC.start, trC.endpos = pa, pb
    util.TraceHull(trC)
    if resC.Hit then pb:Set(resC.HitPos) end
    if not camOk then camM:Set(pos) camOk = true end
    local k = min(1, FrameTime() * 8)
    camM.x, camM.y, camM.z = camM.x + (pb.x - camM.x) * k, camM.y + (pb.y - camM.y) * k, camM.z + (pb.z - camM.z) * k
    VUE.origin:Set(camM)
    VUE.angles:Set(ang)
    VUE.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)
    return VUE
end)
hook.Add("ShouldDrawLocalPlayer", "ArkRita_Monture", function(ply)
    if Monture(ply) then return true end
end)

local COL_FOND, COL_TEXTE, COL_OR = Color(10, 8, 4, 190), Color(255, 240, 210, 235), Color(255, 200, 90)
hook.Add("HUDPaint", "ArkRita_Indications", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local txt, frac
    local s = Monture(lp)
    local T = RT.Tech("rita_soleil_ardent")
    if s then
        frac = 1 - Clamp((CurTime() - s:GetEtatT()) / RT.Num(T, "vol_duree", 12), 0, 1)
        txt = "E : lâcher le soleil sous vous"
    else
        local so = lp.ArkRita_SoleilCl          -- pose par l'entite a sa creation (ark_rita_soleil.lua)
        if IsValid(so) and so:GetEtat() == so.ETATS.ATTENTE then
            frac = 1 - Clamp((CurTime() - so:GetEtatT()) / RT.Num(T, "attente", 3), 0, 1)
            txt = "Clic gauche : lancer   |   Espace : monter dessus"
        end
    end
    if not txt then return end
    local w = math.floor(ScrH() / 1080 * 360)
    local x0, y0 = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() * 0.74)
    surface.SetDrawColor(COL_FOND) surface.DrawRect(x0 - 1, y0 - 1, w + 2, 6)
    surface.SetDrawColor(COL_OR) surface.DrawRect(x0, y0, math.floor(w * frac), 4)
    draw.SimpleText(txt, "ArkUI_Small", ScrW() / 2, y0 + 10, COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

