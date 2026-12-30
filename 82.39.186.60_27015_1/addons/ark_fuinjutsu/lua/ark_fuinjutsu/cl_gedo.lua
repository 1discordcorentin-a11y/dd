-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_gedo.lua
-- ark_fuinjutsu/cl_gedo.lua (01/12/2026) : côté client du SCELLEMENT AKATSUKI (statue Gedō Mazō), mode « aspirer », V5 (debout, collier de chaîne au cou, jeu de puissance, aspiré lentement par la chaîne avec chakra, libération).
-- Branché dans le scellement existant par des crochets gardés par a.gedo / a.Tg (outils\patch_gedo_aspirer_v1.py, _v3.py) : en mode
-- hôte, rien ne change.
--   G.De(biju)              : la statue de ce scellement (NW « ArkFJ_Gedo » posé pendant les mudras), sinon nil
--   G.PreparerChaines(a)    : les chaînes sortent de la BOUCHE de la statue (un seul bout, spire sur la partie liée), chakra VIOLET
--   G.SourceChaine(a, ch)   : point de départ d'une chaîne (dans la bouche, légèrement écarté par chaîne)
--   G.Bouche(a)             : la bouche de la statue (point, sens de sortie)
--   G.DessinerMange(...)    : V3 : le corps du bijū pendant qu'elle le MANGE (traîné, aspiré, écrasé, étiré ; G.TM)
--   G.Camera(c, st)         : la cinématique commune (tous les joueurs) quand c'est la statue
-- V3 (Toshi : « elle apparaît avec une grande brume, comme une invocation ... elle le mange ... il ouvre les yeux, bam ... il disparaît
-- comme une invocation ») : grande brume d'invocation, bouche fermée puis ouverte pour les chaînes, le bijū entier traîné et aspiré
-- dans la bouche (la tête d'abord, les queues en dernier), bouche refermée, les 9 yeux du bandeau s'ouvrent d'un coup (BAM), pof.
local F = ARK_FUINJUTSU
local G = F.GEDO
local T = F.T
local Z = Vector(0, 0, 1)
local min, max, sin, cos, exp, pi = math.min, math.max, math.sin, math.cos, math.exp, math.pi
local Clamp = math.Clamp
local function L(a, b, t) return Clamp((t - a) / (b - a), 0, 1) end
local function Lisse(k) k = Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function Hash(i) local x = sin(i * 127.1 + 311.7) * 43758.5453 return x - math.floor(x) end

G.MAT_CHAINE = "ark_fuinjutsu/chaine_violet"
local MAT_LUEUR = Material("ark_fuinjutsu/lueur")
local MAT_ANNEAU = Material("ark_fuinjutsu/anneau")

function G.De(biju)
    if not IsValid(biju) then return end
    local s = biju:GetNWEntity("ArkFJ_Gedo")
    if IsValid(s) and s:GetClass() == "ark_fuinjutsu_gedo" then return s end
end

-- 02/12 : mode « recracher » ? (banc r1 : une statue toute neuve côté client n'a pas encore ses NetworkVars : GetMode absent)
function G.EstRecr(s) return IsValid(s) and s.GetMode ~= nil and s:GetMode() == "recracher" end

-- hauteur de la statue (u) et repères de la tête
local function Hs(s) return (G.HAUTEUR_MDL or 549) * s:GetModelScale() end
local function Attache(s, nom)
    local i = s:LookupAttachment(nom)
    local at = i and i > 0 and s:GetAttachment(i)
    return at and at.Pos
end
-- bouche : point (un peu en arrière des lèvres, vers la gorge) et sens de sortie (de la gorge vers les lèvres)
local function PointBouche(s)
    local b, g = Attache(s, "bouche"), Attache(s, "gorge")
    if not b then return s:GetPos() + Z * Hs(s) * 0.8, s:GetForward() end
    g = g or (b - s:GetForward() * 10)
    local d = b - g
    d:Normalize()
    return b * 0.7 + g * 0.3, d
end

function G.Bouche(a)
    local s = a.gedo
    if not IsValid(s) then return end
    return PointBouche(s)
end

-- V4 (02/12, Toshi : « il y a juste UNE SEULE chaîne qui le chope par la gorge et rien d'autre ») : des chaînes préparées par le
-- scellement, on ne garde que celle du COU (ancre « cou » de l'analyse du bijū) : de la bouche de la statue à sa gorge, quelques tours
-- serrés autour du cou, plus épaisse (seule, elle doit se lire de loin), tendue droite (pas d'écart de côté).
function G.PreparerChaines(a)
    local s = a.gedo
    if not IsValid(s) then return end
    local M = PointBouche(s)
    local garde
    for _, ch in ipairs(a.ch or {}) do if ch.an and ch.an.quoi == "cou" then garde = ch break end end
    garde = garde or (a.ch or {})[1]
    if not garde then return end
    for _, ch in ipairs(a.ch) do
        if ch ~= garde then
            for _, cs in pairs(ch.mdl or {}) do if IsValid(cs) then cs:Remove() end end
            if IsValid(ch.pointe) then ch.pointe:Remove() end
        end
    end
    a.ch = { garde }
    local ch = garde
    ch.type = "gedo"
    ch.E = nil
    ch.unBout = true
    ch.iG = 1
    ch.S = M
    ch.td = T.chaines
    ch.vol = T.vol * 1.10
    ch.w = (ch.w or (a.G and a.G.w) or 8) * 1.35
    ch.tours = 2.5
    ch.span = ch.tours * ch.w * 1.9
    ch.p = Vector(0, 0, 0)
    print(string.format("[fuinjutsu] Gedō Mazō V4 : UNE chaîne de chakra violet, de la bouche à la gorge (ancre %s)", ch.an and ch.an.quoi or "?"))
end

function G.SourceChaine(a, ch)
    local s = a.gedo
    if not IsValid(s) then return end
    local M, d = PointBouche(s)
    local r = Hs(s) * 0.010                                      -- écart dans la bouche (le faisceau sort d'un même trou)
    local u = d:Cross(Z)
    if u:LengthSqr() < 1e-4 then u = Vector(1, 0, 0) end
    u:Normalize()
    local v = u:Cross(d)
    local an = (ch.iG or 1) * 2.399
    return M + (u * cos(an) + v * sin(an)) * r
end

-- ------------------------------------------------------------------ V4 : le JEU DE PUISSANCE (debout, au sol)
-- (Toshi : « t'as pas besoin de le mettre allongé, il peut rester debout ... il faut que ça le tire, qu'on voie ce jeu de puissance »)
-- Le bijū reste DEBOUT au sol (jamais couché, jamais écrasé, jamais soulevé). La chaîne de la gorge le tire vers la statue par
-- À-COUPS (la statue tire, sa tête recule) ; il s'arc-boute, tire la tête en arrière, ses pattes glissent et labourent le sol.
-- Pendant le clash, sa place suit F.Clash (avant av : la barre du clash) : il gagne du terrain quand il tient, en perd quand le lanceur
-- l'emporte. G.Glisse (position), G.PoseDebout (pose), G.TireStatue (à-coups de la statue), sillons et poussière.
local TM = G.TM
local function Imp(u) if u < 0 then return 0 end if u < 0.12 then return u / 0.12 end return exp(-(u - 0.12) * 5) end
-- à-coups de la statue avant le clash : la chaîne se tend d'un coup, puis elle tire toutes les 1,5 s
local function Coups() return { T.tension, T.tension + 1.5, T.tension + 3.0, T.tension + 4.5 } end
local function Dmax(a)
    local s = a.gedo
    if not (IsValid(s) and IsValid(a.biju)) then return 0, Vector(1, 0, 0) end
    local Sp = s:GetNWVector("ArkGedoBase", s:GetPos())
    local d = Sp - a.biju:GetNetworkOrigin()
    d.z = 0
    local L_ = d:Length()
    d:Normalize()
    return L_ * 0.34, d
end
-- part du terrain perdu (0 = sa place, 1 = Dmax vers la statue), impulsion d'à-coup, résistance, cabré
local function Puissance(a, t)
    local x, imp = 0, 0
    for _, tc in ipairs(Coups()) do
        local premier = tc == T.tension
        x = x + (premier and 0.13 or 0.055) * Lisse(L(tc, tc + 0.14, t)) - (premier and 0.05 or 0.032) * Lisse(L(tc + 0.20, tc + 0.85, t))
        imp = max(imp, Imp(t - tc) * (premier and 1 or 0.7))
    end
    local res, cab = 0, 0
    if F.Clash and t >= F.SALVES[1].deb - 0.2 then
        local av, _, tens, r, _, p, c = F.Clash(t, a)
        res, cab = r or 0, c or 0
        local dans = 0
        for _, sv in ipairs(F.SALVES) do if t >= sv.deb and t < sv.fin then dans = 1 end end
        x = x + 0.52 * (av or 0) + 0.06 * ((p or 0.5) - 0.5) * 2 * dans
        for _, sv in ipairs(F.SALVES) do imp = max(imp, 0.6 * Imp(t - sv.deb)) end      -- la statue tire à chaque salve
    end
    if t >= T.soumis then x = x + 0.16 * Lisse(L(T.soumis, TM.avale, t)) end          -- aspiré : ses pattes glissent encore vers elle
    return Clamp(x, 0, 1), imp, res, cab
end
G.Puissance = Puissance

function G.Glisse(ent, a, t, org)
    local D, d = Dmax(a)
    local x = Puissance(a, t)
    if a.lib then                                                     -- libéré : il s'arrache en arrière et recule
        local tl = t - a.lib.t
        a.gx0 = a.gx0 or (a.gxL or x)
        x = a.gx0 * (1 - Lisse(L(0.0, 0.55, tl))) - 0.10 * Lisse(L(0.05, 0.6, tl)) * (1 - 0.4 * Lisse(L(1.5, 3.0, tl)))
    else
        a.gxL = x
    end
    a.gx = x
    a.gD, a.gd = D, d
    return org + d * (x * D)
end
function G.PoseDebout(Gb, t, a, th, ea, rug)
    if a.lib then                                                     -- libéré : il s'arrache en arrière, puis le cri (debout)
        local TL = F.TL
        local tl = t - a.lib.t
        local thL, _, rugL = F.PoseLib(Gb, t, a)
        if tl < TL.debout then
            return -14 * Lisse(L(0, 0.12, tl)) * (1 - Lisse(L(TL.eclate + 0.1, TL.debout, tl))), 0, max(rugL or 0, 0.6)
        end
        return thL, 0, rugL
    end
    if t < (T.resiste or T.tension) then return 0, 0, 0 end
    local x, imp, res, cab = Puissance(a, t)
    local tenu = Lisse(L(T.resiste or T.tension, T.tension, t))
    local lean = (6 + 9 * res + 12 * cab) * tenu
    if t >= T.soumis then lean = lean * (1 - Lisse(L(T.soumis, TM.aspire + 1.5, t))) - 10 * Lisse(L(TM.aspire, TM.aspire + 2.5, t)) end   -- aspiré : il penche vers elle
    local r = max(0.35 * tenu + 0.4 * res, cab, (t >= TM.aspire and t < TM.avale) and 0.7 or 0)
    return -lean + 7 * imp + 1.2 * sin(t * 11) * tenu, 0, r
end
-- à-coup de la statue (0..1) : sa tête et son buste reculent quand elle tire (entities/ark_fuinjutsu_gedo.lua)
function G.TireStatue(s)
    if G.EstRecr(s) then return G.ReculRecr and G.ReculRecr(s) or 0 end     -- 02/12 : recul quand elle crache le bijū
    for _, a in pairs(F.ACT or {}) do
        if a.gedo == s and not a.lib then
            local t = CurTime() - a.t0
            local _, imp = Puissance(a, t)
            local asp = (t >= TM.aspire and t < TM.avale) and (0.25 + 0.1 * sin(t * 9)) or 0
            return max(imp, asp)
        end
    end
    return 0
end

-- sillons : ses pattes labourent le sol (deux traînées sombres de sa place de départ jusqu'à sa place) ; poussière quand il glisse
-- ARK_KIRI_RENDU (06/12 nuit) : la passe de la salle du ciel de Kiri (ark_cycle_map.lua) ; rien a y dessiner
hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsuGedo_Sillons", function(depth, sky)
    if sky or depth or ARK_KIRI_RENDU then return end
    for biju, a in pairs(F.ACT or {}) do
        if a.gedo and IsValid(biju) and a.G and a.gD and (a.gx or 0) > 0.01 then
            local o = biju:GetNetworkOrigin()
            local d = a.gd
            local cote = d:Cross(Z)
            local larg = a.G.H * 0.22
            local l = (a.gx or 0) * a.gD
            render.SetColorMaterial()
            for _, sg in ipairs({ -1, 1 }) do
                local p0 = o + cote * (larg * sg) + Z * 1.5
                local p1 = p0 + d * l
                local e_ = cote * (a.G.H * 0.03)
                render.DrawQuad(p0 - e_, p1 - e_, p1 + e_, p0 + e_, Color(48, 38, 26, 150))
                render.DrawQuad(p0 + e_, p1 + e_, p1 - e_, p0 - e_, Color(48, 38, 26, 150))   -- les deux faces
            end
        end
    end
end)
local emP
hook.Add("Think", "ArkFuinjutsuGedo_Poussiere", function()
    local now = CurTime()
    for biju, a in pairs(F.ACT or {}) do
        if a.gedo and IsValid(biju) and a.G and a.gD then
            local x = a.gx or 0
            local v = (x - (a.gxPrec or x)) / max(FrameTime(), 0.001)
            a.gxPrec = x
            local lib = a.lib and (now - a.t0 - a.lib.t)
            local fort = math.abs(v) * 6 + ((lib and lib > F.TL.eclate and lib < F.TL.eclate + 0.25) and 3 or 0)
            if fort > 0.15 and (a.nPou or 0) < now then
                a.nPou = now + 0.03
                emP = emP or ParticleEmitter(biju:GetPos(), false)
                local o = biju:GetNetworkOrigin() + a.gd * (x * a.gD)
                local cote = a.gd:Cross(Z)
                for i = 1, math.min(6, math.ceil(fort * 2)) do
                    local p = emP:Add("particle/particle_smokegrenade", o + cote * (a.G.H * math.Rand(-0.35, 0.35)) + a.gd * (a.G.H * math.Rand(-0.2, 0.35)) + Z * 8)
                    if p then
                        p:SetVelocity(-a.gd * math.Rand(20, 90) + VectorRand() * 40 + Z * math.Rand(30, 110))
                        p:SetDieTime(math.Rand(1.0, 1.8))
                        p:SetStartAlpha(150) p:SetEndAlpha(0)
                        p:SetStartSize(a.G.H * 0.05) p:SetEndSize(a.G.H * math.Rand(0.16, 0.28))
                        p:SetColor(150, 132, 110)
                        p:SetAirResistance(60)
                        p:SetRoll(math.Rand(0, 6)) p:SetRollDelta(math.Rand(-0.5, 0.5))
                    end
                end
            end
        end
    end
end)

-- ------------------------------------------------------------------ V4 : aspiré LENTEMENT, DEBOUT, la gorge d'abord
-- (Toshi : « je veux pas que tu le soulèves : il est par terre et tu l'aspires petit à petit ... pas aussi rapide ») : le bijū reste
-- debout à sa place ; son corps est tiré par MORCEAUX vers la bouche : un front part de sa GORGE (là où la chaîne le tient) et avance
-- jusqu'aux queues en 6,5 s ; devant le front le corps s'étire vers la bouche ; passé le front, chaque os file en arc jusqu'à la bouche
-- puis la gorge de la statue, étiré le long de son trajet puis réduit (échelle jamais sous 0,05 : piège de l'échelle 0).
-- Tout se fait os par os dans BuildBonePositions sur la pose de l'hôte, sans nom d'os ni code propre à un bijū.
local function Bez(p0, c, p1, u) local v = 1 - u return p0 * (v * v) + c * (2 * v * u) + p1 * (u * u) end
-- ------------------------------------------------------------------ 02/12 TRAITS NOIRS du bijū étiré (aspirer et recracher)
-- Toshi : « pourquoi y a des traits noirs ? » ; « c'est pareil quand tu scelles le bijū et que tu le manges » (accord pour l'aspiration).
-- Cause (banc gedo_t1, gros plans figés) : le CONTOUR TOON du modèle (coque inversée sombre, matière « ..._contour », trait d'épaisseur
-- fixe dans le maillage) s'écrase avec le corps quand les os sont étirés / écrasés : coque et peau presque confondues, la coque passe
-- devant -> bandes noires ; plus la peau étirée qui s'assombrit (normales réduites par l'écrasement : éclairage presque nul).
-- Correctif : le corps est dessiné en passes : (1) corps SANS contour, (2) contour seulement, os ÉTIRÉS rentrés sous la peau (le
-- contour est coupé sur les parties étirées, il revient os par os dès qu'une partie a repris sa forme), (3) voile de chakra violet
-- (additif) sur les parties étirées seulement (os non étirés rentrés sous la peau) : plus de zones noires. Rien d'autre ne change.
-- G.OPT_ETIRE (banc) : contour = "pousse" (t14, défaut) | "coupe" (t1-t13c) | "normal" (avant : V5 / V1) | "cache" ; voile = true / false ;
-- plein = éclairage plein ; pd = recul de la coque (pousse)
-- (t1-t13c : défaut { contour = "coupe", voile = true } ; t14 : défaut G.OPT_DEFAUT « pousse », plus bas)
G.ORDRE = "v5"      -- t11 : passes dans l'ordre des matières de la V5 (voir G.DessinerPasses) ; banc : G.OPT_ETIRE.ordre = "melange" = t1-t10
G.CACHER = "idx"    -- t13 : render.MaterialOverrideByIndex (2e relecteur : films t7-t12 « sub » : contour gris et fin + traînées
                    -- claires DÈS le début de l'aspiration, rien d'étiré ; films V5 et correctif identiques au pixel juste avant :
                    -- SetSubMaterial laisse une trace sur l'entité, même remis à "" ; les rendus « même image » en souffraient tous)
G.SEUIL_ETIRE = "v" -- t11 : partie « étirée » (contour coupé, voile) quand elle file vers la bouche ; "pre" = t1-t10 (pré-étirement > 0,7)
G.SEUIL_V = 0.15          -- t13c RECRACHER (t13b : 0,30 et 0,45 : coins noirs) ; t12 : étirée au-delà de 15 % du trajet (t1-t11 : dès qu'elle bouge ; 30 % : bandes noires à 8,5 s)
G.SEUIL_CARREFOUR = 0.15  -- t13c ; t13 RECRACHER : comme les autres os (t12 : 50 % : la tête, os carrefour, retrouvait son contour encore
                          -- très étirée -> bande noire sous la tête, film 10,56-10,85 s)
G.SEUIL_V_ASP = 0.30      -- t12 ASPIRER : 30 % (t11 : 2 %, et 15 % enlevaient encore le contour de la tête et des queues à leur forme)
G.SEUIL_CARREFOUR_ASP = 0.6
G.COURONNE = true         -- t13c RECRACHER : AVEC couronne (t13b sans : coins noirs aux jonctions, 7,3 et 8,6 s) ; t13b : sans couronne (t4 : couronne de voisins coupés contre un croissant noir, du temps des
                          -- sous-matières ; t13a : elle coupait le contour de queues entières à leur forme)
G.COURONNE_ASP = "sauf"   -- t13c ASPIRER : couronne SAUF autour des os carrefours (avec : une queue entière perdait son contour à aspire+2,3 ; sans : bandes noires à +3,6 et +5,0)
-- 03/12 nuit, t14 « POUSSE » (3e relecteur, FAIL sur t13c : couper / écraser la coque laisse des coins et des croissants noirs aux
-- jonctions, et tout seuil les échange contre du contour manquant) : AUTRE MÉTHODE. Cause vue aux gros plans : là où le corps est
-- écrasé (flux), la peau et la coque inversée du contour sont presque CONFONDUES (tube aplati : la face du dessus de la peau et la face
-- du dessous de la coque, retournée, regardent toutes les deux la caméra au même endroit) -> la coque gagne par endroits = traits noirs.
-- Au lieu de couper la coque : on la REPOUSSE EN PROFONDEUR, os par os, le long du rayon de la caméra (même place à l'écran), d'autant
-- plus que la partie est déformée (rampe douce, aucun seuil) : la peau passe toujours devant ; la coque reste visible là où il n'y a
-- pas de peau devant elle (le trait de silhouette). Les parties à leur forme ne sont pas poussées : rendu de la V5 / V1 à l'identique
-- (mêmes matières, même ordre : corps, contour, bave). Pas de gabarit, pas de voile ajouté (la V5 n'en a pas ; le recracher garde le
-- voile de sa V1, la coque du voile poussée de même).
G.OPT_DEFAUT = { contour = "pousse", voile = false, plein = false }
G.OPT_ETIRE = table.Copy(G.OPT_DEFAUT)
G.POUSSE_D = 0.025        -- recul de la coque (x hauteur du bijū ; Saiken x4 : 885 u -> 22 u) quand la partie est déformée à fond
G.POUSSE_V_ASP = 0.35     -- ASPIRER : rampe du recul sur l'avancée v (0 = à sa forme -> 1 = avalée) : à fond dès v = 0,35 (t14a-f : 0 -> 0,12)
G.POUSSE_W_RECR = 0.55    -- RECRACHER : rampe sur w = 1 - v (1 = dans la gorge, 0 = reformée) : à fond au-dessus de 0,55 (t14a-f : 0 -> 0,30)
local POUSSE_OEIL                                                -- œil de la vue en cours (posé par G.DessinerPasses)
local function PousseK(x, rampe, debut)                          -- 0..1 : force du recul d'une partie (x = déformation)
    debut = debut or 0                                           -- t14h : la rampe peut commencer plus tard (debut)
    if x <= debut then return 0 end
    local k = Clamp((x - debut) / max(rampe - debut, 1e-3), 0, 1)
    return k * k * (3 - 2 * k)
end
-- t14h (relecteur sur t14f + banc t14g) : les traits DESSINÉS du bijū (rayures de la bouche, paupière) sont des creux de la peau où la
-- coque affleure : le moindre recul les cache. Ils pâlissaient quand la tête commençait à peine à s'étirer (aspirer, v petit) ou
-- finissait de se reformer (recracher, w petit, et les anneaux de voisins la reculaient encore une fois reformée). « Voisins »
-- (t14g) ne les sauve pas (os voisins de la tête, les yeux, encore en vol : 76 % des noirs du museau). -> la rampe COMMENCE plus
-- tard (une partie à peine déformée n'est pas reculée) ; recracher : anneau de voisins seulement autour des os vraiment déformés.
G.POUSSE_V0_ASP = 0.12    -- ASPIRER : recul nul tant que v < 0,12, à fond à G.POUSSE_V_ASP (t14h diag : 0,08 -> 0,25 pâlissait encore la paupière)
G.POUSSE_W0_RECR = 0.25   -- RECRACHER : recul nul tant que w < 0,25, à fond à G.POUSSE_W_RECR (t14i : 0,35 -> 0,65 laissait un coin noir à 11,04 s)
G.POUSSE_D_RECR_PROPRE = 0.015   -- RECRACHER t14j : recul PROPRE d'un os (petit) ; l'anneau à travers une arête déchirée garde G.POUSSE_D_RECR
G.POUSSE_D_RECR = 0.05    -- RECRACHER : recul de la coque (t14c : 2,5 % laissait un coin noir à la jonction sous le flux, film 10,0-10,3 s, 570 px)
-- t14b (gros plans même image, œil exact) : les grandes bandes noires du recracher sont des morceaux du flux RETOURNÉS par la
-- déformation (vus de l'intérieur : la peau, faces arrière, n'est pas dessinée, la coque si) : reculer la coque ne suffit pas (2,5 % :
-- bandes réduites ; 10 % : nouveaux noirs) ; la peau dessinée aussi « recto-verso » les fait disparaître (P2rv : 310 758 -> 17 456 pixels
-- noirs au gros plan 8,1 s). Les parties à leur forme : faces arrière cachées par les faces avant, rien ne change.
G.RV_RECR = true          -- RECRACHER : peau aussi dessinée « recto-verso » (faces arrière) pendant la déformation
G.POUSSE_VOISINS_RECR = 1 -- RECRACHER : le recul s'étend à 1 anneau d'os voisins (x 0,8) : jonctions flux / partie reformée (t14e-f : 2)
-- t14b : reculer l'os d'une TRANSLATION amincissait le contour des parties presque reformées dans les plans proches (perspective :
-- la coque glisse vers le centre de l'os) -> HOMOTHÉTIE DE CENTRE L'ŒIL : chaque point recule le long de SON rayon, la coque garde
-- exactement sa place à l'écran, seule sa profondeur change. Banc : G.OPT_ETIRE.pt = "trans" (t14a) | "homo" (défaut)
local function Pousser(mt, k, H, pdDefaut)                       -- recule l'os en profondeur (même place à l'écran)
    if k <= 0 or not POUSSE_OEIL then return end
    local q = mt:GetTranslation()
    local d = q - POUSSE_OEIL
    local l = d:Length()
    if l < 1 then return end
    local pd = G.OPT_ETIRE.pd or pdDefaut or G.POUSSE_D
    if G.OPT_ETIRE.pt == "trans" then
        mt:SetTranslation(q + d * (k * pd * H / l))
        return
    end
    local s = 1 + k * pd * H / l                                 -- P -> œil + s (P - œil)
    for row = 1, 3 do
        for col = 1, 3 do mt:SetField(row, col, mt:GetField(row, col) * s) end
    end
    mt:SetTranslation(POUSSE_OEIL + d * s)
end
local VIDE = "ark_fuinjutsu/vide"
local CONTOUR_MOTIFS = { "contour", "outline", "lineart", "_line", "silhouette" }
local function IdxContour(ent)
    local mdl = ent:GetModel()
    if ent.arkContourMdl == mdl and ent.arkContour then return ent.arkContour end
    local t = {}
    for i, mt in ipairs(ent:GetMaterials() or {}) do
        local n = string.lower(mt)
        for _, mo in ipairs(CONTOUR_MOTIFS) do if string.find(n, mo, 1, true) then t[#t + 1] = i - 1 break end end
    end
    ent.arkContour, ent.arkContourMdl = t, mdl
    if not ent.arkContourDit then
        ent.arkContourDit = true
        print(string.format("[fuinjutsu] gedo : contour toon de %s : %d matière(s) %s", tostring(mdl), #t, table.concat(t, ",")))
    end
    return t
end
G.IdxContour = IdxContour
-- bancs gedo_t1 / t2 : os étirés réduits à rien SUR PLACE (t1) : la coque tirait de longs triangles noirs entre les os ; rentrés de
-- moitié (t2) : la coque du flux, nappe presque plate, repasse devant la peau (pire). t3 : dans la passe du contour, chaque os étiré
-- est réduit à rien SUR L'OS À SA FORME LE PLUS PROCHE (graphe parent / enfants) : la coque des parties étirées se replie dans une
-- partie à sa forme, rien n'est tiré à travers le flux ; et un GABARIT (stencil) : la coque n'est dessinée que hors du corps (le
-- trait de silhouette), jamais par-dessus la peau. Voile : os à leur forme rentrés de moitié (sous la peau, cachés par elle).
local function Ecraser(mt, k)
    k = k or 0.5
    for col = 1, 3 do
        mt:SetField(1, col, mt:GetField(1, col) * k)
        mt:SetField(2, col, mt:GetField(2, col) * k)
        mt:SetField(3, col, mt:GetField(3, col) * k)
    end
end
-- t10 (reprise) : gabarit = os à leur forme réduits à rien SUR PLACE (sous la peau), passe dessinée SANS écrire la profondeur : seuls
-- les pixels où une partie étirée se voit sont marqués. (t8-t9 « au loin » : les sommets mixtes étaient tirés jusque sous le sol, de
-- longues nappes.) Le contour plus fin au début de l'aspiration venait du VOILE (t7 : os à leur forme rentrés de moitié, ils
-- ressortaient par endroits : traînées claires sur les queues et contour éclairci) -> le voile est limité au gabarit (stencil).
local function Rien(mt) Ecraser(mt, 0.001) end
-- passe du contour : os étirés (etire[i]) réduits à rien sur l'os à sa forme le plus proche (parcours en largeur du graphe des os)
local function Adj(e, nb)
    local adj = e.arkAdjOs
    if not adj or e.arkAdjNb ~= nb then
        adj = {}
        for i = 0, nb - 1 do
            local p = e:GetBoneParent(i)
            if p and p >= 0 then
                adj[i] = adj[i] or {} adj[p] = adj[p] or {}
                adj[i][#adj[i] + 1] = p
                adj[p][#adj[p] + 1] = i
            end
        end
        e.arkAdjOs, e.arkAdjNb = adj, nb
    end
    return adj
end
-- t12 (relecteur : contour enlevé trop tôt sur des parties encore à leur forme, aspirer 26,6-27,5 s et recracher presque reformé) :
-- une partie compte comme ÉTIRÉE (contour coupé, gabarit, voile) seulement quand elle est vraiment déformée : seuil (G.SEUIL_V,
-- 0-1 du trajet) ; un os « carrefour » (3 voisins ou plus : racine, bassin, épaules, il porte une grande partie du corps) seulement
-- au-delà de G.SEUIL_CARREFOUR ; couronne de voisins optionnelle (G.COURONNE). Banc : G.OPT_ETIRE.sv / .sc / .couronne.
local function Reglage(cle, defaut)
    local v = G.OPT_ETIRE[cle]
    if v == nil then v = defaut end
    return v
end
local function EstEtire(e, nb, i, x, asp)                        -- x : avancement de la déformation (0 = à sa forme, 1 = au plus fort)
    if x <= Reglage("sv", asp and G.SEUIL_V_ASP or G.SEUIL_V) then return false end
    local adj = Adj(e, nb)
    if #(adj[i] or {}) >= 3 and x <= Reglage("sc", asp and G.SEUIL_CARREFOUR_ASP or G.SEUIL_CARREFOUR) then return false end
    return true
end
local function ContourCoupe(e, nb, etire, asp)
    local adj = Adj(e, nb)
    -- t4 : la coque est coupée aussi sur les os VOISINS d'un os étiré (une couronne) : plus de coque balayée à la jonction (croissant
    -- noir sous une queue repliée au banc t3)
    -- t7 : pas les os « carrefours » (3 voisins ou plus : racine, bassin, épaules) : la racine coupée enlevait le contour de tout le
    -- corps et des queues dès le début de l'aspiration (t4-t6)
    local cd = G.COURONNE
    if asp then cd = G.COURONNE_ASP end
    local couronne = Reglage("couronne", cd)
    local coupe = {}
    for i = 0, nb - 1 do
        if etire[i] then
            coupe[i] = true
            -- t13c : couronne = "sauf" : pas de couronne autour d'un os carrefour (racine : elle coupait des queues entières à leur forme)
            if couronne and (couronne ~= "sauf" or #(adj[i] or {}) < 3) then
                for _, j in ipairs(adj[i] or {}) do if #(adj[j] or {}) < 3 then coupe[j] = true end end
            end
        end
    end
    etire = coupe
    local cible, file = {}, {}
    for i = 0, nb - 1 do if not etire[i] then cible[i] = i file[#file + 1] = i end end
    local k = 1
    while k <= #file do
        local i = file[k]
        k = k + 1
        for _, j in ipairs(adj[i] or {}) do
            if cible[j] == nil then cible[j] = cible[i] file[#file + 1] = j end
        end
    end
    local pos = {}
    for i = 0, nb - 1 do
        if etire[i] then
            local c = cible[i]
            if c and pos[c] == nil then
                local mc = e:GetBoneMatrix(c)
                pos[c] = mc and mc:GetTranslation() or false
            end
            local mt = e:GetBoneMatrix(i)
            if mt then
                Ecraser(mt, 0.001)
                if c and pos[c] then mt:SetTranslation(pos[c]) end
                e:SetBoneMatrix(i, mt)
            end
        end
    end
end
local MAT_ETIRE
local function VoileEtire()
    if MAT_ETIRE == nil then
        MAT_ETIRE = CreateMaterial("ark_fj_gedo_voile_etire", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc",
            ["$additive"] = "1", ["$model"] = "1", ["$nocull"] = "1" }) or false
    end
    return MAT_ETIRE
end
-- t11 (banc t10a : traînées claires sur les queues et contour plus fin dès le début de l'aspiration, AVANT toute partie étirée,
-- donc ni le gabarit ni le voile) : façon de cacher une matière pendant une passe, réglable au banc (G.OPT_ETIRE.cacher) :
-- "sub" = SetSubMaterial + VIDE translucide (t1-t10) | "subop" = SetSubMaterial + matière OPAQUE sans dessin | "idx" =
-- render.MaterialOverrideByIndex + matière opaque sans dessin (aucune sous-matière de l'entité modifiée)
local RIEN = "ark_fj_gedo_rien"
local MAT_RIEN
local MATS = {}
local function MatNom(nom)
    if nom == "!" .. RIEN and MAT_RIEN == nil then
        MAT_RIEN = CreateMaterial(RIEN, "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$no_draw"] = "1" }) or false
    end
    local m = MATS[nom]
    if m == nil then m = Material(nom) MATS[nom] = m end
    return m
end
-- t14 « pousse » : (1) les matières AVANT le contour (le corps), (2) le contour seul, os déformés reculés le long du rayon de la
-- caméra (passe "contour" du déformeur : Pousser), (3) les matières APRÈS le contour (la bave) : le même ordre que le DrawModel unique
-- de la V5 / V1. Matières cachées par render.MaterialOverrideByIndex (jamais SetSubMaterial : trace sur l'entité). mat (facultatif) :
-- matière mise à la place de toutes (voile du recracher V1) : alors 2 passes, peau (os normaux) puis coque (os reculés).
-- recr = mode recracher (réglages G.POUSSE_D_RECR / G.RV_RECR). Banc : G.OPT_ETIRE.rv (peau recto-verso : les faces arrière de la peau
-- aussi, pour une partie retournée par la déformation, vue « de l'intérieur ») ; G.OPT_ETIRE.sanscoque (sans la coque : diagnostic)
function G.DessinerPousse(ent, flags, setPasse, mat, recr)
    local O = G.OPT_ETIRE
    local rv = O.rv
    if rv == nil then rv = recr and G.RV_RECR or false end
    local ic = IdxContour(ent)
    local nm = #(ent:GetMaterials() or {})
    local mm = mat and MatNom(mat) or nil
    POUSSE_OEIL = G.OEIL_FORCE or EyePos()                       -- (banc : rendus RenderView, l'œil de la vue est donné)
    local estC, cmax = {}, -1
    for _, i in ipairs(ic) do estC[i] = true if i > cmax then cmax = i end end
    local rien = MatNom("!" .. RIEN)
    local function Passe(p, garder)                              -- garder(i) : la matière i est dessinée dans cette passe
        local n = 0
        for i = 0, nm - 1 do
            if garder(i) then
                n = n + 1
                render.MaterialOverrideByIndex(i, mm)
            else
                render.MaterialOverrideByIndex(i, rien)
            end
        end
        if n > 0 then
            setPasse(p == "corps_rv" and "corps" or p)
            ent:InvalidateBoneCache()
            if p == "corps_rv" then render.CullMode(MATERIAL_CULLMODE_CW or 1) end      -- faces arrière seulement
            ent:DrawModel(flags)
            if p == "corps_rv" then render.CullMode(MATERIAL_CULLMODE_CCW or 0) end
        end
    end
    local coque = not O.sanscoque
    if cmax < 0 then                                             -- pas de contour toon : un seul dessin, comme avant
        Passe("corps", function() return true end)
    elseif mm then                                               -- voile : peau entière, puis la coque reculée
        Passe("corps", function(i) return not estC[i] end)
        if rv then Passe("corps_rv", function(i) return not estC[i] end) end
        if coque then Passe("contour", function(i) return estC[i] end) end
    else
        Passe("corps", function(i) return i < cmax and not estC[i] end)
        if rv then Passe("corps_rv", function(i) return i < cmax and not estC[i] end) end
        if coque then Passe("contour", function(i) return estC[i] end) end
        Passe("apres", function(i) return i > cmax and not estC[i] end)
    end
    for i = 0, nm - 1 do render.MaterialOverrideByIndex(i, nil) end
    POUSSE_OEIL = nil
    setPasse("corps")                                            -- os en cache = corps déformé (collier, volutes, regard)
    ent:InvalidateBoneCache()
    ent:SetupBones()
    setPasse(nil)
end
-- passes du corps déformé ; setPasse(p) donne la passe au déformeur ; kv = force du voile ; base = modulation de couleur en cours
function G.DessinerPasses(ent, flags, setPasse, kv, base, recr)
    local O = G.OPT_ETIRE
    if O.contour == "normal" and not O.voile and not O.plein then              -- comme avant (V5 / V1)
        setPasse(nil)
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
        return
    end
    if O.contour == "pousse" then                                -- t14 : coque repoussée en profondeur (voir G.OPT_DEFAUT)
        G.DessinerPousse(ent, flags, setPasse, nil, recr)
        return
    end
    local ic = IdxContour(ent)
    local nm = #(ent:GetMaterials() or {})
    local avant, estC = {}, {}
    for i = 0, nm - 1 do avant[i] = ent:GetSubMaterial(i) or "" end
    for _, i in ipairs(ic) do estC[i] = true end
    local mode = O.cacher or G.CACHER or "sub"
    local vide = mode == "sub" and VIDE or ("!" .. RIEN)
    local function Mettre(i, nom)                                -- nom = avant[i] : la matière d'origine
        if mode == "idx" then
            render.MaterialOverrideByIndex(i, nom ~= avant[i] and MatNom(nom) or nil)
        else
            if nom ~= avant[i] and mode == "subop" then MatNom(nom) end
            ent:SetSubMaterial(i, nom)
        end
    end
    local function Sub(fn) for i = 0, nm - 1 do Mettre(i, fn(i)) end end
    local gab = O.contour == "coupe" and #ic > 0
    -- t11 : ORDRE DE LA V5. Le modèle dessine ses maillages dans l'ordre des matières (Saiken : body_1, body_2, eff, CONTOUR,
    -- bave_b, bave_c) ; en un seul DrawModel, les matières APRÈS le contour sont dessinées après lui. Les passes dessinaient tout le
    -- corps avant le contour : à profondeur égale ce n'est plus le même qui gagne (banc t10a : traînées claires, contour plus fin,
    -- fins traits dans les queues, dès le début, sans rien d'étiré). ordre "v5" : corps (matières avant le contour), contour,
    -- puis les matières après le contour.
    local apres, nApres = {}, 0
    if gab and (O.ordre or G.ORDRE) == "v5" then
        local cmax = -1
        for i in pairs(estC) do if i > cmax then cmax = i end end
        for i = cmax + 1, nm - 1 do if not estC[i] then apres[i] = true nApres = nApres + 1 end end
    end
    if O.contour ~= "normal" then for i in pairs(estC) do Mettre(i, vide) end end
    for i in pairs(apres) do Mettre(i, vide) end
    if O.plein then render.SetLightingMode(1) end
    ent.arkNbEtire = 0
    setPasse("corps")                                            -- (1) le corps, sans contour
    ent:InvalidateBoneCache()
    ent:DrawModel(flags)
    if O.plein then render.SetLightingMode(0) end
    local mv = O.voile and VoileEtire()
    local etire = (ent.arkNbEtire or 0) > 0
    local masque = etire and (gab or (mv and kv > 0.01))
    if masque then
        -- gabarit (t4) : seules les parties ÉTIRÉES marquent leurs pixels (même maillage redessiné sans couleur, os à
        -- leur forme réduits à rien sur place) : les traits intérieurs des parties à leur forme restent comme avant (t3 : tout le corps
        -- marquait, les traits entre la queue et le corps disparaissaient) ; t10 : sans écrire la profondeur
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(77)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.OverrideColorWriteEnable(true, false)             -- (t4-t5 : os à leur forme RENTRÉS de moitié : tout l'intérieur du
        render.OverrideDepthEnable(true, false)                  -- corps était marqué, traits intérieurs perdus) -> t6 : réduits à rien
        setPasse("masque")
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
        render.OverrideDepthEnable(false, false)
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilEnable(false)
    end
    if gab then                                                  -- (2) le contour des parties à leur forme, jamais sur le flux étiré
        if masque then
            render.SetStencilEnable(true)
            render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
            render.SetStencilPassOperation(STENCIL_KEEP)
        end
        Sub(function(i) return estC[i] and avant[i] or vide end)
        setPasse("contour")
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
        render.SetStencilEnable(false)
    end
    if nApres > 0 then                                           -- (2b) ordre V5 : les matières d'après le contour (bave)
        Sub(function(i) return apres[i] and avant[i] or vide end)
        setPasse("apres")
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
    end
    if masque and mv and kv > 0.01 then                          -- (3) voile de chakra violet sur les parties étirées SEULES (t10 : là
        render.SetStencilEnable(true)                            -- où le gabarit est marqué ; le reste du corps n'est pas touché)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        Sub(function(i) return (estC[i] or avant[i] == VIDE) and vide or "!ark_fj_gedo_voile_etire" end)
        render.SetColorModulation(0.55 * kv, 0.26 * kv, 1.0 * kv)
        setPasse("voile")
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
        render.SetColorModulation(base[1], base[2], base[3])
        render.SetStencilEnable(false)
    end
    Sub(function(i) return avant[i] end)
    -- t1 : les autres dessins (collier de la chaîne, volutes, regard, gueule) lisent les matrices d'os EN CACHE : la dernière passe
    -- (os rentrés) faisait disparaître le collier -> on refait les os du corps déformé, comme avant les passes
    setPasse("corps")
    ent:InvalidateBoneCache()
    ent:SetupBones()
    setPasse(nil)
end
-- même dessin, toutes les matières (sauf contour et matières cachées) remplacées par mat (voile global du recracher)
function G.DessinerSansContour(ent, flags, mat)
    local ic = IdxContour(ent)
    local nm = #(ent:GetMaterials() or {})
    local avant, estC = {}, {}
    for i = 0, nm - 1 do avant[i] = ent:GetSubMaterial(i) or "" end
    for _, i in ipairs(ic) do estC[i] = true end
    if (G.OPT_ETIRE.cacher or G.CACHER) == "idx" then              -- t13 : sans toucher aux sous-matières de l'entité
        for i = 0, nm - 1 do render.MaterialOverrideByIndex(i, MatNom((estC[i] or avant[i] == VIDE) and ("!" .. RIEN) or mat)) end
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
        for i = 0, nm - 1 do render.MaterialOverrideByIndex(i, nil) end
        return
    end
    for i = 0, nm - 1 do ent:SetSubMaterial(i, (estC[i] or avant[i] == VIDE) and VIDE or mat) end
    ent:InvalidateBoneCache()
    ent:DrawModel(flags)
    for i = 0, nm - 1 do ent:SetSubMaterial(i, avant[i]) end
end

-- t14g « VOISINS » (relecteur sur t14f : traits noirs partis, MAIS les traits dessinés du visage pâlissent : rayures de la bouche
-- du recracher 10,55-11,22 s, paupière et rayures de la tête de l'aspirer 28,5-28,75 s ; ce sont des creux de la peau où la coque
-- affleure, n'importe quel recul les cache). Les traits noirs ne naissent que là où deux os VOISINS ne bougent plus ensemble (la
-- peau et la coque mélangées entre eux en nappes) ; un bloc qui se déplace d'une pièce (la tête qui vole, une queue entière) garde
-- une coque autour de sa peau. Force du recul d'un os = écart avec ses voisins : |ln(distance déformée / distance au repos)| +
-- |ln(écrasement / écrasement du voisin)|, le plus grand des voisins, en rampe douce de G.POUSSE_E0 à G.POUSSE_E1.
G.POUSSE_MODE = "rampe"     -- "rampe" (t14a-f, t14h : selon l'avancée de chaque os) | "voisins" (t14g : écart avec les voisins)
G.POUSSE_E0, G.POUSSE_E1 = 0.10, 0.45
local function ForceVoisins(e, nb, P, Q, K)
    local adj = Adj(e, nb)
    local e0, e1 = Reglage("e0", G.POUSSE_E0), Reglage("e1", G.POUSSE_E1)
    local log, abs = math.log, math.abs
    local k = {}
    for i = 0, nb - 1 do
        local pi_, qi = P[i], Q[i]
        if pi_ and qi then
            local mx = 0
            for _, j in ipairs(adj[i] or {}) do
                local pj, qj = P[j], Q[j]
                if pj and qj then
                    local dr = (pi_ - pj):Length()
                    if dr > 0.5 then
                        local dd = (qi - qj):Length()
                        local s = abs(log(max(dd, 0.01 * dr) / dr)) + abs(log((K[i] or 1) / (K[j] or 1)))
                        if s > mx then mx = s end
                    end
                end
            end
            k[i] = Lisse((mx - e0) / max(e1 - e0, 1e-3))
        end
    end
    return k
end
local function Deformer(e, nb, a, m)
    local t = m.t
    local M, Gp = m.M, m.Gp
    if not m.C0 then
        local acc, n = Vector(), 0
        for i = 0, nb - 1 do
            local mt = e:GetBoneMatrix(i)
            if mt then acc = acc + mt:GetTranslation() n = n + 1 end
        end
        if n == 0 then return end
        local C0 = acc / n
        local ds = {}
        for i = 0, nb - 1 do
            local mt = e:GetBoneMatrix(i)
            if mt then ds[#ds + 1] = (mt:GetTranslation() - C0):Length() end
        end
        table.sort(ds)
        m.C0, m.R = C0, max(ds[math.max(1, math.floor(#ds * 0.9))] or 40, 40)
        local g = a.gueule or (C0 + ((a.G and a.G.avant) or Vector(1, 0, 0)) * m.R)
        m.gorge = a.gCollier or (g + (C0 - g) * 0.25)              -- sa gorge : le COLLIER de la chaîne (V5) : il part en premier
        local smin, smax = 1e9, -1e9
        for i = 0, nb - 1 do
            local mt = e:GetBoneMatrix(i)
            if mt then
                local sb = (mt:GetTranslation() - m.gorge):Length()
                smin, smax = min(smin, sb), max(smax, sb)
            end
        end
        m.smin, m.smax = smin, max(smax, smin + 1)
    end
    m.etire = {}
    local pousse = G.OPT_ETIRE.contour == "pousse"
    local Hp = m.Hp or G.Hauteur(e)
    m.Hp = Hp
    local voisins = Reglage("pm", G.POUSSE_MODE) == "voisins"
    local cP = (pousse and voisins and m.passe == "contour") and { P = {}, Q = {}, K = {}, V = {} } or nil   -- t14g
    local ua = L(TM.aspire, TM.avale - 0.30, t)
    local W = 0.32
    local f = ua * (1 + W + 0.40) - 0.40
    m.actifs = {}
    -- 08/12 (optimisation, même résultat) : DessinerPousse reconstruit les os 4 fois par dessin (corps, contour, après, corps final)
    -- sur la MÊME pose. Chaque os est gardé pour le dessin en cours (m.gen, posé par G.DessinerMange) avec sa matrice d'entrée : une
    -- entrée identique (les 16 nombres) redonne le même os sans le recalculer ; la passe contour recule toujours une copie (Pousser).
    -- Mode « pousse » + « rampe » (le défaut) seulement ; sinon, et dès qu'une entrée diffère, le calcul d'origine.
    local gen = m.gen
    local ck = pousse and not cP and gen and (m.passe == "corps" or m.passe == "contour" or m.passe == "apres") and m.ck or nil
    for i = 0, nb - 1 do
        local mt = e:GetBoneMatrix(i)
        if mt then
            local c, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, x14, x15, x16
            if ck then
                c = ck[i]
                x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, x14, x15, x16 = mt:Unpack()
            end
            if c and c.gen == gen and c[1] == x1 and c[2] == x2 and c[3] == x3 and c[4] == x4 and c[5] == x5 and c[6] == x6
                and c[7] == x7 and c[8] == x8 and c[9] == x9 and c[10] == x10 and c[11] == x11 and c[12] == x12 and c[13] == x13
                and c[14] == x14 and c[15] == x15 and c[16] == x16 then
                if c.pre then                                    -- même os, mêmes marques qu'au calcul
                    if c.et then m.etire[i] = true end
                    if c.et and m.passe == "corps" then e.arkNbEtire = (e.arkNbEtire or 0) + 1 end
                    local k = m.passe == "contour" and PousseK(c.v, Reglage("pv", G.POUSSE_V_ASP), Reglage("pv0", G.POUSSE_V0_ASP)) or 0
                    if k > 0 and POUSSE_OEIL then
                        local w = Matrix()
                        w:Set(c.out)
                        Pousser(w, k, Hp)
                        e:SetBoneMatrix(i, w)
                    else
                        e:SetBoneMatrix(i, c.out)
                    end
                    if c.v > 0.08 and c.v < 0.85 and #m.actifs < 8 then m.actifs[#m.actifs + 1] = c.q end
                end
            else
            local p = mt:GetTranslation()
            local sn = ((p - m.gorge):Length() - m.smin) / (m.smax - m.smin)
            local v = Clamp((f - sn) / W, 0, 1)
            local pre = Clamp((f + 0.40 - sn) / 0.40, 0, 1) ^ 1.4      -- (v4c : il s'étire vers la bouche bien avant d'y filer)
            if cP then cP.P[i], cP.Q[i] = p, p end
            if ck then
                c = c or {}
                ck[i] = c
                c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8] = x1, x2, x3, x4, x5, x6, x7, x8
                c[9], c[10], c[11], c[12], c[13], c[14], c[15], c[16] = x9, x10, x11, x12, x13, x14, x15, x16
                c.gen, c.pre = gen, pre > 0
            end
            if pre > 0 then
                local dir = M - p
                local dist = dir:Length()
                dir:Mul(1 / max(dist, 1))
                local q = p + dir * (pre * (1 - v) * m.R * 0.35)   -- devant le front : il s'étire vers la bouche
                local g = v ^ 1.35
                if g > 0 then
                    local c = (p + M) * 0.5 + Z * (dist * 0.16)
                    if g < 0.88 then q = Bez(q, c, M, g / 0.88) else q = M + (Gp - M) * ((g - 0.88) / 0.12) end
                end
                local kr = max(0.05, (1 - 0.35 * pre) * (1 - 0.93 * v))
                local ka = max(0.05, (1 + 1.6 * sin(pi * min(v * 1.3, 1))) * (1 - 0.85 * v))
                for col = 1, 3 do
                    local cv = Vector(mt:GetField(1, col), mt:GetField(2, col), mt:GetField(3, col))
                    cv = cv * kr + dir * (cv:Dot(dir) * (ka - kr))
                    mt:SetField(1, col, cv.x) mt:SetField(2, col, cv.y) mt:SetField(3, col, cv.z)
                end
                mt:SetTranslation(q)
                if ck then                                       -- (la passe contour recule mt : on garde l'os avant le recul)
                    local o = mt
                    if m.passe == "contour" then o = Matrix() o:Set(mt) end
                    c.out, c.q, c.v, c.et = o, q, v, false
                end
                if m.passe then                                  -- 02/12 traits noirs : contour coupé / voile sur les parties étirées
                    -- (t1 : pre > 0,25 coupait le contour de parties encore à leur forme ; t11 : pre > 0,7 aussi (la tête dès
                    -- aspire+1,6 s alors que la V5 n'y a aucun trait noir) -> « v » : seulement quand la partie file vers la bouche)
                    local etire = EstEtire(e, nb, i, v, true) or ((G.OPT_ETIRE.seuil or G.SEUIL_ETIRE) == "pre" and pre > 0.7)
                    if ck then c.et = etire end
                    if etire then m.etire[i] = true end
                    if m.passe == "masque" and not etire then Rien(mt) end     -- gabarit = parties étirées seules (t10 : sur place)
                    if etire and m.passe == "corps" then e.arkNbEtire = (e.arkNbEtire or 0) + 1 end
                    -- t14 : coque du contour reculée d'autant plus que la partie file vers la bouche (rampe douce sur v) ;
                    -- t14g : « voisins » : reculée après la boucle, selon l'écart avec les os voisins (ForceVoisins)
                    if cP then cP.Q[i], cP.K[i], cP.V[i] = q, kr, v
                    elseif pousse and m.passe == "contour" then Pousser(mt, PousseK(v, Reglage("pv", G.POUSSE_V_ASP), Reglage("pv0", G.POUSSE_V0_ASP)), Hp) end
                end                                              -- (voile : os inchangés, il est limité au gabarit)
                e:SetBoneMatrix(i, mt)
                if v > 0.08 and v < 0.85 and #m.actifs < 8 then m.actifs[#m.actifs + 1] = q end
            elseif m.passe == "masque" then
                Rien(mt)
                e:SetBoneMatrix(i, mt)
            end
            end
        end
    end
    if m.passe == "contour" and not pousse then ContourCoupe(e, nb, m.etire, true) end
    if cP then                                                   -- t14g : recul = écart avec les voisins, seulement pour les os
        local kE = ForceVoisins(e, nb, cP.P, cP.Q, cP.K)          -- qui filent vers la bouche (v > 0 : les os encore à leur forme
        local pv = Reglage("pv", G.POUSSE_V_ASP)                  -- ou seulement pré-étirés ne bougent pas, comme la V5)
        for i = 0, nb - 1 do
            local k = min(kE[i] or 0, PousseK(cP.V[i] or 0, pv, Reglage("pv0", G.POUSSE_V0_ASP)))
            if k > 0 then
                local mt = e:GetBoneMatrix(i)
                if mt then Pousser(mt, k, Hp) e:SetBoneMatrix(i, mt) end
            end
        end
    end
end

local function Accrocher(ent)
    if ent.arkGedoMange then return end
    ent.arkGedoMange = true
    ent:AddCallback("BuildBonePositions", function(e, nb)
        local a = F.ACT and F.ACT[e]
        local m = a and a.gm
        if not (m and m.deformer and m.M) then return end
        local ok, err = pcall(Deformer, e, nb, a, m)
        if not ok and not m.err then m.err = true print("[fuinjutsu] gedo mange : " .. tostring(err)) end
    end)
end

-- appelé par F.DessinerBiju (crochet V3) : true = le corps est géré ici (dessiné déformé, ou plus rien une fois avalé)
function G.DessinerMange(ent, flags, trans, a, Gb, t)
    t = G.MANGE_GEL or t                                         -- (banc seulement : corps figé à cet instant)
    if a.lib or t < TM.aspire then return false end
    local s = a.gedo
    if not IsValid(s) then return false end
    if t >= TM.avale then
        if not a.gmOmbre then a.gmOmbre = true ent:DrawShadow(true) end
        return true
    end
    local m = a.gm
    if not m then
        m = {}
        a.gm = m
        Accrocher(ent)
        ent:DrawShadow(false)                                    -- V4 : pas d'ombre étirée bizarre pendant qu'il est aspiré
    end
    local M = PointBouche(s)
    m.M = M
    m.Gp = Attache(s, "gorge") or M
    m.t = t
    if trans ~= true then
        render.SuppressEngineLighting(true)                      -- éclairage fixe (déformé, il virait au noir)
        render.ResetModelLighting(0.80, 0.80, 0.84)
        render.SetModelLighting(BOX_TOP, 1.0, 1.0, 1.03)
        render.SetModelLighting(BOX_BOTTOM, 0.55, 0.55, 0.60)
        render.SetColorModulation(0.84, 0.84, 0.87)
        ent:DisableMatrix("RenderMultiply")
        m.deformer = true
        m.gen = (m.gen or 0) + 1                                 -- 08/12 : un dessin = une génération des os gardés (Deformer)
        m.ck = m.ck or {}
        G.DessinerPasses(ent, flags, function(p) m.passe = p end, Lisse(L(TM.aspire, TM.aspire + 0.5, t)), { 0.84, 0.84, 0.87 })   -- 02/12 traits noirs
        m.deformer = false
        render.SetColorModulation(1, 1, 1)
        render.SuppressEngineLighting(false)
    end
    return true
end

-- ------------------------------------------------------------------ la bouche, l'aspiration, le BAM
-- V4 : plus AUCUN œil dessiné par-dessus : les yeux sont ceux du MODÈLE (paupières du MDL, entities/ark_fuinjutsu_gedo.lua).
-- Restent les effets du BAM (éclat, anneaux, onde au sol, post-process) ; plus de lumière violette qui teintait la statue en rose.
local MAT_PINCE = Material("effects/strider_pinch_dudv")
-- 06/12 (optimisation) : UNE recherche des statues par image au lieu de 8 (hooks Think et de rendu, chez tous les joueurs,
-- meme sans statue). Meme liste, meme ordre que ents.FindByClass ; refaite si une statue de la liste n'est plus valide.
-- 19/12/2026 : la recherche se refaisait encore a chaque image, statue ou pas. Une nouvelle image ne la refait plus
-- que si une statue a ete creee depuis (OnEntityCreated) : sans creation, la liste d'hier est celle d'aujourd'hui, et une
-- statue retiree rend la liste invalide, qui est alors refaite comme avant. Comme avant, la liste change au plus une fois
-- par image apres une creation (pas au milieu d'une image).
local STAT_IMG, STAT_L, STAT_NEUVE = -1, {}, true
hook.Add("OnEntityCreated", "ArkFuinjutsuGedo_Statues", function(e)
    if e:GetClass() == "ark_fuinjutsu_gedo" then STAT_NEUVE = true end
end)
local function Statues()
    local f = FrameNumber()
    if f ~= STAT_IMG and STAT_NEUVE then
        STAT_IMG, STAT_L, STAT_NEUVE = f, ents.FindByClass("ark_fuinjutsu_gedo"), false
    else
        STAT_IMG = f
        for i = 1, #STAT_L do
            if not IsValid(STAT_L[i]) then STAT_L = ents.FindByClass("ark_fuinjutsu_gedo") break end
        end
    end
    return STAT_L
end
hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsuGedo_Oeil", function(depth, sky)
    if sky or depth or ARK_KIRI_RENDU then return end
    local now = CurTime()
    for _, s in ipairs(Statues()) do
        local Hh = Hs(s)
        local pf = s:GetNWFloat("ArkGedoPofFin", 0)
        local vis = not (pf > 0 and now > pf + 0.12)
        local tb = s:GetNWFloat("ArkGedoBam", 0)
        local a
        for _, x in pairs(F.ACT or {}) do if x.gedo == s then a = x end end
        local M, d = PointBouche(s)
        if a and vis then
            local t = now - a.t0
            render.SetMaterial(MAT_LUEUR)
            local kc = Lisse(L(T.chaines - 0.2, T.chaines + 0.3, t)) * (1 - Lisse(L(T.chaines + 1.2, T.chaines + 2.4, t)))
            if kc > 0.01 then
                local h = G.CHAINE.halo
                render.DrawSprite(M + d * Hh * 0.01, Hh * 0.10 * kc, Hh * 0.10 * kc, Color(h.r, h.g, h.b, 220 * kc))
            end
            local ka = Lisse(L(TM.aspire - 0.3, TM.aspire + 0.4, t)) * (1 - Lisse(L(TM.avale - 0.3, TM.avale + 0.1, t)))
            if ka > 0.01 and not a.lib then
                local pu = 0.85 + 0.15 * sin(t * 17)
                render.DrawSprite(M + d * Hh * 0.02, Hh * 0.16 * ka * pu, Hh * 0.16 * ka * pu, Color(150, 80, 255, 170 * ka))
                render.DrawSprite(M + d * Hh * 0.02, Hh * 0.05 * ka, Hh * 0.05 * ka, Color(240, 225, 255, 200 * ka))
                if MAT_PINCE and not MAT_PINCE:IsError() then
                    render.UpdateRefractTexture()
                    render.SetMaterial(MAT_PINCE)
                    local r = Hh * (0.22 + 0.04 * sin(t * 13)) * ka
                    render.DrawSprite(M + d * Hh * 0.04, r, r, Color(255, 255, 255, 255))
                    render.SetMaterial(MAT_LUEUR)
                end
            end
        end
        if tb > 0 and vis and now >= tb then                     -- BAM : éclat bref, deux anneaux, onde au sol
            local u = now - tb
            local O = Attache(s, "oeil_1") or (M + Z * Hh * 0.05)
            local ec = exp(-u * 6)
            if ec > 0.02 then
                render.SetMaterial(MAT_LUEUR)
                render.DrawSprite(O, Hh * 0.30 * ec, Hh * 0.30 * ec, Color(235, 220, 255, 170 * ec))
                render.SetMaterial(MAT_ANNEAU)
                for j, dt in ipairs({ 0, 0.12 }) do
                    local k = L(dt, dt + 0.65, u)
                    if k > 0 and k < 1 then
                        local nv = EyePos() - O
                        nv:Normalize()
                        local r = Hh * (0.08 + 1.5 * (1 - (1 - k) ^ 2.2)) * (j == 1 and 1 or 0.75)
                        render.DrawQuadEasy(O, nv, r, r, Color(200, 160, 255, 200 * (1 - k) ^ 1.6), 0)
                    end
                end
            end
            local kb = L(0, 0.8, u)
            if kb < 1 then
                render.SetMaterial(MAT_ANNEAU)
                local base = s:GetNWVector("ArkGedoBase", s:GetPos())
                local r = Hh * (0.6 + 2.6 * (1 - (1 - kb) ^ 2))
                render.DrawQuadEasy(base + Z * 4, Z, r, r, Color(170, 110, 255, 180 * (1 - kb) ^ 1.5), 0)
            end
        end
    end
end)
-- filets aspirés, post-process du BAM
local function PFXGedo()
    local P = ARK_POSTFX
    if not (P and P.DefinirProfil and P.Declencher) then return end
    if G.PFX_OK then return P end
    G.PFX_OK = true
    -- les yeux s'ouvrent : BAM (flash court, gros coup de secousse et de zoom, lignes de vitesse, onde d'écran) ; V4 : pas de bloom
    -- ni de voile qui teintait la statue en rose
    P.DefinirProfil("fj_gedo_bam", { rayon = 6000, anti_doublon = 2, duree_max = 2.5, couleur_defaut = { 220, 200, 255 },
        pistes = {
            { "flash", t = 0, monte = 0.01, tenue = 0.03, descente = 0.18, alpha = 0.12, couleur = { 225, 205, 255 } },
            { "secousse", t = 0, monte = 0, tenue = 0.30, descente = 1.0, amp = 0.045, freq = 14, roulis = 1.6, coup = 0.05 },
            { "zoom", t = 0, monte = 0.03, tenue = 0.08, descente = 0.6, force = 0.09 },
            { "radial", t = 0, monte = 0.02, tenue = 0.10, descente = 0.4, force = 0.05 },
            { "lignes", t = 0, monte = 0.02, tenue = 0.25, descente = 0.35, force = 1.2 },
            { "onde", t = 0.0, duree = 0.8, rayon = 900, force = 0.08, hauteur = 0, vertical = true },
            { "vignette", t = 0, monte = 0.10, tenue = 0.5, descente = 0.7, force = 0.45 },
        } })
    P.DefinirProfil("fj_gedo_avale", { rayon = 6000, anti_doublon = 1, duree_max = 1.2, leger = true,
        pistes = {
            { "zoom", t = 0, monte = 0.04, tenue = 0.05, descente = 0.4, force = 0.04 },
            { "secousse", t = 0, monte = 0, tenue = 0.1, descente = 0.5, amp = 0.012, freq = 10, roulis = 0.5, coup = 0.015 },
        } })
    return P
end
local emA
hook.Add("Think", "ArkFuinjutsuGedo_Mange", function()
    local now = CurTime()
    for biju, a in pairs(F.ACT or {}) do
        local s = a.gedo
        if IsValid(s) and not a.lib then
            local t = now - a.t0
            local Hh = Hs(s)
            local M = PointBouche(s)
            local m = a.gm
            if m and m.actifs and #m.actifs > 0 and t < TM.avale - 0.1 and (a.nAsp or 0) < now then
                a.nAsp = now + 0.02
                emA = emA or ParticleEmitter(M, false)
                for i = 1, 3 do
                    local p0 = m.actifs[math.random(#m.actifs)] + VectorRand() * (m.R * 0.08)
                    local v = M - p0
                    local p = emA:Add(i == 1 and "particle/particle_smokegrenade" or "sprites/light_glow02_add", p0)
                    if p then
                        p:SetVelocity(v * math.Rand(1.1, 1.6))
                        p:SetDieTime(math.Rand(0.55, 0.75))
                        p:SetStartAlpha(i == 1 and 110 or 190) p:SetEndAlpha(0)
                        p:SetStartSize(i == 1 and Hh * 0.05 or Hh * 0.018) p:SetEndSize(Hh * 0.004)
                        if i == 1 then p:SetColor(230, 225, 240) else p:SetColor(180, 120, 255) end
                        p:SetAirResistance(0)
                    end
                end
            end
            local P = PFXGedo()
            if P and t >= TM.avale and t < TM.avale + 0.4 and not a.pfxAvale then
                a.pfxAvale = true
                pcall(P.Declencher, "fj_gedo_avale", M, Hh * 6, s)
            end
        end
    end
    for _, s in ipairs(Statues()) do
        local tb = s:GetNWFloat("ArkGedoBam", 0)
        if tb > 0 and now >= tb then
            local Hh = Hs(s)
            local O = Attache(s, "oeil_1") or (s:GetPos() + Z * Hh * 0.8)
            if not s.arkBamFx then
                s.arkBamFx = true
                local P = PFXGedo()
                if P then pcall(P.Declencher, "fj_gedo_bam", O, Hh * 8, s) end
                for _, a in pairs(F.ACT or {}) do if a.gedo == s and F.Aberration then pcall(F.Aberration, a, 1.2, 0.45) end end
            end
            local u = now - tb
            if u < 0.5 then                                     -- éclair bref (plus de lumière qui reste : la statue virait au rose)
                local dl = DynamicLight(s:EntIndex() + 4600)
                if dl then
                    dl.pos = O + s:GetForward() * (Hh * 0.08)
                    dl.r, dl.g, dl.b = 220, 200, 255
                    dl.brightness = 2.0 * exp(-u * 9)
                    dl.decay = 3000
                    dl.size = Hh * 1.0
                    dl.dietime = now + 0.1
                end
            end
        end
    end
end)

-- ------------------------------------------------------------------ V2 : le SCEAU D'INVOCATION et la fumée
-- (01/12, Toshi : « c'est un fuinjutsu, c'est un sceau de fuinjutsu pour la faire apparaître ») : grand cercle de scellement (le dessin
-- Hakke en grand du scellement, même tracé progressif) CENTRÉ SOUS LA STATUE, en chakra VIOLET comme les chaînes ; il se trace à partir
-- des mains du lanceur (une traînée violette file au sol de ses paumes jusqu'au cercle), puis la statue monte du cercle dans la fumée
-- d'invocation. À la fin elle redescend dans le sceau, qui s'efface.
local MAT_SOL = Material("ark_fuinjutsu/sceau_sol_hk")
local MAT_SOL_FLOU = Material("ark_fuinjutsu/sceau_sol_hk_flou")
local MAT_SOL_ORDRE = Material("ark_fuinjutsu/sceau_sol_hk_ordre")
local MAT_SOL_OMBRE = Material("ark_fuinjutsu/sceau_sol_hk_ombre")
local MAT_FAISCEAU = Material("ark_fuinjutsu/faisceau")
local VIOLET, VIOLET_CLAIR, VIOLET_BLANC = Color(150, 80, 255), Color(178, 112, 255), Color(232, 206, 255)
local function Hk(s) return (G.HAUTEUR_GENOUX_TOT or 460) * s:GetModelScale() end      -- à genoux, haut des branches
local function Sol(p)
    local tr = util.TraceLine({ start = p + Z * 300, endpos = p - Z * 1500, mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or p
end
local function Col(c, k) return Color(c.r, c.g, c.b, 255 * Clamp(k, 0, 1)) end
local function GrilleSceau(s)
    if s.arkSceau then return s.arkSceau end
    local C = s:GetNWVector("ArkGedoBase", s:GetPos())
    local la = s:GetNWEntity("ArkGedoLanceur")
    local ev = IsValid(la) and (la:GetPos() - C) or s:GetForward()
    ev.z = 0
    if ev:Length() < 1 then ev = Vector(1, 0, 0) end
    ev:Normalize()
    local eu = ev:Cross(Z)
    local R = Hk(s) * 0.78                                       -- rayon : la statue à genoux tient dans la couronne
    local sc = { C = C, R = R, ev = ev, eu = eu, grille = {} }
    local NG = 28
    for iy = 0, NG do
        sc.grille[iy] = {}
        for ix = 0, NG do
            local x, y = (ix / NG - 0.5) * 2 * R, (iy / NG - 0.5) * 2 * R
            local pp = C + eu * x + ev * y
            local tr = util.TraceLine({ start = pp + Z * 300, endpos = pp - Z * 1200, mask = MASK_SOLID_BRUSHONLY })
            sc.grille[iy][ix] = { (tr.Hit and tr.HitPos or pp) + Z * 1.8, ix / NG, iy / NG }
        end
    end
    s.arkSceau = sc
    return sc
end
-- 08/12 (optimisation, même image) : les sommets de la grille sont mis à plat UNE fois (position, u, v, dans l'ordre des quads) :
-- mêmes appels mesh.*, mêmes valeurs, même ordre. Avant : une table de 4 coins par quad (784 par passe, 4 passes, 3 vues par image).
local function GrilleSol(sc, col)
    local fP, fU, fV = sc.fP, sc.fU, sc.fV
    if not fP then
        local g = sc.grille
        local NG = #g
        local n = 0
        fP, fU, fV = {}, {}, {}
        for iy = 0, NG - 1 do
            for ix = 0, NG - 1 do
                for _, q in ipairs({ g[iy][ix], g[iy][ix + 1], g[iy + 1][ix + 1], g[iy + 1][ix] }) do
                    n = n + 1
                    fP[n], fU[n], fV[n] = q[1], q[2], q[3]
                end
            end
        end
        sc.fP, sc.fU, sc.fV, sc.nQ = fP, fU, fV, NG * NG
    end
    local r, v, b, al = col.r, col.g, col.b, col.a or 255
    local Pos, Tex, Coul, Suiv = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    mesh.Begin(MATERIAL_QUADS, sc.nQ)
    for i = 1, #fP do
        Pos(fP[i])
        Tex(0, fU[i], fV[i])                                     -- v = 1 côté lanceur : le tracé part de lui
        Coul(r, v, b, al)
        Suiv()
    end
    mesh.End()
end
hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsuGedo_Sceau", function(depth, sky)
    if sky or depth or ARK_KIRI_RENDU then return end
    local now = CurTime()
    for _, s in ipairs(Statues()) do
        local t0 = s:GetNWFloat("ArkGedoSceau", 0)
        if t0 > 0 then
            local ST = G.SCEAU_T
            local ts = now - t0
            local sc = GrilleSceau(s)
            local te = s:GetNWFloat("ArkGedoEfface", 0)
            local fin = (te > 0) and (1 - Lisse(L(te, te + 1.4, now))) or 1
            if fin > 0.01 then
                -- traînée de chakra violet : des paumes du lanceur jusqu'au bord du cercle (côté lanceur)
                local la = s:GetNWEntity("ArkGedoLanceur")
                local bord = sc.C + sc.ev * sc.R
                if IsValid(la) and ts < ST.cercle + 1.0 then
                    local p0 = Sol(la:GetPos() + Angle(0, (la:GetRenderAngles() or la:GetAngles()).y, 0):Forward() * 26)
                    local kt = Lisse(L(0, ST.trace, ts))
                    local ka = (1 - Lisse(L(ST.cercle, ST.cercle + 1.0, ts)))
                    local d = bord - p0
                    local n = 24
                    render.SetMaterial(MAT_FAISCEAU)
                    render.StartBeam(n + 1)
                    for i = 0, n do
                        local u = i / n * kt
                        local q = Sol(p0 + d * u) + Z * 3
                        render.AddBeam(q, 26 + 10 * sin(i * 1.7 + now * 9), u, Col(VIOLET_CLAIR, 0.95 * ka))
                    end
                    render.EndBeam()
                    render.SetMaterial(MAT_LUEUR)
                    render.DrawSprite(Sol(p0 + d * kt) + Z * 12, 90 * ka, 90 * ka, Col(VIOLET_BLANC, 0.9 * ka))
                end
                -- le cercle se dessine (ordre de tracé du dessin), part du côté lanceur
                local pr = Lisse(L(ST.trace * 0.8, ST.cercle, ts))
                if pr > 0 then
                    local fl = exp(-math.max(0, ts - ST.monte) * 2.4) * (ts >= ST.monte and 1 or 0)   -- flash à l'apparition
                    local k = ((0.80 + 0.25 * sin(now * 5)) + 0.6 * fl) * fin
                    local partiel = pr < 0.999
                    if partiel then
                        render.ClearStencil()
                        render.SetStencilEnable(true)
                        render.SetStencilWriteMask(1)
                        render.SetStencilTestMask(1)
                        render.SetStencilReferenceValue(1)
                        render.SetStencilFailOperation(STENCIL_KEEP)
                        render.SetStencilZFailOperation(STENCIL_KEEP)
                        render.SetStencilCompareFunction(STENCIL_ALWAYS)
                        render.SetStencilPassOperation(STENCIL_REPLACE)
                        MAT_SOL_ORDRE:SetFloat("$alphatestreference", Clamp(1 - 0.97 * pr - 0.004, 0.003, 0.999))
                        render.OverrideColorWriteEnable(true, false)
                        render.OverrideDepthEnable(true, false)
                        render.SetMaterial(MAT_SOL_ORDRE)
                        GrilleSol(sc, color_white)
                        render.OverrideDepthEnable(false, false)
                        render.OverrideColorWriteEnable(false, false)
                        render.SetStencilCompareFunction(STENCIL_EQUAL)
                        render.SetStencilPassOperation(STENCIL_KEEP)
                    end
                    render.SetMaterial(MAT_SOL_OMBRE)
                    GrilleSol(sc, Color(10, 4, 20, 190 * fin))
                    render.SetMaterial(MAT_SOL_FLOU)
                    GrilleSol(sc, Col(VIOLET, 0.45 * k + 0.6 * fl))
                    render.SetMaterial(MAT_SOL)
                    GrilleSol(sc, Col(VIOLET_CLAIR, 0.95 * k))
                    GrilleSol(sc, Col(VIOLET_BLANC, 0.18 * k))
                    if partiel then render.SetStencilEnable(false) end
                    if fl > 0.02 then                              -- colonne de lumière à l'apparition
                        render.SetMaterial(MAT_LUEUR)
                        render.DrawSprite(sc.C + Z * Hk(s) * 0.3, sc.R * 2.4 * fl, sc.R * 2.4 * fl, Col(VIOLET, 0.8 * fl))
                    end
                end
            end
        end
    end
end)

-- V3 : GRANDE BRUME D'INVOCATION (Toshi : « elle apparaît avec une grande brume, comme une invocation ») : épaisse et blanche, elle
-- enveloppe le sceau et la statue ; la statue y apparaît d'un coup (NW « ArkGedoPof »), puis la brume se dissipe. Même pof, plus
-- gros, quand elle disparaît (NW « ArkGedoPofFin »).
local emG
local function Brume(s, base, n, fort, coeur)
    emG = emG or ParticleEmitter(base, false)
    local Hh = Hk(s)
    local R = Hh * 0.95
    for i = 1, (coeur or 0) do                                   -- v3b : cœur opaque autour de la statue (elle y apparaît cachée)
        local an = math.Rand(0, 2 * pi)
        local dd = Vector(cos(an), sin(an), 0)
        local p = emG:Add("particle/particle_smokegrenade", base + dd * (R * 0.45 * math.sqrt(math.Rand(0, 1))) + Z * (Hh * math.Rand(0.05, 0.9)))
        if p then
            p:SetVelocity(dd * Hh * math.Rand(0.05, 0.25) * fort + Z * Hh * math.Rand(0.0, 0.10))
            p:SetDieTime(math.Rand(1.3, 2.0))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(Hh * math.Rand(0.40, 0.55)) p:SetEndSize(Hh * math.Rand(0.65, 0.85))
            local g = math.random(232, 250)
            p:SetColor(g, g, g + 5)
            p:SetAirResistance(60)
            p:SetRoll(math.Rand(0, 6)) p:SetRollDelta(math.Rand(-0.5, 0.5))
        end
    end
    for i = 1, n do
        local an = math.Rand(0, 2 * pi)
        local dd = Vector(cos(an), sin(an), 0)
        local rr = R * math.sqrt(math.Rand(0, 1))
        local p = emG:Add("particle/particle_smokegrenade", base + dd * rr + Z * (Hh * math.Rand(0.02, 0.95) ^ 1.25))
        if p then
            p:SetVelocity(dd * Hh * math.Rand(0.08, 0.40) * fort + Z * Hh * math.Rand(0.02, 0.16) * fort)
            p:SetDieTime(math.Rand(1.8, 3.0))
            p:SetStartAlpha(240) p:SetEndAlpha(0)
            p:SetStartSize(Hh * math.Rand(0.22, 0.36)) p:SetEndSize(Hh * math.Rand(0.55, 0.85))
            local g = math.random(222, 246)
            p:SetColor(g, g, g + 6)
            p:SetAirResistance(55)
            p:SetRoll(math.Rand(0, 6)) p:SetRollDelta(math.Rand(-0.5, 0.5))
        end
    end
end
G.Brume = Brume
-- Arkaia (06/12) : POF DE CHAKRA d'un joueur ou d'un bijū retenu par la statue (le porteur disparaît et son bijū jaillit, le joueur
-- entre dans la statue avant d'en sortir en bijū, le bijū retourne dans son porteur) : fumée d'invocation blanche, cœur violet.
-- net « ArkFuinjutsuGedo_Fumee » (ark_fuinjutsu/sv_arkaia.lua) : position du pied, hauteur de ce qui disparaît ou apparaît.
local emP
local CH = G.CHAINE
local function Pof(base, H)
    emP = emP or ParticleEmitter(base, false)
    H = math.Clamp(H or 90, 60, 3000)
    local R = H * 0.55
    for i = 1, 46 do
        local an = math.Rand(0, 2 * pi)
        local dd = Vector(cos(an), sin(an), 0)
        local p = emP:Add("particle/particle_smokegrenade", base + dd * (R * 0.5 * math.sqrt(math.Rand(0, 1))) + Z * (H * math.Rand(0.05, 0.95)))
        if p then
            p:SetVelocity(dd * H * math.Rand(0.4, 1.3) + Z * H * math.Rand(0.05, 0.45))
            p:SetDieTime(math.Rand(0.9, 1.6))
            p:SetStartAlpha(235) p:SetEndAlpha(0)
            p:SetStartSize(H * math.Rand(0.28, 0.42)) p:SetEndSize(H * math.Rand(0.7, 1.0))
            local g = math.random(226, 248)
            p:SetColor(g, g, g + 6)
            p:SetAirResistance(140)
            p:SetRoll(math.Rand(0, 6)) p:SetRollDelta(math.Rand(-0.8, 0.8))
        end
    end
    for i = 1, 18 do                                             -- cœur de chakra violet (celui de la statue)
        local p = emP:Add("sprites/light_glow02_add", base + Z * (H * math.Rand(0.1, 0.8)) + VectorRand() * H * 0.12)
        if p then
            local c = i % 2 == 0 and CH.corps or CH.halo
            p:SetVelocity(VectorRand() * H * 0.9)
            p:SetDieTime(math.Rand(0.35, 0.7))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(H * math.Rand(0.25, 0.5)) p:SetEndSize(0)
            p:SetColor(c.r, c.g, c.b)
            p:SetAirResistance(200)
        end
    end
end
G.Pof = Pof
net.Receive("ArkFuinjutsuGedo_Fumee", function()
    local pos, h = net.ReadVector(), net.ReadFloat()
    Pof(pos, h)
end)
hook.Add("Think", "ArkFuinjutsuGedo_Fumee", function()
    local now = CurTime()
    for _, s in ipairs(Statues()) do
        local base = s:GetNWVector("ArkGedoBase", s:GetPos())
        local tp, tf = s:GetNWFloat("ArkGedoPof", 0), s:GetNWFloat("ArkGedoPofFin", 0)
        if tp > 0 and not s.arkBrumeA then s.arkBrumeA = true Brume(s, base, 80, 1.0, 45) end         -- pof !
        if tp > 0 and now - tp < 1.0 and (s.arkF or 0) < now then s.arkF = now + 0.06 Brume(s, base, 3, 0.6) end
        if tf > 0 and not s.arkBrumeB then s.arkBrumeB = true Brume(s, base, 100, 1.25, 45) end       -- et pof, elle a disparu
        if tf > 0 and now - tf < 0.8 and (s.arkF or 0) < now then s.arkF = now + 0.06 Brume(s, base, 3, 0.7) end
    end
end)

-- ------------------------------------------------------------------ V5 : LE COLLIER (la chaîne fait le tour du cou)
-- (Toshi : « la chaîne ne fait pas le tour du cou » ; « la chaîne doit tirer le bijū dans la bouche ») : la chaîne arrive de la bouche,
-- tendue, et fait un vrai COLLIER serré autour de la gorge : 1,75 tour, dans le plan perpendiculaire à l'axe corps -> cou (centre et
-- largeur pris sur la section « cou » de l'analyse du bijū, projetée sur ce plan), puis elle suit la gorge à chaque image (quand il se
-- débat, glisse, puis quand la gorge file dans la bouche pendant l'aspiration : c'est la chaîne qui l'entraîne). Remplace le trajet
-- de l'hôte pour cette chaîne (crochet dans Chemin, outils\patch_gedo_aspirer_v5.py).
local TOURS = 1.75
local function CentreCorps(a)
    local fr = FrameNumber()
    if a.gCorpsFr == fr and a.gCorps then return a.gCorps end
    local e = a.biju
    local acc, n = Vector(), 0
    for i = 0, e:GetBoneCount() - 1 do
        local m = e:GetBoneMatrix(i)
        if m then acc = acc + m:GetTranslation() n = n + 1 end
    end
    a.gCorps = n > 0 and acc / n or e:GetPos() + Z * a.G.H * 0.35
    a.gCorpsFr = fr
    return a.gCorps
end
function G.CheminCollier(a, ch, t, P, cum)
    local Gb, biju = a.G, a.biju
    if not (Gb and IsValid(biju) and IsValid(a.gedo)) then return end
    local h = ch.an and ch.an.hb and Gb.hb and Gb.hb[ch.an.hb]
    local C, al, u1, a1, u2, a2, lg
    if h and F.HitboxEllipse then C, al, u1, a1, u2, a2, lg = F.HitboxEllipse(biju, h) end
    if not C then return end
    local corps = CentreCorps(a)
    local A = C - corps
    if A:LengthSqr() < 1 then A = Z * 1 end
    A:Normalize()
    local S = G.SourceChaine(a, ch) or C
    local e1 = S - C
    e1 = e1 - A * e1:Dot(A)
    if e1:LengthSqr() < 1e-4 then e1 = A:Cross(Z) end
    e1:Normalize()
    local e2 = A:Cross(e1)
    local w = ch.w or Gb.w
    local function Sup(e) return math.abs(al:Dot(e)) * lg * 0.5 + math.abs(u1:Dot(e)) * a1 + math.abs(u2:Dot(e)) * a2 end
    local r = (Sup(e1) + Sup(e2)) * 0.5 * 0.80 * (ch.kR or 0.94) + w * 0.55     -- serré sur la peau
    a.gCollier, a.gCollierA, a.gCollierR = C, A, r
    local n = 0
    local function Ajout(p) n = n + 1 P[n] = p end
    -- le brin : de la bouche à l'entrée du collier (mou avant la tension, puis tendu et vibrant)
    local E = C + e1 * r - A * (w * 1.25 * TOURS * 0.5)
    local d = (E - S):Length()
    local mou = t < T.tension and (1 - 0.6 * Lisse(L(T.resiste or T.tension, T.tension, t))) or 0
    local vib = 0
    if t > T.tension and F.Clash then
        local _, _, tens, res = F.Clash(t, a)
        vib = w * (0.4 + 0.5 * (tens or 0) + 0.8 * (res or 0)) * math.exp(-max(0, t - T.tension) * 0.05)
    end
    if t >= G.TM.aspire then vib = w * 0.9 end
    local side = (E - S):Cross(Z)
    if side:LengthSqr() < 1e-4 then side = Vector(1, 0, 0) end
    side:Normalize()
    local c1 = (S + E) * 0.5 - Z * (d * 0.12 * mou)
    local N1 = 26
    local ph = ch.ph or 0
    local ondu, sv = Z * cos(ph) + side * sin(ph), sin(t * 2 * pi * 13 + ph)    -- 08/12 (optimisation) : les mêmes pour les 26 points
    for i = 0, N1 - 1 do
        local u = i / N1
        local v = 1 - u
        local p = S * (v * v) + c1 * (2 * v * u) + E * (u * u)
        Ajout(p + ondu * (vib * sin(pi * u) * sv))
    end
    ch.gBrin = {}
    for i = 1, n do ch.gBrin[i] = P[i] end
    -- le collier : TOURS tours serrés autour de la gorge
    ch.iSp0 = n + 1
    local N2 = math.ceil(30 * TOURS)
    for i = 0, N2 do
        local th = 2 * pi * TOURS * i / N2
        Ajout(C + (e1 * cos(th) + e2 * sin(th)) * r + A * (w * 1.25 * (th / (2 * pi)) - w * 1.25 * TOURS * 0.5))
    end
    ch.iSp1 = n
    for i = n + 1, #P do P[i] = nil end
    cum[1] = 0
    for i = 2, n do cum[i] = cum[i - 1] + (P[i] - P[i - 1]):Length() end
    for i = n + 1, #cum do cum[i] = nil end
    local u0 = L(ch.td, ch.td + ch.vol, t)
    ch.LvC = cum[n] * (1 - (1 - u0) ^ 3.4)
    if t >= G.TM.avale - 0.12 and not a.lib then ch.LvC = 0 ch.gBrin = nil end   -- (v5d) tout est entré : plus de chaîne qui pend
    return n, cum[n], S
end

-- le regard des yeux ouverts : le bijū tant qu'il est là, sinon le lanceur
function G.CibleRegard(s)
    for _, a in pairs(F.ACT or {}) do
        if a.gedo == s then
            local t = CurTime() - a.t0
            if IsValid(a.biju) and t < G.TM.avale then return a.gCollier or (a.biju:GetPos() + Z * (a.G and a.G.H * 0.6 or 300)) end
            if IsValid(a.ply) then return a.ply:GetPos() + Z * 60 end
        end
    end
    local la = s:GetNWEntity("ArkGedoLanceur")
    if IsValid(la) then return la:GetPos() + Z * 60 end
end

-- ------------------------------------------------------------------ V5 : le CHAKRA (« faut montrer du chakra car c'est puissant »)
-- Flux de chakra violet sombre qui court le long de la chaîne vers la bouche, volutes arrachées au bijū et aspirées, aura de la statue
-- et de la bouche, poussière soufflée vers elle, secousse qui monte. DA violette de la Gedō (chaînes de la grande guerre), pas de blanc.
local MAT_FLUX = Material("ark_fuinjutsu/faisceau")
local function Intensite(a, t)
    if a.lib then return 0 end
    if t >= G.TM.avale then return 0 end
    if t >= G.TM.aspire then return 0.85 + 0.15 * Lisse(L(G.TM.aspire, G.TM.avale - 1.0, t)) end
    if t < T.tension then return 0 end
    local i = 0.45
    if F.Clash and t >= F.SALVES[1].deb - 0.3 then
        local _, _, tens, res = F.Clash(t, a)
        i = 0.45 + 0.35 * (tens or 0) + 0.15 * (res or 0)
    end
    return math.min(i, 1)
end
G.Intensite = Intensite
hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsuGedo_Chakra", function(depth, sky)
    if sky or depth or ARK_KIRI_RENDU then return end
    local now = CurTime()
    for biju, a in pairs(F.ACT or {}) do
        local s = a.gedo
        local ch = a.ch and a.ch[1]
        if IsValid(s) and IsValid(biju) and a.G then
            local t = now - a.t0
            local I = Intensite(a, t)
            if I > 0.01 then
                local w = (ch and ch.w) or a.G.w
                if ch and ch.gBrin and not ch.cas and #ch.gBrin > 2 then   -- le flux le long de la chaîne, vers la bouche
                    local B = ch.gBrin
                    local nb = #B
                    render.SetMaterial(MAT_FLUX)
                    for pass = 1, 3 do                              -- (v5d) plus large, plus dense : on doit le voir de loin
                        local larg, col                              -- 08/12 (optimisation) : celles de CETTE passe seulement
                        if pass == 1 then larg, col = w * 11, Color(70, 30, 160, 150 * I)
                        elseif pass == 2 then larg, col = w * 6, Color(120, 55, 230, 200 * I)
                        else larg, col = w * 2.6, Color(195, 150, 255, 220 * I) end
                        render.StartBeam(nb)
                        for i = nb, 1, -1 do
                            local u = (nb - i) / (nb - 1)
                            render.AddBeam(B[i], larg * (0.7 + 0.3 * sin(u * 18 - now * 14)), u * 4 - now * 3.2, col)
                        end
                        render.EndBeam()
                    end
                    render.SetMaterial(MAT_LUEUR)                   -- impulsions de chakra qui filent vers la bouche
                    for j = 0, 7 do
                        local u = ((now * 0.9 + j / 8) % 1)
                        local f = u * (nb - 1)
                        local i0 = math.floor(f)
                        local p = B[nb - i0] and B[math.max(1, nb - i0 - 1)] and LerpVector(f - i0, B[nb - i0], B[math.max(1, nb - i0 - 1)])
                        if p then
                            local tl = w * (7 + 4 * sin(u * pi))
                            render.DrawSprite(p, tl * I, tl * I, Color(150, 80, 255, 230 * I))
                        end
                    end
                end
                local Hh = Hs(s)
                local M = PointBouche(s)
                local pu = 0.85 + 0.15 * sin(now * 9)
                render.SetMaterial(MAT_LUEUR)                             -- aura de la bouche et de la statue
                render.DrawSprite(M, Hh * 0.22 * I * pu, Hh * 0.22 * I * pu, Color(140, 70, 255, 170 * I))
                if t >= G.TM.aspire then
                    local base = s:GetNWVector("ArkGedoBase", s:GetPos())
                    local ka = Lisse(L(G.TM.aspire, G.TM.aspire + 1.2, t))
                    render.DrawSprite(base + Z * Hk(s) * 0.55, Hk(s) * 2.0 * pu, Hk(s) * 2.2 * pu, Color(110, 50, 220, 95 * ka))
                    render.DrawSprite(M, Hh * 0.50 * pu, Hh * 0.50 * pu, Color(120, 60, 240, 140 * ka))
                end
            end
        end
    end
end)
local emC
hook.Add("Think", "ArkFuinjutsuGedo_Volutes", function()
    local now = CurTime()
    for biju, a in pairs(F.ACT or {}) do
        local s = a.gedo
        local ch = a.ch and a.ch[1]
        if IsValid(s) and IsValid(biju) and a.G then
            local t = now - a.t0
            local I = Intensite(a, t)
            if I > 0.05 and (a.nVol or 0) < now then
                a.nVol = now + 0.018 / I
                emC = emC or ParticleEmitter(biju:GetPos(), false)
                local M = PointBouche(s)
                local Hh = Hs(s)
                local H = a.G.H
                -- volutes de chakra arrachées : le long de la chaîne et (aspiration) du corps du bijū, vers la bouche
                local sources = {}
                if ch and ch.gBrin and #ch.gBrin > 2 then sources[#sources + 1] = ch.gBrin[math.random(math.floor(#ch.gBrin * 0.4), #ch.gBrin)] end
                if t >= G.TM.aspire and a.gm and a.gm.actifs and #a.gm.actifs > 0 then sources[#sources + 1] = a.gm.actifs[math.random(#a.gm.actifs)] end
                if a.gCollier then sources[#sources + 1] = a.gCollier + VectorRand() * ((a.gCollierR or H * 0.1) * 1.2) end
                for _, p0 in ipairs(sources) do
                    local v = M - p0
                    local dist = v:Length()
                    local fum = emC:Add("particle/particle_smokegrenade", p0)
                    if fum then
                        fum:SetVelocity(v * math.Rand(0.9, 1.4) + VectorRand() * dist * 0.05)
                        fum:SetDieTime(math.Rand(0.7, 1.0))
                        fum:SetStartAlpha(170 * I) fum:SetEndAlpha(0)
                        fum:SetStartSize(H * 0.09) fum:SetEndSize(H * 0.015)
                        fum:SetColor(70, 30, 140)
                        fum:SetAirResistance(0)
                        fum:SetRoll(math.Rand(0, 6)) fum:SetRollDelta(math.Rand(-2, 2))
                    end
                    local gl = emC:Add("sprites/light_glow02_add", p0)
                    if gl then
                        gl:SetVelocity(v * math.Rand(1.2, 1.7))
                        gl:SetDieTime(math.Rand(0.55, 0.8))
                        gl:SetStartAlpha(200 * I) gl:SetEndAlpha(0)
                        gl:SetStartSize(H * 0.025) gl:SetEndSize(H * 0.006)
                        gl:SetColor(165, 100, 255)
                    end
                end
                -- poussière soufflée vers la statue (aspiration)
                if t >= G.TM.aspire and math.random() < 0.6 then
                    local base = s:GetNWVector("ArkGedoBase", s:GetPos())
                    local o = biju:GetNetworkOrigin()
                    local d = base - o
                    d.z = 0
                    local p0 = o + d * math.Rand(-0.2, 0.9) + d:Cross(Z):GetNormalized() * (H * math.Rand(-0.8, 0.8)) + Z * 6
                    local du = emC:Add("particle/particle_smokegrenade", p0)
                    if du then
                        du:SetVelocity(d:GetNormalized() * math.Rand(250, 520) + Z * math.Rand(20, 90))
                        du:SetDieTime(math.Rand(1.0, 1.6))
                        du:SetStartAlpha(90) du:SetEndAlpha(0)
                        du:SetStartSize(H * 0.06) du:SetEndSize(H * 0.20)
                        du:SetColor(140, 125, 105)
                        du:SetAirResistance(40)
                        du:SetRoll(math.Rand(0, 6)) du:SetRollDelta(math.Rand(-0.5, 0.5))
                    end
                end
            end
        end
    end
end)

-- ------------------------------------------------------------------ cinématique commune (la même pour tous les joueurs)
local function Plan(og, va, fov) return { origin = og, angles = (va - og):Angle(), fov = fov, drawviewer = true, vise = va } end
local function K(a, b, t) return Lisse((t - a) / (b - a)) end
-- secousse à l'apparition (pof de la brume) et aux yeux (BAM) : décalage de la caméra
local function SecousseStatue(s)
    if not IsValid(s) then return Vector() end
    local k = 0
    local now = CurTime()
    local tp, tb = s:GetNWFloat("ArkGedoPof", 0), s:GetNWFloat("ArkGedoBam", 0)
    if tp > 0 and now - tp > 0 and now - tp < 1.6 then k = k + exp(-(now - tp) * 2.2) end
    if tb > 0 and now - tb > 0 and now - tb < 1.8 then k = k + 1.6 * exp(-(now - tb) * 3.0) end
    for _, a in pairs(F.ACT or {}) do                            -- V5 : aspiré, ça tremble de plus en plus (chakra puissant)
        if a.gedo == s and not a.lib then
            local t = now - a.t0
            if t >= G.TM.aspire and t < G.TM.avale then k = k + 0.12 + 0.40 * Lisse(L(G.TM.aspire, G.TM.avale - 0.3, t)) end
        end
    end
    if k <= 0.01 then return Vector() end
    local A = Hk(s) * 0.012 * k
    local n = now * 31
    return Vector(sin(n * 1.3) + sin(n * 2.9) * 0.5, cos(n * 1.7) + sin(n * 3.3) * 0.5, sin(n * 2.3)) * A
end

function G.Camera(c, st, s_)
    local b = c.b
    local s = G.De(b)
    if IsValid(s) and G.EstRecr(s) and G.CameraRecr then  -- 02/12 : mode « recracher » (signes et tracé : plans d'aspirer)
        local v = G.CameraRecr(c, st, s)
        if v then return v end
    end
    local a = c.a
    local p0 = st.p0
    local f0 = st.f0
    local r0 = Vector(f0.y, -f0.x, 0)
    if IsValid(s) then
        st.gS = s:GetNWVector("ArkGedoBase", s:GetPos())
        st.gK, st.gF = Hk(s), s:GetForward()
        if (s.Profondeur and s:Profondeur() or 0) < 20 then st.gM = PointBouche(s) st.gO = Attache(s, "oeil_1") or Attache(s, "oeil") end
    end
    if IsValid(b) then st.gB = b:GetNetworkOrigin() end              -- V4 : sa place d'origine (il glisse : les plans fixes le montrent)
    local Sp, Hh, sf = st.gS, st.gK, st.gF
    local B = st.gB or (p0 + f0 * 1300)
    if not Sp then return Plan(p0 - f0 * 260 + r0 * 160 + Z * 90, B + Z * 200, 70) end
    local M = st.gM or (Sp + sf * Hh * 0.15 + Z * Hh * 0.68)
    local O = st.gO or (M + Z * Hh * 0.06)
    local sh = SecousseStatue(s)
    local d = Sp - B
    d.z = 0
    local Ll = max(d:Length(), 1)
    d:Normalize()
    local side = d:Cross(Z)
    if side:Dot(r0) < 0 then side = -side end
    local H = (a and a.G and a.G.H) or (IsValid(b) and (select(2, b:GetModelBounds()).z - select(1, b:GetModelBounds()).z) * b:GetModelScale()) or 600
    if not a then                                                -- mudras, sceau tracé, la statue apparaît dans la brume
        local tf = CurTime() - st.debut
        local t0s = IsValid(s) and s:GetNWFloat("ArkGedoSceau", 0) or 0
        local ts = t0s > 0 and (CurTime() - t0s) or -1
        if ts < 0 then                                           -- les signes : 3/4 avant du lanceur
            local k = K(0, 2.0, tf)
            return Plan(p0 + f0 * (120 - 15 * k) - r0 * 75 + Z * 62, p0 + Z * 52 + f0 * 8, 52)
        elseif ts < G.SCEAU_T.monte - 0.05 then                  -- paumes au sol : la traînée file vers le cercle qui se dessine
            local k = K(0, G.SCEAU_T.monte, ts)
            local Dl = (Sp - p0):Length2D()
            local mil = p0 * 0.42 + Sp * 0.58
            return Plan(mil + side * (Dl * (0.88 - 0.05 * k)) + Z * (Dl * 0.30), mil - d * (Dl * 0.04), 72)
        end
        local k = K(G.SCEAU_T.monte, G.APPARITION, ts)            -- V3 : pof ! la grande brume, la statue y apparaît (de côté, large)
        return Plan(Sp + side * (Hh * (2.30 - 0.20 * k)) - d * (Hh * 0.60) + Z * (Hh * 0.42) + sh, Sp + Z * (Hh * 0.40), 70)
    end
    local t = CurTime() - a.t0
    local g = a.gueule or (B + Z * H * 0.5)
    local S = F.SALVES
    local TM_ = G.TM
    local mil = (B + Sp) * 0.5
    if a.lib then                                                -- LIBÉRÉ : de profil (la chaîne casse, la statue recule, il rugit, pof)
        local tl = t - a.lib.t
        local k = K(0, F.TL.fin + 2.2, tl)
        return Plan(mil + side * ((Ll + Hh) * (1.05 + 0.10 * k)) + Z * (Hh * 0.32) + sh, mil + Z * (Hh * 0.30), 64)
    end
    if t < 2.3 then                                              -- la bouche s'ouvre, LA chaîne violette en jaillit (3/4 avant)
        local k = K(0, 2.3, t)
        return Plan(M + sf * (Hh * (1.05 + 0.08 * k)) + side * (Hh * 0.55) + Z * (Hh * 0.08) + sh, M + (B - M) * (0.20 + 0.10 * k), 64)
    elseif t < 5.3 then                                         -- de côté : elle le prend à la GORGE, se tend d'un coup
        local k = K(2.3, 5.3, t)
        return Plan(mil + side * ((Ll + Hh) * (1.15 - 0.05 * k)) + Z * (Hh * 0.30), mil + Z * (Hh * 0.32), 66)
    elseif t < 7.4 then                                         -- derrière son épaule : arc-bouté, la chaîne de sa gorge à la bouche
        local k = K(5.3, 7.4, t)
        return Plan(B - d * (H * (1.75 - 0.10 * k)) + side * (H * 1.35) + Z * (H * 0.60), g * 0.35 + M * 0.65, 64)
    elseif t < S[1].deb and a.gCollier then                     -- V5 : gros plan du COLLIER : la chaîne fait le tour de sa gorge
        local k = K(7.4, S[1].deb, t)
        local Cn = a.gCollier
        local dS = M - Cn
        dS:Normalize()
        local sd = dS:Cross(Z)
        if sd:Dot(side) < 0 then sd = -sd end
        local Rc = a.gCollierR or H * 0.15
        return Plan(Cn + sd * (Rc * (4.2 - 0.6 * k)) - dS * (Rc * 1.6) + Z * (Rc * 1.1), Cn + dS * (Rc * (0.9 + 0.3 * k)), 52)
    elseif t < S[1].deb then                                    -- derrière son épaule : arc-bouté, la chaîne de sa gorge à la bouche
        local k = K(5.3, S[1].deb, t)
        return Plan(B - d * (H * (1.75 - 0.10 * k)) + side * (H * 1.35) + Z * (H * 0.60), g * 0.35 + M * 0.65, 64)   -- (v4b : plus dans ses queues)
    elseif t < S[2].deb then                                    -- salve 1 : bas, de côté, devant lui : il tire, ses pattes labourent
        local k = K(S[1].deb, S[2].deb, t)
        return Plan(B + d * (Ll * (0.30 + 0.04 * k)) + side * (H * 1.55) + Z * (H * 0.22), B + d * (Ll * 0.32) + Z * (H * 0.45), 62)
    elseif t < T.soumis then                                    -- salves 2-3 : PROFIL FIXE de toute la ligne (on lit le terrain gagné)
        return Plan(mil + side * ((Ll + Hh) * 1.12) + Z * (Hh * 0.30), mil + Z * (Hh * 0.32), 64)
    end
    if t < TM_.aspire + 3.4 then                                -- aspiré : profil large, tiré par morceaux de sa gorge à la bouche
        local k = K(T.soumis, TM_.aspire + 3.4, t)
        local mm = B * 0.5 + M * 0.5
        local D = (M - B):Length()
        return Plan(mm + side * (D * (1.18 - 0.10 * k) + Hh * 0.25) + Z * (Hh * 0.04), mm, 62)
    elseif t < TM_.avale then                                   -- 3/4 sur la bouche : la fin du corps et les queues y entrent
        local k = K(TM_.aspire + 3.4, TM_.avale, t)
        return Plan(M + sf * (Hh * 0.45) + side * (Hh * (1.30 - 0.12 * k)) + Z * (Hh * 0.12), M + (B - M) * (0.35 - 0.15 * k), 60)   -- (v4c : hors de son corps)
    elseif t < TM_.bam then                                     -- la bouche s'est refermée : temps mort, de face, lente avancée
        local k = K(TM_.avale, TM_.bam, t)
        return Plan(M + sf * (Hh * (0.62 - 0.10 * k)) + Z * (Hh * 0.10), M * 0.45 + O * 0.55, 50)
    elseif t < TM_.bam + 1.6 then                               -- BAM : ses yeux (ceux du modèle) s'ouvrent, en gros plan
        local k = K(TM_.bam, TM_.bam + 1.6, t)
        return Plan(O + sf * (Hh * (0.30 + 0.05 * k)) + Z * (Hh * 0.012) + sh, O, 46)
    end
    local k = K(TM_.bam + 1.6, TM_.fin, t)                       -- large : elle disparaît dans son pof, le sceau s'efface
    return Plan(Sp + sf * (Hh * (2.25 + 0.10 * k)) + side * (Hh * 0.95) + Z * (Hh * 0.55) + sh, Sp + Z * (Hh * 0.40), 64)
end

-- ================================================================== 02/12 MODE « RECRACHER » V1 (la statue REND un bijū scellé)
-- Toshi (01/12) : « ou ça recrache un bijū ». Mêmes pièces que l'aspiration V5 validée, à l'envers : elle apparaît dans la brume les
-- YEUX DÉJÀ OUVERTS (elle « contient » le bijū) et regarde le lanceur ; la bouche s'ouvre, chakra violet (aura, poussière soufflée tout
-- autour, secousse qui monte) ; le bijū est EXPULSÉ de la bouche par morceaux (flux compressé et étiré, les queues d'abord, la tête en
-- dernier : chaque os sort à son tour et vole en arc jusqu'à sa place, d'abord écrasé, puis étiré, puis à sa vraie taille ; la peau
-- entre les morceaux sortis et ceux encore dans la gorge fait le flux) ; reformé un peu au-dessus du sol, DEBOUT, il tombe lourdement
-- (onde au sol, poussière) et rugit (gueule ouverte, cabré, anneaux, post-process du cri) ; ses yeux se ferment, la bouche se referme,
-- pof. Tout se lit sur l'entité (os, analyse F.Analyser) : aucun nom propre à un bijū. Minutage : G.TR (s depuis les paumes au sol).
local TR = G.TR
local function RotD(v, k, deg)
    local an = math.rad(deg)
    local c, s_ = cos(an), sin(an)
    return v * c + k:Cross(v) * s_ + k * (k:Dot(v) * (1 - c))
end
local function StatueRecr(b)
    local s = b:GetNWEntity("ArkGedoRecr")
    if IsValid(s) and s:GetClass() == "ark_fuinjutsu_gedo" then return s end
end
local function T0Recr(s)                                         -- heure des paumes au sol (base de G.TR), sinon nil
    if not (IsValid(s) and G.EstRecr(s)) then return end
    if G.RECR_GEL then return CurTime() - G.RECR_GEL end         -- banc : temps figé (gros plans du flux étiré)
    local t0 = s:GetNWFloat("ArkGedoSceau", 0)
    if t0 > 0 then return t0 end
end
-- force du chakra de la statue (0..1) : monte quand la bouche s'ouvre, au plus fort pendant le flux, retombe à l'atterrissage
local function IntRecr(t)
    if t < TR.ouvre - 0.1 then return 0 end
    if t < TR.expulse then return 0.25 + 0.55 * Lisse(L(TR.ouvre, TR.expulse, t)) end
    if t < TR.chute then return 0.92 + 0.08 * sin(t * 7) end
    return 0.9 * (1 - Lisse(L(TR.chute, TR.chute + 0.9, t)))
end
G.IntRecr = IntRecr
-- hauteur au-dessus de sa place : reformé un peu en l'air, il tombe (chute -> impact), s'écrase un peu, se stabilise
local function Leve(t, H)
    if t < TR.chute then return H * G.LEVE_RECR end
    if t < TR.impact then local u = L(TR.chute, TR.impact, t) return H * G.LEVE_RECR * (1 - u * u) end
    local u = t - TR.impact
    return -H * 0.03 * sin(math.min(u / 0.07, 1) * pi / 2) * exp(-u * 6)
end
-- recul de la statue quand elle crache (ENT:Draw de la statue, via G.TireStatue)
function G.ReculRecr(s)
    local t0 = T0Recr(s)
    if not t0 then return 0 end
    local t = CurTime() - t0
    return 1.4 * Imp(t - TR.expulse) + ((t > TR.expulse and t < TR.chute) and (0.30 + 0.08 * sin(t * 11)) or 0)
end

-- le corps : os par os dans BuildBonePositions, sur la pose normale (idle) de l'entité
local function DeformerRecr(e, nb, r)
    local t, M, Gp, lift = r.t, r.M, r.Gp, r.lift or 0
    if not r.ordre then                                          -- ordre de sortie : du plus près de la statue (queues) au plus loin (tête)
        local d = e:GetNetworkOrigin() - M
        d.z = 0
        if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
        d:Normalize()
        local o, dmin, dmax = {}, 1e9, -1e9
        for i = 0, nb - 1 do
            local mt = e:GetBoneMatrix(i)
            if mt then
                local x = (mt:GetTranslation() - M):Dot(d)
                o[i] = x
                dmin, dmax = min(dmin, x), max(dmax, x)
            end
        end
        r.ordre, r.dmin, r.dmax, r.dOut = o, dmin, max(dmax, dmin + 1), d
    end
    r.actifs = {}
    r.etire = {}
    local pousse = G.OPT_ETIRE.contour == "pousse"
    local Hp = r.Hp or G.Hauteur(e)
    r.Hp = Hp
    local kP = (pousse and r.passe == "contour") and {} or nil    -- t14e : force du recul de chaque os (appliquée après la boucle)
    local voisins = Reglage("pm", G.POUSSE_MODE) == "voisins"
    local cP = kP and { P = {}, Q = {}, K = {} } or nil           -- t14g-i : positions / écrasements, pour l'écart avec les voisins
    for i = 0, nb - 1 do
        local mt = e:GetBoneMatrix(i)
        if mt then
            local p = mt:GetTranslation() + Z * lift
            if cP then cP.P[i], cP.Q[i] = p, p end
            local sn = ((r.ordre[i] or r.dmin) - r.dmin) / (r.dmax - r.dmin)
            local v = Clamp((t - (TR.expulse + sn * TR.etale)) / TR.vol, 0, 1)    -- 0 : encore dans la gorge ; 1 : à sa place
            if v < 1 then
                local w = 1 - v
                local q, dir
                if v <= 0 then
                    q, dir = Gp, r.dOut
                else
                    local dist = (p - M):Length()
                    local c = (p + M) * 0.5 + Z * (dist * 0.20)
                    local u = 1 - (1 - v) ^ 2                    -- jaillit vite, ralentit en arrivant
                    q = Bez(M, c, p, u)
                    dir = Bez(M, c, p, math.min(u + 0.04, 1)) - q
                    if dir:LengthSqr() < 1e-4 then dir = r.dOut else dir:Normalize() end
                end
                local kr = max(0.05, 1 - 0.93 * w)                -- écrasé en sortant de la gorge...
                local ka = max(0.05, (1 + 1.6 * sin(pi * min(w * 1.3, 1))) * (1 - 0.85 * w))   -- ...étiré en vol, puis vraie taille
                for col = 1, 3 do
                    local cv = Vector(mt:GetField(1, col), mt:GetField(2, col), mt:GetField(3, col))
                    cv = cv * kr + dir * (cv:Dot(dir) * (ka - kr))
                    mt:SetField(1, col, cv.x) mt:SetField(2, col, cv.y) mt:SetField(3, col, cv.z)
                end
                mt:SetTranslation(q)
                -- 02/12 traits noirs : contour coupé tant que la partie est étirée (t12 : plus quand elle est presque reformée,
                -- w = 1 - v : 1 dans la gorge, 0 à sa place ; même seuil que l'aspiration)
                if EstEtire(e, nb, i, w) then
                    r.etire[i] = true
                    if r.passe == "corps" then e.arkNbEtire = (e.arkNbEtire or 0) + 1 end
                elseif r.passe == "masque" then
                    Rien(mt)
                end
                -- t14 : coque du contour reculée tant que la partie est déformée (rampe douce sur w : elle revient en douceur) ;
                -- t14e : recul appliqué après la boucle, étendu aux os voisins (jonctions)
                if cP then cP.Q[i], cP.K[i] = q, kr end
                if kP and not voisins then kP[i] = PousseK(w, Reglage("pw", G.POUSSE_W_RECR), Reglage("pw0", G.POUSSE_W0_RECR)) end
                e:SetBoneMatrix(i, mt)
                if v > 0.05 and #r.actifs < 8 then r.actifs[#r.actifs + 1] = q end
            elseif lift ~= 0 or r.passe == "masque" then
                mt:SetTranslation(p)
                if r.passe == "masque" then Rien(mt) end              -- gabarit : parties étirées seules (t10 : sur place ;
                e:SetBoneMatrix(i, mt)                                -- voile : os inchangés, limité au gabarit)
            end
        end
    end
    if r.passe == "contour" and not pousse then ContourCoupe(e, nb, r.etire) end
    if kP then                                                   -- t14e : recul étendu aux os VOISINS (x 0,8 par anneau) : la
        local adj = Adj(e, nb)                                   -- coque d'une jonction (os reformé collé au flux) recule aussi
        -- t14g : « voisins » : force = écart avec les voisins (les deux os d'une jonction reculent, pas un bloc qui vole d'une pièce)
        if voisins then kP = ForceVoisins(e, nb, cP.P, cP.Q, cP.K) end
        -- t14i : l'anneau de voisins ne passe que par une arête « déchirée » (les deux os ne bougent plus ensemble : écart > G.POUSSE_E0,
        -- à fond à G.POUSSE_E1) : la jonction flux / partie reformée recule, pas la tête qui vole d'une pièce avec ses yeux (t14h :
        -- rayures de la bouche en pointillés à 10,85 s, reculées par l'anneau venu des os des yeux)
        local e0, e1 = Reglage("e0", G.POUSSE_E0), Reglage("e1", G.POUSSE_E1)
        local log, abs = math.log, math.abs
        local function Ecart(i, j)
            local pi_, pj, qi, qj = cP.P[i], cP.P[j], cP.Q[i], cP.Q[j]
            if not (pi_ and pj and qi and qj) then return 0 end
            local dr = (pi_ - pj):Length()
            if dr <= 0.5 then return 0 end
            local s_ = abs(log(max((qi - qj):Length(), 0.01 * dr) / dr)) + abs(log((cP.K[i] or 1) / (cP.K[j] or 1)))
            return Lisse((s_ - e0) / max(e1 - e0, 1e-3))
        end
        -- t14j : deux reculs : celui de l'os lui-même, PETIT (G.POUSSE_D_RECR_PROPRE : la tête qui vole garde les rayures de sa bouche,
        -- des creux peu profonds), et celui de l'anneau, à travers une arête déchirée, GRAND (G.POUSSE_D_RECR : le coin de la jonction)
        local pdRef = Reglage("pd", G.POUSSE_D_RECR)
        local pdo = Reglage("pdo", G.POUSSE_D_RECR_PROPRE or pdRef)
        local anneau = Reglage("pn", voisins and 0 or G.POUSSE_VOISINS_RECR) > 0
        for i = 0, nb - 1 do
            local ko = kP[i] or 0
            local kr_ = 0
            if anneau then
                for _, j in ipairs(adj[i] or {}) do
                    local kj = (kP[j] or 0) * 0.8
                    if kj > kr_ then
                        kj = kj * Ecart(i, j)
                        if kj > kr_ then kr_ = kj end
                    end
                end
            end
            local d = max(ko * (voisins and pdRef or pdo), kr_ * pdRef)
            if d > 0 then
                local mt = e:GetBoneMatrix(i)
                if mt then Pousser(mt, d / pdRef, Hp, pdRef) e:SetBoneMatrix(i, mt) end
            end
        end
    end
end
local function AccrocherRecr(ent)
    if ent.arkGedoRecrCb then return end
    ent.arkGedoRecrCb = true
    ent:AddCallback("BuildBonePositions", function(e, nb)
        local r = e.arkRecr
        if not (r and r.on and r.M) then return end
        local ok, err = pcall(DeformerRecr, e, nb, r)
        if not ok and not r.err then r.err = true print("[fuinjutsu] gedo recracher : " .. tostring(err)) end
    end)
end
-- tout le corps tourné autour d'une arête au sol (copie de la bascule du scellement) : th < 0 = cabré
local function BasculeR(ent, Gb, th)
    local base = ent:GetNetworkAngles() + Angle(0, ent.yawfix or 0, 0)
    local o = ent:GetNetworkOrigin()
    if math.abs(th) < 0.01 or not (Gb.avant and Gb.droite) then return base, o end
    local piv = o + Gb.avant * (th > 0 and (Gb.xf or Gb.H * 0.12) or -(Gb.xb or Gb.H * 0.12))
    local deg = th * (Gb.sgB or 1)
    local f, u = RotD(base:Forward(), Gb.droite, deg), RotD(base:Up(), Gb.droite, deg)
    return f:AngleEx(u), piv + RotD(o - piv, Gb.droite, deg)
end
local MAT_VOILE_R
local function VoileR()
    if MAT_VOILE_R == nil then
        MAT_VOILE_R = CreateMaterial("ark_fj_gedo_recr_voile", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc",
            ["$additive"] = "1", ["$model"] = "1", ["$nocull"] = "1" }) or false
    end
    return MAT_VOILE_R
end
local function AnalyseR(ent)
    local r = ent.arkRecr
    if r.Gb then return r.Gb end
    local ok, Gb = pcall(F.Analyser, ent)
    if not ok or not Gb then
        print("[fuinjutsu] gedo recracher : analyse du bijū impossible (" .. tostring(Gb) .. ")")
        Gb = { H = G.Hauteur(ent), mach = {} }
    end
    r.Gb = Gb
    return Gb
end
local function FinRecr(ent)
    local r = ent.arkRecr
    ent.arkRecr = nil
    if r and r.Gb then for _, m in ipairs(r.Gb.mach or {}) do ent:ManipulateBoneAngles(m.os, angle_zero) end end
    ent:SetRenderOrigin(nil)
    ent:DrawShadow(true)
end
-- appelé par ENT:Draw / DrawTranslucent du bijū (entities/ark_fuinjutsu_biju.lua) : true = le corps est géré ici
function G.DessinerRecrache(ent, flags, trans)
    local s = StatueRecr(ent)
    if not s then
        if ent.arkRecr then FinRecr(ent) end
        return false
    end
    local t0 = T0Recr(s) or 0
    ent.arkRecr = ent.arkRecr or {}
    local r = ent.arkRecr
    if t0 <= 0 then return true end                              -- mudras : il est encore dans la statue (invisible)
    local t = CurTime() - t0
    local Gb = AnalyseR(ent)                                     -- (dès les paumes au sol : pas d'à-coup au moment du flux)
    if t < TR.expulse or trans == true then return true end
    AccrocherRecr(ent)
    ent:DrawShadow(t >= TR.impact)
    local H = Gb.H or G.Hauteur(ent)
    -- il RUGIT : gueule ouverte (mâchoires de l'analyse) et cabré ; à l'impact, petit à-coup vers l'avant
    local rug = Lisse(L(TR.rugit - 0.15, TR.rugit + 0.10, t)) * (1 - Lisse(L(TR.rugit_fin - 0.5, TR.rugit_fin, t)))
    local j = max(rug, 0.35 * Lisse(L(TR.chute - 0.3, TR.chute, t)) * (1 - Lisse(L(TR.impact, TR.impact + 0.3, t))))
    for _, m in ipairs(Gb.mach or {}) do
        local ang = 46 * j * m.sens
        if math.abs(ang) > 0.01 then
            local f, u = RotD(Vector(1, 0, 0), m.axe, ang), RotD(Vector(0, 0, 1), m.axe, ang)
            ent:ManipulateBoneAngles(m.os, f:AngleEx(u))
        else
            ent:ManipulateBoneAngles(m.os, angle_zero)
        end
    end
    local ui = t - TR.impact
    local th = -9 * rug - 1.2 * rug * sin(t * 13) + ((ui > 0 and ui < 0.8) and 4 * sin(math.min(ui / 0.10, 1) * pi / 2) * exp(-ui * 5) or 0)
    local ang, org = BasculeR(ent, Gb, th)
    ent:SetRenderAngles(ang)
    ent:SetRenderOrigin(org)
    local M = PointBouche(s)
    r.t, r.M, r.Gp, r.lift = t, M, Attache(s, "gorge") or M, Leve(t, H)
    local deforme = t < TR.impact + 0.6
    if deforme then                                              -- éclairage fixe pendant qu'il est déformé (même réglage que l'aspiration)
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.80, 0.80, 0.84)
        render.SetModelLighting(BOX_TOP, 1.0, 1.0, 1.03)
        render.SetModelLighting(BOX_BOTTOM, 0.55, 0.55, 0.60)
        render.SetColorModulation(0.84, 0.84, 0.87)
    end
    r.on = deforme
    if deforme then                                              -- 02/12 traits noirs : corps sans contour, contour coupé, voile étiré
        G.DessinerPasses(ent, flags, function(p) r.passe = p end, 0.8 * (1 - Lisse(L(TR.chute, TR.impact + 0.2, t))), { 0.84, 0.84, 0.87 }, true)
    else
        ent:InvalidateBoneCache()
        ent:DrawModel(flags)
    end
    -- voile de chakra violet sur le corps qui se reforme ; il s'éteint après l'atterrissage (le corps redevient opaque)
    local kv = (1 - Lisse(L(TR.impact, TR.impact + 1.3, t))) * (0.75 + 0.25 * sin(t * 15))
    local mv = VoileR()
    if kv > 0.01 and mv then
        if G.OPT_ETIRE.contour == "normal" then                  -- comme la V1 (banc : « actuel »)
            render.MaterialOverride(mv)
            local kf = 1 + 0.6 * (1 - Lisse(L(TR.chute, TR.impact + 0.2, t)))       -- (r2 : le flux étiré, sombre, devient violet)
            render.SetColorModulation(0.36 * kv * kf, 0.16 * kv * kf, 0.80 * kv * min(kf, 1.25))
            ent:DrawModel(flags)
            render.MaterialOverride(nil)
        elseif G.OPT_ETIRE.contour == "pousse" then              -- t14 : le voile de la V1 (même couleur, même kf), coque reculée
            local kf = 1 + 0.6 * (1 - Lisse(L(TR.chute, TR.impact + 0.2, t)))
            render.SetColorModulation(0.36 * kv * kf, 0.16 * kv * kf, 0.80 * kv * min(kf, 1.25))
            if deforme then
                G.DessinerPousse(ent, flags, function(p) r.passe = p end, "!ark_fj_gedo_recr_voile", true)
            else
                render.MaterialOverride(mv)
                ent:DrawModel(flags)
                render.MaterialOverride(nil)
            end
        else                                                     -- 02/12 : sans la coque du contour (elle faisait un halo violet)
            render.SetColorModulation(0.36 * kv, 0.16 * kv, 0.80 * kv)
            G.DessinerSansContour(ent, flags, "!ark_fj_gedo_recr_voile")
        end
    end
    r.passe = nil
    r.on = false
    render.SetColorModulation(1, 1, 1)
    if deforme then render.SuppressEngineLighting(false) end
    if t >= TR.rugit - 0.3 then                                  -- point de la gueule (anneaux du cri)
        local p = F.Bouche and Gb.bouche and F.Bouche(ent, Gb)
        r.gueule = p or (F.PointGueule and F.PointGueule(ent)) or (ent:GetNetworkOrigin() + Z * H * 0.6)
    end
    return true
end

-- cinématique commune : la même pour tous (cl_cine.lua F.CineCourante -> G.CineRecrache ; caméra G.CameraRecr)
function G.CineRecrache(lp, rayon)
    local now = CurTime()
    local best, bd
    for _, s in ipairs(Statues()) do
        if G.EstRecr(s) then
            local b = s:GetNWEntity("ArkGedoBiju")
            local tc, t0 = s:GetNWFloat("ArkGedoCine", 0), s:GetNWFloat("ArkGedoSceau", 0)
            if IsValid(b) and tc > 0 and ((t0 <= 0 and now - tc < 20) or (t0 > 0 and now - t0 < TR.fin)) then
                local d = lp:GetPos():Distance(b:GetPos())
                if lp:GetNWEntity("ArkGedoIncarne") == s then d = 0 end  -- Arkaia : le joueur qui va l'incarner la voit, où qu'il soit
                if (rayon <= 0 or d <= rayon) and (not bd or d < bd) then best, bd = { s = s, b = b, tc = tc }, d end
            end
        end
    end
    if not best then return end
    local pre = F.PRE[best.b]
    if not (pre and pre.cine) then
        local la = best.s:GetNWEntity("ArkGedoLanceur")
        pre = { ply = la, hote = best.s, t = best.tc, cine = F.NouvelEtatCine and F.NouvelEtatCine(la, best.b, best.tc) }
        F.PRE[best.b] = pre
    end
    return { pre = pre, b = best.b }
end
-- le bijū rendu est créé dans le même paquet que le message de la cinématique (le client ne le connaît pas encore) : la cinématique est
-- annoncée ici dès que l'entité arrive ; et sa boîte de rendu couvre la statue (il sort de sa bouche)
hook.Add("Think", "ArkFuinjutsuGedo_RecrCine", function()
    for _, s in ipairs(Statues()) do
        if G.EstRecr(s) then
            local b = s:GetNWEntity("ArkGedoBiju")
            local tc = s:GetNWFloat("ArkGedoCine", 0)
            if IsValid(b) and tc > 0 and CurTime() - tc < 25 then
                if not F.PRE[b] then
                    local la = s:GetNWEntity("ArkGedoLanceur")
                    F.PRE[b] = { ply = la, hote = s, t = tc, cine = F.NouvelEtatCine and F.NouvelEtatCine(la, b, tc) }
                end
                if b.arkRecrRB ~= s then
                    b.arkRecrRB = s
                    local mn, mx = b:GetRenderBounds()
                    local o = b:GetPos()
                    local sp = s:GetNWVector("ArkGedoBase", s:GetPos())
                    local hk = Hk(s)
                    local a1, a2 = o + mn, o + mx
                    local lo = Vector(min(a1.x, sp.x - hk), min(a1.y, sp.y - hk), min(a1.z, sp.z - 50))
                    local hi = Vector(max(a2.x, sp.x + hk), max(a2.y, sp.y + hk), max(a2.z, sp.z + hk * 1.3))
                    b:SetRenderBoundsWS(lo, hi)
                end
            end
        end
    end
end)

-- secousse : monte quand la bouche s'ouvre, forte pendant le flux, gros coup à l'atterrissage, puis au cri
local function SecousseRecr(s, t)
    local k = 0
    if t >= TR.ouvre and t < TR.expulse then k = k + 0.12 + 0.40 * Lisse(L(TR.ouvre, TR.expulse, t)) end
    if t >= TR.expulse and t < TR.chute then k = k + 0.62 + 0.9 * Imp(t - TR.expulse) end
    if t >= TR.impact then k = k + 2.3 * exp(-(t - TR.impact) * 4.0) end
    if t >= TR.rugit then k = k + 1.5 * exp(-(t - TR.rugit) * 1.8) end
    if k <= 0.01 then return Vector() end
    local A = Hk(s) * 0.012 * k
    local n = CurTime() * 31
    return Vector(sin(n * 1.3) + sin(n * 2.9) * 0.5, cos(n * 1.7) + sin(n * 3.3) * 0.5, sin(n * 2.3)) * A
end
function G.CameraRecr(c, st, s)
    local t0 = s:GetNWFloat("ArkGedoSceau", 0)
    if t0 <= 0 then return end
    local ts = CurTime() - t0
    if ts < G.SCEAU_T.monte - 0.05 then return end               -- signes, paumes au sol, tracé : plans de l'aspiration (validés)
    local b = c.b
    local f0 = st.f0
    local r0 = Vector(f0.y, -f0.x, 0)
    st.gS = s:GetNWVector("ArkGedoBase", s:GetPos())
    st.gK, st.gF = Hk(s), s:GetForward()
    if (s.Profondeur and s:Profondeur() or 0) < 20 then st.gM = PointBouche(s) st.gO = Attache(s, "oeil_1") or Attache(s, "oeil") end
    if IsValid(b) then st.gB = b:GetNetworkOrigin() st.gH = G.Hauteur(b) end
    local Sp, Hh, sf = st.gS, st.gK, st.gF
    local B = st.gB or (st.p0 + f0 * 1300)
    local H = st.gH or 600
    local M = st.gM or (Sp + sf * Hh * 0.15 + Z * Hh * 0.68)
    local O = st.gO or (M + Z * Hh * 0.06)
    local d = Sp - B
    d.z = 0
    d:Normalize()
    local side = d:Cross(Z)
    if side:Dot(r0) < 0 then side = -side end
    local sh = SecousseStatue(s) + SecousseRecr(s, ts)
    if ts < 3.3 then                                             -- pof ! grande brume, elle y apparaît (de côté, large)
        local k = K(G.SCEAU_T.monte, 3.3, ts)
        return Plan(Sp + side * (Hh * (2.30 - 0.20 * k)) - d * (Hh * 0.60) + Z * (Hh * 0.42) + sh, Sp + Z * (Hh * 0.40), 70)
    elseif ts < TR.ouvre then                                    -- ses yeux DÉJÀ OUVERTS regardent le lanceur (de face, lente avancée)
        local k = K(3.3, TR.ouvre, ts)
        return Plan(O + sf * (Hh * (0.42 - 0.07 * k)) + Z * (Hh * 0.012) + sh, O - Z * (Hh * 0.01), 46)
    elseif ts < TR.expulse then                                  -- la bouche s'ouvre, le chakra monte (3/4 avant)
        local k = K(TR.ouvre, TR.expulse, ts)
        return Plan(M + sf * (Hh * (0.62 - 0.10 * k)) + side * (Hh * 0.34) + Z * (Hh * 0.03) + sh, M + Z * (Hh * 0.01), 54)   -- (r2 : plus près)
    elseif ts < TR.expulse + 1.3 then                            -- le flux jaillit de la bouche, vers le lanceur
        local k = K(TR.expulse, TR.expulse + 1.3, ts)
        local cible = B + Z * (H * 0.45)
        return Plan(M + sf * (Hh * 0.50) + side * (Hh * (1.30 + 0.10 * k)) + Z * (Hh * 0.08) + sh, M + (cible - M) * (0.25 + 0.20 * k), 64)
    elseif ts < TR.impact + 0.5 then                             -- profil large : il se reforme, tombe lourdement
        local mm = B * 0.5 + M * 0.5
        local D = (M - B):Length()
        local k = K(TR.expulse + 1.3, TR.impact + 0.5, ts)
        return Plan(mm + side * (D * (1.18 - 0.06 * k) + Hh * 0.25) + Z * (Hh * 0.02) + sh, mm - Z * (Hh * 0.10), 62)
    elseif ts < TR.rugit_fin then                                -- il RUGIT : de face, côté lanceur, en contre-plongée, la statue derrière
        local k = K(TR.impact + 0.5, TR.rugit_fin, ts)
        return Plan(B - d * (H * (1.65 - 0.15 * k)) + side * (H * 0.75) + Z * (H * 0.20) + sh, B + Z * (H * 0.58) + d * (H * 0.30), 60)
    elseif ts < TR.ferme + 0.8 then                              -- ses yeux se FERMENT, la bouche se referme (de face)
        local k = K(TR.rugit_fin, TR.ferme + 0.8, ts)
        return Plan(O + sf * (Hh * (0.40 - 0.05 * k)) + Z * (Hh * 0.012) + sh, O * 0.8 + M * 0.2, 46)   -- (r2 : gros plan)
    end
    local k = K(TR.ferme + 0.8, TR.fin, ts)                      -- large : pof, elle disparaît, le sceau s'efface ; le bijū reste, debout
    return Plan(B - d * (H * (2.30 + 0.10 * k)) + side * (H * 1.30) + Z * (H * 0.60) + sh, (B + Sp) * 0.5 + Z * (Hh * 0.30), 64)
end

-- effets dessinés : aura de la statue et de la bouche, le FLUX (faisceaux qui filent de la bouche vers lui), anneaux au sol, anneaux du cri
hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsuGedo_Recr", function(depth, sky)
    if sky or depth or G.RECR_SANSFX or ARK_KIRI_RENDU then return end
    local now = CurTime()
    for _, s in ipairs(Statues()) do
        local t0 = T0Recr(s)
        local b = t0 and s:GetNWEntity("ArkGedoBiju")
        if t0 and IsValid(b) then
            local t = now - t0
            local pf = s:GetNWFloat("ArkGedoPofFin", 0)
            local vis = not (pf > 0 and now > pf + 0.12) and t >= TR.apparait
            local I = vis and IntRecr(t) or 0
            local Hh, Hk_ = Hs(s), Hk(s)
            local M = PointBouche(s)
            local H = G.Hauteur(b)
            local o = b:GetNetworkOrigin()
            local pu = 0.85 + 0.15 * sin(now * 9)
            if I > 0.01 then                                     -- aura de la bouche et de la statue
                render.SetMaterial(MAT_LUEUR)
                render.DrawSprite(M, Hh * 0.34 * I * pu, Hh * 0.34 * I * pu, Color(140, 70, 255, 175 * I))
                render.DrawSprite(M, Hh * 0.06 * I, Hh * 0.06 * I, Color(225, 200, 255, 190 * I))
                local base = s:GetNWVector("ArkGedoBase", s:GetPos())
                render.DrawSprite(base + Z * Hk_ * 0.55, Hk_ * 2.0 * pu, Hk_ * 2.2 * pu, Color(110, 50, 220, 90 * I))
                if t >= TR.expulse - 0.2 and MAT_PINCE and not MAT_PINCE:IsError() then   -- l'air tremble devant la bouche
                    render.UpdateRefractTexture()
                    render.SetMaterial(MAT_PINCE)
                    local rr = Hh * (0.20 + 0.04 * sin(t * 13)) * I
                    render.DrawSprite(M + s:GetForward() * Hh * 0.04, rr, rr, Color(255, 255, 255, 255))
                end
            end
            -- le FLUX : de la bouche au corps qui se reforme (arc), front qui part de la bouche, puis il se détache de la bouche
            local fr = Lisse(L(TR.expulse, TR.expulse + 0.35, t))
            local u0 = Lisse(L(TR.chute - 0.45, TR.chute + 0.15, t))
            if vis and fr > 0.01 and u0 < 0.99 then
                local Ct = o + Z * (H * (0.45 + G.LEVE_RECR))
                local dist = (Ct - M):Length()
                local cc = (M + Ct) * 0.5 + Z * (dist * 0.20)
                local N = 24
                render.SetMaterial(MAT_FLUX)
                for pass = 1, 3 do
                    local larg = ({ H * 0.30, H * 0.15, H * 0.050 })[pass]
                    local col = ({ { 70, 30, 160, 120 }, { 120, 55, 230, 170 }, { 200, 160, 255, 210 } })[pass]
                    render.StartBeam(N + 1)
                    for i = 0, N do
                        local u = u0 + (fr - u0) * i / N
                        local q = Bez(M, cc, Ct, u)
                        local ka = (1 - u0) * (1 - 0.45 * u)
                        render.AddBeam(q, larg * (0.75 + 0.25 * sin(u * 18 - now * 14)) * (1 - 0.35 * u), u * 4 - now * 3.2,
                            Color(col[1], col[2], col[3], col[4] * ka))
                    end
                    render.EndBeam()
                end
                render.SetMaterial(MAT_LUEUR)                      -- impulsions de chakra qui filent vers lui
                for jj = 0, 7 do
                    local u = u0 + (fr - u0) * ((now * 1.3 + jj / 8) % 1)
                    local tl = H * (0.05 + 0.03 * sin(u * pi))
                    render.DrawSprite(Bez(M, cc, Ct, u), tl, tl, Color(170, 105, 255, 220 * (1 - u0)))
                end
            end
            -- ATTERRISSAGE : onde au sol (chakra violet) et anneau de poussière
            local ui = t - TR.impact
            if ui > 0 and ui < 1.1 then
                render.SetMaterial(MAT_ANNEAU)
                for jj, def in ipairs({ { 0, Color(175, 115, 255), 2.8 }, { 0.10, Color(215, 200, 185), 2.2 } }) do
                    local k = L(def[1], def[1] + 0.85, ui)
                    if k > 0 and k < 1 then
                        local rr = H * (0.35 + def[3] * (1 - (1 - k) ^ 2))
                        local cl = def[2]
                        render.DrawQuadEasy(o + Z * (4 + jj), Z, rr, rr, Color(cl.r, cl.g, cl.b, 200 * (1 - k) ^ 1.5), 0)
                    end
                end
            end
            -- le CRI : anneaux qui sortent de sa gueule + onde au sol tout autour
            local uc = t - TR.rugit
            local r = b.arkRecr
            if uc > 0 and uc < 1.4 then
                render.SetMaterial(MAT_ANNEAU)
                local g = (r and r.gueule) or (o + Z * H * 0.6)
                local nv = EyePos() - g
                nv:Normalize()
                for _, dt in ipairs({ 0, 0.16, 0.32 }) do
                    local k = L(dt, dt + 0.7, uc)
                    if k > 0 and k < 1 then
                        local rr = H * (0.10 + 1.40 * (1 - (1 - k) ^ 2.2))
                        render.DrawQuadEasy(g, nv, rr, rr, Color(200, 225, 255, 190 * (1 - k) ^ 1.6), 0)
                    end
                end
                local k = L(0.02, 1.2, uc)
                if k > 0 and k < 1 then
                    local rr = H * (0.4 + 3.0 * (1 - (1 - k) ^ 2))
                    render.DrawQuadEasy(o + Z * 6, Z, rr, rr, Color(190, 220, 255, 170 * (1 - k) ^ 1.5), 0)
                end
            end
        end
    end
end)

-- particules et post-process : poussière soufflée tout autour de la statue, volutes de chakra qui sortent de la bouche, traînées des
-- morceaux, poussière de l'atterrissage et du cri
local function PFXRecr()
    local P = ARK_POSTFX
    if not (P and P.DefinirProfil and P.Declencher) then return end
    if G.PFX_RECR_OK then return P end
    G.PFX_RECR_OK = true
    P.DefinirProfil("fj_gedo_recr_jet", { rayon = 6000, anti_doublon = 2, duree_max = 1.5, leger = true,
        pistes = {
            { "zoom", t = 0, monte = 0.04, tenue = 0.08, descente = 0.5, force = 0.05 },
            { "radial", t = 0, monte = 0.03, tenue = 0.20, descente = 0.5, force = 0.04 },
            { "lignes", t = 0, monte = 0.03, tenue = 0.25, descente = 0.4, force = 0.7 },
            { "secousse", t = 0, monte = 0, tenue = 0.2, descente = 0.6, amp = 0.02, freq = 12, roulis = 0.8, coup = 0.025 },
        } })
    P.DefinirProfil("fj_gedo_recr_impact", { rayon = 6000, anti_doublon = 2, duree_max = 2.0, couleur_defaut = { 210, 190, 255 },
        pistes = {
            { "secousse", t = 0, monte = 0, tenue = 0.25, descente = 0.9, amp = 0.045, freq = 13, roulis = 1.5, coup = 0.05 },
            { "zoom", t = 0, monte = 0.03, tenue = 0.06, descente = 0.5, force = 0.07 },
            { "radial", t = 0, monte = 0.02, tenue = 0.08, descente = 0.4, force = 0.05 },
            { "onde", t = 0, duree = 0.9, rayon = 1400, force = 0.07, hauteur = 0 },
            { "poussiere", t = 0.03, duree = 1.4, n = 26, eclats = 0.4 },
            { "vignette", t = 0, monte = 0.08, tenue = 0.4, descente = 0.6, force = 0.40 },
        } })
    return P
end
local emR
local function Fumee(p, vel, die, a, s0, s1, r_, g_, b_, glow)
    local q = emR:Add(glow and "sprites/light_glow02_add" or "particle/particle_smokegrenade", p)
    if not q then return end
    q:SetVelocity(vel)
    q:SetDieTime(die)
    q:SetStartAlpha(a) q:SetEndAlpha(0)
    q:SetStartSize(s0) q:SetEndSize(s1)
    q:SetColor(r_, g_, b_)
    q:SetAirResistance(glow and 0 or 45)
    if not glow then q:SetRoll(math.Rand(0, 6)) q:SetRollDelta(math.Rand(-0.6, 0.6)) end
end
hook.Add("Think", "ArkFuinjutsuGedo_RecrFx", function()
    if G.RECR_SANSFX then return end
    local now = CurTime()
    for _, s in ipairs(Statues()) do
        local t0 = T0Recr(s)
        local b = t0 and s:GetNWEntity("ArkGedoBiju")
        if t0 and IsValid(b) then
            local t = now - t0
            local pf = s:GetNWFloat("ArkGedoPofFin", 0)
            local I = (pf > 0 and now > pf) and 0 or IntRecr(t)
            local Hk_ = Hk(s)
            local base = s:GetNWVector("ArkGedoBase", s:GetPos())
            local M = PointBouche(s)
            local H = G.Hauteur(b)
            local o = b:GetNetworkOrigin()
            emR = emR or ParticleEmitter(base, false)
            local r = b.arkRecr
            if I > 0.05 and (s.arkRecrN or 0) < now then
                s.arkRecrN = now + 0.02 / I
                local an = math.Rand(0, 2 * pi)                    -- poussière soufflée tout autour de la statue
                local dd = Vector(cos(an), sin(an), 0)
                Fumee(base + dd * (Hk_ * math.Rand(0.35, 0.85)) + Z * 8, dd * math.Rand(300, 650) * I + Z * math.Rand(20, 80),
                    math.Rand(1.0, 1.6), 100 * I, Hk_ * 0.05, Hk_ * 0.20, 150, 132, 110)
                local flux = t >= TR.expulse and t < TR.chute + 0.2      -- volutes de chakra : de la bouche vers lui
                local cible = flux and (o + Z * H * (0.45 + G.LEVE_RECR)) or (M + s:GetForward() * Hk_ * 0.35 + Z * Hk_ * 0.05)
                local v = cible - M
                local dist = v:Length()
                local e_ = flux and H or Hk_
                Fumee(M + VectorRand() * Hk_ * 0.03, v * math.Rand(0.9, 1.4) + VectorRand() * dist * 0.06, math.Rand(0.7, 1.0),
                    170 * I, e_ * 0.09, e_ * 0.02, 70, 30, 140)
                Fumee(M, v * math.Rand(1.2, 1.7), math.Rand(0.55, 0.8), 200 * I, e_ * 0.025, e_ * 0.006, 165, 100, 255, true)
                -- (r2) le chakra MONTE autour d'elle : volutes violet sombre et étincelles sur tout le haut du corps, qui s'élèvent
                local an2 = math.Rand(0, 2 * pi)
                local d2 = Vector(cos(an2), sin(an2), 0)
                local p2 = base + d2 * (Hk_ * math.Rand(0.15, 0.45)) + Z * (Hk_ * math.Rand(0.25, 0.95))
                Fumee(p2, d2 * Hk_ * math.Rand(0.05, 0.20) + Z * Hk_ * math.Rand(0.25, 0.55), math.Rand(0.8, 1.3), 120 * I, Hk_ * 0.05,
                    Hk_ * 0.16, 80, 35, 160)
                Fumee(p2 + VectorRand() * Hk_ * 0.05, Z * Hk_ * math.Rand(0.3, 0.7) + VectorRand() * Hk_ * 0.05, math.Rand(0.5, 0.8),
                    220 * I, Hk_ * 0.014, Hk_ * 0.003, 175, 110, 255, true)
            end
            if r and r.actifs and #r.actifs > 0 and t < TR.chute + 0.1 and (b.arkRecrN2 or 0) < now then   -- traînées des morceaux
                b.arkRecrN2 = now + 0.025
                for _ = 1, 2 do
                    Fumee(r.actifs[math.random(#r.actifs)] + VectorRand() * H * 0.05, VectorRand() * H * 0.05, math.Rand(0.35, 0.5),
                        200, H * 0.035, H * 0.006, 180, 120, 255, true)
                end
            end
            if t >= TR.expulse and t < TR.expulse + 0.5 and not s.arkRecrJet then
                s.arkRecrJet = true
                local P = PFXRecr()
                if P then pcall(P.Declencher, "fj_gedo_recr_jet", M, Hk_ * 6, s) end
            end
            if t >= TR.impact and t < TR.impact + 0.5 and not s.arkRecrImpact then        -- ATTERRISSAGE : anneau de poussière
                s.arkRecrImpact = true
                for _ = 1, 48 do
                    local an = math.Rand(0, 2 * pi)
                    local dd = Vector(cos(an), sin(an), 0)
                    Fumee(o + dd * (H * math.Rand(0.25, 0.6)) + Z * 10, dd * math.Rand(400, 950) + Z * math.Rand(30, 170),
                        math.Rand(1.4, 2.4), 170, H * 0.08, H * math.Rand(0.25, 0.40), 150, 132, 110)
                end
                local P = PFXRecr()
                if P then pcall(P.Declencher, "fj_gedo_recr_impact", o + Z * H * 0.2, H * 6, b) end
            end
            if t >= TR.rugit and t < TR.rugit + 0.5 and not s.arkRecrCri then             -- le CRI : poussière soufflée, post-process du cri
                s.arkRecrCri = true
                for _ = 1, 30 do
                    local an = math.Rand(0, 2 * pi)
                    local dd = Vector(cos(an), sin(an), 0)
                    Fumee(o + dd * (H * math.Rand(0.4, 0.8)) + Z * 10, dd * math.Rand(500, 1000) + Z * math.Rand(20, 90),
                        math.Rand(1.2, 2.0), 140, H * 0.07, H * math.Rand(0.22, 0.34), 155, 138, 116)
                end
                local a = { biju = b, G = (r and r.Gb) or { H = H } }
                if F.Declencher then F.Declencher("fj_cri", (r and r.gueule) or (o + Z * H * 0.6), a, H * 4) end
                if F.Aberration then pcall(F.Aberration, a, 1.0, 0.45) end
            end
        end
    end
end)

-- 08/12 : surveillance FPS (ark_core/sh_ark_fps_surveillance.lua), 4 fois par seconde : une statue recrache un bijū. La statue
-- elle-meme (aspiration comprise) est suivie par sa classe d'entite.
ARK_FPSSURV_SONDES = ARK_FPSSURV_SONDES or {}
ARK_FPSSURV_SONDES.fuinjutsu_gedo = function(Marquer)
    for _, s in ipairs(Statues()) do
        if G.EstRecr(s) then Marquer("fuinjutsu:gedo_recr") return end
    end
end

