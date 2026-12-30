-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/sorts/d.lua
-- d.lua (25/11/2026) : Katon rang D (choisi par Toshi « Fil du dragon ») : kunai + fil sur la cible, puis le feu file le long du fil et l'embrase.
-- 27/11 : plus de dragon : le FEU (brique commune cl_feu_ref.lua, matiere de la reference de Toshi) file de la bouche sur la cible comme un liquide, l'enveloppe et la brule.
local S = ARK_KATON_KT
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("katon/d", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = { duree = 6.0, retard = 0.1 }
-- 27/11 V5 (Toshi : « de pas gardee des forme droite ») : gerbe de l'explosion en ARCS qui se recourbent, coeur en spirales (nil = V4)
D.ARC = 0.85
S.SORTS.d = D
local sin, cos, sqrt, floor, max, min, exp, pi, abs = math.sin, math.cos, math.sqrt, math.floor, math.max, math.min, math.exp, math.pi, math.abs
local Z = Vector(0, 0, 1)
local PORTEE, V_K, V_F = 1600, 2300, 1000            -- 09/12 (Toshi : « augmente la portee de la rang D ») : 1050 -> 1600, panel : portee
local T_J = 0.22                                   -- sortie de main du kunai
local RAYON_VISEE = 80                             -- 09/12 : verrouillage autour du viseur (panel : rayon_visee)
local T_POUSSE = 0.12                              -- 27/11 V4c : la boule gonfle d'abord, la gerbe (0,1 s) projette la cible (0,06 en V3)
D.PORTEE = PORTEE
D.T_POUSSE = T_POUSSE
-- temps : arrivee du kunai, debut du souffle, arrivee du dragon
local function Temps(e)
    local d = e:GetC2().x
    local tk = T_J + d / V_K
    local tf = tk + 0.62
    return d, tk, tf, tf + 0.10 + d / V_F
end
D.Temps = Temps
if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function Geste(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    function D.Preparer(e, p)
        local o, f = p:EyePos(), p:GetAimVector()
        local PORTEE = math.max(S.Valeur(e, "portee", PORTEE), 100)     -- 09/12 : portee du panel
        local tr = util.TraceHull({ start = o, endpos = o + f * PORTEE, filter = p, mins = Vector(-14, -14, -14), maxs = Vector(14, 14, 14), mask = MASK_SHOT })
        local c = tr.Entity
        local fin = tr.HitPos
        -- Arkaia : seule une cible valide pour le serveur (ni allie, ni immunise, ni K.O.) est accrochee par le fil.
        local valide = not S.CibleValide or S.CibleValide(p, c)
        if IsValid(c) and (c:IsPlayer() or c:IsNPC()) and valide then fin = c:WorldSpaceCenter() e:SetC3(Vector(c:EntIndex(), 0, 0)) e.Cible = c
        else
            -- 09/12 (Toshi : « la 1re tech Katon est dure a mettre ») : sans cible sous le viseur, verrouille la cible valide la plus
            -- proche de la ligne du viseur (segment pieds-tete), a moins de rayon_visee (panel) et a portee, vue sans mur.
            local rayon = S.Valeur(e, "rayon_visee", RAYON_VISEE)
            local best, ecart = nil, rayon
            if rayon > 0 then
                for _, b in ipairs(S.Victimes(p)) do
                    local bas = b:GetPos()
                    local haut = b:EyePos()
                    for k = 0, 4 do
                        local q = LerpVector(k / 4, bas, haut)
                        local long = (q - o):Dot(f)
                        if long > 0 and long <= PORTEE then
                            local dd = q:Distance(o + f * long)
                            if dd <= ecart then
                                local mur = util.TraceLine({ start = o, endpos = b:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY })
                                if not mur.Hit then best, ecart = b, dd end
                            end
                        end
                    end
                end
            end
            if best then fin = best:WorldSpaceCenter() e:SetC3(Vector(best:EntIndex(), 0, 0)) e.Cible = best end
        end
        e.O0, e.Axe = o, fin - o                                   -- Arkaia : trajet du kunai, pour l'accroche en vol (D.Penser)
        e:SetC1(fin)
        local y = fin - p:GetPos()
        e:SetCap(Angle(0, math.deg(math.atan2(y.y, y.x)), 0))
        e:SetC2(Vector(math.max((fin - o):Length(), 60), 0, 0))
        local d, tk, tf, ta = Temps(e)
        Geste(p, ACT_GMOD_GESTURE_ITEM_THROW or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE, 0.5)
        -- 26/11 : 2e temps = crachat de reference (Fireball_Lv3) dont le feu sort de la bouche quand le souffle part sur le fil (T0 + tf)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.JouerAnim then ARK_MUDRAS_NV2.JouerAnim(p, "fireball", e:GetT0() - CurTime() + tf) end
        timer.Simple(T_J + 0.08, function() if IsValid(e) then SonR(e, "fireball_2.wav", 70, 180, 0.25) end end)
        timer.Simple(tk + 0.25, function() if IsValid(p) then Geste(p, ACT_GMOD_GESTURE_ITEM_PLACE, 0.5) end end)
        timer.Simple(tf + 0.05, function() if IsValid(p) then SonR(p, "fireball_1.wav", 95, 84, 1) SonR(p, "brulure_a.wav", 92, 104, 1) end end)
        timer.Simple(ta, function() if IsValid(e) then SonR(e, "explosion_0.wav", 102, 92, 1) SonR(e, "brulure_b.wav", 92, 100, 0.7) end end)
    end
    -- Arkaia (06/12/2026, Slayn : « Des que le fil touche une cible, l'immobiliser. Le fil doit rester attache a la cible et la
    -- suivre si sa position change, puis exploser ») : sans cible a la visee, le kunai accroche la 1re cible valide qu'il traverse
    -- en vol (meme gabarit que la visee, de sa position a l'image d'avant a celle-ci) ; la prise part de ce contact (e.ArkContact).
    local MI, MA = Vector(-14, -14, -14), Vector(14, 14, 14)
    local function Accrocher(e, t, tk)
        local p = e:GetLanceur()
        if not (IsValid(p) and e.O0 and e.Axe) then return end
        if not e.tVol then                                 -- 09/12 : le kunai part de la ou est le lanceur a la sortie de main
            local o, fin = p:EyePos(), e.O0 + e.Axe
            e.O0, e.Axe = o, fin - o
        end
        local span = max(tk - T_J, 0.01)
        local k0, k1 = math.Clamp(((e.tVol or T_J) - T_J) / span, 0, 1), math.Clamp((t - T_J) / span, 0, 1)
        e.tVol = t
        if k1 <= k0 then return end
        local tr = util.TraceHull({ start = e.O0 + e.Axe * k0, endpos = e.O0 + e.Axe * k1, mins = MI, maxs = MA, mask = MASK_SHOT,
            filter = function(x)
                return x ~= p and x ~= e and (x:IsPlayer() or x:IsNPC()) and (x:IsNPC() or x:Alive())
                    and (not S.CibleValide or S.CibleValide(p, x)) and true or false
            end })
        local c = tr.Entity
        if not (tr.Hit and IsValid(c) and (c:IsPlayer() or c:IsNPC())) then return end
        -- 06/12/2026 : ArkContact et pas Contact, que toute entite scriptee herite de sa base (ENT.Contact = "") :
        -- `not e.Contact` etait toujours faux et `t > (e.Contact or tk)` comparait un nombre a "" (d.lua:79 en boucle).
        e.Cible, e.ArkContact = c, t
        e:SetC3(Vector(c:EntIndex(), 0, 0))
        e:SetC1(c:WorldSpaceCenter())
    end
    D.Accrocher = Accrocher
    function D.Penser(e, t)
        local d, tk, tf, ta = Temps(e)
        if not IsValid(e.Cible) and not e.ArkContact and t > T_J and t <= tk + 0.05 then Accrocher(e, t, tk) end
        local c = e.Cible
        if IsValid(c) and t > (e.ArkContact or tk) and t < ta + T_POUSSE then
            if c:IsPlayer() and not c:Alive() then e.Cible = nil return end
            -- le fil la retient. Arkaia : retenue soumise a ARK_CC (S.Retenir, demandee une fois) ; refusee = cible libre.
            if e.Retenue == nil then e.Retenue = S.Retenir(e, c, ta + T_POUSSE - t) end
            if e.Retenue and (c.ArkKatonLieFin or 0) > CurTime() then c.ArkKatonLie = math.min(CurTime() + 0.2, c.ArkKatonLieFin) end
            e:SetC1(c:WorldSpaceCenter())
        end
        if t > ta + T_POUSSE and not e.Fait then
            e.Fait = true
            local o = e:GetC1()
            for _, b in ipairs(S.Victimes(e:GetLanceur())) do
                local v = b:WorldSpaceCenter() - o
                if v:Length() < 170 then
                    v.z = 0
                    v:Normalize()
                    -- Arkaia : degats de l'arbre (le kit n'en faisait aucun), puis projection soumise a ARK_CC (S.Lever).
                    S.Degats(e:GetLanceur(), e, b, S.Valeur(e, "damage", 0), e:GetSort(), o)
                    S.Lever(e, b, v * 200 + Z * 330 + e:GetCap():Forward() * 260)
                end
            end
        end
    end
    hook.Add("SetupMove", "ArkKatonKT_Lie", function(p, mv) if (p.ArkKatonLie or 0) > CurTime() then mv:SetMaxClientSpeed(1) mv:SetMaxSpeed(1) end end)
    return
end
local H, L = S.H, S.L
local RING_PRES, RING_COUPE = 1500, 4000                   -- 08/12 (FPS) : anneaux du fil, voir D.Dessiner
local M_B = Material("slayn/arkaia/arkaia_katon/kt/kt_blanc")
local V1 = Vector()
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local function Trait(pts, cam, larg, c, al)
    local n = #pts
    if n < 2 then return end
    render.SetMaterial(M_B)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local a, b = pts[i], pts[i + 1]
        local tx, ty, tz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
        local vx, vy, vz = cam.x - a[1], cam.y - a[2], cam.z - a[3]
        local nx, ny, nz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
        local ll = sqrt(vx * vx + vy * vy + vz * vz)
        local l = max(larg, ll * 0.0009) / (sqrt(nx * nx + ny * ny + nz * nz) + 1e-6)
        nx, ny, nz = nx * l, ny * l, nz * l
        V1:SetUnpacked(a[1] - nx, a[2] - ny, a[3] - nz) PO(V1) TC(0, 0.5, 0.5) CO(c[1], c[2], c[3], al) AV()
        V1:SetUnpacked(b[1] - nx, b[2] - ny, b[3] - nz) PO(V1) TC(0, 0.5, 0.5) CO(c[1], c[2], c[3], al) AV()
        V1:SetUnpacked(b[1] + nx, b[2] + ny, b[3] + nz) PO(V1) TC(0, 0.5, 0.5) CO(c[1], c[2], c[3], al) AV()
        V1:SetUnpacked(a[1] + nx, a[2] + ny, a[3] + nz) PO(V1) TC(0, 0.5, 0.5) CO(c[1], c[2], c[3], al) AV()
    end
    mesh.End()
end
S.TraitD = Trait                                   -- 27/11 : utilise par le rendu « storm » (fil incandescent, cl_feu_storm.lua)
-- 27/11 (Toshi : « je veux juste que ce soie du feux qui vas sur lui pas du katon [...] peut etre ajoutee un peux de liquide ? », puis la
-- reference « genre sa comme feux » et « faut en faire plusieur forme etc sa s adapte le feux avec la tech ») : le feu du D est dessine par la
-- brique commune lua/ark_katon_kt/cl_feu_ref.lua (FR.Jet, FR.Personne, FR.Flaque, FR.Braises). Versions d'avant : _travail_v/avant_d_liquide/
-- (d.lua = dragon de reference + champ HDR ; d_liquide_maillage_v1.lua = goutte / nappe en maillage 3D).
function D.Dessiner(e, t, cam)
    -- 27/11 rendu au choix (convar client ark_katon_d_rendu : rubans = ce fichier | storm = cl_feu_storm.lua | roblox = cl_feu_roblox.lua)
    -- Arkaia (natures V2) : plus de convar ark_katon_d_rendu ni de fichier de banc, le rendu par defaut « storm » est fige.
    local rd = "storm"                                           -- 27/11 : D STORM VALIDE par Toshi (« c bien »), rendu par defaut
    if rd == "storm" and S.DessinerDStorm then S.DessinerDStorm(e, t, cam) end      -- storm : feu Storm sur le fil (le kunai + fil ci-dessous restent)
    if rd == "roblox" and S.DessinerDRoblox then return S.DessinerDRoblox(e, t, cam) end
    local d0, tk, tf, ta = Temps(e)
    local lan = e:GetLanceur()
    local p = e:GetDepart()
    local f0 = e:GetCap():Forward()
    local r0 = Vector(f0.y, -f0.x, 0)
    local main, bouche = p + Z * 52 + f0 * 14 + r0 * 8, p + Z * 62 + f0 * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then main = m:GetTranslation() end
        b = lan:LookupBone("ValveBiped.Bip01_Head1")
        m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then bouche = m:GetTranslation() + f0 * 9 + Z * 1 end
    end
    local fin = e:GetC1()
    local ci = e:GetC3().x > 0 and Entity and Entity(e:GetC3().x)
    if ci and IsValid(ci) and t < ta + 0.05 and t > tk then fin = ci:WorldSpaceCenter() end
    e.FinV = (t > ta and e.FinV) or fin
    if t > ta then fin = e.FinV end
    local dep = t > tf - 0.25 and bouche or main
    local ax = fin - dep
    local lg = ax:Length()
    local f = ax / max(lg, 1)
    local r = Vector(f.y, -f.x, 0)
    r:Normalize()
    local u = r:Cross(f)
    -- ========================== KUNAI + FIL
    local kk = math.Clamp((t - T_J) / max(tk - T_J, 0.01), 0, 1)
    if t > T_J and t < ta + 0.05 then
        local bout = dep + ax * kk
        local pts = {}
        local tendu = L(tk, tk + 0.12, t)
        local d0x, d0y, d0z = dep.x, dep.y, dep.z                          -- 08/12 (FPS) : dep + (bout - dep) * x sans Vector (69 par image)
        local bdx, bdy, bdz = bout.x - d0x, bout.y - d0y, bout.z - d0z
        for i = 0, 22 do
            local x = i / 22
            local on = (1 - tendu) * sin(x * pi) * (16 * sin(x * 9 - t * 30)) + tendu * 1.6 * exp(-5 * max(t - tk, 0)) * sin(x * 40 - t * 60) * sin(x * pi)
            pts[#pts + 1] = { d0x + bdx * x + u.x * on, d0y + bdy * x + u.y * on, d0z + bdz * x + u.z * on - (1 - tendu) * 14 * sin(x * pi) }
        end
        Trait(pts, cam, 0.22, { 214, 220, 232 }, 235)
        local g = (t * 1.6) % 1
        local qa = {}
        for i = 0, 4 do qa[#qa + 1] = pts[1 + floor(min(g + i * 0.02, 1) * 22)] end
        if t < tf then Trait(qa, cam, 0.5, { 255, 255, 255 }, 255) end
        if t < tk + 0.02 then
            local b0 = bout
            for _, w in ipairs({ { 9, 0, 2.0 }, { 0, -7, 0.7 } }) do
                Trait({ { b0.x + f.x * w[1], b0.y + f.y * w[1], b0.z + f.z * w[1] }, { b0.x + f.x * w[2], b0.y + f.y * w[2], b0.z + f.z * w[2] } }, cam, w[3], { 52, 56, 66 }, 255)
            end
        end
        -- 08/12 (FPS, relais pour Slayn) : anneaux du fil autour de la cible (rayon 15 u) : 18 segments jusqu'a 1 500 u du spectateur,
        -- 6 jusqu'a 4 000 u (moins de 4 px a l'ecran), rien au-dela (moins de 3 px, trait de moins d'un pixel).
        local dr = cam:DistToSqr(fin)
        local nr = dr <= RING_PRES * RING_PRES and 18 or (dr <= RING_COUPE * RING_COUPE and 6 or 0)
        if t > tk and ci and IsValid(ci) and nr > 0 then
            for q = 0, 3 do
                local P = {}
                local k = L(tk + 0.05 * q, tk + 0.16 + 0.05 * q, t)
                for i = 0, nr do
                    local an = i / nr * 2 * pi * k + q
                    P[#P + 1] = { fin.x + cos(an) * 15, fin.y + sin(an) * 15, fin.z - 14 + q * 9 + 3 * sin(an + q) }
                end
                if k > 0.1 then Trait(P, cam, 0.25, { 214, 220, 232 }, 235) end
            end
        end
    end
    -- ========================== FEU (27/11, brique commune cl_feu_ref.lua = matiere de la reference de Toshi) : le feu sort de la bouche en
    -- FLUX plein qui file sur la cible comme un liquide (gouttes qui tombent), s'etale sur elle, l'ENVELOPPE et brule, flaque a ses pieds
    if rd == "storm" and S.DessinerDStorm then return end
    local FR = S.FEUREF
    if not FR then return end
    local a, ia = t - tf, t - ta
    local Tv = max(ta - tf, 0.05)
    local g = (e:GetGraine() or 1) % 97
    local id = e:EntIndex() * 16
    local cible = ci and IsValid(ci)
    local fin2 = cible and t <= ta and (fin - f * 10) or (e.Fin2 or fin)            -- surface du corps cote lanceur
    if t <= ta then e.Fin2 = fin2 end
    -- 27/11 V2 (Toshi : « faut que le Katon soie vrm sur le fil ») : le chemin du feu EST le fil du kunai (bouche -> centre de la cible)
    local axe = fin - dep
    local Lg = max(axe:Length(), 1)
    local function P(s) return dep.x + axe.x * s, dep.y + axe.y * s, dep.z + axe.z * s end
    local function SolSous(x, y, z)
        if not util or not util.TraceLine then return z - 60 end
        local tr = util.TraceLine({ start = Vector(x, y, z + 8), endpos = Vector(x, y, z - 400), mask = MASK_SOLID_BRUSHONLY })
        return tr and tr.Hit and tr.HitPos.z or z - 60
    end
    local GF, GJ, GP = FR.Groupe(0, 1), FR.Groupe(0, 1), FR.Groupe(0.4, 1)
    -- 1. bouche : le feu se forme, puis FLUX continu jusqu'a la cible (la tete du flux arrive a ta, la suite s'y deverse encore 0,3 s)
    if a > -0.12 and a < Tv + 0.65 then
        if a < 0.12 then FR.Lueur(GJ, dep.x, dep.y, dep.z, 60 * L(-0.12, 0.03, a), 0.8 * (1 - L(0.04, 0.12, a))) end
        if a > 0 then
            -- 27/11 RUBANS (3e reference « Fire tornado ») : faisceau de traits de feu qui file en tournoyant
            -- rubans en spirale SERREE autour du fil, du lanceur a la cible ; clairs et rouge profond / presque noirs
            FR.Faisceau(GJ, { P = P, Lg = Lg, t = a, v = Lg / Tv, te = 0.34, r = 6.5, n = 48, g = g + 2, W = 7, spire = 26, sombre = 0.26, k = 1.15 })
            -- le FIL S'EMBRASE derriere la tete du feu, reste incandescent puis s'eteint en braises
            local sh = min(1, a / Tv)
            local ew = 1.6 * (1 - L(Tv + 0.25, Tv + 0.85, a))
            if ew > 0.01 and sh > 0.01 then
                local pf, pg = {}, {}
                for i = 0, 18 do
                    local sv = sh * i / 18
                    local x, y, z = P(sv)
                    local vib = 1.2 * sin(sv * 40 - t * 50) * sin(pi * sv)
                    pf[#pf + 1] = { x + u.x * vib, y + u.y * vib, z + u.z * vib, 1.4 * (0.6 + 0.4 * sin(pi * i / 18)) + 0.3, 1 }
                    pg[#pg + 1] = { x, y, z, 6, 0.8 }
                end
                FR.Ruban(GJ, pf, ew, false, t * 0.7)
                FR.Ruban(GJ, pg, 0.22 * ew, false, t * 0.3)
            end
            for k2 = 1, 16 do                                            -- braises qui se detachent du fil
                local sk = H(k2, g + 30)
                local tau = a - sk * Tv - 0.25
                if tau > 0 and tau < 0.9 then
                    local x, y, z = P(sk)
                    FR.Braise(GJ, x + 8 * sin(tau * 5 + k2), y + 8 * cos(tau * 4 + k2), z + 45 * tau, 1.4, (1 - tau / 0.9) * min(1, tau / 0.05))
                end
            end
            local s = min(1, a / Tv)
            local x, y, z = P(s)
            S.Lumiere(id, Vector(x, y, z), 320, 3.2 * (1 - L(0, 0.3, a - Tv)))
        end
    end
    -- 2. sur la cible : le feu l'enveloppe et brule (~1,6 s), flaque a ses pieds, braises
    if ia >= 0 and ia < 2.4 then
        local I = e.Imp
        if not I then
            I = { x = fin2.x, y = fin2.y, z = fin2.z, cible = cible and ci or nil }
            if cible then
                local pp = ci:GetPos()
                I.pied = Vector(pp.x, pp.y, pp.z)
                I.sol = SolSous(pp.x, pp.y, pp.z + 4)
                I.h0 = math.Clamp(fin.z - pp.z, 28, 54)
            else
                I.pied = Vector(fin2.x, fin2.y, fin2.z)
                I.sol = SolSous(fin2.x, fin2.y, fin2.z)
            end
            e.Imp = I
            if S.Secouer and cam:Distance(fin) < 900 then S.Secouer(2 + 4.5 * (1 - cam:Distance(fin) / 900), 0.45) end
        end
        local k = L(0, 0.22, ia) * (1 - L(1.25, 1.95, ia))
        if ia < 0.25 then FR.Lueur(GP, I.x - f.x * 12, I.y - f.y * 12, I.z, 220 + 220 * ia, 1.0 * (1 - ia / 0.25)) end
        if I.cible then
            local pp = IsValid(I.cible) and I.cible:GetPos() or I.pied
            local ang = IsValid(I.cible) and I.cible.GetAngles and I.cible:GetAngles()
            local yaw = ang and math.rad(ang.y) or math.atan2(dep.y - pp.y, dep.x - pp.x)
            -- 27/11 V3 (Toshi : « fait une explosion quand sa touche pas de tornade ») : EXPLOSION de rubans au point d'impact
            -- V4c (Toshi : « le katon ameliore l explosion ») : plus grosse (boule qui gonfle, gerbe en etoile, onde au sol), ~1 s, lumiere forte
            FR.Explosion(GP, { x = I.x, y = I.y, z = I.z, R = 150, t = ia, g = g + 3, n = 64, W = 9, sol = I.sol, arc = D.ARC })
            S.Lumiere(id + 1, Vector(I.x, I.y, I.z), 950, 6.5 * (1 - L(0.0, 1.0, ia)))
        else
            S.Lumiere(id + 1, Vector(I.x, I.y, I.z), 760, 10 * (1 - L(0.0, 1.0, ia)))
        end
        -- flaque a l'endroit du choc (sous la cible, ou sous le point touche s'il est pres du sol)
        local prox = I.cible and 1 or (1 - L(40, 90, I.z - I.sol))
        local Rf = 46 * (1 - exp(-max(0, ia - 0.08) * 5)) * (1 - 0.5 * L(1.4, 2.2, ia))
        if not I.cible then FR.Explosion(GF, { x = I.x, y = I.y, z = I.z, R = 130, t = ia, g = g + 5, n = 52, W = 8, sol = I.sol, arc = D.ARC }) end
    end
    FR.Dessiner(GF, cam)
    FR.Dessiner(GJ, cam)
    FR.Dessiner(GP, cam)
end

