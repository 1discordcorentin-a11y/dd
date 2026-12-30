-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_feu_storm.lua
-- cl_feu_storm.lua (27/11/2026, Toshi : « prend celui de Obito » puis « la Rang D c le fil hein pas la boule ») : rendu « storm » du
-- Katon D = le FEU QUI COURT SUR LE FIL du kunai (Ryuka ; Storm n'a pas d'effet « feu sur un fil » : la tete de feu est la boule du
-- gokakyu d'Obito REDUITE (CP1 = K_FIL) qui file le long du fil, ses flammes emises en espace monde font la trainee qui brule sur le fil)
-- ; kunai + fil dessines par d.lua comme avant ; impact = gokakyu EVEILLE d'Obito. Rendu d'origine : BOULE DE FEU d'Obito de Naruto Storm
-- Connections portee telle quelle (effets d'origine 4efb_gkk1 + 1efcmn convertis en PCF / MDL / VTF par la chaine Storm :
-- D:\ss_katon\_travail\storm\outils\fx_chaine_katon.py, manifeste gkk.json -> particles/arkaia_ktst_gkk.pcf) :
--   arkaia_ktst_gkk_balle : boule en vol (CP0 = position, oriente dans la direction de vol), part de la bouche quand le feu part (tf),
--   arkaia_ktst_gkk_imp_air + _imp_sol : impact du gokakyu eveille d'Obito (2obteff1_awaskl_hit_air01 / hit_nor01 : grosses bouffees
--   de feu toon qui virent a la fumee sombre, rais) a l'impact (ta), en l'air sur la cible et au sol sous elle (V1 : explosion commune 1efc_exp_hit01).
-- Choix du rendu : convar client ark_katon_d_rendu = rubans (defaut, d.lua) | storm (ce fichier) | roblox (cl_feu_roblox.lua).
-- Gameplay du D inchange (partie serveur de d.lua : cible, degats, portee, minutages).
local S = ARK_KATON_KT
if not S then return end
local PCF = "particles/arkaia_ktst_gkk.pcf"
local SYS = { "arkaia_ktst_gkk_balle", "arkaia_ktst_gkk_imp_air", "arkaia_ktst_gkk_imp_sol" }    -- 27/11 V2 : impact du gokakyu EVEILLE d'Obito
if game and game.AddParticles then
    game.AddParticles(PCF)
    for _, n in ipairs(SYS) do PrecacheParticleSystem(n) end
