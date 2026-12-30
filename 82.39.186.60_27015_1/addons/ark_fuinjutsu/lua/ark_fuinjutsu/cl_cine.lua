-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_cine.lua
-- ark_fuinjutsu/cl_cine.lua (30/11/2026) : CINÉMATIQUE COMMUNE du Fuinjutsu. Règle de Toshi : « tout le long, faut pas que tu oublies
-- que ce sera une cinématique que tout le monde aura sur son écran. Ils verront tous la même chose. »
-- UN SEUL calcul de caméra (plans, zooms, tremblement) utilisé EN JEU (CalcView de tous les joueurs concernés : tout le serveur par
-- défaut, ark_fuinjutsu_cine_rayon pour limiter) ET au banc (le client filmé appelle F.VueCine : le film est la preuve de ce que
-- voient les joueurs). Synchronisé sur t0 (réseau) : des mudras (net ArkFuinjutsuCine) à la fin, ou à la fin de la libération.
-- Les plans sont ceux mis au point au banc (gen_cl_cine.py les recopie du harnais) ; l'état « film » est celui de LA cinématique en
-- cours (positions de départ figées, repères lissés). Pendant la cinématique : HUD du jeu masqué, bandes noires fines, barre CLASH
-- pour tous (consigne seulement pour le lanceur et le bijū joueur), les spectateurs ne bougent pas (serveur : ark_fuinjutsu_cine_bloque).
local F = ARK_FUINJUTSU
local T = F.T
local Z = Vector(0, 0, 1)
local film                 -- état de la cinématique en cours (recalculé à chaque image : celui du scellement suivi)
local CINE_B               -- bijū de la cinématique en cours
local function Note() end
F.PRE = F.PRE or {}        -- bijū -> cinématique annoncée aux mudras { ply, hote, t, cine }

