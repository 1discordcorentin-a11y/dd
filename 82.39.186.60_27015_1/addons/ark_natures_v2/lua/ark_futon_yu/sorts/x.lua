-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sorts/x.lua
-- Futon HIDEN / rang X (25/11/2026) « Rasenshuriken » (choix de Toshi : « en Hiden on vas faire le Rasenshuriken »). Au-dessus du S : le plus grand du kit.
-- 1. charge 2,0 s : la sphere se forme au-dessus de la main, les 4 grandes lames se deploient et tournent de plus en plus vite (R 420 u) ;
-- 2. il part vers le point vise ; 3. DOME geant (R 1 900 u, 4,6 s) : des milliers d'aiguilles de vent coupent tous ceux qui sont dedans, ils sont aspires et souleves ;
-- 4. le dome se referme d'un coup puis EXPLOSE : les 4 lames partent dans les 4 directions. DA Yuno.
local S = ARK_FUTON_YU
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("futon/x", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local D = {}
S.SORTS.x = D
local T_N, T_P, T_L = 0.72, 1.08, 2.60          -- noyau, lames, lancer
local RS, HS = 520, 530                          -- rayon du shuriken, hauteur au-dessus du lanceur
local V = 4600                                   -- 25/11 « c trop lent le shuriken quand tu l envoie » (avant 1650)
local RZ, T_D, T_I = 1900, 4.6, 0.38             -- dome : rayon, duree, implosion
local DMAX = 4500                                -- 06/12 (Slayn : « Donner au projectile une longue portee ») : 2100 -> 4500 u
D.duree = T_L + DMAX / V + 0.6 + T_D + T_I + 3.6
D.retard = 0.05
local Z = Vector(0, 0, 1)
local H_L = 680                                  -- le lanceur s'eleve (25/11 « il monte en l'air avec le Rasen Shuriken dans les mains »)
local MAIN = 84                                  -- hauteur des mains levees
local function Lisse(a, b, x) local u = math.Clamp((x - a) / (b - a), 0, 1) return u * u * (3 - 2 * u) end
-- deplacement PARTAGE (predit) : monte, plane pendant la charge, petit recul au lancer, redescend doucement
hook.Add("Move", "ArkFutonYU_RS", function(ply, mv)
    local t0 = ply:GetNWFloat("ArkRS_T0", 0)
    if t0 <= 0 then return end
    local t = CurTime() - t0
    if t < 0.13 or t > T_L + 3 then return end
    if t < T_L then
        local cible = ply:GetNWFloat("ArkRS_Z0", 0) + ply:GetNWFloat("ArkRS_H", 0) * (1 - (1 - math.Clamp((t - 0.13) / 0.80, 0, 1)) ^ 2) + 4 * math.sin(t * 3) * Lisse(0.9, 1.2, t)
        local vz = math.Clamp((cible - mv:GetOrigin().z) / 0.05, -500, 2400)
        if ply:OnGround() and vz > 20 then vz = math.max(vz, 230) end
        mv:SetVelocity(Vector(0, 0, vz))
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    elseif t < T_L + 0.22 then
        local f = Angle(0, ply:EyeAngles().y, 0):Forward()
        mv:SetVelocity(f * -130 + Vector(0, 0, 40))
    elseif not ply:OnGround() then
        local v = mv:GetVelocity()
        if v.z < -420 then mv:SetVelocity(Vector(v.x * 0.96, v.y * 0.96, -420)) end
    end
end)
-- 08/12 (Toshi : « recule la cam quand on met le Rasenshuriken, on ne voit rien quand je le lance ») : pendant la montee, la
-- charge et le lancer (ArkRS_T0, jusqu'a T_L + 3 s), la camera recule de CAM_RECUL par le chemin commun ARK_CAM_RECUL
-- (ark_core/cam/cl_ark_camera.lua : recul a plat, hauteur pleine, fondu a l'aller et au retour).
local CAM_RECUL = 1100                           -- shuriken de 520 u de rayon a 530 u au-dessus d'un lanceur monte de 680 u
if CLIENT then
    ARK_CAM_RECUL = ARK_CAM_RECUL or {}
    ARK_CAM_RECUL.futon_rasenshuriken = function(ply)
        local t0 = IsValid(ply) and ply:GetNWFloat("ArkRS_T0", 0) or 0
        if t0 <= 0 then return 0 end
        local t = CurTime() - t0
        return (t > -0.2 and t < T_L + 3) and CAM_RECUL or 0
    end
end

if SERVER then
    function D.Preparer(e, p)
        e.Etat = { dans = {}, nc = 0 }
        local o = p:GetPos()
        local tr = util.TraceHull and util.TraceHull({ start = o, endpos = o + Z * (H_L + 120), mins = Vector(-16, -16, 0), maxs = Vector(16, 16, 72), mask = MASK_SOLID_BRUSHONLY, filter = p }) or {}
        p:SetNWFloat("ArkRS_H", math.Clamp((tr.Hit and tr.HitPos and (tr.HitPos.z - o.z) or (H_L + 120)) - 110, 0, H_L))
        p:SetNWFloat("ArkRS_Z0", o.z)
        p:SetNWFloat("ArkRS_T0", CurTime() + 0.05)
        timer.Simple(0.40, function() if IsValid(p) then p:SetNWFloat("ArkFutonLeve", CurTime() + T_L + 0.15) end end)
        timer.Simple(T_N, function() SonR(e, "s_rs_charge.wav", 96, 100, 1) end)
        timer.Simple(0.05 + T_L - 0.10, function() SonR(e, "s_rs_lance.wav", 108, 100, 1) end)
        timer.Simple(T_L + 3.2, function() if IsValid(p) then p:SetNWFloat("ArkRS_T0", 0) end end)
        timer.Simple(0.18, function() SonR(e, "s_dash.wav", 92, 116, 0.8) end)
        timer.Simple(0.05, function() SonR(e, "s_souffle_grave.wav", 90, 110, 1) end)
        for k = 0, 4 do timer.Simple(0.75 + 0.34 * k, function() SonR(e, "s_kamaitachi.wav", 84 + 2 * k, 92 + 11 * k, 0.45 + 0.1 * k) end) end
        timer.Simple(0.80, function() SonR(e, "s_tornade.wav", 88, 120, 0.6) end)
        timer.Simple(0.05 + T_P, function() SonR(e, "s_whoosh.wav", 92, 96, 1) SonR(e, "s_senpu.wav", 90, 120, 0.8) end)
        timer.Simple(1.55, function() SonR(e, "s_tornade.wav", 92, 140, 0.8) end)
        timer.Simple(0.05 + T_L, function() SonR(e, "s_dash.wav", 102, 84, 1) SonR(e, "s_kamaitachi.wav", 98, 130, 1) end)
    end

    local function Leve(b, d)
        if b.SetNWFloat and (b.ArkFutonNW or 0) < CurTime() then b.ArkFutonNW = CurTime() + 0.1 b:SetNWFloat("ArkFutonLeve", CurTime() + d) end
    end
    function D.Penser(e, t)
        local st = e.Etat
        local lan = e:GetLanceur()
        if t < T_L or st.fini then return end
        -- lancer : vers le point vise
        if not st.p0 then
            if not IsValid(lan) or not lan:Alive() then st.fini = true return end    -- Arkaia : un lanceur mort ne lance pas (comme le javelot)
            local o = lan:GetPos()
            local fy = Angle(0, lan:EyeAngles().y, 0):Forward()
            st.p0 = o + Z * 70 + fy * (60 + RS * 0.2)              -- sortie de la main droite (img 17 du lancer)
            local a = lan:EyeAngles()
            local F = Angle(math.Clamp(a.p or 0, -20, 45), a.y, 0):Forward()
            local but = o + Z * 64 + F * DMAX
            local tr = util.TraceLine({ start = o + Z * 64, endpos = but, mask = MASK_SOLID, filter = function(x) return not (x == e or x:IsPlayer() or (x.IsNPC and x:IsNPC())) end })
            if tr.Hit and tr.HitNormal then but = tr.HitPos end
            st.but = Vector(but.x, but.y, S.Sol(but) + 130)
            st.dir = st.but - st.p0
            st.dist = st.dir:Length()
            st.dir:Normalize()
            e:SetC2(st.p0)
            e:SetC3(st.dir)
        end
        if not st.dome then
            local d = math.min(V * (t - T_L), st.dist)
            local pos = st.p0 + st.dir * d
            local boum = d >= st.dist - 1
            -- 06/12 (Slayn : « Il doit exploser au premier contact avec une cible ou un obstacle. S'il ne touche rien, il explose de
            -- lui-meme une fois sa portee maximale atteinte ») : le trajet de ce tick est trace contre le monde et les objets (avant :
            -- seul le point vise au lancer comptait, et le vol vers le sol + 130 traversait murs et reliefs) ; les cibles restent
            -- testees juste apres, par leur distance au shuriken
            local d0 = st.d or 0
            if d > d0 + 1 then
                local tr = util.TraceLine({ start = st.p0 + st.dir * d0, endpos = pos, mask = MASK_SOLID,
                    filter = function(x) return not (x == e or x == lan or x:IsPlayer() or (x.IsNPC and x:IsNPC())) end })
                if tr.Hit and not tr.StartSolid then
                    pos = tr.HitPos - st.dir * 24
                    boum = true
                end
            end
            st.d = d
            -- 06/12 (dechets serveur) : distance au carre en composantes (Z = haut), au lieu de 3 Vector par victime.
            local lim2 = (RS * 0.42) * (RS * 0.42)
            for _, b in ipairs(S.Victimes(lan)) do
                local bp = b:GetPos()
                local dx, dy, dz = bp.x - pos.x, bp.y - pos.y, bp.z + 40 - pos.z
                if dx * dx + dy * dy + dz * dz < lim2 then boum = true break end
            end
            if boum then
                st.dome, st.td = pos, t
                S.Evt("x_dome", e, 1, pos, st.dir, RZ)
                SonR(e, "s_goheki.wav", 120, 84, 1)
                SonNV2("futon/x", S.SONS .. "s_impact.wav", pos, 120, 62, 1)
                hook.Run("ArkErm_Son", e, S.SONS .. "s_impact.wav", "jouer", 0)
                SonNV2("futon/x", S.SONS .. "s_goheki.wav", pos, 120, 70, 1)
                hook.Run("ArkErm_Son", e, S.SONS .. "s_goheki.wav", "jouer", 0)
                for k = 0, 11 do timer.Simple(0.15 + 0.37 * k, function() SonR(e, "s_kamaitachi.wav", 105, 118 + (k % 4) * 12, 0.75) end) end
                for k = 0, 2 do timer.Simple(0.1 + 1.45 * k, function() SonR(e, "s_tornade_grave.wav", 105, 104 + 8 * k, 0.9) SonR(e, "s_tornade.wav", 104, 128, 0.6) end) end
                hook.Run("ArkErm_Debug", "futon_yu x dome a " .. math.floor(st.dist) .. " u")
            end
            return
        end
        -- dome : aspire, souleve, coupe
        local td = t - st.td
        local c = st.dome
        local imp = td > T_D
        if td < T_D + T_I then
            local ra = math.min(td / 0.45, 1)
            for i, b in ipairs(S.Victimes(lan)) do
                local p = b:GetPos()
                local vx, vy, vz = p.x - c.x, p.y - c.y, p.z - c.z         -- 06/12 : p - c en composantes (dechets serveur)
                local r2 = math.sqrt(vx * vx + vy * vy)
                local dedans = r2 < RZ * ra and math.abs(vz) < RZ * 0.8
                if st.dans[b] or dedans then
                    if not st.dans[b] then
                        st.dans[b] = true hook.Run("ArkErm_Debug", "futon_yu x prend " .. b:Nick())
                        S.Coup(e, b, "x_prise", true)                       -- Arkaia : degats de l'impact du dome (une fois)
                    end
                    -- Arkaia : le dome est une prise ARK_CC (« root », duree_dome du panel, bornee a l'implosion). Refusee
                    -- ou ecoulee : la victime n'est plus aspiree ; si elle sort du dome, coupures et explosion ne la suivent plus.
                    if S.Tenu(e, b, "root", math.min(S.Valeur(e, "duree_dome", T_D + T_I), T_D + T_I - td)) then
                        local ux, uy = -vx / math.max(r2, 1), -vy / math.max(r2, 1)
                        local m = math.min(td / 3.2, 1)
                        local rv = 190 + (i * 83) % 330                                   -- chacun tourne sur son orbite
                        local vit = math.Clamp((r2 - rv) * 0.9, -260, 520) * (imp and 2.6 or 1)
                        local tg = 260 + 300 * m
                        local zt = c.z + 60 + (i * 61) % 300 + 60 * math.sin(td * 2.3 + i * 1.9)
                        local vz = math.Clamp((zt - p.z) * 3.2, -320, 360)
                        if b.OnGround and b:OnGround() then vz = 272 end
                        local w = b:GetVelocity()
                        b:SetVelocity(Vector(ux * vit + uy * tg - w.x, uy * vit - ux * tg - w.y, vz - w.z))
                        Leve(b, 0.3)
                    elseif not dedans then
                        st.dans[b] = nil
                    end
                end
            end
            if not imp and td > 0.35 and td >= (st.nc + 1) * 0.24 then
                st.nc = math.floor(td / 0.24)
                local k = 0
                for b in pairs(st.dans) do
                    if S.Vise(e, b) then                                    -- Arkaia : vivant et encore une cible
                        k = k + 1
                        do                                                  -- 08/12 (Toshi : hit en boucle) : chaque tick (0,24 s), plus un sur deux
                            S.Evt("x_coupe", e, 20 + k, b:WorldSpaceCenter(), st.dir, st.nc)
                            S.Coup(e, b, "x_coupe")                         -- Arkaia : degats (une coupure)
                            if st.nc % 3 == 0 then S.Reaction(b, "arkaia_m_beaten_upfront_head", 0.2) end
                        end
                    end
                end
                if k > 0 then SonR(e, "s_kunai_hit.wav", 92, 100 + (st.nc * 7) % 30, 0.5) end
            end
            if imp and not st.imp then
                st.imp = true
                S.Evt("x_imp", e, 2, c, st.dir, T_I)
                SonR(e, "s_dash.wav", 108, 130, 1)
            end
            return
        end
        if not st.fini then
            st.fini = true
            S.LacherTout(e)                                                 -- Arkaia : fin du dome, les prises tombent
            S.Evt("x_fin", e, 3, c, st.dir, RZ)
            SonR(e, "s_goheki.wav", 125, 60, 1)
            SonR(e, "s_impact.wav", 125, 58, 1)
            SonR(e, "s_hit_lourd.wav", 120, 62, 1)
            SonR(e, "s_sol.wav", 118, 58, 1)
            for k = 1, 3 do timer.Simple(0.16 * k, function() SonR(e, "s_impact.wav", 115, 56 + 6 * k, 0.9) end) end
            timer.Simple(0.45, function() SonR(e, "s_goheki.wav", 115, 54, 0.9) end)
            local k = 0
            for b in pairs(st.dans) do
                if S.Vise(e, b) then                                        -- Arkaia : vivant et encore une cible
                    k = k + 1
                    local v = b:GetPos() - c
                    local dh = Vector(v.x, v.y, 0)
                    if dh:Length() < 10 then dh = Vector(math.cos(k * 2.4), math.sin(k * 2.4), 0) end
                    dh:Normalize()
                    S.Coup(e, b, "x_explosion")                             -- Arkaia : degats de l'explosion
                    if b.SetNWFloat then b:SetNWFloat("ArkFutonLeve", CurTime() + 1.8) end
                    b:SetVelocity(dh * 1750 + Z * 760 - b:GetVelocity())
                    S.Evt("x_touche", e, 300 + k, b:GetPos(), dh, 0)
                    S.Projete(b, dh, 0.6, 760)
                    hook.Run("ArkErm_Debug", "futon_yu x explose " .. b:Nick())
                end
            end
        end
    end
    return
end

-- ================================================================== CLIENT
local Y, L = S.Y, S.Lisse
local cos, sin, min, max, pi, abs, exp, floor, log, tan = math.cos, math.sin, math.min, math.max, math.pi, math.abs, math.exp, math.floor, math.log, math.tan
local E1, E2 = Vector(1, 0, 0), Vector(0, 1, 0)
-- 09/12 (pilote FPS : Futon sans dechets Lua par image) : grands traits du vol (~490 Vector neufs par image) et souffle au sol du dome
-- (44) avec 3 Vector recycles et des operations en place (Set / Mul / Add / Sub), dans le meme ordre que les operateurs : memes floats,
-- donc memes points (preuve hors jeu en float32, toute la vie du sort). Repli : `ark_futon_vec 0` (ou ARK_FUTON_VEC = false), relu
-- a chaque dessin. Une seule table (Dessin0 est pres de la limite de 60 upvalues de LuaJIT).
local XV = { p = Vector(), o = Vector(), t = Vector(), cv = CreateClientConVar("ark_futon_vec", "1", true, false, "Futon x : Vector recycles dans le vol et le dome (0 = comme avant)") }
function XV.on() return ARK_FUTON_VEC ~= false and XV.cv:GetBool() end
local VM = Vector()                                  -- reste seulement pour NappePlan (inutilisee)
local SPL = S.Spine()
-- 05/12 (optimisation, passe 3) : plus aucun Vector par sommet : mesh.Position(x, y, z) (2 passages Lua -> C de moins par sommet, avant :
-- VM:SetUnpacked + mesh.Position(VM)) et composantes des Vector lues une fois par appel, hors des boucles (avant : jusqu'a 33 lectures
-- par sommet, chacune un passage dans le C de GMod). Memes expressions dans le meme ordre : memes valeurs au bit pres.
-- STRIP : grilles emises en bandes de triangles (cl_yuno.lua, Emettre) : memes triangles, meme sens, 35 a 50 % de sommets en moins.
local STRIP = true
local mBegin, mEnd, mPos, mTex, mCol, mAdv = mesh.Begin, mesh.End, mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
-- bandes sur une liste de quads de grille Q[1..nq] (Q = indice du sommet (i, k), rangees de largeur W, quads (i, k) (i, k + 1)
-- (i + 1, k + 1) (i + 1, k)) : (i + 1, k), (i, k), puis (i + 1, k + 1), (i, k + 1)... ; 2 sommets doubles entre deux rangees.
-- Appels de ce fichier : 2 600 quads au plus (sphere 26 x 96), donc moins de 6 000 sommets par mesh.Begin.
local function Bandes(Q, nq, W, Emit)
    local nv = 4
    for qq = 2, nq do nv = nv + ((Q[qq] == Q[qq - 1] + 1) and 2 or 6) end
    mBegin(MATERIAL_TRIANGLE_STRIP, nv - 2)
    for qq = 1, nq do
        local i1 = Q[qq]
        if qq == 1 or Q[qq - 1] ~= i1 - 1 then           -- debut de rangee : (i + 1, k), (i, k)
            local d = i1 + W
            if qq > 1 then Emit(Q[qq - 1] + 1) Emit(d) end -- 2 sommets doubles : triangles vides, parite gardee
            Emit(d) Emit(i1)
        end
        Emit(i1 + W + 1) Emit(i1 + 1)
    end
    mEnd()
end

-- 05/12 (optimisation, passe 4, levier D) : PIECES RIGIDES en IMesh. Un Disque sans « demi » ni o.z, un Croissant et un AnneauCam ne
-- changent d'une image a l'autre que par leur position, leurs axes, leur rotation et leur taille : tout cela passe dans une matrice
-- modele (cam.PushModelMatrix) ; la forme (en unites de rayon), les UV et les couleurs sont construits UNE fois dans un IMesh (Mesh()).
-- Cle = tout ce qui fixe la forme et les octets de couleur (matiere, epaisseur, rapports largeur / rayon, couleur, alpha EXACT) : une
-- cle vue a une image precedente est construite (une cle qui change a chaque image, alpha en rampe par exemple, reste en dynamique,
-- sans construction). Image : memes triangles, memes UV, memes octets de couleur ; positions calculees par la carte (float32, matrice
-- x forme) au lieu du Lua (ecart mesure par la preuve, quelques 1e-4 u). Quads hors champ dessines aussi (la carte les coupe).
-- Limites : 672 quads (Disque, 2 688 sommets) par IMesh, bien sous 32 768. Au plus IM_MAX IMesh vivants ; une entree inutilisee
-- depuis plus de 0,5 s est detruite (crochet Think, retire des que le cache est vide) ; cache garde dans S (rechargement : rien ne fuit).
local IMESH = true
local IM_MAX = 48
local IMC = S.IMC or { n = 0, nb = 0, t = {}, tp = 0, fp = 0 }
S.IMC = IMC
local IM_M = Matrix()
local PushMM, PopMM = _G.cam.PushModelMatrix, _G.cam.PopModelMatrix  -- (« cam » est l'oeil en argument dans les fonctions de dessin)
local function IM_Purge()
    local now = RealTime()
    if now - IMC.tp < 0.5 then return end
    local fp = IMC.fp                                -- image du dernier passage : une entree pas servie depuis est detruite
    IMC.tp, IMC.fp = now, FrameNumber()
    for cle, en in pairs(IMC.t) do
        if en.der < fp then
            if en.a then en.a:Destroy() end
            if en.b then en.b:Destroy() end
            if en.ok then IMC.nb = IMC.nb - 1 end
            IMC.t[cle] = nil
            IMC.n = IMC.n - 1
        end
    end
    if IMC.n <= 0 then IMC.n = 0 hook.Remove("Think", "ArkFutonYU_IMC") end
end
-- entree prete a dessiner (deja construite, ou a construire : cle deja vue a une image precedente), sinon nil (dessin dynamique).
-- nv = sommets a construire. Au plus IM_BUDGET sommets construits par image (une construction coute autant de passages qu'un dessin
-- dynamique complet) : les autres cles attendent l'image suivante, en dynamique (memes triangles), et la pointe reste bornee.
local IM_BUDGET = 5400
local function IM_Entree(cle, nv)
    local f = FrameNumber()
    local en = IMC.t[cle]
    if not en then
        en = { vu = f, der = f }
        IMC.t[cle] = en
        IMC.n = IMC.n + 1
        if IMC.n == 1 then IMC.tp, IMC.fp = RealTime(), f hook.Add("Think", "ArkFutonYU_IMC", IM_Purge) end
        return nil
    end
    en.der = f
    if en.ok then return en end
    if en.vu < f and IMC.nb < IM_MAX then
        if IMC.fb ~= f then IMC.fb, IMC.kb = f, 0 end
        if IMC.kb + nv <= IM_BUDGET then
            IMC.kb = IMC.kb + nv
            return en
        end
    end
    return nil
end
-- rapport quantifie (2^-36 pres) : la cle ne bouge pas avec le bruit d'arrondi de r et w (meme rapport, autre taille)
local function IM_Q(x) return floor(x * 68719476736 + 0.5) / 68719476736 end
-- matrice : colonnes R (u1 cos sp + u2 sin sp), R (u2 cos sp - u1 sin sp), R n, C (rotation sp dans le plan, taille R)
local function IM_Matrice(Cx, Cy, Cz, ax, ay, az, bx, by, bz, ex, ey, ez, R, sp)
    local cs, sn = cos(sp), sin(sp)
    IM_M:SetUnpacked(R * (ax * cs + bx * sn), R * (bx * cs - ax * sn), R * ex, Cx,
        R * (ay * cs + by * sn), R * (by * cs - ay * sn), R * ey, Cy,
        R * (az * cs + bz * sn), R * (bz * cs - az * sn), R * ez, Cz,
        0, 0, 0, 1)
end

-- SPHERE de vent peinte en spirales (loxodromes) : c, R ; o = { mat, N, m, q, rot, flux, col, alpha(u) u = 0 sommet -> 1 bas, a0 centre, a1 bord, p, ph1, axe }
-- 05/12 (optimisation) : sommets ranges dans des tableaux plats recycles (avant : une table neuve par sommet, jusqu'a 2 600 par sphere
-- et 10 spheres par image -> a-coups du ramasse-miettes) ; cos / sin de chaque meridien calcules une fois par appel (memes valeurs).
-- Les quads dont les 4 sommets ont un alpha exactement 0 (faces arriere avec face = true) sont sautes : VMT yu_spirale (+ _b),
-- yu_st_rasen, yu_st_rasen2, fv_voile, yu_st_dome2 = $translucent + $vertexalpha (alpha 0 -> rien). Ordre garde, compte exact.
local SV_X, SV_Y, SV_Z, SV_U, SV_V, SV_A, SV_Q, SV_C, SV_S = {}, {}, {}, {}, {}, {}, {}, {}, {}
local NUL_SV = { yu_spirale = true, yu_st_rasen = true, yu_st_rasen2 = true, fv_voile = true, yu_st_dome2 = true }
local BLANC = { 255, 255, 255 }
-- 05/12 (optimisation, passe 2) : sphere entiere hors champ (sans o.fn : rayon R exact) -> rien ; sinon code de pyramide par sommet
-- (S.Code) et quads dont les 4 codes ont un bit commun sautes (entierement hors champ). Ordre garde, compte exact.
local SV_O = {}
local VUE = S.VUE
-- 05/12 (optimisation, passe 5) : copie de S.Code qui lit les axes de la vue dans des locales du fichier, posees une fois par appel de
-- Disque / Aiguilles (VueLoc) au lieu de 14 lectures de VUE par code. Memes expressions, dans le meme ordre : memes codes.
local VL_ex, VL_ey, VL_ez, VL_fx, VL_fy, VL_fz, VL_rx, VL_ry, VL_rz, VL_ux, VL_uy, VL_uz, VL_tx, VL_ty, VL_kx, VL_ky, VL_hm
local function VueLoc()
    VL_ex, VL_ey, VL_ez, VL_fx, VL_fy, VL_fz = VUE.ex, VUE.ey, VUE.ez, VUE.fx, VUE.fy, VUE.fz
    VL_rx, VL_ry, VL_rz, VL_ux, VL_uy, VL_uz = VUE.rx, VUE.ry, VUE.rz, VUE.ux, VUE.uy, VUE.uz
    VL_tx, VL_ty, VL_kx, VL_ky = VUE.tx, VUE.ty, VUE.kx, VUE.ky
    VL_hm = VUE.hm                                  -- passe 7 : refraction de l'eau, plan de coupe (voir S.VueMaj)
end
local function CodeV(x, y, z, m)
    local dx, dy, dz = x - VL_ex, y - VL_ey, z - VL_ez
    local c = dx * VL_fx + dy * VL_fy + dz * VL_fz
    local h = dx * VL_rx + dy * VL_ry + dz * VL_rz
    local v = dx * VL_ux + dy * VL_uy + dz * VL_uz
    local lx, ly = VL_tx * c + m * VL_kx, VL_ty * c + m * VL_ky
    local k = 0
    if h > lx then k = 1 elseif -h > lx then k = 2 end
    if v > ly then k = k + 4 elseif -v > ly then k = k + 8 end
    if c < -m then k = k + 16 end
    if VL_hm and z - m > VL_hm then k = k + 32 end
    return k
end
local function Lg(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) end
-- facteur qui borne |a x + b y + c z| pour x^2 + y^2 + z^2 <= 1 : 1 si la base est orthonormee, sinon |a| + |b| + |c|
local function Borne(a, b, c)
    local la, lb, lc = Lg(a), Lg(b), Lg(c)
    if abs(la - 1) < 1e-4 and abs(lb - 1) < 1e-4 and abs(lc - 1) < 1e-4 and abs(a:Dot(b)) < 1e-4 and abs(a:Dot(c)) < 1e-4 and abs(b:Dot(c)) < 1e-4 then return 1.001 end
    return la + lb + lc
end
local SV_AN = {}
local SVC1, SVC2, SVC3 = 255, 255, 255
local SV_LODPX = 12                                  -- 08/12 : LOD a l'ecran des spheres (voir SphereVent)
local function EmitSV(j)
    mPos(SV_X[j], SV_Y[j], SV_Z[j])
    mTex(0, SV_U[j], SV_V[j])
    mCol(SVC1, SVC2, SVC3, 255 * SV_A[j])
    mAdv()
end
local function SphereVent(c, R, cam, o)
    if VUE.ok and not o.fn and S.HorsVue(c.x, c.y, c.z, abs(R) * Borne(o.u1 or E1, o.u2 or E2, o.n or Z) + 1) then return end
    local cul, band = VUE.ok, S.band
    -- passe 5 : code de pyramide calcule dans la boucle (expressions de S.Code, marge 0), axes de la vue lus une fois par appel
    local V_ex, V_ey, V_ez, V_fx, V_fy, V_fz, V_rx, V_ry, V_rz, V_ux, V_uy, V_uz, V_tx, V_ty, V_mx, V_my, V_hm
    if cul then
        V_ex, V_ey, V_ez, V_fx, V_fy, V_fz = VUE.ex, VUE.ey, VUE.ez, VUE.fx, VUE.fy, VUE.fz
        V_rx, V_ry, V_rz, V_ux, V_uy, V_uz = VUE.rx, VUE.ry, VUE.rz, VUE.ux, VUE.uy, VUE.uz
        V_tx, V_ty, V_mx, V_my = VUE.tx, VUE.ty, 0 * VUE.kx, 0 * VUE.ky
        V_hm = VUE.hm                               -- passe 7 : refraction de l'eau, plan de coupe (voir S.VueMaj)
    end
    local nt, ns = o.nt or 22, o.ns or 72
    -- 08/12 (FPS des techniques, x a -24 % en jeu) : LOD a l'ecran de la grille. Un anneau et un meridien sur 2 (ou sur 4) : les
    -- sommets gardes sont ceux de la grille complete (memes angles, memes UV, memes alphas), seuls les quads sont plus grands. Applique
    -- seulement si la plus grande arete de la grille reduite fait au plus SV_LODPX px vue du point le plus proche de la sphere (de
    -- pres : grille complete, rendu d'origine). Au harnais (vue loin), les spheres du noyau ont des aretes de 2 a 8 px.
    -- ARK_FUTON_LODX = false : grille complete partout.
    if ARK_FUTON_LODX ~= false and VUE.ok and not o.fn and VUE.kp then
        local dx, dy, dz = c.x - VUE.ex, c.y - VUE.ey, c.z - VUE.ez
        local dn = math.sqrt(dx * dx + dy * dy + dz * dz) - abs(R) * Borne(o.u1 or E1, o.u2 or E2, o.n or Z)
        if dn > 1 then
            local e = abs(R) * max(2 * pi / ns, ((o.ph1 or (pi - 0.06)) - (o.ph0 or 0.06)) / nt) * VUE.kp / dn
            local st = 1
            while st < 4 and e * st * 2 <= SV_LODPX and ns % (st * 2) == 0 and nt % (st * 2) == 0 and ns / (st * 2) >= 16 and nt / (st * 2) >= 5 do
                st = st * 2
            end
            if st > 1 then nt, ns = nt / st, ns / st end
        end
    end
    local q, N, m = o.q or 1.0, o.N or 8, o.m or 2
    local pu = -m / (2 * pi * max(q, 0.35))
    local col = Y.Col(o.col) or BLANC
    local u1, u2, n = o.u1 or E1, o.u2 or E2, o.n or Z
    -- passe 3 : composantes et options lues une fois par appel (avant : 15 lectures de Vector par sommet de la grille)
    local ax, ay, az, bx, by, bz, ex, ey, ez = u1.x, u1.y, u1.z, u2.x, u2.y, u2.z, n.x, n.y, n.z
    local cx, cy, cz, kx, ky, kz = c.x, c.y, c.z, cam.x, cam.y, cam.z
    local fn, face, oa, a0, a1, op, alpha, rot, flux = o.fn, o.face, o.a or 1, o.a0 or 0.3, o.a1 or 0.7, o.p or 1.6, o.alpha, o.rot or 0, o.flux or 0
    local p0, p1 = o.ph0 or 0.06, o.ph1 or (pi - 0.06)
    local W = ns + 1
    for k = 0, ns do
        local an = k / ns * 2 * pi
        SV_C[k], SV_S[k], SV_AN[k] = cos(an), sin(an), an
    end
    for i = 0, nt do
        local ph = p0 + (p1 - p0) * i / nt
        local sp, cp, sl = sin(ph), cos(ph), log(tan(ph / 2))
        local ali = alpha and alpha((ph - p0) / (p1 - p0)) or 1         -- ne depend que de l'anneau (avant : appele par sommet)
        for k = 0, ns do
            local an = SV_AN[k]
            local ca, sa = SV_C[k] * sp, SV_S[k] * sp
            local nx, ny, nz = ax * ca + bx * sa + ex * cp, ay * ca + by * sa + ey * cp, az * ca + bz * sa + ez * cp
            local rr = R * (fn and fn(an, ph) or 1)
            local x, y, z = cx + nx * rr, cy + ny * rr, cz + nz * rr
            local vx, vy, vz = kx - x, ky - y, kz - z
            local l = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
            local nv = (nx * vx + ny * vy + nz * vz) / l
            local f = 1 - abs(nv)
            local a = (face and L(-0.10, 0.0, nv) or 1) * oa * min(a0 + a1 * f ^ op, 1) * ali
            local th = an - rot
            local id = i * W + k + 1
            SV_X[id], SV_Y[id], SV_Z[id] = x, y, z
            SV_U[id], SV_V[id], SV_A[id] = m * th / (2 * pi) + pu * sl - flux, N * (th + q * sl) / (2 * pi), a
            if cul then
                local dx, dy, dz = x - V_ex, y - V_ey, z - V_ez
                local c_ = dx * V_fx + dy * V_fy + dz * V_fz
                local h_ = dx * V_rx + dy * V_ry + dz * V_rz
                local v_ = dx * V_ux + dy * V_uy + dz * V_uz
                local lx, ly = V_tx * c_ + V_mx, V_ty * c_ + V_my
                local kc = 0
                if h_ > lx then kc = 1 elseif -h_ > lx then kc = 2 end
                if v_ > ly then kc = kc + 4 elseif -v_ > ly then kc = kc + 8 end
                if c_ < 0 then kc = kc + 16 end
                if V_hm and z > V_hm then kc = kc + 32 end
                SV_O[id] = kc
            end
        end
    end
    local mat = o.mat or "yu_spirale"
    render.SetMaterial(S.Mat(mat))
    local saut, nq = NUL_SV[mat], 0
    for i = 0, nt - 1 do
        for k = 0, ns - 1 do
            local id = i * W + k + 1
            if (not saut or SV_A[id] ~= 0 or SV_A[id + 1] ~= 0 or SV_A[id + W + 1] ~= 0 or SV_A[id + W] ~= 0)
                and (not cul or band(band(SV_O[id], SV_O[id + 1]), band(SV_O[id + W + 1], SV_O[id + W])) == 0) then nq = nq + 1 SV_Q[nq] = id end
        end
    end
    if nq == 0 then return end
    SVC1, SVC2, SVC3 = col[1], col[2], col[3]
    if STRIP then Bandes(SV_Q, nq, W, EmitSV) return end
    mBegin(MATERIAL_QUADS, nq)
    for qq = 1, nq do
        local id = SV_Q[qq]                              -- (i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k) : meme ordre qu'avant
        EmitSV(id) EmitSV(id + 1) EmitSV(id + W + 1) EmitSV(id + W)
    end
    mEnd()
end
-- NAPPE en spirale sur un plan quelconque
local function NappePlan(c, u1, u2, n, o)
    local nr, ns = o.nr or 24, o.ns or 96
    local q, N, m = o.q or 0.6, o.N or 14, o.m or 3
    local pu = -m / (2 * pi * max(q, 0.35))
    local col = Y.Col(o.col) or { 255, 255, 255 }
    local Pr, Pa, Pz, tot = {}, {}, {}, 0
    for i = 0, nr do
        local r = o.r0 + (o.r1 - o.r0) * (i / nr) ^ 1.3
        Pr[i], Pa[i], Pz[i] = r, min(max(o.alpha(r / o.R), 0), 1), (o.z or 0) + (o.relief and o.relief(r / o.R) or 0)
        tot = tot + Pa[i]
    end
    if tot < 0.02 then return end
    render.SetMaterial(S.Mat(o.mat or "yu_spirale"))
    mesh.Begin(MATERIAL_QUADS, nr * ns)
    for i = 0, nr - 1 do
        for k = 0, ns - 1 do
            for v = 1, 4 do
                local ii = (v == 1 or v == 2) and i or i + 1
                local kk = (v == 1 or v == 4) and k or k + 1
                local an, r = kk / ns * 2 * pi, Pr[ii]
                local ca, sa, z = cos(an) * r, sin(an) * r, Pz[ii]
                VM:SetUnpacked(c.x + u1.x * ca + u2.x * sa + n.x * z, c.y + u1.y * ca + u2.y * sa + n.y * z, c.z + u1.z * ca + u2.z * sa + n.z * z)
                mesh.Position(VM)
                local th, sl = an - (o.rot or 0), log(r / o.R)
                mesh.TexCoord(0, m * th / (2 * pi) + pu * sl - (o.flux or 0), N * (th + q * sl) / (2 * pi))
                mesh.Color(col[1], col[2], col[3], 255 * Pa[ii])
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

-- MAILLAGE DE STORM : piece (S.STORM), centre C, rayon R (lames = 1), axes u1 u2 n, rotation sp ; o = { mat, a, uv(u, v, x, y, r) -> u, v, polaire, c1, c2 (face, bord), p, zk (epaisseur), fn(x, y, z) -> alpha }
-- 05/12 (optimisation, passe 2) : piece entiere hors champ -> rien. Bornes de la piece (rayon dans le plan, |z|) calculees une fois.
local STB = setmetatable({}, { __mode = "k" })
local function Storm(piece, C, R, u1, u2, n, sp, cam, o)
    local M = S.STORM and S.STORM[piece]
    if not M or (o.a or 1) <= 0.02 then return end
    local d, nt = M.d, M.n
    if VUE.ok then
        local b = STB[M]
        if not b then
            local rm, zm = 0, 0
            for j = 1, nt * 27, 9 do
                local r = math.sqrt(d[j] * d[j] + d[j + 1] * d[j + 1])
                if r > rm then rm = r end
                if abs(d[j + 2]) > zm then zm = abs(d[j + 2]) end
            end
            b = { rm, zm }
            STB[M] = b
        end
        if S.HorsVue(C.x, C.y, C.z, abs(R) * (b[1] * (Lg(u1) + Lg(u2)) + b[2] * abs(o.zk or 1) * Lg(n)) + 1) then return end
    end
    local cs, sn = cos(sp), sin(sp)
    local c1, c2 = Y.Col(o.c1) or { 253, 254, 255 }, Y.Col(o.c2) or { 120, 190, 250 }
    local zk, p, a = o.zk or 1, o.p or 1.6, 255 * (o.a or 1)
    render.SetMaterial(S.Mat(o.mat))
    local pu, q, N, m = 0, o.q or 1, o.N or 4, o.m or 1
    if o.polaire then pu = -m / (2 * pi * max(abs(q), 0.35)) end
    -- passe 3 : composantes lues une fois par appel (avant : 24 lectures de Vector par sommet, 1 296 sommets pour le noyau)
    local Cx, Cy, Cz, ax, ay, az, bx, by, bz, ex, ey, ez = C.x, C.y, C.z, u1.x, u1.y, u1.z, u2.x, u2.y, u2.z, n.x, n.y, n.z
    local kx, ky, kz = cam.x, cam.y, cam.z
    local k = 1
    local reste = nt
    while reste > 0 do
        local nb = min(reste, 5000)
        mBegin(MATERIAL_TRIANGLES, nb)
        for _ = 1, nb do
            local th0
            for v = 1, 3 do
                local x, y, z, u, vv, al, nx, ny, nz = d[k], d[k + 1], d[k + 2] * zk, d[k + 3], d[k + 4], d[k + 5], d[k + 6], d[k + 7], d[k + 8]
                k = k + 9
                local lx, ly = x * cs - y * sn, x * sn + y * cs
                local mx, my = nx * cs - ny * sn, nx * sn + ny * cs
                local wx, wy, wz = Cx + (ax * lx + bx * ly + ex * z) * R, Cy + (ay * lx + by * ly + ey * z) * R, Cz + (az * lx + bz * ly + ez * z) * R
                local gx, gy, gz = ax * mx + bx * my + ex * nz, ay * mx + by * my + ey * nz, az * mx + bz * my + ez * nz
                local vx, vy, vz = kx - wx, ky - wy, kz - wz
                local l = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
                local f = max(1 - abs((gx * vx + gy * vy + gz * vz) / l), 0) ^ p
                local r = math.sqrt(x * x + y * y)
                if o.bord then f = max(f, o.bord(x, y, r)) end
                if o.polaire then
                    local th = math.atan2(y, x)
                    if v == 1 then th0 = th elseif th - th0 > pi then th = th - 2 * pi elseif th0 - th > pi then th = th + 2 * pi end
                    local sl = log(max(r, 0.02))
                    u, vv = m * th / (2 * pi) + pu * sl - (o.flux or 0), N * (th + q * sl) / (2 * pi)
                elseif o.uv then u, vv = o.uv(u, vv) end
                mPos(wx, wy, wz)
                mTex(0, u, vv)
                mCol(c1[1] + (c2[1] - c1[1]) * f, c1[2] + (c2[2] - c1[2]) * f, c1[3] + (c2[3] - c1[3]) * f, a * al * (o.fa and o.fa(r, z, f) or 1))
                mAdv()
            end
        end
        mEnd()
        reste = reste - nb
    end
end

-- DISQUE peint (texture radiale) : lentille dessus + dessous, tournee de sp ; o = { mat, a, e = epaisseur, c, r0 }
-- 05/12 (optimisation) : grille (nr + 1) x (ns + 1) calculee une fois par appel (avant : chaque sommet 4 fois par face) ; seule la
-- hauteur lz depend de la face, elle est calculee par anneau et par face avec la meme expression. Avec « demi », les quads dont les
-- 4 sommets ont un alpha exactement 0 sont sautes : yu_st_etoile et yu_st_air = $translucent + $vertexalpha (alpha 0 -> rien).
local DQ_LX, DQ_LY, DQ_U, DQ_V, DQ_A, DQ_PX, DQ_PY, DQ_PZ, DQ_LZ, DQ_Q = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
local NUL_DQ = { yu_st_etoile = true, yu_st_air = true }
-- 05/12 (optimisation, passe 2) : disque entier hors champ -> rien ; sinon code de pyramide de chaque sommet pris sur le plan
-- (hauteur o.z) avec la marge du bombe (e R (1 - r^2)^1.2 a cet anneau) : valable pour les 2 faces. Quads hors champ sautes.
local DQ_O, DQ_CA, DQ_SA, DQ_CC, DQ_SC = {}, {}, {}, {}, {}
local DQC1, DQC2, DQC3 = 255, 255, 255
local function EmitDQ(j)
    mPos(DQ_PX[j], DQ_PY[j], DQ_PZ[j])
    mTex(0, DQ_U[j], DQ_V[j])
    mCol(DQC1, DQC2, DQC3, DQ_A[j])
    mAdv()
end
-- passe 4 (levier D) : face d'un disque rigide en IMesh, rayon 1, rotation 0 ; memes quads (i, k), (i, k + 1), (i + 1, k + 1),
-- (i + 1, k) dans le meme ordre, memes UV, meme couleur, alpha 255 o.a (le chemin dynamique emet 255 o.a x 1 sans « demi »)
local function DQ_Construire(im, sg, e, a255, c)
    mesh.Begin(im, MATERIAL_QUADS, 12 * 56)
    for i = 0, 11 do
        for k = 0, 55 do
            for v = 1, 4 do
                local ii = (v >= 3) and i + 1 or i
                local kk = (v == 2 or v == 3) and k + 1 or k
                local r = ii / 12
                local an = kk / 56 * 2 * pi
                local ca, sa = cos(an) * r, sin(an) * r
                mPos(ca, sa, sg * e * (1 - r * r) ^ 1.2)
                mTex(0, 0.5 + 0.5 * ca, 0.5 - 0.5 * sa)
                mCol(c[1], c[2], c[3], a255)
                mAdv()
            end
        end
    end
    mEnd()
end
local function Disque(C, R, u1, u2, n, sp, cam, o)
    if (o.a or 1) <= 0.02 then return end
    local nr, ns = 12, 56
    local e = o.e or 0
    if VUE.ok then
        local ln = Lg(n)
        if S.HorsVue(C.x, C.y, C.z, abs(R) * (Lg(u1) + Lg(u2)) + (abs(e * R) + abs(o.z or 0)) * ln + 1) then return end
    end
    local cul, Code, band = VUE.ok, CodeV, S.band   -- passe 5 : CodeV (copie de S.Code, axes de la vue en locales)
    if cul then VueLoc() end
    local faces = e > 0 and 2 or 1
    local c = o.c or BLANC
    local dessus = (cam - C):Dot(n) > 0 and 1 or -1
    if IMESH and not o.demi and (o.z or 0) == 0 then
        local mat, a255 = o.mat or "yu_st_disque", 255 * (o.a or 1)
        local en = IM_Entree(string.format("D%s %.17g %.17g %.17g %.17g %.17g", mat, e, a255, c[1], c[2], c[3]), faces * 2688)
        if en then
            local m = S.Mat(mat)
            if not en.ok then
                en.a = Mesh(m) DQ_Construire(en.a, faces == 2 and -1 or 0, e, a255, c)
                if faces == 2 then en.b = Mesh(m) DQ_Construire(en.b, 1, e, a255, c) end
                en.ok = true
                IMC.nb = IMC.nb + 1
            end
            render.SetMaterial(m)
            IM_Matrice(C.x, C.y, C.z, u1.x, u1.y, u1.z, u2.x, u2.y, u2.z, n.x, n.y, n.z, R, sp)
            PushMM(IM_M, true)
            if faces == 1 then en.a:Draw()
            elseif dessus > 0 then en.a:Draw() en.b:Draw()          -- la face cachee d'abord (sg = -dessus), comme avant
            else en.b:Draw() en.a:Draw() end
            PopMM()
            return
        end
    end
    local dm = o.demi and (cam - C) or nil
    if dm then dm = dm - n * dm:Dot(n) dm:Normalize() end
    local mat = o.mat or "yu_st_disque"
    render.SetMaterial(S.Mat(mat))
    local W = ns + 1
    local oz = o.z or 0
    local lnn = cul and Lg(n) or 0
    -- passe 3 : composantes lues une fois par appel (avant : 12 a 21 lectures de Vector par sommet de la grille, + 12 par face)
    local Cx, Cy, Cz, ax, ay, az, bx, by, bz, ex, ey, ez = C.x, C.y, C.z, u1.x, u1.y, u1.z, u2.x, u2.y, u2.z, n.x, n.y, n.z
    local dx, dy, dz
    if dm then dx, dy, dz = dm.x, dm.y, dm.z end
    local oa = o.a or 1
    for kk = 0, ns do                               -- cos / sin de chaque meridien une fois par appel (avant : par sommet), memes expressions
        local an = kk / ns * 2 * pi
        local ac = an + sp
        DQ_CA[kk], DQ_SA[kk], DQ_CC[kk], DQ_SC[kk] = cos(an), sin(an), cos(ac), sin(ac)
    end
    for ii = 0, nr do
        local r = ii / nr
        local mg = abs(e * R) * (1 - r * r) ^ 1.2 * lnn                -- ecart max d'une face au plan a cet anneau
        for kk = 0, ns do
            local ca, sa = DQ_CA[kk] * r, DQ_SA[kk] * r
            local lx, ly = DQ_CC[kk] * r * R, DQ_SC[kk] * r * R
            local id = ii * W + kk + 1
            DQ_LX[id], DQ_LY[id] = lx, ly
            DQ_U[id], DQ_V[id] = 0.5 + 0.5 * ca, 0.5 - 0.5 * sa
            local ad = 1
            if dm then ad = L(0.02, 0.14, ((ax * lx + bx * ly) * dx + (ay * lx + by * ly) * dy + (az * lx + bz * ly) * dz) / R) end
            DQ_A[id] = 255 * oa * ad
            if cul then DQ_O[id] = Code(Cx + ax * lx + bx * ly + ex * oz, Cy + ay * lx + by * ly + ey * oz, Cz + az * lx + bz * ly + ez * oz, mg + 0.01) end
        end
    end
    local saut, nq = dm and NUL_DQ[mat], 0
    for i = 0, nr - 1 do
        for k = 0, ns - 1 do
            local id = i * W + k + 1
            if (not saut or DQ_A[id] ~= 0 or DQ_A[id + 1] ~= 0 or DQ_A[id + W + 1] ~= 0 or DQ_A[id + W] ~= 0)
                and (not cul or band(band(DQ_O[id], DQ_O[id + 1]), band(DQ_O[id + W + 1], DQ_O[id + W])) == 0) then nq = nq + 1 DQ_Q[nq] = id end
        end
    end
    if nq == 0 then return end
    DQC1, DQC2, DQC3 = c[1], c[2], c[3]
    if not STRIP then mBegin(MATERIAL_QUADS, nq * faces) end
    for f = 1, faces do
        -- la face cachee d'abord
        local sg = faces == 1 and 0 or (f == 1 and -dessus or dessus)
        for ii = 0, nr do
            local r = ii / nr
            DQ_LZ[ii] = sg * e * R * (1 - r * r) ^ 1.2 + (o.z or 0)
        end
        for ii = 0, nr do
            local lz = DQ_LZ[ii]
            for kk = 0, ns do
                local id = ii * W + kk + 1
                local lx, ly = DQ_LX[id], DQ_LY[id]
                DQ_PX[id], DQ_PY[id], DQ_PZ[id] = Cx + ax * lx + bx * ly + ex * lz, Cy + ay * lx + by * ly + ey * lz, Cz + az * lx + bz * ly + ez * lz
            end
        end
        if STRIP then
            Bandes(DQ_Q, nq, W, EmitDQ)                  -- un mesh.Begin par face (les positions changent d'une face a l'autre)
        else
            for qq = 1, nq do
                local id = DQ_Q[qq]                      -- (i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k) : meme ordre qu'avant
                EmitDQ(id) EmitDQ(id + 1) EmitDQ(id + W + 1) EmitDQ(id + W)
            end
        end
    end
    if not STRIP then mEnd() end
end
-- CROISSANT : trait de vitesse turquoise doux, coeur blanc ; axe n, rayon r, de a0 sur lg radians, demi-largeur w
local CYAN = { 110, 200, 255 }
local BANDES = { { -1, 0, 0 }, { -0.55, 0.45, 0 }, { -0.16, 1, 1 }, { 0.16, 1, 1 }, { 0.55, 0.45, 0 }, { 1, 0, 0 } }
-- 05/12 (optimisation) : les 6 rangees x 21 sommets sont calcules une fois (avant : 400 calculs pour 126 sommets), memes expressions.
local CR_X, CR_Y, CR_Z, CR_R, CR_G, CR_B, CR_A = {}, {}, {}, {}, {}, {}, {}
local function EmitCR(id)
    mPos(CR_X[id], CR_Y[id], CR_Z[id])
    mTex(0, 0.5, 0.5)
    mCol(CR_R[id], CR_G[id], CR_B[id], CR_A[id])
    mAdv()
end
-- passe 4 (levier D) : croissant rigide en IMesh, rayon 1, depart a0 = 0 (kw = w / r, kz = z / r quantifies) ; memes quads
-- (b, i), (b + 1, i), (b + 1, i + 1), (b, i + 1) dans le meme ordre, memes couleurs et alphas (memes expressions, meme a)
local function CR_Construire(im, lg, kw, kz, a, cc, vx, vn)
    local W = 21
    for row = 1, 6 do
        local q = BANDES[row]
        for iu = 0, 20 do
            local u = iu / 20
            local d = q[1] * kw * max(sin(pi * u ^ 1.6), 0) ^ 0.8
            local an = lg * u
            local rr = 1 + d * vx
            local id = (row - 1) * W + iu + 1
            CR_X[id], CR_Y[id], CR_Z[id] = cos(an) * rr, sin(an) * rr, kz + d * vn
            CR_R[id], CR_G[id], CR_B[id], CR_A[id] = cc[1] + (252 - cc[1]) * q[3], cc[2] + (255 - cc[2]) * q[3], cc[3] + (255 - cc[3]) * q[3], 255 * a * q[2] * L(0, 0.15, u) * L(1, 0.9, u)
        end
    end
    mesh.Begin(im, MATERIAL_QUADS, 20 * 5)
    for b = 1, 5 do
        for i = 0, 19 do
            local lo, hi = (b - 1) * W + i + 1, b * W + i + 1
            EmitCR(lo) EmitCR(hi) EmitCR(hi + 1) EmitCR(lo + 1)
        end
    end
    mEnd()
end
-- fixe (passe 4) : appel dont la forme ne change pas d'une image a l'autre (noyau, sillage des pointes, vol) : seul candidat a l'IMesh
local function Croissant(C, u1, u2, n, r, a0, lg, w, a, z, c, vt, fixe)
    if a <= 0.02 or w < 0.5 then return end
    -- 05/12 (optimisation, passe 2) : trait entier hors champ (sphere : |r| + |w| dans le plan, |z| + |w| le long de n) -> rien
    if VUE.ok and S.HorsVue(C.x, C.y, C.z, (abs(r) + abs(w)) * (Lg(u1) + Lg(u2)) + (abs(z or 0) + abs(w)) * Lg(n) + 1) then return end
    local ns, cc = 20, c or CYAN
    local vx, vn = cos(vt or 0.5), sin(vt or 0.5)
    if IMESH and fixe and r > 1 then
        local kw, kz = IM_Q(w / r), IM_Q((z or 0) / r)
        local en = IM_Entree(string.format("C %.17g %.17g %.17g %.17g %.17g %.17g %.17g %.17g", lg, kw, kz, vt or 0.5, a, cc[1], cc[2], cc[3]), 400)
        if en then
            local m = S.Mat("fv_voile")
            if not en.ok then
                en.a = Mesh(m) CR_Construire(en.a, lg, kw, kz, a, cc, vx, vn)
                en.ok = true
                IMC.nb = IMC.nb + 1
            end
            render.SetMaterial(m)
            IM_Matrice(C.x, C.y, C.z, u1.x, u1.y, u1.z, u2.x, u2.y, u2.z, n.x, n.y, n.z, r, a0)
            PushMM(IM_M, true)
            en.a:Draw()
            PopMM()
            return
        end
    end
    render.SetMaterial(S.Mat("fv_voile"))
    local W = ns + 1
    -- passe 3 : composantes lues une fois par appel (avant : 12 lectures de Vector par sommet, 126 sommets)
    local Cx, Cy, Cz, ax, ay, az, bx, by, bz, ex, ey, ez = C.x, C.y, C.z, u1.x, u1.y, u1.z, u2.x, u2.y, u2.z, n.x, n.y, n.z
    for row = 1, 6 do
        local q = BANDES[row]
        for iu = 0, ns do
            local u = iu / ns
            local d = q[1] * w * max(sin(pi * u ^ 1.6), 0) ^ 0.8
            local an = a0 + lg * u
            local rr = r + d * vx
            local zz = (z or 0) + d * vn
            local ca, sa = cos(an) * rr, sin(an) * rr
            local id = (row - 1) * W + iu + 1
            CR_X[id], CR_Y[id], CR_Z[id] = Cx + ax * ca + bx * sa + ex * zz, Cy + ay * ca + by * sa + ey * zz, Cz + az * ca + bz * sa + ez * zz
            CR_R[id], CR_G[id], CR_B[id], CR_A[id] = cc[1] + (252 - cc[1]) * q[3], cc[2] + (255 - cc[2]) * q[3], cc[3] + (255 - cc[3]) * q[3], 255 * a * q[2] * L(0, 0.15, u) * L(1, 0.9, u)
        end
    end
    if STRIP then
        -- quads (b, i) (b + 1, i) (b + 1, i + 1) (b, i + 1) : bande (b + 1, 0) double, puis (b + 1, iu), (b, iu) pour iu = 0..ns
        -- (le double met le 1er vrai triangle en position impaire : meme sens que QUADS) ; entre deux bandes, le dernier sommet double.
        mBegin(MATERIAL_TRIANGLE_STRIP, 5 * (2 * W + 1) + 4 - 2)
        for b = 1, 5 do
            local lo, hi = (b - 1) * W + 1, b * W + 1
            if b > 1 then EmitCR((b - 2) * W + ns + 1) end
            EmitCR(hi)
            for iu = 0, ns do EmitCR(hi + iu) EmitCR(lo + iu) end
        end
        mEnd()
        return
    end
    mBegin(MATERIAL_QUADS, ns * 5)
    for b = 1, 5 do
        for i = 0, ns - 1 do
            local lo, hi = (b - 1) * W + i + 1, b * W + i + 1  -- (b, i), (b + 1, i), (b + 1, i + 1), (b, i + 1) : meme ordre qu'avant
            EmitCR(lo) EmitCR(hi) EmitCR(hi + 1) EmitCR(lo + 1)
        end
    end
    mEnd()
end
-- anneau net face camera
-- passe 3 : cos / sin des 49 angles calcules une fois au chargement (memes expressions : memes valeurs ; avant : 768 par anneau)
local AN_C, AN_S = {}, {}
for i = 0, 48 do
    local an = i / 48 * 2 * pi
    AN_C[i], AN_S[i] = cos(an), sin(an)
end
local AN_P = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255 }   -- Cx Cy Cz, b1, b2, c, 255 * a (appel en cours)
local function PtAnneau(i, rr, al)
    local P = AN_P
    local ca, sa = AN_C[i] * rr, AN_S[i] * rr
    mPos(P[1] + P[4] * ca + P[7] * sa, P[2] + P[5] * ca + P[8] * sa, P[3] + P[6] * ca + P[9] * sa)
    mTex(0, 0.5, 0.5)
    mCol(P[10], P[11], P[12], P[13] * al)
    mAdv()
end
-- passe 4 (levier D) : anneau rigide en IMesh, rayon 1 (kw = w / r quantifie) ; memes quads dans le meme ordre que MATERIAL_QUADS
-- ci-dessous, memes couleurs, alpha 255 a x (0 ou 1)
local function AN_Construire(im, kw, c, a)
    local P = AN_P
    P[1], P[2], P[3], P[4], P[5], P[6], P[7], P[8], P[9] = 0, 0, 0, 1, 0, 0, 0, 1, 0
    P[10], P[11], P[12], P[13] = c[1], c[2], c[3], 255 * a
    mesh.Begin(im, MATERIAL_QUADS, 96)
    for q = 1, 2 do
        for i = 0, 47 do
            for k = 1, 4 do
                local bord = (k == 1 or k == 4)
                local rr = q == 1 and (bord and 1 - kw or 1) or (bord and 1 or 1 + kw)
                local al = q == 1 and (bord and 0 or 1) or (bord and 1 or 0)
                PtAnneau((k == 1 or k == 2) and i or i + 1, rr, al)
            end
        end
    end
    mEnd()
end
local function AnneauCam(C, r, w, c, a, cam)
    if a <= 0.02 then return end
    local v = cam - C
    v:Normalize()
    local b1, b2 = Y.Base(v)
    -- 05/12 (optimisation, passe 2) : anneau entier hors champ (sphere de rayon |r| + |w|) -> rien
    if VUE.ok and S.HorsVue(C.x, C.y, C.z, (abs(r) + abs(w)) * (Lg(b1) + Lg(b2)) + 1) then return end
    if IMESH and r > 1 then
        local kw = IM_Q(w / r)
        local en = IM_Entree(string.format("A %.17g %.17g %.17g %.17g %.17g", kw, a, c[1], c[2], c[3]), 384)
        if en then
            local m = S.Mat("fv_voile")
            if not en.ok then
                en.a = Mesh(m) AN_Construire(en.a, kw, c, a)
                en.ok = true
                IMC.nb = IMC.nb + 1
            end
            render.SetMaterial(m)
            IM_Matrice(C.x, C.y, C.z, b1.x, b1.y, b1.z, b2.x, b2.y, b2.z, v.x, v.y, v.z, r, 0)
            PushMM(IM_M, true)
            en.a:Draw()
            PopMM()
            return
        end
    end
    render.SetMaterial(S.Mat("fv_voile"))
    local P = AN_P
    P[1], P[2], P[3], P[4], P[5], P[6], P[7], P[8], P[9] = C.x, C.y, C.z, b1.x, b1.y, b1.z, b2.x, b2.y, b2.z
    P[10], P[11], P[12], P[13] = c[1], c[2], c[3], 255 * a
    if STRIP then
        -- quads (i, bord) (i, milieu) (i + 1, milieu) (i + 1, bord) : meme schema que Croissant (bord = rangee b, milieu = b + 1)
        mBegin(MATERIAL_TRIANGLE_STRIP, 2 * (1 + 2 * 49) + 1 - 2)
        for q = 1, 2 do
            local rb, rm, ab, am = (q == 1) and r - w or r, (q == 1) and r or r + w, (q == 1) and 0 or 1, (q == 1) and 1 or 0
            if q == 2 then PtAnneau(48, r - w, 0) end    -- dernier sommet de l'anneau 1, double
            PtAnneau(0, rm, am)
            for i = 0, 48 do PtAnneau(i, rm, am) PtAnneau(i, rb, ab) end
        end
        mEnd()
        return
    end
    mBegin(MATERIAL_QUADS, 96)
    for q = 1, 2 do
        for i = 0, 47 do
            for k = 1, 4 do
                local bord = (k == 1 or k == 4)
                local rr = q == 1 and (bord and r - w or r) or (bord and r or r + w)
                local al = q == 1 and (bord and 0 or 1) or (bord and 1 or 0)
                PtAnneau((k == 1 or k == 2) and i or i + 1, rr, al)
            end
        end
    end
    mEnd()
end
local function Prof(on) if render.OverrideDepthEnable then render.OverrideDepthEnable(on, on) end end
-- BOULE : Rasengan de l'anime : coeur blanc, bleu clair, filets blancs qui tourbillonnent dans tous les sens, halo
-- 05/12 (passe 4, levier F) : couleurs et options recyclees (avant : ~20 tables neuves par noyau, ~10 par shuriken) ; chaque table
-- d'options recoit a chaque appel exactement les champs du constructeur d'avant (Storm, SphereVent et Disque lisent pendant l'appel
-- et ne gardent rien). Les couleurs fixes sont aussi la cle des IMesh (levier D) : meme table, meme cle.
-- (regroupees dans la table ON : le fichier depasserait 200 variables locales)
local ON = {
    C1 = { 40, 140, 255 }, C2 = { 120, 214, 255 }, C3 = { 240, 252, 255 }, C4 = { 236, 250, 255 }, C5 = { 130, 212, 255 },
    C6 = { 170, 226, 255 }, C7 = { 110, 206, 255 }, C8 = { 60, 150, 255 }, C9 = { 170, 222, 255 },
    STN = { mat = "fv_voile", c1 = { 190, 238, 255 }, c2 = { 52, 148, 246 }, p = 1.2 },
    SV1 = { mat = "yu_st_rasen", face = true, N = 2, m = 1, q = 0.9, nt = 22, ns = 48, a0 = 0.80, a1 = 0.20 },
    SV2 = { mat = "yu_st_rasen2", face = true, N = 3, m = 1, q = -0.8, nt = 22, ns = 48, a0 = 0.9, a1 = 0.1 },
    SV3 = { mat = "yu_st_rasen2", face = true, N = 3, m = 1, q = 1.1, nt = 22, ns = 48, a0 = 0.8, a1 = 0.2 },
    SV4 = { mat = "fv_voile", face = true, N = 1, m = 1, q = 1, nt = 18, ns = 40, a0 = 0, a1 = 0.95, p = 2.2, col = { 220, 246, 255 } },
    SV5 = { mat = "fv_voile", face = true, N = 1, m = 1, q = 1, nt = 18, ns = 40, a0 = 0.20, a1 = 0.75, p = 1.4, col = { 190, 236, 255 } },
    W = Vector(0, 0, 0), AX = Vector(0, 0, 0),                      -- recycles par SetUnpacked (meme arrondi que Vector())
    BL = { 228, 238, 248 }, FLOU = { 176, 220, 255 },
}
ON.DAIR = { mat = "yu_st_air" }
ON.DFL = { mat = "yu_st_etoile", e = 0.02, c = ON.FLOU }
ON.DET = { mat = "yu_st_etoile", e = 0.06, c = ON.BL }
ON.DDM = { mat = "yu_st_etoile", e = 0.06, c = ON.BL, demi = true }
local function Noyau(C, rn, u1, u2, n, sp, a, cam, t, mur, pouls)
    mur, pouls = mur or 1, pouls or 0
    rn = rn * (1 + 0.03 * sin(t * 23) + 0.02 * sin(t * 41))
    local v = cam - C
    v:Normalize()
    local O = ON
    Y.Lueur(C, rn * 5.0, O.C1, 0.50 * a, cam)
    Y.Lueur(C, rn * 2.6, O.C2, 0.75 * a, cam)
    Prof(true)
    O.STN.a = a
    Storm("noyau", C, rn / 0.3694 * 0.975, u1, u2, n, sp * 0.4, cam, O.STN)
    Prof(false)
    local o = O.SV1
    o.rot, o.flux, o.a, o.u1, o.u2, o.n = sp * 0.45, t * 0.9, a, u1, u2, n
    SphereVent(C, rn * 0.985, cam, o)
    local w = O.W
    w:SetUnpacked(n.x * 0.5 + u1.x, n.y * 0.5 + u1.y, n.z * 0.5 + u1.z)
    w:Normalize()
    local w1, w2 = Y.Base(w)
    o = O.SV2
    o.rot, o.flux, o.a, o.u1, o.u2, o.n = -sp * 0.6, -t * 1.6, a, w1, w2, w
    SphereVent(C, rn * 1.0, cam, o)
    o = O.SV3
    o.rot, o.flux, o.a, o.u1, o.u2, o.n = sp * 0.8, t * 2.2, a, u1, u2, n
    SphereVent(C, rn * 1.01, cam, o)
    -- bord clair, coeur blanc eclatant
    o = O.SV4
    o.a, o.u1, o.u2, o.n = a, u1, u2, n
    SphereVent(C, rn * 1.02, cam, o)
    Y.Lueur(C + v * rn * 0.7, rn * 0.95, O.C3, 0.85 * a, cam)
    AnneauCam(C, rn * 1.10, rn * 0.14, O.C4, 0.85 * a, cam)
    AnneauCam(C, rn * 1.34, rn * 0.28, O.C5, 0.45 * a, cam)
    -- filets de chakra blancs qui s'enroulent autour
    local ax = O.AX
    for k = 1, 6 do
        ax:SetUnpacked(sin(k * 2.4 + t * 2.6), math.cos(k * 1.7 - t * 3.1), sin(k * 3.1 + t * 2))
        ax:Normalize()
        local c1, c2 = Y.Base(ax)
        Croissant(C, c1, c2, ax, rn * (1.08 + 0.06 * (k % 3)), k * 1.3 + t * 18, 2.4, rn * 0.085, a * 0.95, 0, O.C6, 1.2, true)
    end
    if pouls > 0.02 then
        local rp = rn * (1 + 1.5 * sin(pi * pouls) ^ 0.6)
        o = O.SV5
        o.a, o.u1, o.u2, o.n = a * sin(pi * pouls), u1, u2, n
        SphereVent(C, rp, cam, o)
        Y.Lueur(C, rp * 2.4, O.C7, 0.9 * a * sin(pi * pouls), cam)
    end
end

-- LE RASENSHURIKEN : C centre, R rayon, axes u1 u2 n, sp = angle, kl = deploiement des lames, kn = taille de la boule, vit = flou, mur / pouls : voir Noyau
local function Shuriken(C, R, u1, u2, n, sp, kl, kn, a, cam, t, vit, mur, pouls)
    if a <= 0.02 then return end
    local rn = R * 0.20 * kn
    if kl > 0.03 then
        local O = ON
        local RL = R * (0.22 + 0.78 * kl)
        -- voile d'air : arcs fins autour
        O.DAIR.a = 0.60 * a * vit
        Disque(C, RL * 1.24, u1, u2, n, sp * 0.55, cam, O.DAIR)
        Y.Lueur(C, RL * 1.25, O.C8, 0.14 * a, cam)
        -- flou de rotation puis etoile a 4 croissants (anime)
        for q = 3, 1, -1 do O.DFL.a = (0.34 - 0.08 * q) * a * vit Disque(C, RL * 1.06, u1, u2, n, sp - 0.16 * q, cam, O.DFL) end
        O.DET.a = a
        Disque(C, RL * 1.06, u1, u2, n, sp, cam, O.DET)
        local vd = cam - C
        vd:Normalize()
        local pf = L(0.40, 0.14, abs(vd:Dot(n)))                 -- vu de profil : la lame passe devant la boule
        Noyau(C, rn, u1, u2, n, sp, a, cam, t, mur, pouls)
        if pf > 0.02 then O.DDM.a = a * pf Disque(C, RL * 1.06, u1, u2, n, sp, cam, O.DDM) end
        -- sillage fin des 4 pointes
        for k = 0, 3 do Croissant(C, u1, u2, n, RL * 0.985, sp + k * pi / 2 + 1.98 - 1.1, 1.1, RL * 0.016, a * 0.8 * vit, 0, O.C9, 0.4, true) end
        return
    end
    Noyau(C, rn, u1, u2, n, sp, a, cam, t, mur, pouls)
end

-- 05/12 (optimisation) : sommet d'aiguille, fonction du fichier (avant : une fermeture creee par aiguille, 1 400 par image)
local function PtAig(px, py, pz, r_, g_, b_, al)
    mPos(px, py, pz)                                 -- passe 3 : sans Vector (avant : VM:SetUnpacked + mesh.Position(VM))
    mTex(0, 0.5, 0.5)
    mCol(r_, g_, b_, al)
    mAdv()
end
-- AIGUILLES : nb petits traits effiles, tous dans un seul maillage (face camera), dans une demi-sphere, qui sautent toutes les 0,07 s
-- 05/12 (optimisation, passe 2) : chaque aiguille est d'abord calculee (memes expressions) puis gardee seulement si elle peut
-- dessiner : alpha 0 sur fv_voile ($translucent + $vertexalpha) -> rien, ou 4 sommets hors d'un meme plan de la pyramide -> hors
-- champ. Les gardees sont emises dans le meme ordre, mesh.Begin au compte exact.
local AG = {}
-- 05/12 (optimisation, passe 4, levier H) : tout ce qui ne depend que de la graine g, de l'aiguille k et de son cycle n (11 S.H, 2
-- sin / cos, une racine par aiguille et par image) est calcule une fois par cycle (toutes les 0,10 a 0,17 s) et garde par aiguille.
-- Memes expressions, memes valeurs : x = c_x + (cos(an) sin(ph)) rr, dans le meme ordre d'operations qu'avant.
local AGC = {}                                       -- AGC[g][k] = { pas, phase, n, cos an sin ph, sin an sin ph, cos ph, h3, dx, dy, dz, h7, h8, ve }
local AGC_N = 0
local function AG_Cache(g)
    local G = AGC[g]
    if G then return G end
    if AGC_N >= 4 then for k in pairs(AGC) do AGC[k] = nil end AGC_N = 0 end   -- au plus 4 graines gardees (2 en pratique : dome, explosion)
    G = {}
    AGC[g] = G
    AGC_N = AGC_N + 1
    return G
end
local function Aiguilles(c, R, t, g, nb, a, cam, sol)
    if a <= 0.02 then return end
    render.SetMaterial(S.Mat("fv_voile"))
    local cul, Code, band = VUE.ok, CodeV, S.band   -- passe 5 : CodeV (copie de S.Code, axes de la vue en locales)
    if cul then VueLoc() end
    local ng = 0
    local c_x, c_y, c_z, kx, ky, kz = c.x, c.y, c.z, cam.x, cam.y, cam.z   -- passe 3 : lus une fois (avant : 6 lectures par aiguille ; « cy » est pris)
    local G = AG_Cache(g)
    local kR = 0.6 + 0.4 * R / 1900
    for k = 1, nb do
        local A = G[k]
        if not A then
            A = { 0.10 + 0.07 * S.H(g, k), S.H(g, k + 900), nil }
            G[k] = A
        end
        local pas = A[1]
        local cy = t / pas + A[2]
        local n = floor(cy)
        local u = cy - n
        if A[3] ~= n then
            local gg = (k * 13 + n * 37) % 7919
            local an, sp = S.H(gg, 1) * 2 * pi, S.H(gg, 2)
            local ph = sp ^ 0.75 * pi * 0.5                      -- 0 = sommet
            -- direction : tangente (tourbillon) + desordre
            local dx, dy, dz = sin(an) + (S.H(gg, 4) - 0.5) * 1.5, -cos(an) + (S.H(gg, 5) - 0.5) * 1.5, (S.H(gg, 6) - 0.5) * 1.5
            local l = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
            A[3], A[4], A[5], A[6] = n, cos(an) * sin(ph), sin(an) * sin(ph), cos(ph)
            A[7], A[8], A[9], A[10] = 0.06 + 0.92 * S.H(gg, 3) ^ 0.62, dx / l, dy / l, dz / l
            A[11], A[12], A[13] = 46 + 120 * S.H(gg, 7) ^ 2, 1.6 + 2.6 * S.H(gg, 8), S.H(gg, 9) < 0.3
        end
        local rr = R * A[7]
        local x, y, z = c_x + A[4] * rr, c_y + A[5] * rr, max(c_z + A[6] * rr * 0.92, sol + 6)
        local dx, dy, dz = A[8], A[9], A[10]
        local lg = A[11] * kR
        local av = (u - 0.3) * lg * 2.2
        x, y, z = x + dx * av, y + dy * av, z + dz * av
        local vx, vy, vz = kx - x, ky - y, kz - z
        local d = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
        local wx, wy, wz = dy * vz - dz * vy, dz * vx - dx * vz, dx * vy - dy * vx
        local l = math.sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
        local w = A[12] * (0.8 + d / 2600)
        wx, wy, wz = wx / l * w, wy / l * w, wz / l * w
        local al = 255 * a * sin(pi * u) ^ 0.6 * L(40, 160, d)
        local ve = A[13]
        local r_, g_, b_ = ve and 130 or 253, ve and 195 or 254, 255
        -- losange tres allonge
        local x1, y1, z1, x3, y3, z3 = x - dx * lg, y - dy * lg, z - dz * lg, x + dx * lg, y + dy * lg, z + dz * lg
        local x2, y2, z2, x4, y4, z4 = x + wx, y + wy, z + wz, x - wx, y - wy, z - wz
        if al ~= 0 and (not cul or band(band(Code(x1, y1, z1, 0), Code(x2, y2, z2, 0)), band(Code(x3, y3, z3, 0), Code(x4, y4, z4, 0))) == 0) then
            local q = AG[ng + 1]
            if not q then q = {} AG[ng + 1] = q end
            ng = ng + 1
            q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9], q[10], q[11], q[12] = x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4
            q[13], q[14], q[15], q[16] = r_, g_, b_, al
        end
    end
    if ng == 0 then return end
    mBegin(MATERIAL_QUADS, ng)
    for k = 1, ng do
        local q = AG[k]
        local r_, g_, b_, al = q[13], q[14], q[15], q[16]
        PtAig(q[1], q[2], q[3], r_, g_, b_, al) PtAig(q[4], q[5], q[6], r_, g_, b_, al)
        PtAig(q[7], q[8], q[9], r_, g_, b_, al) PtAig(q[10], q[11], q[12], r_, g_, b_, al)
    end
    mEnd()
end

local function Assombrir(k)
    if k < 0.01 or not surface or not (_G.cam and _G.cam.Start2D) then return end
    _G.cam.Start2D()
    surface.SetDrawColor(2, 8, 12, 150 * k)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    _G.cam.End2D()
end

-- POUSSIERE dessinee (planche yu_gaz)
local function PoussierePrep(nb, g, o)
    local T = {}
    for k = 1, nb do T[k] = { S.H(g, k) * 2 * pi, o.r0 + o.dr * S.H(g, k + 50), o.v * (0.45 + 0.9 * S.H(g, k + 100)), o.s * (0.6 + 0.8 * S.H(g, k + 150)), o.dur * (0.7 + 0.5 * S.H(g, k + 200)), o.h * S.H(g, k + 250), S.H(g, k + 300) } end
    return T
end
-- passe 4 (levier F) : grains recycles (avant : une table neuve par grain et par image, 110 par image) et fonction de tri du fichier
-- (avant : une fermeture par image). Meme suite de valeurs dans le meme ordre avant le tri, meme comparaison : meme ordre trie.
local PQ, PQ_R = {}, {}
local function PlusLoin(x, y) return x[8] > y[8] end
local function Poussiere(T, c, t, cam, a)
    local A = EyeAngles()
    local R, U = A:Right(), A:Up()
    -- passe 3 : composantes lues une fois par appel (avant : 6 lectures par grain + 12 par grain dessine)
    local Rx, Ry, Rz, Ux, Uy, Uz = R.x, R.y, R.z, U.x, U.y, U.z
    local cx, cy, cz, kx, ky, kz = c.x, c.y, c.z, cam.x, cam.y, cam.z
    local Q = PQ
    for i = #Q, 1, -1 do Q[i] = nil end
    local nq = 0
    for k = 1, #T do
        local q = T[k]
        local u = t / q[5]
        if u < 1 then
            local r = q[2] + q[3] * (1 - (1 - u) ^ 2.6) * 0.8
            local x, y, z = cx + cos(q[1]) * r, cy + sin(q[1]) * r, cz + q[6] * (0.3 + 0.9 * u ^ 0.5) + q[4] * (0.35 + 0.55 * u ^ 0.6) + 60 * u
            nq = nq + 1
            local p = PQ_R[nq]
            if not p then p = {} PQ_R[nq] = p end
            p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8] = x, y, z, q[4] * (0.4 + 0.75 * u ^ 0.6), (q[7] - 0.5) * 1.5, u, q[7], (x - kx) ^ 2 + (y - ky) ^ 2 + (z - kz) ^ 2
            Q[nq] = p
        end
    end
    if #Q == 0 then return end
    table.sort(Q, PlusLoin)
    if VUE.ok then                                   -- 05/12 (optimisation, passe 2) : grains entierement hors champ retires (ordre garde)
        local j = 0
        for i = 1, #Q do
            local q = Q[i]
            if not S.HorsVue(q[1], q[2], q[3], abs(q[4]) * 1.5 + 1) then j = j + 1 Q[j] = q end
        end
        for i = #Q, j + 1, -1 do Q[i] = nil end
        if j == 0 then return end
    end
    render.SetMaterial(S.Mat("yu_gaz"))
    mBegin(MATERIAL_QUADS, #Q)
    for _, q in ipairs(Q) do
        local ca, sa = cos(q[5]) * q[4], sin(q[5]) * q[4]
        local ax, ay, az, bx, by, bz = Rx * ca + Ux * sa, Ry * ca + Uy * sa, Rz * ca + Uz * sa, Ux * ca - Rx * sa, Uy * ca - Ry * sa, Uz * ca - Rz * sa
        local f = min(1 + floor(13 * q[6] ^ 1.2), 15)
        local uu, vv = (f % 4) * 0.25, floor(f / 4) * 0.25
        local al = 255 * a * L(0, 0.06, q[6]) * L(1, 0.4, q[6]) * L(q[4] * 0.4, q[4] * 1.4, math.sqrt(q[8]))
        local cr = 236 - 26 * q[7]
        for v = 1, 4 do
            local sx = (v == 1 or v == 4) and -1 or 1
            local sy = (v == 1 or v == 2) and 1 or -1
            mPos(q[1] + ax * sx + bx * sy, q[2] + ay * sx + by * sy, q[3] + az * sx + bz * sy)
            mTex(0, uu + (sx < 0 and 0.004 or 0.246), vv + (sy > 0 and 0.004 or 0.246))
            mCol(cr, cr + 4, cr + 9, al)
            mAdv()
        end
    end
    mEnd()
end

-- ANIMATION DE NARUTO (Storm 2nrx) sur le lanceur : modele d'anims ValveBiped invisible ; ses rotations d'os sont recopiees sur le joueur (longueurs d'os du joueur gardees)
local MDL_RS = "models/slayn/arkaia/arkaia_futon/anims/arkaia_futon_rs.mdl"
local PRE = "arkaia_futon_rs_"
-- programme : { debut, sequence, image de depart, images par seconde, image de fin (tenue) }
local PROG = {
    { 0.00, "saut", 0, 30, 19, 20 },
    { 0.66, "charge", 0, 30, 20, 22 },                      -- bras droit leve a l'image 4-6, tenu
    { T_L - 17 / 30, "lancer", 0, 30, 53, 54 },             -- arme (img 3-13) puis lance (sortie de main img 17)
}
local FIN_RS = T_L + 37 / 30
local PXY = {}
local function Px(lan)
    local x = PXY[lan]
    if x and IsValid(x.cs) then return x end
    local cs = ClientsideModel(MDL_RS, RENDERGROUP_OPAQUE)
    if not IsValid(cs) then return end
    cs:SetNoDraw(true)
    x = { cs = cs, os = {} }
    PXY[lan] = x
    return x
end
hook.Add("Think", "ArkFutonYU_RSProxy", function()
    for l, x in pairs(PXY) do
        if not IsValid(l) or CurTime() - (l.ArkRS_T or -99) > FIN_RS + 0.4 then
            if IsValid(x.cs) then x.cs:Remove() end
            PXY[l] = nil
            -- 17/12 : rappel d'os rendu a la fin du sort (il restait sur le vrai joueur jusqu'a son depart)
            if IsValid(l) and l.ArkRS_CB then l:RemoveCallback("BuildBonePositions", l.ArkRS_CB) l.ArkRS_CB = nil end
        end
    end
end)
local function Poids(t) return L(0.0, 0.10, t) * (1 - L(FIN_RS - 0.25, FIN_RS, t)) end
local function Mettre(x, lan, t)
    local q = PROG[1]
    for _, p in ipairs(PROG) do if t >= p[1] then q = p end end
    if x.seq ~= q[2] then
        x.snap = x.der
        x.tsnap = CurTime()
        x.seq = q[2]
        local id = x.cs:LookupSequence(PRE .. q[2])
        if id and id >= 0 then x.cs:ResetSequence(id) x.cs:SetPlaybackRate(0) end
    end
    local img = min(q[3] + (t - q[1]) * q[4], q[5])
    if q[2] == "charge" then img = img + 0.25 * sin(CurTime() * 22) end          -- il tremble sous la force
    x.cs:SetCycle(math.Clamp(img / (q[6] - 1), 0, 0.999))
    x.cs:SetPos(lan:GetPos())
    x.cs:SetAngles(Angle(0, lan:EyeAngles().y, 0))
    x.cs:InvalidateBoneCache()
    x.cs:SetupBones()
end
local function Corps(ent)
    local t = CurTime() - (ent.ArkRS_T or -99)
    if t < 0 or t > FIN_RS then return end
    local x = PXY[ent]                                   -- 17/12 : cree par Poser (dessin), jamais au milieu d'un calcul d'os
    if not x or not IsValid(x.cs) then return end
    local k = Poids(t)
    if k < 0.01 then return end
    Mettre(x, ent, t)
    local n = ent:GetBoneCount()
    local vieux, neuf = {}, {}
    for i = 0, n - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then vieux[i] = Matrix(m) end
    end
    local sn = x.snap and 1 - min((CurTime() - (x.tsnap or 0)) / 0.12, 1) or 0
    local der = {}
    for i = 0, n - 1 do
        local om = vieux[i]
        if om then
            local pb = x.os[i]
            if pb == nil then
                pb = x.cs:LookupBone(ent:GetBoneName(i) or "") or false
                x.os[i] = pb
            end
            local par = ent:GetBoneParent(i)
            local pm = pb and x.cs:GetBoneMatrix(pb)
            local inv = par >= 0 and neuf[par] and vieux[par]:GetInverse()     -- nil si l'os parent est a l'echelle 0 (os cache)
            local nm
            if pm then
                local a = pm:GetAngles()
                if sn > 0 and x.snap[i] then a = LerpAngle(sn, a, x.snap[i]) end
                der[i] = a
                if k < 1 then a = LerpAngle(k, om:GetAngles(), a) end
                local pos
                if inv then pos = neuf[par] * (inv * om:GetTranslation())
                else pos = LerpVector(k, om:GetTranslation(), pm:GetTranslation()) end
                nm = Matrix()
                nm:SetTranslation(pos)
                nm:SetAngles(a)
            elseif inv then nm = neuf[par] * (inv * om)
            else nm = om end
            neuf[i] = nm
            ent:SetBoneMatrix(i, nm)
        end
    end
    x.der = der
end
local function Poser(lan, t)
    if not lan.AddCallback or not lan.GetBoneCount then return end
    lan.ArkRS_T = CurTime() - t
    if not Px(lan) then return end
    if not lan.ArkRS_CB then lan.ArkRS_CB = lan:AddCallback("BuildBonePositions", function(ent) if CurTime() - (ent.ArkRS_T or -99) < FIN_RS then Corps(ent) end end) end
end
-- paume droite (monde)
local function Main(lan)
    if not (IsValid(lan) and lan.LookupBone and lan.GetBoneMatrix) then return end
    local b = lan:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = b and lan:GetBoneMatrix(b)
    return m and m:GetTranslation()
end

-- 05/12 (passe 4, levier F) : etat d'ecran, couleurs, options, points et fermetures recycles dans le dessin (avant : S.PPX neuf,
-- ~60 tables d'options, ~1 500 tables de points et 6 fermetures par image) ; chaque table d'options recoit a chaque appel exactement
-- les champs du constructeur d'avant ; les fermetures des spirales lisent des upvalues fixees juste avant l'appel (synchrone).
-- (regroupees dans les tables OD et DV : le fichier depasserait 200 variables locales, et Dessin0 60 upvalues)
local function PPX(t, s, f, nb)
    local p = S.PPX or {}
    p.t, p.s, p.f, p.nb = t, s, f, nb
    S.PPX = p
end
local DV = {}                                        -- parametres des fermetures des spirales (poses juste avant l'appel)
local function DO_As(f) return L(1.0, 0.93, f / max(DV.R / RZ, 0.05)) * L(0.02, 0.08, f) end
local OD = {
    BL = { 255, 255, 252 }, D1 = { 60, 140, 255 }, D2 = { 200, 255, 225 },
    F1 = { 90, 190, 255 }, F2 = { 120, 208, 255 }, F3 = { 222, 238, 250 },
    COL = { ep = 0.3, ns = 7, reflet = 0.9, vert = 1 },
    DEC = { reflet = 1, halo = 0.6, ns = 7, vert = 1 },
    DEP = { reflet = 1, halo = 0.8, ns = 8, vert = 1 },
    DEP2 = { reflet = 1, halo = 0.8, ns = 8, vert = 1 },
    TRA = { a = 0.75, ep = 0.3, ns = 7, vert = 1 },
    LI = { a = 0.8, ep = 0.3, ns = 7, reflet = 1, halo = 0.9, vert = 1 },
    FAN = { mat = "yu_st_etoile", e = 0.03, c = { 180, 224, 255 } },
    L_COL = Y.Liste(), L_TRA = Y.Liste(), L_LI = Y.Liste(),
    DO1 = { mat = "yu_sillon", R = RZ, r0 = RZ * 0.03, r1 = RZ * 1.02, nr = 20, ns = 80, N = 5, m = 2, q = 0.9, z = 1.5,
        alpha = function(f) return 0.9 * L(0.2, 1.6, DV.td) * L(1.0, 0.75, f) end },
    DO2 = { mat = "yu_spirale", R = RZ, r0 = RZ * 0.03, nr = 20, ns = 96, N = 5, m = 2, q = 0.8, z = 5, col = { 180, 242, 210 },
        alpha = function(f) return 0.55 * DV.a * DO_As(f) end },
    DO3 = { mat = "yu_spirale", R = RZ, r0 = RZ * 0.03, nr = 20, ns = 96, N = 12, m = 3, q = 0.8, z = 11,
        alpha = function(f) return 0.75 * DV.a * DO_As(f) end },
    DS1 = { mat = "yu_st_dome2", N = 2, m = 1, q = 1.0, nt = 26, ns = 96, ph0 = 0.03, a0 = 0.95, a1 = 0.05, col = { 214, 226, 238 } },
    DS2 = { mat = "yu_st_dome2", N = 4, m = 1, q = 1.3, nt = 22, ns = 88, ph0 = 0.03, a0 = 0.45, a1 = 0.10, col = { 214, 226, 238 } },
    DS3 = { N = 9, m = 2, q = 1.2, nt = 22, ns = 96, ph0 = 0.03, a0 = 0.10, a1 = 0.30, p = 1.6, col = { 226, 238, 248 } },
    DS4 = { mat = "fv_voile", N = 1, m = 1, q = 1, nt = 20, ns = 72, ph0 = 0.02, a0 = 0, a1 = 0.95, p = 3.2, col = { 250, 254, 255 } },
    DS5 = { mat = "fv_voile", N = 1, m = 1, q = 1, nt = 16, ns = 64, ph0 = 0.02, ph1 = pi * 0.5, a0 = 0, a1 = 0.6, p = 3.6, col = { 150, 214, 255 } },
    SOU = { reflet = 0.9, halo = 0.5, ns = 7, vert = 1 },
    NA = { mat = "yu_spirale", R = RZ * 1.75, nr = 10, ns = 120, N = 46, m = 6, q = 0.9,
        relief = function(f) return 150 * (1 - DV.u) * sin(pi * min(max((f * RZ * 1.75 - DV.r0) / (DV.r1 - DV.r0), 0), 1)) end,
        alpha = function(f) return (1 - L(0.35, 0.8, DV.t)) * sin(pi * min(max((f * RZ * 1.75 - DV.r0) / (DV.r1 - DV.r0), 0), 1)) end },
}
local DomeX                                          -- passe 4 : 3. DOME, defini apres Dessin0
local function Dessin0(e, t, cam)
    local dep, cap = e:GetDepart(), e:GetCap()
    local g = e:GetGraine()
    local lan = e:GetLanceur()
    local perso = IsValid(lan) and lan:GetPos() or dep
    local base = dep                                             -- le vent reste au sol sous lui
    if IsValid(lan) and t < FIN_RS then Poser(lan, t) end
    local ks = L(0, 1.2, t)
    local p0, dir = e:GetC2(), e:GetC3()
    local sp = 3 * t + 9 * max(t - 0.4, 0) ^ 1.7                 -- angle : de plus en plus vite
    if t > 1.6 then sp = 3 * 1.6 + 9 * 1.2 ^ 1.7 + 27 * (t - 1.6) end
    -- ------------------------------------------------ 1. CHARGE
    if t < T_L and not e.DomT then
        local F = cap:Forward()
        local kn, kl = L(T_N, T_P + 0.1, t), L(T_P, T_P + 0.45, t) ^ 0.7
        local R = RS * (0.30 + 0.70 * L(1.10, 2.0, t))
        -- posee au-dessus de la main droite ; au lancer elle suit la main puis passe devant
        local rn = R * 0.2 * kn
        local mn = Main(lan)
        if mn and (mn - perso):Length() > 140 then mn = nil end
        local haut = perso + Z * MAIN + F * 4
        local jet = L(T_L - 0.14, T_L, t)
        local C = (mn or haut) + Z * ((rn + 5) * (1 - jet) + 10 * jet) + F * (rn * 0.6 * jet)
        e.CMain = e.CMain and (e.CMain + (C - e.CMain) * 0.55) or C
        C = e.CMain
        -- 06/12 (Slayn : « certaines techniques de futon […] font un post-process a tous les joueurs de la map ») : l'assombrissement
        -- etait dessine pour tous ceux qui dessinent l'entite (bornes de 13 000 u) ; il ne touche plus que ceux qui sont pres du lanceur
        local prc = 1 - L(RZ * 1.3, RZ * 2.6, (cam - perso):Length())
        PPX(CurTime(), 0.55 * L(0.3, 1.6, t) * prc, 0, 0)
        Assombrir(0.55 * L(0.3, 1.6, t) * prc)
        e.FiletC = perso + Z * 120
        -- penche vers l'avant au moment du lancer
        local inc = 0.16
        local n = Z * cos(inc) + F * sin(inc)
        local rdF = Vector(F.y, -F.x, 0)
        local ar, jt = L(T_L - 0.56, T_L - 0.22, t), L(T_L - 0.22, T_L, t)
        n = n * (1 - 0.35 * ar) + rdF * (0.75 * ar - 0.15 * jt) + F * (0.28 * jt)          -- bascule avec le bras qui s'arme
        n:Normalize()
        local u1, u2 = Y.Base(n)
        -- colonne d'air qui monte vers la sphere
        local bas = perso - Z * 120
        local b_x, b_y, b_z, C_z = bas.x, bas.y, bas.z, C.z       -- passe 4 : lus une fois (memes valeurs)
        for k = 1, 16 do
            local ph = (t * (0.7 + 0.4 * ks) + S.H(g, k)) % 1
            local an, r1 = k * 2.39996, 120 + 420 * S.H(g, k + 30)
            local pts = Y.Ouvre(OD.L_COL)
            for i = 0, 14 do
                local v = i / 14
                local u = min(max(ph * 1.35 - 0.35 * (1 - v), 0), 1)
                local r = r1 * (1 - u) ^ 1.3 + R * 0.15
                local aa = an + 4.2 * u
                Y.Pt(pts, b_x + cos(aa) * r, b_y + sin(aa) * r, b_z + (C_z - b_z) * u ^ 1.5, (6 + 8 * S.H(g, k + 60)) * max(sin(pi * v ^ 1.3), 0) ^ 0.8 + 0.1, L(0, 0.3, v) * L(1, 0.9, v) * L(0, 0.08, u) * L(1, 0.85, u))
            end
            local o = OD.COL
            o.a, o.ou, o.halo = 0.65 * ks * L(0.75, 1.1, t), -t * 3 + k, k % 3 == 0 and 0.6 or 0
            Y.Brin(pts, cam, o)
        end
        local kc = L(1.0, 1.6, t)
        -- decollage : anneaux d'air sous ses pieds (au sol) ; souffle sous lui pendant qu'il plane
        for k = 1, 2 do
            local u = L(0.08 + 0.06 * k, 0.62 + 0.1 * k, t) ^ 0.6
            if u > 0.01 and u < 0.99 then
                local o = OD.DEC
                o.a, o.ou = 1 - L(0.5, 1, u), t * 2
                for q = 1, 4 do Y.Arc(base + Z * (8 + 6 * k), E1, E2, Z, 60 + 420 * u, 60 + 430 * u, q * 1.571 + t * 2 + k, 1.3, 22 * (1 - u), cam, o) end
            end
        end
        for k = 1, 5 do
            local ph = (t * 1.3 + k * 0.2) % 1
            Croissant(perso - Z * (10 + 90 * ph), E1, E2, Z, 26 + 60 * ph, k * 2.4 + t * 7, 2.0, 5 * sin(pi * ph), 0.8 * L(0.3, 0.6, t), 0, nil, 0.9)
        end
        for k = 1, 4 do
            local w0 = sp * (0.30 + 0.05 * (k % 3)) + k * 2.39996
            local r = R * (1.18 + 0.16 * (k % 3) + 0.05 * sin(t * 5 + k))
            Croissant(C - n * (R * (0.16 * (k % 4) - 0.18)), u1, u2, n, r, w0, 1.1 + 0.5 * S.H(g, k + 300), R * (0.048 + 0.020 * (k % 2)), 0.95 * kc * L(T_L, T_L - 0.12, t), 0, nil, 0.75)
        end
        Shuriken(C, R, u1, u2, n, sp, kl, kn, L(T_N, T_N + 0.1, t), cam, t, L(1.15, 1.9, t), L(1.60, 1.90, t), math.Clamp((t - 1.52) / 0.48, 0, 1))
        -- deploiement des lames : anneau net
        local ta = t - T_P
        if ta > 0 and ta < 0.5 then
            local o = OD.DEP
            o.a, o.ou = 1 - L(0.2, 0.5, ta), ta * 2
            for k = 1, 4 do local r = R * (0.3 + 1.3 * L(0, 0.45, ta) ^ 0.6) Y.Arc(C, u1, u2, n, r, r, k * 1.571 + ta * 3, 1.5, R * 0.05 * (1 - L(0, 0.5, ta)), cam, o) end
            Y.Lueur(C, R * 1.6, OD.BL, 0.6 * (1 - L(0, 0.25, ta)), cam, true)
        end
        return
    end
    -- ------------------------------------------------ 2. VOL
    if dir:LengthSqr() < 0.1 then
        dir = (cap:Forward() * DMAX - Z * (HS - 130))
        dir:Normalize()
        p0 = dep + Z * HS
    end
    local age = t - T_L
    if not e.DomT then
        local C = p0 + dir * (V * max(age, 0))
        e.FiletC = C
        local prv = 1 - L(RZ * 1.3, RZ * 2.6, min((cam - C):Length(), (cam - perso):Length()))      -- 06/12 : pres de la boule ou du lanceur
        PPX(CurTime(), 0.5 * prv, 0, 0)
        Assombrir(0.5 * prv)
        local rd = Vector(dir.y, -dir.x, 0)
        rd:Normalize()
        local n = Z * 0.74 + rd * 0.60 + Vector(dir.x, dir.y, 0) * 0.28
        n:Normalize()
        local u1, u2 = Y.Base(n)
        -- traines : 4 helices des pointes + brins (passe 4 : composantes lues une fois, points et options recycles)
        local C_x, C_y, C_z, d_x, d_y, d_z = C.x, C.y, C.z, dir.x, dir.y, dir.z
        local a_x, a_y, a_z, b_x, b_y, b_z = u1.x, u1.y, u1.z, u2.x, u2.y, u2.z
        for k = 1, 20 do
            local lg = min(160 + 620 * S.H(g, k + 100), V * age)
            if lg > 40 then
                local r0 = RS * (k <= 8 and 0.92 or (0.15 + 0.7 * S.H(g, k + 120)))
                local a0 = k <= 8 and (sp + k * pi / 4) or (k * 2.4 + sp * 0.5)
                local pts = Y.Ouvre(OD.L_TRA)
                for i = 0, 20 do
                    local u = i / 20
                    local x = lg * (1 - u)
                    local aa = a0 - x * 0.0075
                    local r = r0 * (1 - 0.35 * (1 - u))
                    Y.Pt(pts, C_x - d_x * x + (a_x * cos(aa) + b_x * sin(aa)) * r, C_y - d_y * x + (a_y * cos(aa) + b_y * sin(aa)) * r, C_z - d_z * x + (a_z * cos(aa) + b_z * sin(aa)) * r, (6 + 9 * S.H(g, k + 140)) * max(sin(pi * u ^ 1.5), 0) ^ 0.8 + 0.1, L(0, 0.5, u) * L(1, 0.93, u))
                end
                local o = OD.TRA
                o.ou, o.reflet, o.halo = -t * 4 + k, k % 2 == 0 and 1 or 0.3, k % 3 == 0 and 0.7 or 0
                Y.Brin(pts, cam, o)
            end
        end
        for k = 1, 5 do
            Croissant(C - dir * (30 * k), u1, u2, n, RS * (1.10 + 0.10 * (k % 3)), sp * 0.5 + k * 2.39996, 1.2, RS * 0.05, 0.9, 0, nil, 0.75, true)
        end
        -- images fantomes + grands traits droits derriere
        for k = 1, 3 do
            local q = C - dir * min(70 * k, V * age)
            OD.FAN.a = 0.30 - 0.08 * k
            Disque(q, RS * (1 - 0.05 * k), u1, u2, n, sp - 0.35 * k, cam, OD.FAN)
        end
        local VEC = XV.on()                         -- 09/12 : Vector recycles (voir XV)
        for k = 1, 14 do
            local lg = min(500 + 900 * S.H(g, k + 200), V * age)
            if lg > 60 then
                local an, r = k * 2.39996, RS * (0.10 + 0.95 * S.H(g, k + 220))
                local o
                if VEC then                         -- o = u1 * (cos(an) * r) + u2 * (sin(an) * r), en place
                    o = XV.o
                    o:Set(u1) o:Mul(cos(an) * r)
                    local T = XV.t
                    T:Set(u2) T:Mul(sin(an) * r)
                    o:Add(T)
                else
                    o = u1 * (cos(an) * r) + u2 * (sin(an) * r)
                end
                local li = Y.Ouvre(OD.L_LI)
                for q = 0, 8 do
                    local u = q / 8
                    local P
                    if VEC then                     -- P = C + o * (0.55 + 0.45 * u) - dir * (lg * (1 - u)), en place
                        P = XV.p
                        P:Set(o) P:Mul(0.55 + 0.45 * u) P:Add(C)
                        local T = XV.t
                        T:Set(dir) T:Mul(lg * (1 - u))
                        P:Sub(T)
                    else
                        P = C + o * (0.55 + 0.45 * u) - dir * (lg * (1 - u))
                    end
                    Y.Pt(li, P.x, P.y, P.z, (5 + 12 * S.H(g, k + 240)) * max(sin(pi * u ^ 1.6), 0) ^ 0.8 + 0.2, L(0, 0.5, u) * L(1, 0.9, u))
                end
                OD.LI.ou = -t * 6 + k
                Y.Brin(li, cam, OD.LI)
            end
        end
        Shuriken(C, RS, u1, u2, n, sp, 1, 1, 1, cam, t, 1, 1, 0)
        if age < 0.6 then
            local b1, b2 = Y.Base(dir)
            for k = 1, 8 do
                local co = k % 4 local r = (60 + 380 * L(0, 0.5, age) ^ 0.6) * (0.5 + 0.2 * co)
                local o = OD.DEP2
                o.a, o.ou = 1 - L(0.2, 0.55, age), age * 2 + k
                Y.Arc(p0 + dir * (40 + 90 * co), b1, b2, dir, r, r, k * 0.8 + age * 4, 2.2, (26 - 6 * co) * (1 - 0.6 * L(0, 0.6, age)), cam, o)
            end
        end
        return
    end
    return DomeX(e, t, cam, g, sp)
end
-- ------------------------------------------------ 3. DOME
-- passe 4 : le dome dans sa propre fonction, appelee en fin de Dessin0 (LuaJIT : 60 upvalues au plus par fonction) ; il ne lisait
-- de Dessin0 que e, t, cam, g et sp
DomeX = function(e, t, cam, g, sp)
    local c = e.DomP
    local td = t - e.DomT
    local sol = e.DomS or (c.z - 130)
    local tf = e.FinT and (t - e.FinT) or nil
    local ti = e.ImpT and (t - e.ImpT) or nil
    e.FiletC = c + Z * 200
    local pr = 1 - L(RZ * 1.3, RZ * 2.6, (cam - c):Length())
    do
        local nb = (td < 0.10) and 1 or 0
        local f = 1 - L(0.10, 0.45, td)
        local s = 0.55
        if tf then nb = (tf < 0.08) and 1 or 0 f = 1 - L(0.08, 0.5, tf) s = 0.55 * (1 - L(0, 0.8, tf)) end
        PPX(CurTime(), s * pr, f * pr, pr > 0.5 and nb or 0)      -- 06/12 : noir et blanc et assombrissement aussi limites a la zone (avant : f seul)
        Assombrir(s * pr)
    end
    if tf then return end
    local kr = L(0, 0.50, td) ^ 0.45
    local imp = ti and L(0, T_I, ti) or 0
    local R = RZ * kr * (1 - 0.86 * imp ^ 1.6) * (1 + 0.012 * sin(td * 17))
    local a = L(0, 0.06, td)
    if not e.SolX then e.SolX = Y.SolGrille(Vector(c.x, c.y, sol), RZ * 1.1) end
    local H = e.SolX
    -- passe 4 : cs et cc ne dependent que de e.DomP et e.DomS (fixes pendant le dome) : calcules une fois, gardes sur l'entite
    if e.DomCsP ~= c or e.DomCsS ~= sol then e.DomCsP, e.DomCsS, e.DomCs, e.DomCc = c, sol, Vector(c.x, c.y, sol), Vector(c.x, c.y, sol + 40) end
    local cs = e.DomCs
    -- sol : spirale de vent + terre creusee
    local ro = RZ * max(kr, 0.05)
    DV.td, DV.a, DV.R = td, a, R
    local o = OD.DO1
    o.rot, o.H = td * 0.1, H
    Y.Spirale(cs, o)
    o = OD.DO2
    o.r1, o.rot, o.flux, o.H = min(ro, max(R, RZ * 0.06)), td * 1.6, -td * 0.4, H
    Y.Spirale(cs, o)
    o = OD.DO3
    o.r1, o.rot, o.flux, o.H = min(ro, max(R, RZ * 0.06)), td * 2.4, -td * 0.9, H
    Y.Spirale(cs, o)
    -- DOME plein, peint blanc / bleu a coups de pinceau en diagonale (Storm) ; on le traverse du regard quand on est dedans
    local cc = e.DomCc
    local ph1 = pi * 0.53
    local dans = L(R * 0.98, R * 1.12, (cam - cc):Length())
    local op = a * (0.30 + 0.62 * L(0.10, 0.7, td)) * (0.25 + 0.75 * dans)
    -- le shuriken geant continue de tourner dedans
    local rs = RS + (RZ * 0.66 - RS) * L(0, 0.6, td)
    rs = rs * (1 - 0.8 * imp)
    local n = Vector(0.52 * cos(td * 0.9 + 0.6), 0.52 * sin(td * 0.9 + 0.6), 1)
    n:Normalize()
    local u1, u2 = Y.Base(n)
    Y.Lueur(cc + Z * R * 0.3, R * 1.55, OD.D1, 0.22 * a, cam)
    Shuriken(cc + Z * (R * 0.36), rs, u1, u2, n, sp * 0.8, 1, 1.0, a * 0.95, cam, t, 1)
    o = OD.DS1
    o.face, o.rot, o.flux, o.ph1, o.a = dans > 0.5, td * 0.5, -td * 0.55, ph1, op
    SphereVent(cc, R * 0.985, cam, o)
    o = OD.DS2
    o.face, o.rot, o.flux, o.ph1, o.a = dans > 0.5, td * 1.1, -td * 0.9, ph1, op
    SphereVent(cc, R * 0.995, cam, o)
    o = OD.DS3
    o.face, o.rot, o.flux, o.ph1, o.a = dans > 0.5, td * 2.2, -td * 1.2, ph1, op
    SphereVent(cc, R, cam, o)
    -- lisere blanc lumineux + coquilles qui se detachent
    o = OD.DS4
    o.ph1, o.a = ph1, a * dans
    SphereVent(cc, R * 1.012, cam, o)
    for k = 0, 1 do
        local ph = (td * 0.55 + k * 0.5) % 1
        o = OD.DS5
        o.a = a * dans * (1 - ph) ^ 1.5 * (1 - imp)
        SphereVent(cc, R * (1.02 + 0.22 * ph), cam, o)
    end
    -- aiguilles partout + aiguilles qui giclent du bord
    Aiguilles(cc, R * 0.97, td, g, dans > 0.5 and 420 or 1400, a * (1 - 0.5 * imp), cam, sol)
    -- grandes coupures dans la coquille (passe 4 : axe ax et sa base, jamais lus, retires)
    for k = 1, 12 do
        local pas = 0.34 + 0.12 * S.H(g, k + 600)
        local cy = td / pas + S.H(g, k + 620)
        local nn = floor(cy)
        local u = cy - nn
        local gg = (k * 19 + nn * 41) % 997
        local rr = R * (1.01 + 0.03 * S.H(gg, 13))
        local zz = R * (0.35 + 0.45 * S.H(gg, 14))
        Croissant(cc, E1, E2, Z, math.sqrt(max(rr * rr - zz * zz, 1)), S.H(gg, 15) * 6.28 + u * 2.2, 0.7 + 0.7 * S.H(gg, 16), (10 + 14 * S.H(gg, 17)) * sin(pi * u) * R / 1900, a * dans * sin(pi * u) ^ 0.7, zz, nil, 1.1)
    end
    -- souffle au sol autour du dome
    local VEC = XV.on()                             -- 09/12 : Vector recycles (voir XV ; Y.Arc lit le centre tout de suite, sans le garder)
    for k = 1, 22 do
        local ph = (td * 0.9 + S.H(g, k + 700)) % 1
        local an = k * 2.39996 - td * 0.8
        local r = R * (1.0 + 0.30 * ph)
        o = OD.SOU
        o.a, o.ou = a * 0.7 * sin(pi * ph) * (1 - imp), td * 2 + k
        local cc
        if VEC then                                 -- cs + Z * (10 + 46 * S.H(g, k + 720)), en place
            cc = XV.p
            cc:Set(Z) cc:Mul(10 + 46 * S.H(g, k + 720)) cc:Add(cs)
        else
            cc = cs + Z * (10 + 46 * S.H(g, k + 720))
        end
        Y.Arc(cc, E1, E2, Z, r * 1.01, r, an, 0.42, 20 * sin(pi * ph), cam, o)
    end
    -- naissance du dome
    if td < 0.8 then
        Y.Lueur(c, 1700, OD.BL, 1.0 * (1 - L(0.02, 0.30, td)), cam, true)
        Y.Lueur(c, 900, OD.D2, 0.9 * (1 - L(0.05, 0.5, td)), cam, true)
        for k = 1, 3 do
            local u = L(0.04 * k, 0.55 + 0.1 * k, td) ^ 0.6
            local r0, r1 = RZ * (1.75 * u) * 0.86, RZ * 1.75 * u
            if r1 > 60 then
                DV.u, DV.r0, DV.r1, DV.t = u, r0, r1, td
                o = OD.NA
                o.r0, o.r1, o.rot, o.flux, o.z = max(r0, 30), r1, td * 1.2, -td * 2, 30 + 12 * k
                Y.Spirale(cs, o)
            end
        end
    end
end

function D.Dessiner(e, t, cam)
    Y.Teinte(true)
    local ok, err = pcall(Dessin0, e, t, cam)
    Y.Teinte(false)
    if not ok then error(err, 0) end
end
-- effets ponctuels en bleu
local function FXB(fx)
    local d = fx.dessin
    fx.dessin = function(t, cam)
        Y.Teinte(true)
        local ok, err = pcall(d, t, cam)
        Y.Teinte(false)
        if not ok then error(err, 0) end
    end
    return S.AjouterFX0(fx)
end
S.AjouterFX0 = S.AjouterFX0 or S.AjouterFX
local function EnBleu(f, ...)                       -- un evenement d'un autre sort, en bleu
    if not f then return end
    local av = S.AjouterFX
    S.AjouterFX = FXB
    local ok, err = pcall(f, ...)
    S.AjouterFX = av
    if not ok then print("[ark_futon_yu] " .. tostring(err)) end
end
S.EVT.x_touche = function(e, i, pos, dir, sol, val) EnBleu(S.EVT.d_touche, e, i, pos, dir, sol, val) end

S.EVT.x_dome = function(e, i, pos, dir, sol, val)
    if not IsValid(e) then return end
    e.DomT, e.DomP, e.DomS = CurTime() - e:GetT0(), pos, sol
    S.Secouer(26, 1.2)
    for k = 1, 8 do timer.Simple(0.5 * k, function() S.Secouer(5, 0.5) end) end
end
S.EVT.x_imp = function(e) if IsValid(e) then e.ImpT = CurTime() - e:GetT0() S.Secouer(8, 0.35) end end
S.EVT.x_coupe = function(e, i, pos, dir, sol, val)
    local g = (i * 61 + val * 17) % 997
    local an = g * 0.37
    local l = Vector(cos(an) * 0.8, sin(an) * 0.8, 0.6 * ((val % 2) * 2 - 1))
    l:Normalize()
    local n = Y.Base(l)
    FXB({ dur = 0.5, dessin = function(t, cam)
        local pr = S.Pres(cam, pos, 40, 130)
        Y.Taille(pos, l, n, 190, 7, t, cam, pr, g)
        Y.Lueur(pos, 46, OD.BL, 0.7 * (1 - L(0.01, 0.16, t)) * pr, cam)
    end })
end
-- EXPLOSION finale : le dome creve, les 4 lames partent dans les 4 directions
S.EVT.x_fin = function(e, i, c, dir, sol, rz)
    if IsValid(e) then e.FinT = CurTime() - e:GetT0() end
    S.Secouer(34, 1.8)
    timer.Simple(0.35, function() S.Secouer(10, 1.0) end)
    local g = math.random(1, 997)
    local cs = Vector(c.x, c.y, sol)
    local cc = Vector(c.x, c.y, sol + 40)
    local H = IsValid(e) and e.SolX or nil
    local PO = PoussierePrep(110, g, { r0 = rz * 0.10, dr = rz * 0.85, v = rz * 0.55, s = 230, dur = 1.5, h = 40 })
    -- passe 4 (levier F) : directions des 50 traits (ne dependent que de g) calculees une fois, memes Vector ; options et fermetures
    -- de l'explosion creees une fois par explosion (avant : a chaque image) ; leurs champs variables sont poses avant chaque appel.
    local TD = {}
    for k = 1, 50 do
        local an, el = k * 2.39996, 0.10 + 1.25 * S.H(g, k)
        TD[k] = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
    end
    local ft, fu, fr0, fr1
    local O_CRA = { mat = "yu_sillon", R = rz, r0 = rz * 0.03, r1 = rz * 1.0, nr = 20, ns = 80, N = 5, m = 2, q = 0.9, rot = 0.5, H = H, z = 1.5, alpha = function(f) return 0.95 * L(1.0, 0.75, f) * (1 - L(2.2, 3.4, ft)) end }
    local O_BB1 = { mat = "yu_st_dome2", N = 2, m = 1, q = 1, nt = 20, ns = 80, ph0 = 0.03, ph1 = pi * 0.53, a0 = 0.9, a1 = 0.1 }
    local O_BB2 = { mat = "fv_voile", N = 1, m = 1, q = 1, nt = 18, ns = 64, ph0 = 0.02, ph1 = pi * 0.53, a1 = 0.9, p = 2.4, col = { 250, 254, 255 } }
    local O_OND = { mat = "yu_spirale", R = rz * 1.75, nr = 10, ns = 120, N = 40, m = 6, q = 0.9,
        relief = function(f) return 190 * (1 - fu) * sin(pi * min(max((f * rz * 1.75 - fr0) / (fr1 - fr0), 0), 1)) end,
        alpha = function(f) return (1 - L(0.4, 0.95, ft)) * sin(pi * min(max((f * rz * 1.75 - fr0) / (fr1 - fr0), 0), 1)) end }
    local LU200 = cc + Z * 200
    -- 05/12 (optimisation) : zone (cl_fx.lua) : tout reste a moins de 3 900 u de cs pour rz = 1 900 (flash 2 300 x 1,415 + 214,
    -- onde 1,75 rz, bandes 1,7 rz, traits 2 880 + 360, poussiere 1,55 rz + 520, aiguilles 1,3 rz + 600) ; rayon pris : 5 000 + 1,5 rz.
    -- Aucun effet de bord dans ce dessin (les secousses partent ci-dessus, a la reception).
    FXB({ dur = 3.4, zc = cs, zr = 5000 + 1.5 * rz, dessin = function(t, cam)
        -- cratere : reste puis s'efface
        ft = t
        Y.Spirale(cs, O_CRA)
        if t < 2.0 then Poussiere(PO, cs, t, cam, 0.26) end
        if t > 1.7 then return end
        -- boule blanche qui eclate
        local rb = rz * (0.16 + 1.02 * L(0, 0.30, t) ^ 0.5)
        local ab = 1 - L(0.16, 0.55, t)
        local dh = (cam - cc):Length() > rb * 1.02
        local o = O_BB1
        o.face, o.rot, o.flux, o.a = dh, t * 2, -t * 2, ab
        SphereVent(cc, rb, cam, o)
        o = O_BB2
        o.a0, o.a = 0.25 * (1 - L(0, 0.15, t)), ab
        SphereVent(cc, rb * 1.02, cam, o)
        Y.Lueur(LU200, 2300, BLANC, 1.0 * (1 - L(0.02, 0.28, t)), cam, true)
        Y.Lueur(LU200, 1500, OD.F1, 0.8 * (1 - L(0.05, 0.6, t)), cam, true)
        -- grandes bandes blanches horizontales qui balaient
        for k = 1, 16 do
            local t0 = 0.05 + 0.018 * (k % 6)
            local u = L(t0, t0 + 0.95, t) ^ 0.55
            local hz = 40 + (k % 8) / 8 * rz * 0.75
            local r = rz * (0.35 + 1.35 * u) * (1 - 0.30 * (hz / (rz * 0.75)) ^ 2)
            local al = L(t0, t0 + 0.08, t) * (1 - L(t0 + 0.45, t0 + 1.0, t))
            Croissant(cs, E1, E2, Z, r, k * 2.39996 + u * 2.4, 1.3 + 0.8 * S.H(g, k + 30), (46 + 70 * S.H(g, k + 40)) * (1 - 0.6 * u), al * 0.95, hz, k % 3 == 0 and OD.F2 or OD.F3, 1.15)
        end
        -- onde au sol
        for k = 1, 2 do
            local u = L(0.03 * k, 0.7 + 0.1 * k, t) ^ 0.6
            local r0, r1 = rz * 1.75 * u * 0.84, rz * 1.75 * u
            if r1 > 60 then
                fu, fr0, fr1 = u, r0, r1
                o = O_OND
                o.r0, o.r1, o.rot, o.flux, o.z = max(r0, 30), r1, t * 1.2, -t * 2, 30 + 12 * k
                Y.Spirale(cs, o)
            end
        end
        -- traits fins vers l'exterieur
        for k = 1, 50 do
            local d = TD[k]
            local x = 120 + 2300 * L(0, 1.0, t) ^ 0.6 * (0.6 + 0.6 * S.H(g, k + 70))
            local q = cs + d * x
            Y.Pointe(q.x, q.y, max(q.z - 160 * t * t, sol + 6), d, (200 + 160 * S.H(g, k + 140)) * (1 - 0.5 * L(0.3, 1.1, t)), 9, 1 - L(0.4, 1.0, t), cam, "aig", 0.2)
        end
        Aiguilles(cs, rz * (0.4 + 0.9 * L(0, 0.6, t)), t, g, 400, 1 - L(0.25, 0.8, t), cam, sol)
    end })
end

-- passe 4 (levier F) : table recyclee (memes 9 cles ; 6 constantes, 3 mises a jour a chaque image avant l'appel)
local CM_X = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkFutonYU_X", function()
    local p = S.PPX
    if not p or CurTime() - p.t > 0.12 then return end
    if p.f < 0.01 and p.nb < 0.5 then return end
    local nb = p.nb > 0.5
    CM_X["$pp_colour_brightness"] = nb and -0.08 or 0.18 * p.f
    CM_X["$pp_colour_contrast"] = nb and 2.2 or (1 + 0.2 * p.f)
    CM_X["$pp_colour_colour"] = nb and 0 or (1 + 0.15 * p.f)
    DrawColorModify(CM_X)
end)