end
-- Arkaia (natures V2) : convars client ark_katon_d_rendu, _c_rendu, _b_rendu, _a_rendu et _c_rubans retirees, valeurs par defaut
-- figees dans les sorts (storm partout) ; convar serveur ark_katon_a_forme retiree (forme « origine » figee, FormeOrigineZK). Le A tsunami
-- (gkm) et la forme barrage (zk_da) ne sont plus atteints : leurs PCF ne sont plus charges (assets non livres).
local Z = Vector(0, 0, 1)
local K = 1                                                  -- CP1.x = echelle (1 = taille d'origine a 0,4985 u/cm)
local K_FIL = 0.45                                           -- tete de feu sur le fil : boule du gokakyu a 45 %
-- Arkaia 07/12 (correctif) : repere ORTHONORME pour SetControlPointOrientation. Avant : (f, -(f x Z), Z). Des que f monte ou descend
-- (|f.z| > 0,1 : cible plus haute ou plus basse que la bouche, mannequin, pente), le moteur refusait le repere (« Attempt to set particle
-- collection ... to invalid orientation matrix », a chaque image pour le front) et gardait l'orientation d'avant. Maintenant :
-- avant = f, droite = -(f x Z) normalise (horizontale, comme avant), haut = avant x droite. f horizontal : haut = Z exactement, donc
-- le meme repere qu'avant. f (quasi) vertical (f x Z nul) : avant = +-Z, droite = +Y du monde.
local function Orienter(p, cp, f)
    local fx, fy, fz = f.x, f.y, f.z
    local l = math.sqrt(fx * fx + fy * fy + fz * fz)
    if l < 1e-6 then return end
    fx, fy, fz = fx / l, fy / l, fz / l
    local rx, ry = -fy, fx                                       -- -(f x Z) = (-fy, fx, 0)
    local rl = math.sqrt(rx * rx + ry * ry)
    if rl < 1e-4 then fx, fy, fz, rx, ry, rl = 0, 0, fz > 0 and 1 or -1, 0, 1, 1 end     -- (quasi) vertical : avant cale sur Z
    rx, ry = rx / rl, ry / rl
    p:SetControlPointOrientation(cp, Vector(fx, fy, fz), Vector(rx, ry, 0), Vector(-fz * ry, fz * rx, fx * ry - fy * rx))
end
local function Lancer(nom, pos, f, k)
    if not CreateParticleSystemNoEntity then return nil end
    local p = CreateParticleSystemNoEntity(nom, pos, f and f:Angle() or Angle(0, 0, 0))
    if not p then return nil end
    p:SetControlPoint(0, pos)
    if f then Orienter(p, 0, f) end
    p:SetControlPoint(1, Vector(k or K, 0, 0))
    p:SetControlPoint(7, EyePos())
    return p
end
local function SolSous(p)
    local tr = util.TraceLine({ start = p + Z * 8, endpos = p - Z * 400, mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or (p - Z * 40)
end
-- 27/11 FIL V2 (Toshi : « Bah pk sa fait une boule de feux faut faire en sorte que le fil s enflamme et sa explose quand sa touche » ;
-- « retire la boule au bout un sa doit etre une pointe de feux qui avance tout du long ») : PLUS DE BOULE. Le FIL S'ENFLAMME comme une
-- meche : une POINTE DE FEU effilee (losange etire vers la cible, textures Storm de la boule du gokakyu : langues de feu qui defilent +
-- coeur jaune + tourbillon) court de la bouche a la cible ; derriere elle, flammes Storm posees sur le fil (arkaia_ktst_gkk_meche, une
-- par point, allumees au passage du front), fil incandescent, etincelles du front (arkaia_ktst_gkk_front) ; a l'arrivee : impact du
-- gokakyu eveille d'Obito ; puis le fil brule se consume en braises.
local SYS_M, SYS_F = "arkaia_ktst_gkk_meche2", "arkaia_ktst_gkk_front"
local SYS_I, K_IMP = "arkaia_ktst_gkk_imp_dragon", 0.75       -- 27/11 FIL V4 (Toshi : « La 1 ») : impact Goryuka Sasuke x Itachi, a 75 % (rang D)      -- 27/11 FIL V3 : foyers legers serres (« ici faut que sa reste enflamee »)
if game and game.AddParticles then PrecacheParticleSystem(SYS_M) PrecacheParticleSystem(SYS_F) PrecacheParticleSystem(SYS_I) end
local NM = 30                                                -- points du fil qui s'enflamment (V2 : 14 = pointilles)
local KS, KC = {}, {}                                        -- 08/12 (FPS) : cles « s » .. k / « c » .. k faites une fois (plus de concatenation par image)
for k = 1, NM do KS[k], KC[k] = "s" .. k, "c" .. k end
-- 19/12 (FPS) : meme chose pour les nuages et l'embrasement de la masse, cles faites au premier passage
local function Cles(pre) return setmetatable({}, { __index = function(c, i) local s = pre .. i c[i] = s return s end }) end
local KNF, KXC, KXP = Cles("f"), Cles("c"), Cles("p")
local K_MECHE, K_FRONT = 0.34, 0.45
local M_PF, M_PC, M_PT = Material("slayn/arkaia/arkaia_katon/storm/fil/pointe_feu"), Material("slayn/arkaia/arkaia_katon/storm/fil/pointe_coeur"),
    Material("slayn/arkaia/arkaia_katon/storm/fil/pointe_tourbillon")
local V2 = Vector()
local NAPPE = { { M_PF, 11, { 255, 170, 80 }, 230, 3 }, { M_PC, 4, { 255, 235, 190 }, 200, 0 } }     -- 08/12 (FPS) : couches de la nappe, faites une fois
-- losange etire, face camera : pointe F (avant), largeur max w a la fraction m de la longueur L, queue effilee
local function Losange(mat, F, dir, cam, L, w, m, c, al, u0)
    local cx, cy, cz = cam.x - F.x, cam.y - F.y, cam.z - F.z
    local sx, sy, sz = dir.y * cz - dir.z * cy, dir.z * cx - dir.x * cz, dir.x * cy - dir.y * cx
    local l = math.sqrt(sx * sx + sy * sy + sz * sz) + 1e-6
    sx, sy, sz = sx / l * w, sy / l * w, sz / l * w
    local Mx, My, Mz = F.x - dir.x * L * m, F.y - dir.y * L * m, F.z - dir.z * L * m
    local Bx, By, Bz = F.x - dir.x * L, F.y - dir.y * L, F.z - dir.z * L
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, 2)
    local function S_(x, y, z, u, v, a) V2:SetUnpacked(x, y, z) mesh.Position(V2) mesh.TexCoord(0, u + (u0 or 0), v) mesh.Color(c[1], c[2], c[3], a) mesh.AdvanceVertex() end
    -- avant : pointe -> milieu
    S_(F.x, F.y, F.z, 1, 0.5, al) S_(F.x, F.y, F.z, 1, 0.5, al) S_(Mx + sx, My + sy, Mz + sz, 1 - m, 0, al) S_(Mx - sx, My - sy, Mz - sz, 1 - m, 1, al)
    -- arriere : milieu -> queue effilee (s'efface)
    S_(Mx - sx, My - sy, Mz - sz, 1 - m, 1, al) S_(Mx + sx, My + sy, Mz + sz, 1 - m, 0, al) S_(Bx, By, Bz, 0, 0.5, 0) S_(Bx, By, Bz, 0, 0.5, 0)
    mesh.End()
end
-- 08/12 (optimisation FPS, relais pour Slayn : « moins de meches de loin », « garde le rendu de pres ») : chaque spectateur choisit
-- les flammes du fil A L'ALLUMAGE de chacune, selon sa distance a ce point : toutes jusqu'a 2 000 u, une sur deux jusqu'a 4 500 u,
-- une sur trois au-dela. Une flamme sautee l'est pour toute la vie du sort (marque « s ») : rien n'apparait ni ne clignote si le
-- spectateur bouge. Lumieres du monde du D (sans noworld : elles re-eclairent les lightmaps) : rayon entier jusqu'a 2 000 u, moitie a
-- 7 000 u, coupees au-dela de 10 000 u (comme le Kirin).
local MD_PRES, MD_MOY = 2000, 4500
local function PasMeche(cam, p)
    local d2 = cam:DistToSqr(p)
    if d2 <= MD_PRES * MD_PRES then return 1 end
    if d2 <= MD_MOY * MD_MOY then return 2 end
    return 3
end
-- 18/12 (relais : « pas de changement de l'image pour tous ; version a moins de sommets SEULEMENT dans les modes FPS bas et ULTRA »,
-- regle de Slayn « viser les PC faibles, modes selon le PC ») : en mode PERFORMANCE (boost) ou ULTRA de l'ecran « Mode FPS », les
-- flammes du fil du D sont 2 (boost) ou 3 (ultra) fois plus espacees que le pas de PasMeche, et ses deux lumieres du monde ont un
-- rayon moitie (surface eclairee / 4). Mode QUALITE : 1 et 1, rendu identique. Le B et le C (qui prennent PasMeche) ne changent pas.
local KTD_PAS, KTD_LUM = 1, 1
local function LireModeKtD()
    local F = ARK_FPS
    local m = F and isfunction(F.Choix) and F.Choix() or nil
    KTD_PAS = (m == "boost" and 2) or (m == "ultra" and 3) or 1
    KTD_LUM = (m == "boost" or m == "ultra") and 0.5 or 1
end
hook.Add("ARK_FPS_Change", "ArkKatonKtD_Mode", LireModeKtD)
hook.Add("InitPostEntity", "ArkKatonKtD_Mode", LireModeKtD)
LireModeKtD()
local DL_PRES, DL_LOIN, DL_COUPE = 2000, 7000, 10000
local function LumiereD(id, p, r, k, cam)
    local d = cam:Distance(p)
    if d > DL_COUPE then return end
    S.Lumiere(id, p, r * (1 - 0.5 * math.Clamp((d - DL_PRES) / (DL_LOIN - DL_PRES), 0, 1)) * KTD_LUM, k)
end
S.KT_D_LOD = { PasMeche = PasMeche, LumiereD = LumiereD }      -- (harnais)
function S.DessinerDStorm(e, t, cam)
    local D = S.SORTS.d
    local _, tk, tf, ta = D.Temps(e)
    cam = cam or EyePos()
    local E = e.KTST
    if not E then E = { m = {} } e.KTST = E end
    local lan = e:GetLanceur()
    local f0 = e:GetCap():Forward()
    local p = e:GetDepart()
    local bouche = p + Z * 62 + f0 * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then bouche = m:GetTranslation() + f0 * 9 + Z * 1 end           -- meme depart que le fil de d.lua
    end
    local fin = e:GetC1()
    local ci = e:GetC3().x > 0 and Entity(e:GetC3().x)
    if ci and IsValid(ci) and t < ta then fin = ci:WorldSpaceCenter() end
    if t < ta then E.fin, E.dep = Vector(fin), Vector(bouche) end
    local dep, fn = (t < ta) and bouche or (E.dep or bouche), (t < ta) and fin or (E.fin or fin)
    local axe = fn - dep
    local Lg = math.max(axe:Length(), 1)
    local dir = axe / Lg
    local u = math.Clamp((t - tf) / math.max(ta - tf, 0.05), 0, 1)
    local brule = t >= tf
    -- 1. flammes Storm posees sur le fil : allumees au passage du front, eteintes a l'impact (elles finissent leur vie)
    -- 08/12 (FPS) : apres l'impact, dep et fn sont figes (E.dep / E.fin) : le point de chaque flamme ne bouge plus, on ne le recalcule
    -- (2 Vector) et on ne le renvoie au moteur que s'il peut encore bouger (avant l'impact, ou sans depart fige) ou a l'allumage.
    local suivre = t < ta or not E.dep
    for k = 1, NM do
        local s = (k - 0.5) / NM
        local mk = E.m[k]
        local allumer = brule and u >= s and not mk and not E.m[KS[k]]
        local pk = (allumer or (mk and suivre)) and dep + axe * s or nil
        if allumer then
            if k % (PasMeche(cam, pk) * KTD_PAS) ~= 0 then E.m[KS[k]] = true                    -- 08/12 : flamme sautee de loin (voir PasMeche)
            else E.m[k] = Lancer(SYS_M, pk, dir, K_MECHE) or false end
        end
        local pm = E.m[k]
        if pm and pm:IsValid() then
            if pk then pm:SetControlPoint(0, pk) end
            if t > ta + 0.12 and not E.m[KC[k]] then E.m[KC[k]] = true pm:StopEmission(false, false) end
        end
    end
    -- 2. front : etincelles Storm + POINTE DE FEU effilee orientee vers la cible
    if brule and t < ta then
        local F = dep + axe * u
        if not E.front then E.front = Lancer(SYS_F, F, dir, K_FRONT) end
        if E.front and E.front:IsValid() then E.front:SetControlPoint(0, F) Orienter(E.front, 0, dir) end
        local pul = 1 + 0.12 * math.sin(t * 40)
        Losange(M_PT, F + dir * 6, dir, cam, 95 * pul, 13, 0.35, { 255, 150, 60 }, 170, t * 2)
        Losange(M_PF, F + dir * 4, dir, cam, 85 * pul, 15, 0.3, { 255, 190, 90 }, 255, t * 3)
        Losange(M_PC, F, dir, cam, 50, 6.5, 0.3, { 255, 240, 200 }, 255)
        LumiereD(e:EntIndex() * 16, F, 240, 3.5, cam)
    elseif E.front and not E.front_fin then E.front_fin = true E.front:StopEmission(false, true) end
    -- 2 bis. NAPPE DE FEU continue sur le fil brule (lanceur -> pointe) : bande face camera texturee des langues de feu Storm qui
    -- defilent (pointe_feu = texture de la boule du gokakyu) + coeur jaune ; aucun trou entre les foyers. Tant que la pointe avance.
    if brule and t < ta + 0.15 and u > 0.01 then
        local kf = 1 - math.Clamp((t - ta) / 0.15, 0, 1)
        local F = dep + axe * u
        local n = math.max(2, math.floor(u * 24))
        local cx, cy, cz = cam.x - dep.x, cam.y - dep.y, cam.z - dep.z
        local sx, sy, sz = dir.y * cz - dir.z * cy, dir.z * cx - dir.x * cz, dir.x * cy - dir.y * cx
        local l = math.sqrt(sx * sx + sy * sy + sz * sz) + 1e-6
        sx, sy, sz = sx / l, sy / l, sz / l
        local dx, dy, dz, ex, ey, ez = dep.x, dep.y, dep.z, axe.x, axe.y, axe.z     -- 08/12 (FPS) : dep + axe * s sans Vector (384 par image)
        for _, cc in ipairs(NAPPE) do
            render.SetMaterial(cc[1])
            mesh.Begin(MATERIAL_QUADS, n)
            for i = 0, n - 1 do
                for c = 0, 3 do
                    local j = (c == 0 or c == 3) and i or i + 1
                    local s = u * j / n
                    local w = cc[2] * (0.8 + 0.25 * math.sin(s * 37 + t * 23)) * math.min(1, s * Lg / 30) * kf
                    local sg = (c == 0 or c == 1) and -1 or 1
                    V2:SetUnpacked(dx + ex * s + sx * w * sg, dy + ey * s + sy * w * sg, dz + ez * s + sz * w * sg + (sg > 0 and w * 0.4 or 0))
                    mesh.Position(V2)
                    mesh.TexCoord(0, s * Lg / 60 - t * cc[5], sg < 0 and 0.02 or 0.98)
                    mesh.Color(cc[3][1], cc[3][2], cc[3][3], cc[4] * kf)
                    mesh.AdvanceVertex()
                end
            end
            mesh.End()
        end
    end
    -- 3. fil incandescent derriere le front, puis braises qui se consument (0,9 s apres l'impact)
    if S.TraitD and brule then
        local ub = (t < ta) and u or 1
        local q = math.Clamp((t - ta) / 0.9, 0, 1)
        if q < 1 then
            local pts = {}
            local dx, dy, dz, ex, ey, ez = dep.x, dep.y, dep.z, axe.x, axe.y, axe.z
            for i = 0, 16 do
                local s = ub * i / 16
                pts[#pts + 1] = { dx + ex * s, dy + ey * s, dz + ez * s }       -- 08/12 (FPS) : sans Vector
            end
            if t < ta then
                S.TraitD(pts, cam, 1.3, { 255, 110, 30 }, 120)
                S.TraitD(pts, cam, 0.35, { 255, 210, 140 }, 255)
            else                                                 -- braises : tirets qui rougeoient et s'eteignent
                for i = 1, 16 do
                    local h = (math.sin(i * 12.9898 + 3.1) * 43758.5453) % 1
                    if h > q * 1.1 then
                        local a, b2 = pts[i], pts[i + 1]
                        local fl = 0.6 + 0.4 * math.sin(t * (7 + i) + i)
                        S.TraitD({ a, { a[1] + (b2[1] - a[1]) * 0.6, a[2] + (b2[2] - a[2]) * 0.6, a[3] + (b2[3] - a[3]) * 0.6 } }, cam, 0.45,
                            { 255, 120 - 80 * q, 30 }, 230 * (1 - q) * fl)
                    end
                end
            end
        end
    end
    -- 4. l'impact : gokakyu eveille d'Obito, en l'air sur la cible et au sol sous elle
    if t >= ta and not E.boum then
        E.boum = true
        local d2 = Vector(dir.x, dir.y, 0)
        d2:Normalize()
        E.sol = Lancer(SYS_I, SolSous(fn), d2, K_IMP)               -- V3 : gokakyu eveille d'Obito (SYS[2] / SYS[3]) ; V4 : Goryuka
        if S.Secouer and cam:Distance(fn) < 900 then S.Secouer(2 + 4 * (1 - cam:Distance(fn) / 900), 0.45) end
    end
    if E.boum and t < ta + 1.2 then LumiereD(e:EntIndex() * 16 + 1, fn, 800, 7 * (1 - math.Clamp((t - ta) / 1.2, 0, 1)), cam) end
    if t > ta + 0.9 and not E.coupe then
        E.coupe = true
        for _, k in ipairs({ "air", "sol" }) do if E[k] and E[k]:IsValid() then E[k]:StopEmission(false, false) end end
    end
    if t > ta + 3.5 and not E.fini then
        E.fini = true
        for _, k in ipairs({ "air", "sol" }) do if E[k] and E[k]:IsValid() then E[k]:StopEmission(false, true) end end
    end
end

-- ===================== Katon C « Nuage de cendres » = NUEE ARDENTE d'Asuma (Haisekisho) de Storm (27/11, effets d'origine 2efb_hss :
-- D:\ss_katon\_travail\storm\outils\hss_manifeste.py -> particles/arkaia_ktst_hss.pcf) : bouffee de cendre a la bouche (sht01), boule de
-- cendre soufflee qui file sur la zone (blt01), nuages de cendre en attente poses le long de la zone (mov01), puis EMBRASEMENT en cascade
-- du lanceur vers le fond (hit01 : flammes fire06, lueurs, onde, eclats). Convar client ark_katon_c_rendu = storm. Gameplay du C inchange.
local PCF_C = "particles/arkaia_ktst_hss.pcf"
local SC = { souffle = "arkaia_ktst_hss_souffle", boule = "arkaia_ktst_hss_boule", nuage = "arkaia_ktst_hss_nuage", feu = "arkaia_ktst_hss_feu" }
if game and game.AddParticles then
    game.AddParticles(PCF_C)
    for _, n in pairs(SC) do PrecacheParticleSystem(n) end
end
-- Arkaia : convar ark_katon_c_rendu retiree (storm fige dans sorts/c.lua).
local function Couper(p, net) if p and p:IsValid() then p:StopEmission(false, net and true or false) end end
-- C V2 (27/11, Toshi : « faut que sa fassse une zone pas un trait » + dessin « comme sa » = bulle de BD) : souffle par un COL ETROIT a
-- la bouche, puis la cendre GONFLE en une grosse MASSE OVALE posee sur la zone (nuages repartis en surface, apparus du col vers les
-- bords), puis toute la masse s'embrase et explose sur TOUTE sa surface (cascade selon la distance a la bouche). Zone = c.lua D.BULLE.
-- Pres de la camera, effets reduits (V1 : grand aplat orange en bord d'image).
local function Ovale(B, pas, decal)
    local L = {}
    for xx = -B.a, B.a, pas do
        for yy = -B.b, B.b, pas * 0.87 do
            local ox = xx + ((math.floor((yy + B.b) / (pas * 0.87)) % 2 == 1) and pas * 0.5 or 0) + (decal or 0)
            if (ox / B.a) ^ 2 + (yy / B.b) ^ 2 <= 0.82 then L[#L + 1] = { B.dc + ox, yy } end
        end
    end
    return L
end
local NUB, EXB
-- 08/12 (FPS, relais pour Slayn : « sans forcément tuer vraiment le visuel des techniques ») : nuages et embrasements choisis A LEUR
-- APPARITION selon la distance du spectateur, regle du D (PasMeche) : tous jusqu'a 2 000 u, un sur deux jusqu'a 4 500 u, un sur
-- trois au-dela (le 1er toujours garde). Un point saute l'est pour toute la vie du sort : rien n'apparait si le spectateur s'approche.
-- Lumieres des embrasements : rayon entier jusqu'a 2 000 u, moitie a 7 000 u, coupees au-dela de 10 000 u.
function S.DessinerCStorm(e, t, cam)
    local D = S.SORTS.c
    local M = D.MIN
    if not M or not M.BULLE then return end
    local B = M.BULLE
    NUB = NUB or Ovale(B, 170)
    EXB = EXB or Ovale(B, 215, 40)
    cam = cam or EyePos()
    local E = e.KTSC
    if not E then E = { nu = {}, ex = {} } e.KTSC = E end
    local f = e:GetCap():Forward()
    local r = Vector(f.y, -f.x, 0)
    local p0 = e:GetDepart()
    local lan = e:GetLanceur()
    local bouche = p0 + Z * 62 + f * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then bouche = m:GetTranslation() + f * 9 end
    end
    local function P(d, y) return SolSous(p0 + f * d + r * y + Z * 40) end
    local function Kc(pos, k) local d = cam:Distance(pos) return k * math.Clamp((d - 120) / 260, 0.45, 1) end    -- reduit pres de la camera
    local T_F = M.T_E + 0.02
    local col = B.dc - B.a                                   -- entree de la masse (bout du col)
    -- 1. bouffee de cendre a la bouche
    if t >= M.T_B and not E.souffle then E.souffle = Lancer(SC.souffle, bouche, f) end
    if E.souffle and t > M.T_B + 0.35 then Couper(E.souffle) end
    -- 2. le COL : boule de cendre soufflee de la bouche jusqu'au centre de la masse
    if t >= M.T_B and t < M.T_B + M.D_B then
        E.dep = E.dep or Vector(bouche)
        local pos = E.dep + f * math.min(B.dc, (t - M.T_B) / M.D_B * B.dc)
        if not E.boule then E.boule = Lancer(SC.boule, pos, f, 1.3) end
        if E.boule and E.boule:IsValid() then E.boule:SetControlPoint(0, pos) end
    elseif E.boule and not E.boule_fin then E.boule_fin = true Couper(E.boule) end
    -- 3. la MASSE : nuages de cendre en surface, qui gonflent du col vers les bords, jusqu'a l'embrasement
    for i, n in ipairs(NUB) do
        local dist = math.sqrt((n[1] - col) ^ 2 + n[2] ^ 2)
        local tn = M.T_B + 0.12 + dist / (2 * B.a) * M.D_B
        local tc = T_F + math.sqrt(n[1] ^ 2 + n[2] ^ 2) / M.V_I
        if t >= tn and E.nu[i] == nil then
            if (i - 1) % PasMeche(cam, p0 + f * n[1] + r * n[2]) ~= 0 then E.nu[i] = false    -- 08/12 : nuage saute de loin (voir plus haut)
            else
                local pos = P(n[1], n[2])
                E.nu[i] = Lancer(SC.nuage, pos, f, Kc(pos, 1.25)) or false
            end
        end
        if E.nu[i] and t >= tc and not E.nu[KNF[i]] then E.nu[KNF[i]] = true Couper(E.nu[i]) end
    end
    -- 4. EMBRASEMENT sur toute la surface : une explosion par point, en cascade selon la distance a la bouche
    for i, x in ipairs(EXB) do
        local ti = t - (T_F + math.sqrt(x[1] ^ 2 + x[2] ^ 2) / M.V_I)
        if ti >= 0 and E.ex[i] == nil then
            if (i - 1) % PasMeche(cam, p0 + f * x[1] + r * x[2]) ~= 0 then E.ex[i] = false     -- 08/12 : embrasement saute de loin
            else
                local pos = P(x[1], x[2])
                E.ex[i] = Lancer(SC.feu, pos, f, Kc(pos, 1)) or false
                E.ex[KXP[i]] = pos
                if i == 1 and S.Secouer then S.Secouer(9, 0.8) end
            end
        end
        if E.ex[i] and ti > 1.0 and not E.ex[KXC[i]] then E.ex[KXC[i]] = true Couper(E.ex[i]) end
        -- V2b : lumiere SANS le sol (elle faisait un grand coin jaune sur le sol, Toshi) : eclaire seulement les persos
        local pl = E.ex[KXP[i]]
        if pl and ti >= 0 and ti < 1.2 and i % 2 == 1 and DynamicLight then
            local dc = cam:Distance(pl)                          -- 08/12 : rayon selon la distance, coupee au-dela de 10 000 u (comme le D)
            local dl = dc <= DL_COUPE and DynamicLight(e:EntIndex() * 16 + 2 + (i % 12))
            if dl then
                dl.pos = pl + Z * 60
                dl.r, dl.g, dl.b = 255, 112, 26
                dl.brightness = 6 * (1 - ti / 1.2)
                dl.Decay = 2000
                dl.Size = 900 * (1 - 0.5 * math.Clamp((dc - DL_PRES) / (DL_LOIN - DL_PRES), 0, 1))
                dl.DieTime = CurTime() + 0.12
                dl.noworld = true
            end
        end
    end
end

-- ===================== Katon B = ENDAN de Jiraiya en STORM (27/11, Toshi : « Balle de Jiraiya (Endan) : une grosse balle de feu, puis
-- explosion et feu au sol. ok ») : effets d'origine 2efb_edn (D:\ss_katon\_travail\storm\outils\edn_manifeste.py -> particles/
-- arkaia_ktst_edn.pcf) : grosse balle de feu (blt01) crachee de la bouche vers le point vise (b.lua D.ENDAN : C1 = point d'impact,
-- C2.x = distance, vitesse V), explosion a l'impact (1efc_exp_hit01, comme le jeu), feu au sol qui brule DUREE_SOL (hitworld01, une
-- flamme au centre + 4 autour pour faire une zone). Rang B : plus gros que le D (CP1). Convar client ark_katon_b_rendu (defaut storm).
-- Arkaia (natures V2, 04/12/2026) : chargement et precache d'arkaia_ktst_edn RETIRES. Aucun de ses systemes n'est affiche
-- (B V2 ci-dessous : « plus aucun systeme edn » ; inventaire katon.md § 4 et § 9) : 65 Mo de materiaux non livres.
-- Arkaia : convar ark_katon_b_rendu retiree (storm fige dans sorts/b.lua).
local function LumiereSansSol(id, pos, r, k)
    if not DynamicLight or k <= 0 then return end
    local dl = DynamicLight(id)
    if dl then
        dl.pos = pos dl.r, dl.g, dl.b = 255, 112, 26 dl.brightness = k dl.Decay = 2000 dl.Size = r
        dl.DieTime = CurTime() + 0.12 dl.noworld = true
    end
end
-- 08/12 (FPS) : lumieres du B selon la distance du spectateur (regle du D) : rayon entier jusqu'a 2 000 u, moitie a 7 000 u, coupees
-- au-dela de 10 000 u.
local function LumiereSansSolD(id, pos, r, k, cam)
    local d = cam:Distance(pos)
    if d > DL_COUPE then return end
    LumiereSansSol(id, pos, r * (1 - 0.5 * math.Clamp((d - DL_PRES) / (DL_LOIN - DL_PRES), 0, 1)), k)
end
-- B V2 (Toshi : « c degeulasse », « on reconnais meme pas la boule ... l explosion es trop moche on comprend rien ») : la balle = la BOULE
-- du gokakyu d'Obito (arkaia_ktst_gkk_balle, celle du 1er test du D) en plus gros ; UNE explosion = celle validee pour le D (Goryuka
-- Sasuke x Itachi, arkaia_ktst_gkk_imp_dragon) en plus gros ; feu au sol = 5 foyers de flammes du gokakyu (arkaia_ktst_gkk_meche).
-- Plus aucun systeme edn (quad plat de la balle, langues plates).
-- B V3 (Toshi : « La boule es trop compacte et les forme de vitesse sont mal placee ») : boule aeree arkaia_ktst_bal_boule
-- (outils/bal_manifeste.py : sans traits de vitesse, coeur clair reduit, langues de feu tout autour) ; V2 : arkaia_ktst_gkk_balle.
local K_BALLE, K_EXP, K_SOL = 1.5, 1.25, 0.85
local SBB2, SBE2, SBS2 = "arkaia_ktst_bal_boule", "arkaia_ktst_gkk_imp_dragon", "arkaia_ktst_gkk_meche"
if game and game.AddParticles then game.AddParticles("particles/arkaia_ktst_bal.pcf") PrecacheParticleSystem(SBB2) PrecacheParticleSystem(SBS2) end
function S.DessinerBStorm(e, t, cam)
    local D = S.SORTS.b
    local N = D.ENDAN
    if not N or not D.TempsEndan then return end
    cam = cam or EyePos()
    local E = e.KTSB
    if not E then E = { sol = {} } e.KTSB = E end
    local d, ti = D.TempsEndan(e)
    local fin = e:GetC1()
    local f0 = e:GetCap():Forward()
    local lan = e:GetLanceur()
    local p = e:GetDepart()
    local bouche = p + Z * 62 + f0 * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then bouche = m:GetTranslation() + f0 * 14 end
    end
    local id = e:EntIndex() * 16
    -- 1. la balle : part de la bouche a T_TIR, file vers le point vise, arrive a ti
    if t >= N.T_TIR and t < ti then
        E.dep = E.dep or Vector(bouche)
        local u = math.Clamp((t - N.T_TIR) / math.max(ti - N.T_TIR, 0.05), 0, 1)
        local pos = E.dep + (fin - E.dep) * u
        local dir = fin - E.dep
        dir:Normalize()
        if not E.balle then E.balle = Lancer(SBB2, pos, dir, K_BALLE) end
        if E.balle and E.balle:IsValid() then
            E.balle:SetControlPoint(0, pos)
            Orienter(E.balle, 0, dir)
            E.balle:SetControlPoint(7, cam)
        end
        LumiereSansSolD(id, pos, 400, 5, cam)
    elseif t >= ti and E.balle and not E.balle_fin then E.balle_fin = true Couper(E.balle, true) end
    -- 2. explosion a l'impact + feu au sol en zone
    if t >= ti and not E.boum then
        E.boum = true
        local dir = Vector(f0.x, f0.y, 0)
        local sol = SolSous(fin)
        E.solp = sol
        E.exp = Lancer(SBE2, sol + Z * 85, dir, K_EXP)              -- surelevee : les grands sprites ne se coupent plus en ligne droite dans le sol
        E.sol[1] = Lancer(SBS2, sol + Z * 12, dir, K_SOL)
        local pas = PasMeche(cam, sol)                       -- 08/12 (FPS) : 5 foyers jusqu'a 2 000 u, 3 (centre + 2 opposes) jusqu'a 4 500 u, le centre au-dela
        for k = 1, 4 do
            if pas == 1 or (pas == 2 and k % 2 == 0) then
                local a = k / 4 * 6.2832 + 0.4
                E.sol[k + 1] = Lancer(SBS2, SolSous(sol + Vector(math.cos(a), math.sin(a), 0) * N.R_SOL * 0.6 + Z * 30) + Z * 12, dir, K_SOL * 0.8)
            end
        end
        if S.Secouer and cam:Distance(fin) < 1100 then S.Secouer(3 + 5 * (1 - cam:Distance(fin) / 1100), 0.5) end
    end
    if E.boum and t < ti + 1.0 then LumiereSansSolD(id + 1, fin + Z * 40, 1000, 8 * (1 - (t - ti)), cam) end
    if E.boum and t < ti + N.DUREE_SOL then LumiereSansSolD(id + 2, E.solp + Z * 40, 500, 2.5 * (0.8 + 0.2 * math.sin(t * 13)), cam) end
    if E.boum and t > ti + 1.0 and not E.exp_fin then E.exp_fin = true Couper(E.exp) end
    if E.boum and t > ti + N.DUREE_SOL and not E.sol_fin then E.sol_fin = true for _, ps in pairs(E.sol) do Couper(ps) end end
end

-- ===================== Katon A = GOKA MEKKYAKU de Madara en STORM (27/11, Toshi : A « Tsunami de flammes » = Goka Mekkyaku avec les
-- effets d'origine de Storm, ENORME, mur / vague de feu geante sur une tres grande zone devant le lanceur, brule tout, puis feu au sol ;
-- aucun aplat plat ni quad visible). Effets d'origine 4efb_gkm1 (D:\ss_katon\_travail\storm\outils\gkm_manifeste.py -> particles/
-- arkaia_ktst_gkm.pcf) : souffle a la bouche (blt00), MUR DE FEU (blt01) porte par le front de la vague du gameplay (a.lua : 860 u/s,
-- 2150 u, cone), feu au sol sur toute la zone balayee (hitworld00 + foyers du gokakyu valides au B). Convar client ark_katon_a_rendu
-- (defaut storm ; autre = rendu de reference d'avant). Gameplay : a.lua (D.MEKKYAKU).
local PCF_A = "particles/arkaia_ktst_gkm.pcf"
local SAS, SAM, SAG = "arkaia_ktst_gkm_souffle", "arkaia_ktst_gkm_mur", "arkaia_ktst_gkm_sol"
-- Arkaia : A tsunami retire (mode « souffle » fige dans sorts/a.lua) : S.DessinerAStorm n'est plus appele, le PCF gkm n'est plus
-- charge ni ses systemes precaches (fichier non livre) ; convar ark_katon_a_rendu retiree.
-- if game and game.AddParticles then game.AddParticles(PCF_A) for _, n in ipairs({ SAS, SAM, SAG }) do PrecacheParticleSystem(n) end end
local A = { NM = 7, H_MUR = 200, K_MUR_MIN = 1.2, K_SOUF = 2.4, K_SOL = 1.6, K_FOYER = 1.6, DT_FOYER = 0.09, K_FIN = 1.7 }   -- H_MUR : hauteur du mur a CP1 = 1 (planche)
S.A_STORM = A
function S.DessinerAStorm(e, t, cam)
    local D = S.SORTS.a
    if not D or not D.FRONT then return end
    cam = cam or EyePos()
    local E = e.KTSA
    if not E then E = { murs = {}, sol = {}, nsol = 0, fin = {} } e.KTSA = E end
    local a = t - D.T_B
    if a < 0 then return end
    local f = e:GetCap():Forward()
    f.z = 0 f:Normalize()
    local r = Vector(f.y, -f.x, 0)
    local p = e:GetDepart()
    local TFIN, MK = D.TFIN, D.MEKKYAKU
    local T_SOL = MK and MK.T_SOL or 3.2
    local d = D.FRONT(t)
    local la = D.LARG(d)
    local ht = (80 + 0.23 * d) * (0.5 + 0.5 * math.Clamp(a / 0.5, 0, 1))
    local id = e:EntIndex() * 16
    local lan = e:GetLanceur()
    -- 1. SOUFFLE : jaillit de la bouche et file jusqu'au front naissant
    if not E.souffle then
        local bouche = p + Z * 62 + f * 16
        if IsValid(lan) and lan.LookupBone then
            local b = lan:LookupBone("ValveBiped.Bip01_Head1")
            local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
            if m then bouche = m:GetTranslation() + f * 14 end
        end
        E.bouche = bouche
        E.souffle = Lancer(SAS, bouche, f, A.K_SOUF)
    end
    if E.souffle and E.souffle:IsValid() and a < 0.6 then
        local pos = E.bouche + f * math.min(a * 900, d)
        E.souffle:SetControlPoint(0, pos)
        E.souffle:SetControlPoint(7, cam)
    elseif a >= 0.6 and not E.souffle_fin then E.souffle_fin = true Couper(E.souffle) end
    -- 2. MUR : NM murs portes par le front (cone : bords en retrait), echelle = hauteur de la vague ; le mur nait a 250 u du lanceur
    -- (avant : le souffle seul, comme le jeu ou le mur nait au bout du souffle) : le lanceur n'est pas dans les flammes
    if t < TFIN and d >= 250 then
        local k = math.max(A.K_MUR_MIN, ht / A.H_MUR)
        for i = 1, A.NM do
            local u = (i - 1) / (A.NM - 1) * 2 - 1
            local pos = SolSous(p + f * (d - 0.20 * la * u * u) + r * (la * u * 0.9) + Z * 80)
            local ps = E.murs[i]
            if not ps then ps = Lancer(SAM, pos, f, k) E.murs[i] = ps or false end
            if ps and ps:IsValid() then
                ps:SetControlPoint(0, pos)
                ps:SetControlPoint(1, Vector(k, 0, 0))
                ps:SetControlPoint(7, cam)
            end
        end
        -- 3. FEU AU SOL : foyers semes juste derriere le front, sur toute la largeur ; brulent jusqu'a TFIN + T_SOL
        if t >= (E.prochain or 0) and d > 120 then
            E.prochain = t + A.DT_FOYER
            E.nsol = E.nsol + 1
            local n = E.nsol
            local hx, hy = (n * 0.618034) % 1, (n * 0.754877) % 1
            local x = math.max(d - 120 - 260 * hx, 40)
            local y = (hy * 2 - 1) * D.LARG(x) * 0.85
            local q = SolSous(p + f * x + r * y + Z * 80) + Z * 10
            E.sol[#E.sol + 1] = Lancer(n % 3 == 0 and SAG or "arkaia_ktst_gkk_meche", q, f, n % 3 == 0 and A.K_SOL or A.K_FOYER)
        end
        LumiereSansSol(id, p + f * d + Z * (0.4 * ht), 900 + la, 6)
        if not E.sec then E.sec = true if S.Secouer then S.Secouer(5, 2.6) end end
    elseif t >= TFIN and not E.murs_fin then
        E.murs_fin = true
        for _, ps in pairs(E.murs) do if ps then Couper(ps) end end
        -- 4. DEFERLEMENT : la vague s'abat au bout de sa course (explosions du Goryuka validees au D, en grand)
        for i = -1, 1 do
            local q = SolSous(p + f * (D.PORT - 0.2 * la * i * i) + r * (la * 0.55 * i) + Z * 80)
            E.fin[#E.fin + 1] = Lancer("arkaia_ktst_gkk_imp_dragon", q + Z * 110, f, A.K_FIN)
        end
        if S.Secouer then S.Secouer(9, 0.8) end
    end
    if t >= TFIN and t < TFIN + T_SOL then
        local w = 1 - (t - TFIN) / T_SOL
        LumiereSansSol(id + 1, p + f * (D.PORT * 0.6) + Z * 60, 1400, 3 * w * (0.85 + 0.15 * math.sin(t * 11)))
    end
    if t > TFIN + 1.0 and not E.fin_c then E.fin_c = true for _, ps in pairs(E.fin) do Couper(ps) end end
    if t > TFIN + T_SOL and not E.sol_fin then E.sol_fin = true for _, ps in pairs(E.sol) do Couper(ps) end end
end

-- ===================== Katon A V2 = GRAND SOUFFLE DE FEU de la reference en DA Katon (28/11, Toshi : « La rang A reprend le grand souffle de
-- feux de la reference ») : systemes d'origine du portage (ark_natures, arkaia_nt_k3.pcf : NS_KatonRang_S_Start_Final, Ns_Katon_Rang_S_Final,
-- NS_KatonRang_S_Effect_Final) recopies TELS QUELS dans particles/arkaia_katon_zk_da.pcf (arkaia_ktzk_*), textures remappees sur le feu
-- Katon valide (outil local convertir_souffle_da.py). CP0 pose comme le moteur de la reference (position + repere
-- avant / droite / haut) ; poses de Katon_09 : Start (80, 0, 30) et S_Final (60, 0, 30) cm depuis GetLocation, rotation = tangage de la
-- visee + lacet ; Effect (20, 0, 30), lacet + 180. Ecart « sans entrave » : la pose suit le lanceur qui marche / saute / tourne et sa
-- visee en temps reel (lissage 0,08 s ; la reference : tangage a 10 deg / s, perso tourne a 15 deg / s). Gameplay : a.lua (D.ZK).
local PCF_ZK = "particles/arkaia_katon_zk_da.pcf"
local ZK_SYS = { depart = "arkaia_ktzk_ns_katonrang_s_start_final", souffle = "arkaia_ktzk_ns_katon_rang_s_final", effet = "arkaia_ktzk_ns_katonrang_s_effect_final" }
-- Arkaia : forme « barrage » retiree (forme « origine » figee, FormeOrigineZK) : le PCF zk_da n'est plus charge (fichier non livre).
-- if game and game.AddParticles then game.AddParticles(PCF_ZK) for _, n in pairs(ZK_SYS) do PrecacheParticleSystem(n) end end
-- ORIGINE de la reference (outil local convertir_origine.py) : V7 = banc seulement (comparaison ORIGINE | DA, harnais yukzo :
-- ARK_KATON_ZK_ORIGINE = true) ; V10 = forme PAR DEFAUT, en qualite HD (convertir_origine_hd.py)
local PCF_ZO = "particles/arkaia_katon_zk_origine.pcf"
local ZK_SYS_O = { depart = "arkaia_ktzo_ns_katonrang_s_start_final", souffle = "arkaia_ktzo_ns_katon_rang_s_final", effet = "arkaia_ktzo_ns_katonrang_s_effect_final" }
if game and game.AddParticles and file.Exists(PCF_ZO, "GAME") then game.AddParticles(PCF_ZO) for _, n in pairs(ZK_SYS_O) do PrecacheParticleSystem(n) end end
-- 08/12 (FPS) : variante LOINTAINE de l'origine (arkaia_katon_zk_loin.pcf, arkaia_ktzl_*) : memes systemes, durees, materiaux et
-- modeles ; grandes flammes, trainees et etincelles a moitie (emission et max_particles). Choisie UNE fois a l'allumage, camera a plus
-- de ZK_LOIN u du lanceur (comme les flammes du fil de kt d) ; fichier absent (article pas a jour) : l'origine partout, comme avant.
local PCF_ZL = "particles/arkaia_katon_zk_loin.pcf"
local ZK_SYS_L = { depart = "arkaia_ktzl_ns_katonrang_s_start_final", souffle = "arkaia_ktzl_ns_katon_rang_s_final", effet = "arkaia_ktzl_ns_katonrang_s_effect_final" }
local ZK_LOIN = 3000
local ZL_OK = false
if game and game.AddParticles and file.Exists(PCF_ZL, "GAME") then
    game.AddParticles(PCF_ZL) for _, n in pairs(ZK_SYS_L) do PrecacheParticleSystem(n) end
    ZL_OK = true
    -- prechargement d'arrivee (cl_prechauffe.lua) : la 1re creation d'un systeme coute 100 a 450 ms, la variante y passe aussi
    ARK_NV2_PRECHARGEMENT_PLUS = ARK_NV2_PRECHARGEMENT_PLUS or {}
    ARK_NV2_PRECHARGEMENT_PLUS.nv2_katon_embrasement = { pcf = { ZK_SYS_L.souffle, ZK_SYS_L.effet, ZK_SYS_L.depart } }
end
local function PoserZK(ps, pos, ang)
    ps:SetControlPoint(0, pos)
    ps:SetControlPointOrientation(0, ang:Forward(), ang:Right(), ang:Up())
end
local function CreerZK(nom, pos, ang)
    if not CreateParticleSystemNoEntity then return nil end
    local ps = CreateParticleSystemNoEntity(nom, pos, ang)
    if ps then PoserZK(ps, pos, ang) end
    return ps
end
-- ===================== A V7 (28/11, Toshi : « Et pour le katon ta juste a reprendre celui de la reference de base et mettre notre da ») : le
-- grand souffle de la reference TEL QUEL (3 systemes d'origine, formes, tailles, trajets, timing), matiere Storm seule changee
-- (outil local convertir_souffle_v7.py). Les grandes flammes (MASSE) ont un bas FONDU (plus de coupe nette au sol) ; vue
-- plongeante : leurs planches sans fondu (_haut), car vu d'en haut le sol ne coupe rien et le fondu mangerait la moitie de la flamme.
local MASSE_ZK = { "fo002", "fo003", "fo004", "fo005", "fo006", "fo007", "fo009" }
S.ZK_HAUT = S.ZK_HAUT or {}
-- 08/12 (FPS, sonde a chaud du relais : pointe de 33 ms dans le dessin du A a 2,99 s, prechargement fini) : les planches « _haut »
-- n'existent pas pour ark_kt_zo (forme origine, la seule jouee) ; ni dans l'article des kits, ni ailleurs. Passer en vue plongeante
-- (>= 60 deg sur la masse) faisait chercher 7 textures absentes dans tous les montages (a-coup) et posait la texture d'erreur sur
-- les grandes flammes. On ne bascule plus que si les planches existent, verifie UNE fois au chargement (file.Exists).
local HAUT_EXISTE = {}
for _, d in ipairs({ "ark_kt_zo", "ark_kt_zk" }) do
    HAUT_EXISTE[d] = file and file.Exists and file.Exists("materials/" .. d .. "/k3/s_final/" .. MASSE_ZK[1] .. "_haut.vtf", "GAME") or false
end
S.ZK_HAUT_EXISTE = HAUT_EXISTE                             -- (harnais)
local function TexturesMasseZK(haut, dos)                -- V10 : dos = ark_kt_zk (DA) ou ark_kt_zo (origine HD)
    dos = dos or "ark_kt_zk"
    if not HAUT_EXISTE[dos] then return end              -- 08/12 : pas de planches « _haut » : les matieres gardent leur planche (VMT)
    if S.ZK_HAUT[dos] == haut then return end
    S.ZK_HAUT[dos] = haut
    for _, n in ipairs(MASSE_ZK) do
        local m = Material(dos .. "/k3/s_final/" .. n)
        if m and not m:IsError() then m:SetTexture("$basetexture", dos .. "/k3/s_final/" .. n .. (haut and "_haut" or "")) end
    end
end
-- V10 (29/11, Toshi : « refait exactement pareille a droite avec notre soufle » sur la comparaison ORIGINE | V7 ; « je veux ce feux la de
-- partout ») : forme par defaut = ORIGINE de reference en qualite HD (convertir_origine.py + convertir_origine_hd.py : arkaia_ktzo_*,
-- ark_kt_zo) ; convar ark_katon_a_forme : origine (defaut) | barrage (V9 : T, mur epais en Lua sur le PCF DA arkaia_ktzk_*)
local function FormeOrigineZK()
    -- Arkaia : plus de convar ark_katon_a_forme, la forme par defaut (origine) est figee.
    return true
end
function S.DessinerASouffle(e, t, cam)
    local D = S.SORTS.a
    local Z9 = D and D.ZK
    if not Z9 or t < Z9.T_SOUF then return end
    cam = cam or EyePos()
    local E = e.KTZK
    if not E then E = {} e.KTZK = E end
    local fin = Z9.T_SOUF + Z9.DUREE
    local lan = e:GetLanceur()
    local ok = IsValid(lan) and (not lan.Alive or lan:Alive())
    local base = ok and lan:GetPos() or e:GetDepart()
    local av = ok and lan:EyeAngles() or e:GetCap()
    local now = CurTime()
    local cible = Angle(math.Clamp(av.p, -60, 60), av.y, 0)
    if not E.ang then E.ang, E.t = cible, now end
    local k = 1 - math.exp(-math.max(now - E.t, 0) / 0.08)
    E.t = now
    E.ang = LerpAngle(k, E.ang, cible)
    local ang = Angle(E.ang.p, E.ang.y, 0)
    local yaw = Angle(0, ang.y, 0)
    local function Off(o) return base + yaw:Forward() * o.x + Vector(0, 0, o.z) end
    if t < fin and ok then
        if not E.souffle then
            local cps0 = SolSous(base + Z * 40) - Z * 200000
            local SY = FormeOrigineZK() and ZK_SYS_O or ZK_SYS
            if SY == ZK_SYS_O and ZL_OK and cam:DistToSqr(base) > ZK_LOIN * ZK_LOIN then SY = ZK_SYS_L end   -- 08/12 : variante lointaine
            E.orig = FormeOrigineZK()
            E.depart = CreerZK(SY.depart, Off(Z9.DEPART), ang) or false
            if E.depart then E.depart:SetControlPoint(12, cps0) end
            E.souffle = CreerZK(SY.souffle, Off(Z9.BOUCHE), ang) or false
            if E.souffle then E.souffle:SetControlPoint(12, cps0) end
            E.effet = CreerZK(SY.effet, Off(Z9.EFFET), Angle(0, ang.y + 180, 0)) or false
            if S.Secouer and cam:Distance(base) < 2000 then S.Secouer(4, 1.0) end
        end
        -- V3 : CP12 = sol sous le lanceur, 200 000 u plus bas : les flammes reglent leur taille sur leur hauteur (plus de coupe droite au sol)
        if not E.solt or now > E.solt then E.solt = now + 0.2 E.sol = SolSous(base + Z * 40) end
        -- vue plongeante (> ~25 deg sur la masse) : la coupe au sol ne se voit pas -> CP12 abaisse de 1 000 u = tailles de la reference entieres
        -- (vue de haut gardee) ; vue basse (jeu a la 3e personne, face, cote) : tailles reglees sur la hauteur, aucun sprite dans le sol
        local mc = (E.sol or base) + ang:Forward() * 1600
        local dh = math.max(math.sqrt((cam.x - mc.x) ^ 2 + (cam.y - mc.y) ^ 2), 1)
        local el = math.deg(math.atan2(cam.z - (E.sol or base).z, dh))
        local kb = math.Clamp((el - 75) / 7, 0, 1)                    -- V3h : tailles entieres seulement vue presque a la verticale (>= 75-82 deg : sprites a plat, pas de coupe visible)
        kb = kb * kb * (3 - 2 * kb)
        local cps = (E.sol or base) - Z * (200000 + 1000 * kb)
        if E.depart and E.depart:IsValid() and t < Z9.T_SOUF + 2.5 then PoserZK(E.depart, Off(Z9.DEPART), ang) E.depart:SetControlPoint(7, cam) E.depart:SetControlPoint(12, cps) end
        if E.souffle and E.souffle:IsValid() then
            PoserZK(E.souffle, Off(Z9.BOUCHE), ang) E.souffle:SetControlPoint(12, cps)
            -- V8 (dessin de Toshi : jet puis BARRAGE en bande fine perpendiculaire) : CP3 = sol sous la bouche + 40 u, cap seul : repere du
            -- barrage (grandes flammes qui partent a droite et a gauche depuis la pointe du jet, convertir_souffle_v8.py), a plat au sol
            local p3 = Off(Z9.BOUCHE)
            p3.z = (E.sol or base).z + 40
            E.souffle:SetControlPoint(3, p3)
            E.souffle:SetControlPointOrientation(3, yaw:Forward(), yaw:Right(), yaw:Up())
        end
        if E.effet and E.effet:IsValid() then PoserZK(E.effet, Off(Z9.EFFET), Angle(0, ang.y + 180, 0)) end
        -- lumiere le long du souffle (ne touche pas le sol : pas de coin jaune)
        local o, f = Off(Z9.BOUCHE), ang:Forward()
        local id = e:EntIndex() * 16
        LumiereSansSol(id + 3, o + f * 260, 700, 4)
        LumiereSansSol(id + 4, o + f * 800, 1000, 3)
        if (not E.sec_t or now > E.sec_t) and S.Secouer and cam:Distance(o) < 1600 then E.sec_t = now + 0.5 S.Secouer(1.6, 0.6) end
        -- V7 : le souffle de la reference seul, tel quel (plus d'eventail V6 ni de T) ; planches de la masse selon la vue (bas fondu / vue de haut)
        local dos = E.orig and "ark_kt_zo" or "ark_kt_zk"
        TexturesMasseZK(el >= (S.ZK_HAUT[dos] and 52 or 60), dos)
    end
    if t >= fin and not E.fini and E.souffle ~= nil then
        E.fini = true
        if E.souffle and E.souffle:IsValid() then E.souffle:StopEmission(false, false) end        -- detache : les flammes en vol finissent
        if E.depart and E.depart:IsValid() then E.depart:StopEmission(false, false) end
        if E.effet and E.effet:IsValid() then E.effet:StopEmissionAndDestroyImmediately() end       -- livraison arret = « effacer »
    end
end