do
    local function Biju() return CINE_B end                        -- bijū de la cinématique en cours
    local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
    local function K(a, b, t) return Lisse((t - a) / (b - a)) end
    local suivi, camsuivi, gp      -- visée et caméra lissées (plan qui suit l'âme, gros plan de chaîne)
    local CamAnim, CamVentreFin, CamClash, CamLib, CamCasse
    local function Plan(og, va, fov) return { origin = og, angles = (va - og):Angle(), fov = fov, drawviewer = true, vise = va } end
    local noteAnalyse
    local ETAPE = "ame"            -- 29/11 : étape 2, l'âme (le scellement démarre au bijū soumis) ; 29/11 soir : par prise (film.etape)
    ARK_FJ_TEST_TETE = false
    local ETAPE_ANC = "chaines"        -- 29/11 : Toshi « fait etape par etape » -> film des chaînes seules
    -- 29/11 soir : ANIM du lanceur (prise fj_3) : la caméra reste sur lui pendant tout le scellement
    function CamAnim(t, p0, f0, r0, Cb, H, a)
        local pl = (film and film.pl) or p0
        if film and not film.pl then film.pl = p0 end
        if t < 1.3 then                       -- il plaque les paumes : 3/4 avant bas, proche
            local k = K(0, 1.3, t)
            return Plan(pl + f0 * (105 + 10 * k) + r0 * (70 + 15 * k) + Z * (38 + 6 * k), pl + Z * (26 + 2 * k), 58)
        elseif t < (T.impact or T.tension) + 1.4 then   -- les chaînes tirent : 3/4 avant, lanceur entier, le bijū au fond
            local k = K(1.3, (T.impact or T.tension) + 1.4, t)
            return Plan(pl + r0 * (120 - 10 * k) + f0 * (90 - 10 * k) + Z * 55, pl + Z * 22 + f0 * 30, 60)
        elseif t < T.entree - 1.0 then        -- effort (salves) : profil, lanceur entier et centré
            local k = K((T.impact or T.tension) + 1.4, T.entree - 1.0, t)
            return Plan(pl + r0 * (105 - 10 * k) + f0 * 35 + Z * 40, pl + Z * 20 + f0 * 15, 54)
        elseif t < T.entree + 1.6 then        -- il POUSSE : de face, bas
            local k = K(T.entree - 1.0, T.entree + 1.6, t)
            return Plan(pl + f0 * (118 - 12 * k) - r0 * 55 + Z * 36, pl + Z * 28, 56)
        else                                  -- fin : il se relève (plan moyen de côté)
            local k = K(T.entree + 1.6, T.fin + 1.0, t)
            return Plan(pl + r0 * (175 + 20 * k) + f0 * 40 + Z * 70, pl + Z * (38 + 10 * k), 56)
        end
    end
    -- 29/11 soir (b15) : CLASH en salves puis trajet DROIT de l'âme (bouche A -> ventre B), aspirée, la tête en dernier
    function CamClash(t, p0, f0, r0, Cb, H, a, sh)
        local A, B = a.gueule, a.ventre
        if film and A then film.A = film.A and (film.A + (A - film.A) * 0.08) or A end
        if film and B then film.B = film.B and (film.B + (B - film.B) * 0.2) or B end
        A, B = film and film.A or A, film and film.B or B
        if not (A and B) then return Plan(p0 - f0 * 240 + r0 * 170 + Z * 150, Cb + Z * H * 0.3, 64) end
        local D = B - A
        local dist = D:Length()
        local dir = D / math.max(dist, 1)
        local cote = Vector(dir.y, -dir.x, 0)
        cote:Normalize()
        if (p0 - A):Dot(cote) < 0 then cote = -cote end
        local pl = (film and film.pl) or p0
        local TI = T.impact or T.tension
        local S = F.SALVES
        if t < S[2].deb then                  -- V5 : salve 1 + sa résistance dans UN plan (3/4 avant de la gueule, côté hôte), lente avancée
            local k = K(T.gueule - 0.4, S[2].deb, t)
            return Plan(A + D * (0.66 - 0.06 * k) + cote * (H * (1.05 - 0.10 * k)) + Z * (H * 0.20) + sh * 0.4, A + D * (0.16 + 0.10 * k) + Z * (H * 0.03), 64)   -- c3 : reculé
        elseif t < S[3].deb then              -- salve 2 : depuis l'hôte, le ruban vient droit sur lui, le bijū résiste au fond
            local k = K(S[2].deb, S[3].deb, t)                -- V5b : encart du lanceur supprimé (coupe de trop)
            return Plan(B - D * (0.06 + 0.04 * k) + cote * (H * 0.66) + Z * (H * 0.15) + sh * 0.4, A + D * (0.12 + 0.12 * k) + Z * (H * 0.04), 62)   -- c3 : reculé
        elseif t < T.entree then              -- V5b : salve 3 + aspiration : UN plan LARGE de profil, toute la ligne bouche -> ventre
            local k = K(S[3].deb, T.entree - 1.3, t)
            return Plan(A + D * 0.5 + cote * (dist * (1.00 - 0.06 * k) + H * 0.45) + Z * (H * 0.22), A + D * 0.5 + Z * (H * 0.02), 64)
        else                                  -- aspiré : la tête sort de la gueule et file droit vers le ventre (on la suit, lentement)
            local _, ar = F.Clash(t, a)
            local hp = A + D * ar
            local k = K(T.aspire + 0.35, T.entree - 0.6, t)
            return Plan(hp + cote * (H * (1.25 - 0.30 * k)) + dir * (H * 0.10) + Z * (H * (0.16 - 0.06 * k)), hp + dir * (H * 0.25) - Z * (H * 0.03 * k), 60)
        end
    end
    -- 30/11 : une salve perdue : la chaîne qui CASSE, de côté, assez près (le maillon éclate, les deux bouts fouettent et tombent)
    function CamCasse(t, a, H, sh)
        local dc = a.derniereCasse
        local w = (dc.ch and dc.ch.w) or a.G.w
        if film then film.pc = film.pc or dc.pos end
        local p = film and film.pc or dc.pos
        local Cs = (a.sol and a.sol.C) or a.biju:GetPos()
        local d = p - Cs
        d.z = 0
        if d:Length() < 1 then d = Vector(1, 0, 0) end
        d:Normalize()
        local perp = d:Cross(Z)
        local k = K(dc.t, dc.t + 1.5, t)
        return Plan(p + perp * (w * (22 - 2 * k)) + d * (w * 4) + Z * (w * (3 + 1 * k)) + sh * 0.4, p - Z * (w * (1 + 4 * k)), 56)
    end
    -- 30/11 LIBÉRATION V2 (Toshi : « faut vraiment un zoom sur sa gueule ... on voit pas autour » ; « il se libère d'un coup ») :
    -- (1) large haut côté lanceur : TOUT pète d'un coup (chaînes, sceau), il se redresse violemment ;
    -- (2) plongée sur la GUEULE levée face caméra, ZOOM brutal (0,25 s) jusqu'à ce qu'elle remplisse l'écran, tenu ;
    -- (3) recul d'un coup : large, l'onde balaie tout et projette le lanceur ; (4) le bijū libre, contre-plongée 3/4 avant.
    function CamLib(t, p0, f0, r0, Cb, H, a, sh)
        local TL = F.TL
        local tl = t - a.lib.t
        local G = a.G
        local ho = IsValid(a.hote) and a.hote:GetPos() or (film and film.ho) or (Cb + G.avant * H)
        if film and IsValid(a.hote) and not film.hoL then film.hoL = a.hote:GetPos() end
        ho = (film and film.hoL) or ho
        local sc = a.sol
        local Cs = (sc and sc.C) or Cb
        local R = (sc and sc.R) or H
        local pl = (film and film.pl) or p0
        if film then film.CbL = film.CbL or Cb Cb = film.CbL end
        local dy = G.yaw0 and math.NormalizeAngle(a.biju:GetNetworkAngles().y - G.yaw0) or 0
        local fb = Vector(G.avant.x, G.avant.y, 0)
        fb:Rotate(Angle(0, dy, 0))
        fb:Normalize()
        local side = fb:Cross(Z)
        if (pl - Cb):Dot(side) < 0 then side = -side end
        local M = a.gueule or (Cb + Z * H * 0.6)
        if film then film.MgL = film.MgL and (film.MgL + (M - film.MgL) * 0.5) or M M = film.MgL end
        if tl < TL.cri - 0.12 then            -- (1) tout pète d'un coup : large haut, côté lanceur
            local toL = pl - Cs
            toL.z = 0
            toL:Normalize()
            local sd = toL:Cross(Z)
            local k = K(0, TL.cri - 0.12, tl)
            return Plan(Cs + toL * (R * (1.30 + 0.12 * k)) + sd * (R * 0.50) + Z * (R * (0.66 + 0.06 * k)) + sh * 0.5, Cs + Z * (H * (0.20 + 0.15 * k)), 70)
        end
        if film and not film.thL then film.thL = F.TempsOndeLanceur and F.TempsOndeLanceur(a) or (TL.cri + 0.7) end
        local thL = (film and film.thL) or (TL.cri + 0.7)
        local finGros = math.max(TL.cri + 0.45, math.min(TL.cri + 0.62, thL - 0.12))
        if tl < finGros then                  -- (2) la GUEULE plein cadre : plongée, zoom brutal puis tenu
            local kz = K(TL.cri - 0.12, TL.cri + 0.13, tl)
            kz = 1 - (1 - kz) ^ 3
            local og = M + Z * (H * 0.62) + fb * (H * 0.10)
            return Plan(og + sh * 0.2, M, 76 - 50 * kz)
        end
        local Lp = pl
        if film then film.LpL = film.LpL or Lp Lp = film.LpL end
        local D = Lp - M
        D.z = 0
        D:Normalize()
        local perp = D:Cross(Z)
        if (ho - M):Dot(perp) > 0 then perp = -perp end
        if tl < thL + 1.15 then               -- (3) recul d'un coup : large, l'onde balaie tout et projette le lanceur
            local k = K(finGros, thL + 1.15, tl)
            local vise = Lp * 0.5 + Vector(Cb.x, Cb.y, Lp.z) * 0.5 + Z * (H * 0.22)
            return Plan(Lp + perp * (1050 + 60 * k) + D * (300 + 40 * k) + Z * (330 + 20 * k) + sh * 0.5, vise, 74)
        end
        local k = K(thL + 1.15, TL.fin + 1.0, tl)  -- (4) le bijū LIBRE : contre-plongée 3/4 avant
        return Plan(Cb + fb * (H * (1.45 - 0.12 * k)) + side * (H * 0.80) + Z * (H * 0.10) + sh * 0.5, Cb + Z * (H * (0.55 + 0.04 * k)), 64)
    end
    -- 29/11 soir : cinématique, étapes VENTRE + SCEAU puis FIN
    function CamVentreFin(t, p0, f0, r0, Cb, H, a, sh)
        local ve, vn = a.ventre, a.ventre_n
        local ho = IsValid(a.hote) and a.hote:GetPos() or (film and film.ho)
        if film and IsValid(a.hote) then film.ho = a.hote:GetPos() end
        if film and ve then film.ve, film.vn = ve, vn end
        ve, vn = ve or (film and film.ve), vn or (film and film.vn)
        if not ve then return Plan(p0 - f0 * 240 + r0 * 170 + Z * 150, Cb + Z * H * 0.3, 64) end
        local rt = vn:Cross(Z)
        rt:Normalize()
        if rt:Dot(r0) < 0 then rt = -rt end
        -- V5b : UN SEUL PLAN de l'hôte, de l'arrivée de l'âme (il est repoussé, cambré) jusqu'à l'encre : plan en pied 3/4 avant qui
        -- avance lentement jusqu'au ventre ; repère lissé (horizontal) pour ne pas suivre chaque secousse du pli
        if t < T.petrif then
            local vh = Vector(vn.x, vn.y, 0)
            if vh:Length() < 0.2 then vh = film and film.vh or Vector(1, 0, 0) end
            vh:Normalize()
            if film then
                film.vs = film.vs and (film.vs + (ve - film.vs) * 0.10) or ve
                film.vh = film.vh and (film.vh + (vh - film.vh) * 0.05) or vh
                ve, vh = film.vs, film.vh
                vh:Normalize()
            end
            local r2 = vh:Cross(Z)
            r2:Normalize()
            if r2:Dot(r0) < 0 then r2 = -r2 end
            local k = K(T.entree - 1.3, T.encre - 0.2, t)
            return Plan(ve + vh * (165 - 115 * k) + r2 * (120 - 98 * k) + Z * (24 - 18 * k) + sh * 0.25, ve + Z * (16 - 15 * k), 60 - 10 * k)
        end
        if film and t >= T.petrif then                                -- V6b : repères FIGÉS pendant la statue (la caméra clignotait)
            film.CbF = film.CbF or Cb
            film.hoF = film.hoF or ho
            film.AF = film.AF or film.A or a.gueule
            Cb, ho = film.CbF, film.hoF
        end
        local A = (film and (film.AF or film.A)) or a.gueule or (Cb + Z * H * 0.2)
        local dirh = ho and (ho - Cb) or -f0
        dirh.z = 0
        dirh:Normalize()
        local cot = dirh:Cross(Z)
        if cot:Dot(r0) < 0 then cot = -cot end
        if t < T.petrif_fin then              -- V5 : la PIERRE avance (3 s, UN plan) : de la tête vers les queues, lent recul
            local k = K(T.petrif, T.petrif_fin, t)
            return Plan(A + dirh * (H * (0.80 + 0.55 * k)) + cot * (H * (0.60 + 0.55 * k)) + Z * (H * (0.20 + 0.16 * k)), A * (1 - 0.75 * k) + Cb * (0.75 * k) + Z * (H * 0.08), 58 + 4 * k)
        elseif t < T.effondre + 0.8 then      -- pause (fissures) + les chaînes commencent à se retirer : 3/4 arrière, lente avancée
            local k = K(T.petrif_fin, T.effondre + 0.8, t)
            return Plan(Cb - dirh * (H * (1.05 - 0.12 * k)) + cot * (H * (0.85 - 0.05 * k)) + Z * (H * (0.36 - 0.05 * k)), Cb - dirh * (H * 0.25) + Z * (H * 0.10), 62)
        elseif t < T.effondre + (T.effondre_fin - T.effondre) * 0.55 then  -- V6 : le corps est RONGÉ (queues -> tête) : plan lent 3/4 du corps
            local k = K(T.effondre + 0.8, T.effondre + (T.effondre_fin - T.effondre) * 0.55, t)
            local og = Cb + cot * (H * (1.55 - 0.15 * k)) - dirh * (H * (0.55 - 0.45 * k)) + Z * (H * (0.48 - 0.06 * k))
            return Plan(og, Cb + dirh * (H * (0.05 + 0.30 * k)) + Z * (H * (0.16 - 0.04 * k)), 62)
        elseif t < T.fin - 0.8 then           -- V6 : la TÊTE rongée en dernier : plan rapproché, lente avancée
            local k = K(T.effondre + (T.effondre_fin - T.effondre) * 0.55, T.fin - 0.8, t)
            film.At = film.At or A
            local At = film.At
            return Plan(At + dirh * (H * (0.62 - 0.12 * k)) + cot * (H * (0.52 - 0.08 * k)) + Z * (H * (0.20 - 0.02 * k)), At - dirh * (H * 0.12) + Z * (H * 0.02), 52)
        else                                  -- le sceau au sol s'éteint, le lanceur se RELÈVE ; l'hôte (sceau au ventre) dans le cadre
            local k = K(T.fin - 0.8, T.fin + 0.9, t)
            local pl = (film and film.pl) or p0
            local h2 = ho or (pl + f0 * 900)
            local mil = (pl + h2) * 0.5
            local dl = (h2 - pl)
            dl.z = 0
            local dd = dl:Length()
            dl:Normalize()
            local cot = Vector(dl.y, -dl.x, 0)
            if (Cb - mil):Dot(cot) > 0 then cot = -cot end
            -- 30/11 : par-dessus l'épaule du lanceur qui se relève, l'hôte (sceau au ventre) au fond, le sceau au sol qui s'éteint
            -- 30/11 b23 : le lanceur ENTIER au tiers gauche (il était coupé en bas), l'hôte au fond
            return Plan(pl - dl * (190 + 30 * k) + cot * (95 + 10 * k) + Z * (58 + 10 * k), pl + dl * (330 + 40 * k) + Z * (24 + 6 * k), 56)
        end
    end
    local function Camera(s, f, r, large_seul)
        local tf = film and (CurTime() - film.debut) or 0
        local p0 = (film and film.p0) or s:GetPos()
        local f0 = (film and film.f0) or Vector(f.x, f.y, 0):GetNormalized()
        local r0 = Vector(f0.y, -f0.x, 0)
        local b = Biju()
        local a = IsValid(b) and F.Etat(b)
        if a and a.G and film then film.a, film.b = a, b end
        if (not a or not a.G) and film and film.a then a = film.a end     -- fin : l'etat reste (bijū retire, encre sur le ventre)
        if a and not a.G then a = nil end
        local sh = F.Secousse and F.Secousse() or Vector()
        local G = a and a.G
        local H = G and G.H or 500
        if a and a.G and not IsValid(b) then b = nil end
        local Cb = IsValid(b) and b:GetPos() or (film and film.Cb) or (p0 + f0 * 1150)
        if film and IsValid(b) then film.Cb = b:GetPos() end
        local Cm = Cb + Z * H * 0.42
        if a and G and IsValid(b) and not noteAnalyse then
            noteAnalyse = true
            local noms = {}
            for _, x in ipairs(G.ancres or {}) do noms[#noms + 1] = x.quoi .. "=" .. ((x.hb and G.hb[x.hb]) and G.hb[x.hb].nom or "boite") end
            Note(string.format("ANALYSE %s : H %.0f, maillon %.1f, %d hitbox, ancres %s, machoires %d, lacet %.0f, chaines %d",
                tostring(b:GetModel()), H, G.w, #G.hb, table.concat(noms, ", "), #G.mach, G.lacet_local, #(a.ch or {})) .. " | " .. tostring(G.diag))
        end
        if not a then
            local E0 = film and film.etape
            if E0 == "anim" then                  -- b14 : signes puis bras levés, de 3/4 avant, plan moyen (tout le corps)
                local k = K(0, 2.6, tf)
                return Plan(p0 + f0 * (150 - 20 * k) + r0 * (95 + 10 * k) + Z * (52 - 6 * k), p0 + Z * (40 - 6 * k), 56)
            end
            if E0 == "complet" and tf > 1.0 then  -- b14 : derrière l'épaule, le lanceur en bas à gauche, le bijū au loin (plus coupé)
                local k = K(1.0, 2.6, tf)
                return Plan(p0 - f0 * (170 - 30 * k) + r0 * (95 - 15 * k) + Z * (78 - 8 * k), p0 + f0 * 700 + Z * (H * (0.10 + 0.04 * k)), 60)
            end
            -- mudras : gros plan des mains (3/4 avant), puis plan d'ensemble derrière le lanceur
            if large_seul or tf > 1.0 then
                local k = K(1.0, 3.2, tf)
                return Plan(p0 - f0 * (230 - 40 * k) + r0 * 150 + Z * (120 - 20 * k), p0 + f0 * 700 + Z * (H * 0.35), 62)
            end
            local k = K(0, 1.0, tf)
            return Plan(p0 + f0 * (120 - 15 * k) - r0 * 75 + Z * 62, p0 + Z * 52 + f0 * 8, 52)
        end
        local t = CurTime() - a.t0
        local fb = G.avant
        local rb = fb:Cross(Z)
        local E = (film and film.etape) or ETAPE
        if film and not film.regard and a.gueule and t > (T.impact or T.tension) + 1.2 then
            film.regard = true
            if F.SurBanc then RunConsoleCommand("rss_fj_regard", tostring(a.gueule.x), tostring(a.gueule.y)) end   -- banc : l'hôte regarde la gueule
        end
        if E == "anim" then return CamAnim(t, p0, f0, r0, Cb, H, a) end
        if E == "complet" and a.lib then return CamLib(t, p0, f0, r0, Cb, H, a, sh) end              -- 30/11 : libération
        if E == "complet" and a.derniereCasse and t - a.derniereCasse.t < 1.5 then return CamCasse(t, a, H, sh) end
        if film and film.pc and not (a.derniereCasse and t - a.derniereCasse.t < 1.5) then film.pc = nil end
        if E == "complet" and t >= T.entree - 1.3 then return CamVentreFin(t, p0, f0, r0, Cb, H, a, sh) end
        if E == "complet" and t >= T.gueule - 0.4 then return CamClash(t, p0, f0, r0, Cb, H, a, sh) end
        if E == "ame" or (E == "complet" and t >= T.soumis - 2.2) then
            local g = a.gueule or (Cb + fb * H * 0.8 + Z * H * 0.2)
            local ho = IsValid(a.hote) and a.hote:GetPos() or (Cb + fb * H * 1.5)
            local dh = ho - g
            dh.z = 0
            local dist = dh:Length()
            dh:Normalize()
            local cote = dh:Cross(Z)
            if cote:Dot(r0) < 0 then cote = -cote end
            local mil = (g + ho) * 0.5
            local Hs = a.Hs or H * 0.3
            local S = a.ameCentre or a.P0ame or (g + dh * H * 0.3 + Z * Hs)
            local function DehorsC(og)            -- hors du corps couché
                local c = a.Cc or Cb
                local v = og - c
                v.z = 0
                local Rr = (a.rc or H * 0.6) * 1.05
                if v:Length() < Rr and og.z < c.z + H * 0.55 then v:Normalize() og = Vector(c.x, c.y, og.z) + v * Rr end
                return og
            end
            if a.testTete and t < T.gueule - 0.2 then   -- b7 : CONTRÔLE de la tête-copie seule (face puis profil), plan fixe
                return Plan(a.testTete + cote * (H * 0.95) + Z * (H * 0.05), a.testTete, 50)
            end
            if t < T.gueule then                  -- couché, soumis : de côté, la tête et l'hôte
                local k = K(T.soumis - 2.2, T.gueule, t)
                return Plan(DehorsC(mil + cote * (dist * (1.05 - 0.1 * k) + 420) + Z * (H * 0.30 - 40 * k)), mil + Z * (H * 0.12), 64)
            elseif t < T.ame + 0.40 then          -- b3 : RAPPROCHÉ sur la bouche : le torrent jaillit de la grille / de la gueule
                local og = g + dh * (H * 0.85) + cote * (H * 1.05) + Z * (H * 0.22)     -- b5 : 3/4 de côté : le torrent sort de la grille sans foncer sur la caméra
                return Plan(DehorsC(og), g + dh * (H * 0.35) + Z * (H * 0.10), 62)
            elseif t < T.ame + 0.9 then           -- la gueule s'ouvre, le ruban en jaillit : 3/4 avant de la tête
                local k = K(T.gueule, T.ame + 0.9, t)
                local og = g + dh * (H * (1.75 - 0.1 * k)) + cote * (H * 1.30) + Z * (H * 0.38)      -- a8 : bien reculé : gueule, ruban, ciel
                return Plan(DehorsC(og), g + dh * (H * 0.10) + Z * (H * (0.15 + 0.35 * k)), 66)
            elseif t < T.ame_vol + 0.5 then       -- il serpente et boucle : large de côté, on suit sa tête
                local k = K(T.ame + 0.9, T.ame_vol + 0.5, t)
                local vise = mil * (0.75 - 0.25 * k) + S * (0.25 + 0.25 * k)
                return Plan(DehorsC(mil + cote * (dist * (1.65 - 0.1 * k) + 950) + Z * (H * 0.50)), vise + Z * (H * 0.22), 70)   -- a7 : plus loin
            elseif t < T.entree - 0.25 then       -- la tête cherche l'hôte : 3/4 derrière l'hôte, la tête en face
                local k = K(T.ame_vol + 0.5, T.entree - 0.25, t)
                -- b3 : RAPPROCHÉ sur le visage du bijū en chakra (de côté), l'hôte au bord du cadre
                local Ht = a.teteCentre or S
                local og = Ht + cote * (H * (1.30 - 0.06 * k)) + dh * (H * 0.55) + Z * (H * 0.22)   -- b7 : toute la tête de 3/4, un peu de ruban
                return Plan(og, Ht, 58)
            else                                  -- esquisse de l'étape suivante : la tête entre dans le ventre, le ruban est aspiré
                local k = K(T.entree - 0.25, T.entree + 1.1, t)
                local ve = a.ventre or (ho + Z * 40)
                return Plan(DehorsC(mil + cote * (dist * (1.45 - 0.1 * k) + 820) + Z * (H * 0.45)), mil + Z * (H * 0.32), 70)   -- a8 : large, tout le ruban aspiré
            end
        end
        if E == "chaines" or E == "complet" then
            local w = G.w
            if large_seul then        -- 2e bijū : plan large 3/4 qui tourne un peu
                local k = K(0, 4.8, t)
                return Plan(Cb + fb * (H * 1.75) - rb * (H * (1.45 - 0.25 * k)) + Z * (H * 0.70) + sh * 0.5, Cb + Z * H * 0.22, 70)
            end
            -- garde la caméra HORS du bijū (sphère autour du corps)
            local function Dehors(og)
                local c = Cm
                local R = H * 0.80
                local v = og - c
                if v:Length() < R then v:Normalize() og = c + v * R end
                return og
            end
            local sc = a.sol
            local Cs = (sc and sc.C) or Cb
            local Rs = (sc and sc.R) or H
            local TI = T.impact or T.tension
            if t < 0.85 then          -- b14 : paumes plaquées : de côté et bas, lanceur entier, le sceau part de ses mains vers le bijū
                local k = K(0, 0.85, t)
                local pl = (film and film.pl) or s:GetPos()
                if film and not film.pl then film.pl = s:GetPos() end
                return Plan(pl + r0 * (115 + 20 * k) + f0 * (55 - 10 * k) + Z * (34 + 14 * k), pl + f0 * (25 + 90 * k) + Z * (22 - 4 * k), 66)   -- 30/11 : lanceur dans le cadre
            elseif t < 2.0 and sc then    -- PLONGÉE VERTICALE : le sceau entier se trace SOUS le bijū encore debout, les chaînes jaillissent de la couronne
                local k = K(0.45, 2.0, t)
                return { origin = Cs + Z * (Rs * (2.55 - 0.25 * k)), angles = Angle(89.9, (-sc.ev):Angle().y, 0), fov = 70, drawviewer = true }
            elseif t < 2.85 then      -- gros plan d'une patte enchaînée : spires posées sur la peau (caméra dehors) ; V5 : tenu 0,85 s
                if not film.chM then
                    for _, c2 in ipairs(a.ch) do if c2.an and c2.an.quoi == "membre" then film.chM = c2 break end end
                    film.chM = film.chM or a.ch[1]
                end
                local ch = film.chM
                local h = ch.an and ch.an.hb and G.hb[ch.an.hb]
                local c = h and F.HitboxEllipse and F.HitboxEllipse(b, h) or Cm
                local d = c - Cb
                d.z = 0
                if d:Length() < 1 then d = fb end
                d:Normalize()
                local k = K(2.0, 2.85, t)
                local og = c + d * (H * (0.78 - 0.10 * k)) + fb * (H * 0.40) + Z * (H * (0.12 + 0.04 * k))
                return Plan(Dehors(og), c + Z * (H * 0.03), 54)
            elseif t < 2.85 then      -- large 3/4 : spires autour du cou, du corps, des pattes ; pointes plantées dans la couronne
                local k = K(2.5, 2.85, t)
                return Plan(Cb + fb * (H * 1.55) - rb * (H * (1.25 - 0.1 * k)) + Z * (H * 0.40), Cm, 64)
            elseif t < T.tension then -- IL RÉSISTE : contre-plongée de face, il se cabre, tire, rugit ; les chaînes tremblent
                local k = K(2.85, T.tension, t)
                local og = Cb + fb * (H * (1.40 - 0.12 * k)) + rb * (H * 0.70) + Z * (H * 0.08)
                return Plan(Dehors(og) + sh, Cm + Z * H * 0.22, 62)
            elseif t < TI + 0.80 then -- ARRACHÉ AU SOL : large de côté, il s'écrase à plat ventre sur le sceau (ralenti, secousse)
                local k = K(T.tension, TI + 0.80, t)
                local og = Cs - rb * (Rs * (1.25 - 0.05 * k)) + fb * (Rs * 0.10) + Z * (Rs * 0.28)
                return Plan(og + sh, Cs + Z * (H * 0.15), 66)
            elseif t < TI + 1.80 and sc then   -- PLONGÉE haute : couché au milieu du sceau, la couronne tout autour ; il se débat
                local k = K(TI + 0.80, TI + 1.80, t)
                local og = Cs + sc.ev * (Rs * (0.95 - 0.08 * k)) + Z * (Rs * (1.85 + 0.08 * k))
                return Plan(og + sh * 0.5, Cs, 68)
            elseif E == "complet" and t < T.gueule - 0.4 and a.ch then   -- V5c : 3 GROS PLANS lents des chaînes (réf. Kurama)
                local function Chaine(q1, q2)
                    for _, c2 in ipairs(a.ch) do if c2.an and (c2.an.quoi == q1 or c2.an.quoi == q2) then return c2 end end
                    return a.ch[1]
                end
                local function Part(ch)
                    local h = ch.an and ch.an.hb and G.hb[ch.an.hb]
                    if h and F.HitboxEllipse then
                        local c, al, u1, a1, u2, a2 = F.HitboxEllipse(b, h)
                        if c then return c, math.max(a1, a2), al end
                    end
                    return Cm, H * 0.15, Z
                end
                local T1, T2 = TI + 3.0, TI + 4.15
                local function HorsCorps(og)  -- hors du corps couché (cylindre a.Cc / a.rc)
                    local cc, rc = a.Cc or Cb, (a.rc or H * 0.6) * 1.02
                    local v = og - cc
                    v.z = 0
                    if v:Length() < rc and og.z < cc.z + H * 0.55 then v:Normalize() og = Vector(cc.x, cc.y, og.z) + v * rc end
                    return og
                end
                if t < T1 then                -- 1) les spires d'un POIGNET / d'une cheville (réf. 2), vues du côté de ses ancres
                    local ch = film.chG
                    if not ch then
                        local bv
                        for _, c2 in ipairs(a.ch) do
                            if c2.an and c2.an.quoi == "membre" and c2.S then
                                local c3 = Part(c2)
                                local v = (c3 - (p0 + f0 * 600))
                                local s = -v:Length()                 -- le plus proche du lanceur (côté caméra)
                                if not bv or s > bv then ch, bv = c2, s end
                            end
                        end
                        ch = ch or Chaine("cou", "membre")
                        film.chG = ch
                    end
                    local c, rr = Part(ch)
                    local wc = ch.w or w
                    local d = ((ch.S or c) + (ch.E or c)) * 0.5 - c
                    d.z = 0
                    if d:Length() < 1 then d = fb end
                    d:Normalize()
                    local k = K(TI + 1.80, T1, t)
                    local dd = d * math.cos(math.rad(-22 + 40 * k)) + d:Cross(Z) * math.sin(math.rad(-22 + 40 * k))
                    film.gc = film.gc and (film.gc + (c - film.gc) * 0.15) or c
                    local og = film.gc + dd * (rr * 3.4 + wc * (12 - 2 * k)) + Z * (rr * 1.8 + wc * 4)      -- c3 : reculé
                    return Plan(HorsCorps(og), film.gc, 56)
                elseif t < T2 then            -- 2) le X du TORSE : vu de haut et de côté, lente avancée
                    local ch = Chaine("corps", "x")
                    local c, rr = Part(ch)
                    local k = K(T1, T2, t)
                    film.gx = film.gx and (film.gx + (c - film.gx) * 0.15) or c
                    local s2 = (p0 - c)
                    s2.z = 0
                    s2:Normalize()
                    local og = film.gx + s2 * (rr * (4.4 - 0.4 * k)) + rb * (rr * (1.3 - 0.7 * k)) + Z * (rr * (4.2 - 0.2 * k))   -- c3 : reculé
                    return Plan(og, film.gx + Z * (rr * 0.3), 62)
                else                          -- 3) une ANCRE dans le sceau : rides, la chaîne tendue qui monte vers la partie liée
                    local ch = Chaine("membre", "cou")
                    local c = Part(ch)
                    local S = ch.S or Cb
                    local d = c - S
                    d.z = 0
                    local dl = math.max(d:Length(), 1)
                    d:Normalize()
                    local sd = d:Cross(Z)
                    local k = K(T2, T.gueule - 0.4, t)
                    local wc = ch.w or w
                    return Plan(S - d * (wc * (19 - 3 * k)) + sd * (wc * (10 - 4 * k)) + Z * (wc * (5 + 2 * k)), S + d * (dl * 0.30) + Z * ((c.z - S.z) * 0.22), 60)   -- c3 : reculé
                end
            elseif t < TI + 2.30 then -- CONTRÔLE de FACE : derrière l'hôte, la gueule relevée vers lui
                local ho = IsValid(a.hote) and a.hote:GetPos() or (Cs + fb * Rs)
                local g = a.gueule or (Cb + fb * H * 0.8 + Z * H * 0.2)
                local dh = ho - g
                dh.z = 0
                dh:Normalize()
                local k = K(TI + 1.60, TI + 2.30, t)
                return Plan(ho + dh * (H * (0.68 - 0.06 * k)) + Z * (H * 0.50), g - dh * (H * 0.35), 62)
            else                      -- CONTRÔLE de CÔTÉ : l'hôte et la gueule face à face, le corps couché sur le sceau
                local ho = IsValid(a.hote) and a.hote:GetPos() or p0
                local g = a.gueule or (Cb + Z * H * 0.3)
                local dh = ho - g
                dh.z = 0
                dh:Normalize()
                local cote = dh:Cross(Z)
                if cote:Dot(r0) < 0 then cote = -cote end
                if t >= TI + 3.30 and sc then
                    if t < TI + 4.70 then     -- il se calme : 3/4 arrière bas, le dos se soulève, petits sursauts dans les chaînes
                        local k2 = K(TI + 3.30, TI + 4.70, t)
                        local cc = a.Cc or Cs
                        return Plan(cc + fb * (Rs * (0.85 - 0.06 * k2)) - rb * (Rs * 0.75) + Z * (Rs * 0.28) + sh * 0.3, cc + Z * (H * 0.10), 60)
                    end
                    -- immobile et soumis, au milieu du sceau : large haut depuis le lanceur, lente avancée
                    local k3 = K(TI + 4.70, TI + 6.4, t)
                    return Plan(Cs + sc.ev * (Rs * (1.35 - 0.12 * k3)) + Z * (Rs * (0.85 - 0.05 * k3)), Cs + Z * (H * 0.05), 66)
                end
                local k = K(TI + 2.30, TI + 3.30, t)
                local mil = (g + ho) * 0.5
                local dist = (g - ho):Length2D()
                local og = mil + cote * (dist * (0.95 - 0.08 * k) + 380) + Z * (140 + 30 * k) - dh * (60 * k)
                return Plan(og + sh * 0.3, mil + Z * 30, 66)
            end
        end
        if large_seul then
            local k = K(0, T.fin, t)
            return Plan(p0 - f0 * 260 + r0 * (380 + 140 * k) + Z * 230 + sh * 0.5, Cb * 0.55 + p0 * 0.45 + Z * H * 0.35, 70)
        end
        if t < 1.15 then          -- les chaînes jaillissent du sol et filent (large, contre-plongée, de côté)
            local k = K(0, 1.15, t)
            return Plan(Cb - rb * (H * (2.15 - 0.15 * k)) + fb * (H * 0.55) + Z * (H * 0.10), Cm + Z * H * 0.05 * k, 72)
        elseif t < 1.85 and a.ch and a.ch[#a.ch] and a.ch[#a.ch].pMid then   -- TRÈS gros plan d'une chaîne du dos, en l'air
            local ch = a.ch[#a.ch]
            local ang = ch.angMid
            local tg, nn = ang:Forward(), ang:Up()
            local w = G.w
            local cible = ch.pMid
            gp = gp and (gp + (cible - gp) * 0.25) or cible
            local cote = tg:Cross(Z)
            if cote:Dot(r0) < 0 then cote = -cote end
            local og = gp + cote * (w * 5.5) - tg * (w * 2.2) + Z * (w * 1.2)
            return Plan(og, gp, 50)
        elseif t < 2.75 then      -- tension : plus près, 3/4 avant, secousse (ralenti)
            local k = K(1.15, 2.75, t)
            local og = Cb + fb * (H * (1.55 - 0.12 * k)) - rb * (H * 0.95) + Z * (H * 0.42)
            return Plan(og + sh, Cm + Z * H * 0.08, 64)
        elseif t < 3.5 then       -- plan d'ensemble : lanceur et hôte au premier plan, bijū cloué
            local k = K(2.75, 3.5, t)
            return Plan(p0 - f0 * 330 + r0 * (300 + 30 * k) + Z * 210 + sh * 0.4, Cb + Z * H * 0.28, 60)
        elseif t < 5.15 then      -- gros plan de la gueule, de face et un peu en dessous : l'âme sort (ralenti)
            local g = a.gueule or (Cb + Z * H * 0.7)
            local k = K(3.5, 5.15, t)
            local og = g + fb * (H * (0.78 + 0.22 * k)) + rb * (H * 0.42) - Z * (H * (0.16 - 0.06 * k))
            local va = g + (a.dirGueule or fb) * (H * 0.30 * K(4.0, 5.1, t))
            return Plan(og + sh * 0.3, va, 58)
        elseif t < 6.6 then       -- l'âme file vers l'hôte : caméra qui la poursuit, de côté
            local ve = a.ventre or (IsValid(a.hote) and a.hote:GetPos() + Z * 40) or p0
            local g = a.gueule or Cm
            local d = ve - g
            d.z = 0
            d:Normalize()
            local perp = d:Cross(Z)
            if perp:Dot(r0) < 0 then perp = -perp end
            local cible = a.ameCentre or (g + ve) * 0.5
            suivi = suivi and (suivi + (cible - suivi) * 0.22) or cible
            local v = K(5.05, 7.05, t)
            local dist = H * 0.62 * (1 - 0.55 * v)
            local og = suivi + perp * dist - d * (dist * 0.55) + Z * (dist * 0.12)
            camsuivi = camsuivi and (camsuivi + (og - camsuivi) * 0.15) or og
            return Plan(camsuivi, suivi, 64)
        elseif t < 9.3 then       -- ventre de l'hôte : l'âme entre (ralenti), le sceau se dessine
            local ve, vn = a.ventre, a.ventre_n
            if not ve then return Plan(p0 + Z * 100, Cb, 60) end
            local rt = vn:Cross(Z)
            rt:Normalize()
            local k = K(6.6, 8.2, t)              -- large : l'âme encore grande tourbillonne, puis on se rapproche du sceau
            local k2 = K(8.2, 9.3, t)
            local og = ve + vn * (230 - 172 * k - 14 * k2) + rt * (120 - 92 * k - 6 * k2) + Z * (40 - 30 * k - 3 * k2)
            return Plan(og + sh * 0.3, ve + vn * 2 + Z * (25 * (1 - k)), 58 - 6 * k - 4 * k2)
        elseif t < 11.25 then     -- le bijū s'efface sous les chaînes (large, derrière lanceur et hôte)
            local k = K(9.3, 11.25, t)
            return Plan(p0 - f0 * (240 + 40 * k) + r0 * 170 + Z * (150 + 20 * k), Cb + Z * H * 0.3, 64)
        else                      -- l'encre reste sur le ventre de l'hôte
            local ve, vn = a.ventre, a.ventre_n
            if not ve then return Plan(p0 + Z * 100, Cb, 60) end
            local rt = vn:Cross(Z)
            rt:Normalize()
            local k = K(11.25, T.fin, t)
            return Plan(ve + vn * (75 - 10 * k) - rt * 28 + Z * 14, ve + Z * 10, 54)
        end
    end

    -- ---------------------------------------------------------------- la cinématique suivie et sa vue
    local function NouvelEtat(ply, biju, t)
        local p0 = IsValid(ply) and ply:GetPos() or (IsValid(biju) and biju:GetPos() or vector_origin)
        local f0 = IsValid(ply) and Angle(0, ply:EyeAngles().y, 0):Forward() or (IsValid(biju) and (biju:GetPos() - p0) or Vector(1, 0, 0))
        f0.z = 0                                                        -- l'avant du lanceur au lancement (plans validés au banc)
        if f0:Length() < 1 then f0 = Vector(1, 0, 0) end
        f0:Normalize()
        return { debut = t, p0 = p0, f0 = f0, etape = "complet" }
    end
    F.NouvelEtatCine = NouvelEtat
    -- fin de la cinématique d'un scellement (s du scellement) : fin de la technique, ou fin de la libération
    local function FinCine(a)
        if a.lib then return a.lib.t + F.TL.fin + 0.6 + (a.gedo and 2.2 or 0) end   -- (V4 statue : on voit son pof)
        return (a.Tg or T).fin + 0.4                                    -- 01/12 V3 : statue : fin avancée
    end
    -- la cinématique suivie (la plus proche si plusieurs), ou nil ; rayon : ark_fuinjutsu_cine_rayon (0 = tout le serveur)
    -- Arkaia (06/12) : la statue Gedō a son rayon (ark_fuinjutsu_gedo_cine_rayon, 0 = tout le serveur) ; jamais pour un joueur en
    -- duel (monde séparé : il garde son combat ; le serveur ne le fige pas, sh_ark_fuinjutsu_gedo.lua G.Voit)
    local function EstGedo(b, x) return (x and (x.gedo and true)) or (F.GEDO and F.GEDO.De and F.GEDO.De(b) ~= nil) or false end
    function F.CineCourante()
        if F.CV_CINE and not F.CV_CINE:GetBool() then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local rayon = F.CV_CINE_RAYON and F.CV_CINE_RAYON:GetFloat() or 0
        local M = ARK_MONDES
        local duel = M and M.Joueur and M.Joueur(lp) ~= nil
        local rayonG = F.CV_CINE_RAYON_GEDO and F.CV_CINE_RAYON_GEDO:GetFloat() or 0
        local function Voit(b, x, d)
            if EstGedo(b, x) then
                if duel then return false end
                return rayonG <= 0 or d <= rayonG
            end
            return rayon <= 0 or d <= rayon
        end
        if F.GEDO and F.GEDO.CineRecrache then                       -- 02/12 : statue Gedō, mode « recracher » (pas de scellement)
            local cr = F.GEDO.CineRecrache(lp, duel and 1 or rayonG)  -- (en duel : seul celui qui va l'incarner, d = 0)
            if cr then return cr end
        end
        local now = CurTime()
        local best, bd
        for b, a in pairs(F.ACT) do
            if IsValid(b) and a.t0 and now - a.t0 <= FinCine(a) then
                local d = lp:GetPos():Distance(b:GetPos())
                if Voit(b, a, d) and (not bd or d < bd) then best, bd = { a = a, b = b }, d end
            end
        end
        if best then
            best.a.cine = best.a.cine or (F.PRE[best.b] and F.PRE[best.b].cine) or NouvelEtat(best.a.ply, best.b, now - 2.4)
            return best
        end
        for b, p in pairs(F.PRE) do
            if IsValid(b) and now - p.t < 9 and not F.ACT[b] then
                local d = lp:GetPos():Distance(b:GetPos())
                if Voit(b, p, d) and (not bd or d < bd) then best, bd = { pre = p, b = b }, d end
            end
        end
        return best
    end

    -- ---------------------------------------------------------------- Arkaia (06/12) : FONDU AU NOIR de la statue Gedō
    -- Slayn : « lorsqu'il est lancé, il y a tout le monde qui doit avoir un fade de son écran, puis ... une cinématique pendant qu'il
    -- aspire ». Entrée : l'écran fond au noir sur SA vue (FD.entre), la caméra bascule dans le noir, qui s'ouvre sur la cinématique
    -- (FD.ouvre). Sortie : fondu au noir juste avant la fin connue (FD.sort), la vue revient dans le noir, qui s'ouvre (FD.rouvre).
    -- Coupure (lanceur mort, mudras annulés) : le noir s'ouvre aussitôt sur sa vue. Les fondus Source se cumulent (alpha le plus fort).
    local NOIR = Color(0, 0, 0, 255)
    local FD = { entre = 0.45, ouvre = 0.9, sort = 0.5, rouvre = 0.8 }
    F.FONDU_GEDO = FD
    local fondu                                                         -- { b, bascule, ouvert, sortie, img }
    -- heure de fin connue de la cinématique Gedō suivie (pour fondre au noir juste avant), sinon nil
    local function FinPrevue(c)
        if c.a and c.a.t0 then return c.a.t0 + FinCine(c.a) end
        local G = F.GEDO
        local s = G and G.De and G.De(c.b)
        if s and G.EstRecr and G.EstRecr(s) and G.TR then
            local t0 = s:GetNWFloat("ArkGedoSceau", 0)
            if t0 > 0 then return t0 + G.TR.fin end
        end
    end
    -- rend true tant que l'écran fond au noir (la caméra n'a pas encore basculé : on garde sa vue)
    local function Fondu(c)
        local lp = LocalPlayer()
        local now = CurTime()
        if not fondu or fondu.b ~= c.b then
            fondu = { b = c.b, bascule = now + FD.entre }
            lp:ScreenFade(SCREENFADE.OUT, NOIR, FD.entre, 0.05)
        end
        fondu.img = FrameNumber()
        if now < fondu.bascule then return true end
        if not fondu.ouvert then
            fondu.ouvert = true
            lp:ScreenFade(SCREENFADE.IN, NOIR, FD.ouvre, 0)
        end
        local fin = FinPrevue(c)
        if fin and not fondu.sortie and now >= fin - FD.sort then
            fondu.sortie = true
            lp:ScreenFade(SCREENFADE.OUT, NOIR, FD.sort, 0.1)
        end
        return false
    end
    -- la cinématique n'est plus suivie (finie, coupée) : le noir s'ouvre sur sa vue
    hook.Add("Think", "ArkFuinjutsu_CineFondu", function()
        if not fondu or FrameNumber() - (fondu.img or 0) <= 3 then return end
        local lp = LocalPlayer()
        if IsValid(lp) and (fondu.ouvert or fondu.sortie) then lp:ScreenFade(SCREENFADE.IN, NOIR, FD.rouvre, 0)
        elseif IsValid(lp) then lp:ScreenFade(SCREENFADE.IN, NOIR, 0.35, 0) end
        fondu = nil
    end)
    F.FonduGedo = function() return fondu end                          -- (lecture : harnais hors jeu)

    -- annonce « aspirer » par numéros (sh_ark_fuinjutsu_gedo.lua AnnoncerCine) : un joueur loin reçoit le bijū et la statue au
    -- paquet suivant (G.VUES les met dans son PVS) ; l'annonce attend ici qu'ils existent chez lui (8 s au plus)
    local ATTENTE = {}
    F.CINE_ATTENTE = ATTENTE
    local function Resoudre()
        local now = CurTime()
        for iB, w in pairs(ATTENTE) do
            local b = Entity(iB)
            if IsValid(b) then
                ATTENTE[iB] = nil
                local f0 = Angle(0, w.yaw, 0):Forward()
                F.PRE[b] = { ply = Entity(w.iL), hote = Entity(w.iS), t = w.t, gedo = true,
                             cine = { debut = w.t, p0 = w.p0, f0 = f0, etape = "complet" } }
            elseif now - w.t > 8 then
                ATTENTE[iB] = nil
            end
        end
    end
    F.ResoudreCineGedo = Resoudre
    net.Receive("ArkFuinjutsuGedoCine", function()
        local iL, iB, iS = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16)
        local p0, yaw = net.ReadVector(), net.ReadFloat()
        ATTENTE[iB] = { iL = iL, iS = iS, p0 = p0, yaw = yaw, t = CurTime() }
        Resoudre()
    end)
    hook.Add("Think", "ArkFuinjutsu_CineAttente", function() if next(ATTENTE) then Resoudre() end end)
    -- sons de la statue et du scellement pendant sa cinématique : joués ICI, à leur place (l'oreille est sur la caméra)
    net.Receive("ArkFuinjutsuGedoSon", function()
        local ch, pos = net.ReadString(), net.ReadVector()
        local niv, pit, vol = net.ReadUInt(8), net.ReadUInt(8), net.ReadFloat()
        sound.Play(ch, pos, niv, pit, vol)
    end)
    -- 14/12 (Toshi) : « faire en sorte qu'elle n'entre pas dans les murs ou dans les arbres, car ça cache la statue ». Chaque plan
    -- garde le point qu'il regarde (Plan : vise) ; on trace de ce point vers la caméra : si un mur, un rocher ou un tronc est entre
    -- les deux, la caméra se pose juste devant. Elle rentre d'un coup (jamais dans le mur) et ressort en douceur ; un changement de
    -- plan (la caméra saute) repart sans lissage. Un feuillage sans collision n'arrête pas la trace.
    local DEG = { MARGE = 16, SORTIE = 1.2, COUPE = 160 }   -- u devant l'obstacle, part de la distance rendue par seconde, saut (u)
    local degage = { b = nil, f = 1, o = Vector(), vu = false }
    local trD, resD = { mask = MASK_SOLID_BRUSHONLY }, {}
    local function Degager(v, c)
        local va = v.vise
        if not va then degage.vu = false return v end
        local d = v.origin - va
        local l = d:Length()
        if l < 1 then degage.vu = false return v end
        trD.start, trD.endpos, trD.output = va, v.origin, resD
        util.TraceLine(trD)
        local but = 1
        if resD.Hit and not resD.StartSolid then but = math.max(resD.Fraction * l - DEG.MARGE, 0) / l end
        local coupe = not degage.vu or degage.b ~= c.b or degage.o:DistToSqr(v.origin) > DEG.COUPE * DEG.COUPE
        if coupe or but <= degage.f then
            degage.f = but
        else
            degage.f = math.min(but, degage.f + DEG.SORTIE * FrameTime())
        end
        degage.b, degage.vu = c.b, true
        degage.o:Set(v.origin)
        if degage.f >= 0.999 then return v end
        d:Mul(degage.f)
        v.origin = va + d          -- nouveau vecteur (l'origine du plan peut être un état) ; même axe : les angles restent justes
        return v
    end
    F.DegagerCam = Degager                                  -- (lecture : harnais hors jeu)

    -- 14/12 soir (vidéos de Toshi) : la caméra restait plantée DANS le feuillage d'un arbre pendant tout le clash. Les feuilles
    -- n'ont pas de collision : la trace de Degager passe au travers. On recule le plan de coupe proche (znear) : ce qui est collé à
    -- l'objectif (feuilles, branches) n'est plus dessiné. Bornes : 40 % de la distance du point regardé, jamais au-delà des sujets
    -- (bijū, statue, la chaîne et le bijū étiré entre eux, lanceur, hôte), jamais au-delà du sol, des murs ou de l'eau vus aux bords
    -- de l'image (sinon un trou s'ouvrirait en bas de l'écran). Les modèles (arbres, rochers) ne bornent pas : ce sont eux qu'on coupe.
    local ZN = { VISE = 0.4, MARGE = 0.8, MAX = 600, MIN = 3, R_MIN = 40 }
    local trZ, resZ = { mask = bit.bor(MASK_SOLID_BRUSHONLY, MASK_WATER) }, {}
    local BORDS = { { 0, -1 }, { -1, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 1, 1 } }   -- (x, y) en demi-image
    local function Sphere(e)                                -- centre et rayon de la boîte du modèle, échelle comprise
        local c = e:GetPos()
        local mn, mx = e:GetModelBounds()
        if not mn then return c, ZN.R_MIN end
        local sc = e:GetModelScale() or 1
        c.z = c.z + (mn.z + mx.z) * 0.5 * sc
        return c, math.max((mx - mn):Length() * 0.5 * sc, ZN.R_MIN)
    end
    local function DistSegment(p, a, b)
        local ab = b - a
        local l2 = ab:LengthSqr()
        local t = l2 > 0 and math.Clamp((p - a):Dot(ab) / l2, 0, 1) or 0
        return p:Distance(a + ab * t)
    end
    local function DistSujet(og, e)
        if not IsValid(e) then return math.huge end
        local c, r = Sphere(e)
        return og:Distance(c) - r
    end
    local function PlanProche(v, c)
        local va = v.vise
        if not (va and v.angles) then return end
        local og = v.origin
        local z = math.min(og:Distance(va) * ZN.VISE, ZN.MAX)
        local b = c.b
        local cB, rB
        if IsValid(b) then
            cB, rB = Sphere(b)
            z = math.min(z, og:Distance(cB) - rB)
        end
        local s = F.GEDO and F.GEDO.De and F.GEDO.De(b)
        if IsValid(s) then
            local cS, rS = Sphere(s)
            z = math.min(z, og:Distance(cS) - rS)
            if cB then z = math.min(z, DistSegment(og, cB, cS) - rB * 0.5) end
        end
        local x = c.a or c.pre
        if x then z = math.min(z, DistSujet(og, x.ply), DistSujet(og, x.hote)) end
        if z <= ZN.MIN then return end
        local A = v.angles
        local fw, rt, up = A:Forward(), A:Right(), A:Up()
        local tv = math.tan(math.rad(math.Clamp(v.fov or 75, 10, 170) * 0.5)) * 0.75     -- fov Source : horizontal en 4/3
        local th = tv * ScrW() / math.max(ScrH(), 1)
        local zt = z
        for _, k in ipairs(BORDS) do
            local dir = fw + rt * (th * k[1]) + up * (tv * k[2])                          -- composante avant = 1 : fraction = profondeur
            trZ.start, trZ.endpos, trZ.output = og, og + dir * zt, resZ
            util.TraceLine(trZ)
            if resZ.Hit and not resZ.StartSolid and resZ.HitTexture ~= "**studio**" then z = math.min(z, resZ.Fraction * zt) end
        end
        z = z * ZN.MARGE
        if z > ZN.MIN then v.znear = z end
    end
    F.PlanProcheCam = PlanProche                            -- (lecture : harnais hors jeu)

    -- la vue de la cinématique (origine, angles, fov, drawviewer) avec le tremblement, ou nil
    function F.VueCine()
        local c = F.CineCourante()
        if not c then F.CineVue = nil return end
        if EstGedo(c.b, c.a or c.pre) and Fondu(c) then F.CineVue = nil return end      -- Arkaia (06/12) : fondu au noir d'abord
        local st = c.a and c.a.cine or c.pre.cine
        film, CINE_B = st, c.b
        local s = c.a and c.a.ply or c.pre.ply
        if not IsValid(s) then s = { GetPos = function() return st.p0 end } end
        local cam = Camera                                              -- 01/12 : scellement Akatsuki : caméra de la statue
        if F.GEDO and F.GEDO.Camera and F.GEDO.De and F.GEDO.De(c.b) then
            cam = function(s_, f_) return F.GEDO.Camera(c, st, s_, f_) end
        end
        local ok, v = pcall(cam, s, st.f0, nil, false)
        film, CINE_B = nil, nil
        if not ok then
            if not F.ErrCine then F.ErrCine = true print("[fuinjutsu] cinematique : " .. tostring(v)) end
            F.CineVue = nil
            return
        end
        if v then v = Degager(v, c) PlanProche(v, c) end
        if v and F.SecousseCam then
            local A, P = F.SecousseCam()
            v.angles = v.angles + A
            v.origin = v.origin + P
        end
        F.CineVue = v and { c = c, t = CurTime() } or nil
        return v
    end
end

