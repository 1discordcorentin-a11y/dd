-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_styles_boucle.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── STYLES D'ANIMATION : LA PARTIE QUI BOUCLE VRAIMENT (client) ──────────────
--
--  12/12/2026 (Toshi : « certaines animations bouclent, on voit la fin puis le début ; quand tu cours on voit le début
--  de la course et la fin de la course alors que tu es encore en train de courir ; pareil sur les postures »).
--
--  Beaucoup de séquences du catalogue (sh_styles_catalogue.lua) viennent de jeux où elles portent aussi leur entrée et
--  leur sortie : le départ de la course, l'arrêt, l'installation dans la pose. Rejouées de 0 à 1 en boucle, on voit
--  l'arrêt puis le départ à chaque tour.
--
--  On MESURE donc, une fois par (modèle, séquence), la fenêtre [a, b] du cycle dont la fin retombe sur le début :
--  60 poses échantillonnées sur un modèle caché, os relevés par rapport au bassin. On cherche la période du régime
--  établi (le décalage dont les poses se répètent le mieux : les foulées se répètent, le départ et l'arrêt non), on
--  garde la plus longue suite d'instants qui se retrouvent une période plus tôt ou plus tard, puis un nombre entier de
--  périodes au meilleur raccord (poses ET élans). Si le clip entier est un seul cycle, rien ne change. La cadence (sh_styles_anim.lua) et l'aperçu du menu (cl_styles_menu.lua) ne jouent ensuite que [a, b].
--
--  COÛT. Rien par image pour les joueurs sans style. La mesure se fait en tâche de fond, 6 poses par image (une
--  séquence = 10 images), une seule fois par séquence et par modèle pour la session ; ensuite une lecture de table.

ARK_STYLES = ARK_STYLES or {}
local S = ARK_STYLES

local N = 60                 -- poses échantillonnées sur le cycle
local PAR_IMAGE = 6          -- poses mesurées par image
local MARGE = 4              -- (u²/os) écart toléré même pour un raccord parfait (tremblement de mesure)

local OS = {
    "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Head1",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_R_Calf",
}

local fenetres = {}          -- [modele .. "#" .. seq] = { a, b } ; false = rien à changer
local infos = {}             -- [cle] = { nom, duree, boucle (drapeau du modele), raison, raccord } : commande de diagnostic
local file, enFile = {}, {}  -- mesures demandées
local cs, travail             -- modèle caché, mesure en cours

local function Cle(modele, seq) return modele .. "#" .. seq end

--- Fenêtre [a, b] du cycle à jouer pour cette séquence sur ce modèle, ou nil (clip entier, ou mesure pas encore faite)
function S.Fenetre(modele, seq)
    if not modele or not seq or seq < 0 then return nil end
    local k = Cle(modele, seq)
    local f = fenetres[k]
    if f then return f[1], f[2] end
    if f == nil and not enFile[k] then
        enFile[k] = true
        file[#file + 1] = { k = k, modele = modele, seq = seq }
    end
    return nil
end

local function Commencer(t)
    if not IsValid(cs) then
        cs = ClientsideModel(t.modele, RENDERGROUP_OTHER)
        if not IsValid(cs) then return false end
        cs:SetNoDraw(true)
        cs:SetPos(vector_origin)
        cs:SetAngles(angle_zero)
    elseif cs:GetModel() ~= t.modele then
        cs:SetModel(t.modele)
    end
    cs:ResetSequence(t.seq)
    cs:SetPlaybackRate(0)
    cs:SetPoseParameter("move_x", 1)
    cs:SetPoseParameter("move_y", 0)
    t.os = {}
    for i, nom in ipairs(OS) do
        local id = cs:LookupBone(nom)
        if id then t.os[#t.os + 1] = id end
    end
    if #t.os < 6 then return false end
    local info = cs.GetSequenceInfo and cs:GetSequenceInfo(t.seq)
    infos[t.k] = { nom = cs:GetSequenceName(t.seq), duree = cs:SequenceDuration(t.seq),
                   boucle = info and info.flags and bit.band(info.flags, 1) ~= 0 }
    t.poses, t.i = {}, 0
    return true
end

-- une pose : positions des os par rapport au bassin (déplacement au sol retiré), à plat dans une table de nombres
local function Echantillonner(t)
    cs:SetCycle(t.i / N)
    cs:InvalidateBoneCache()
    cs:SetupBones()
    local m0 = cs:GetBoneMatrix(t.os[1])
    if not m0 then return false end
    local b = m0:GetTranslation()
    local p = {}
    for j = 1, #t.os do
        local m = cs:GetBoneMatrix(t.os[j])
        if not m then return false end
        local v = m:GetTranslation()
        p[#p + 1] = v.x - b.x
        p[#p + 1] = v.y - b.y
        p[#p + 1] = (j == 1) and v.z or (v.z - b.z)
    end
    t.poses[t.i + 1] = p
    return true
end

local function Ecart(p, q)
    local s = 0
    for i = 1, #p do local d = p[i] - q[i] s = s + d * d end
    return s
end

-- vitesse de la pose a l'instant i (difference centree, bornee aux extremites)
local function Vitesse(P, i)
    local a, b = P[math.max(i - 1, 0) + 1], P[math.min(i + 1, N) + 1]
    local v = {}
    for k = 1, #a do v[k] = b[k] - a[k] end
    return v
end

local function Conclure(t)
    local P = t.poses
    local nb = #P[1]
    local marge = MARGE * #t.os
    -- 0. ampleur du mouvement : ecart moyen de chaque pose a la pose moyenne
    local moy = {}
    for k = 1, nb do moy[k] = 0 end
    for i = 1, N + 1 do for k = 1, nb do moy[k] = moy[k] + P[i][k] / (N + 1) end end
    local var = 0
    for i = 1, N + 1 do var = var + Ecart(P[i], moy) / (N + 1) end
    t.raccord = Ecart(P[1], P[N + 1]) / var             -- ecart fin / debut, en part de l'ampleur du mouvement
    if var < marge then t.raison = "pose figee" return false end               -- pose quasi figee : rien a boucler
    -- elans (vitesses) de chaque pose, ramenes a la meme echelle que les poses : deux poses symetriques autour d'un
    -- geste (le bras qui monte, puis qui redescend) se ressemblent mais n'ont pas le meme elan
    local V, varV = {}, 0
    for i = 0, N do V[i] = Vitesse(P, i) end
    local nulle = {}
    for k = 1, nb do nulle[k] = 0 end
    varV = 0
    for i = 0, N do varV = varV + Ecart(V[i], nulle) / (N + 1) end
    local wV = varV > 0 and var / varV or 0
    local function Dist(a, b) return Ecart(P[a + 1], P[b + 1]) + wV * Ecart(V[a], V[b]) end
    -- 1. la periode du regime etabli : le decalage T (au moins 15 % du clip) dont les poses se repetent le mieux.
    --    Une course qui part et s'arrete repete ses foulees, pas son depart ni son arret.
    --    Score d'un decalage = le 30e centile des ecarts (le regime etabli peut n'occuper qu'une partie du clip) ; au
    --    plus 60 % du clip, pour garder assez de paires (sinon le depart et l'arret, tous deux debout, se « repetent »).
    local tMin, tMax = math.ceil(N * 0.15), math.floor(N * 0.6)
    local score = {}
    local best = math.huge
    for T = tMin, tMax do
        local e = {}
        for i = 0, N - T do e[#e + 1] = Dist(i, i + T) end
        table.sort(e)
        score[T] = e[math.max(1, math.floor(#e * 0.3))]
        if score[T] < best then best = score[T] end
    end
    -- aucune repetition franche : le clip est un seul cycle (posture, course sans depart ni arret), on n'y touche pas
    if best > var * 0.15 + marge then t.raison = "un seul cycle" return false end
    local T
    for k = tMin, tMax do if score[k] <= best * 1.2 + marge then T = k break end end
    if not T then t.raison = "pas de periode" return false end
    -- 2. instants du regime etabli : ceux dont la pose se retrouve une periode plus tot ou plus tard
    local seuil = var * 0.15 + marge
    local ok = {}
    for i = 0, N do
        local e = math.huge
        if i + T <= N then e = Dist(i, i + T) end
        if i - T >= 0 then e = math.min(e, Dist(i, i - T)) end
        ok[i] = e <= seuil
    end
    local lo, hi, s
    for i = 0, N + 1 do
        if i <= N and ok[i] then
            s = s or i
        elseif s then
            if not lo or (i - 1 - s) > (hi - lo) then lo, hi = s, i - 1 end
            s = nil
        end
    end
    if not lo or hi - lo < T then t.raison = "regime trop court" return false end
    -- tout le clip est en regime etabli et sa fin rejoint son debut : il boucle deja bien
    if lo <= 1 and hi >= N - 1 and Dist(0, N) <= seuil then t.raison = "boucle deja" return false end   -- (elan des bouts : mesure d un seul cote)
    -- 3. la fenetre : un nombre entier de periodes dans le regime etabli, au meilleur raccord (poses ET elans)
    local Cout = Dist
    local k = math.floor((hi - lo) / T)
    local bi, bc
    for d = -1, 1 do                                    -- la periode mesuree a un echantillon pres
        local L = k * (T + d)
        if L >= T and L <= hi - lo then
            for a = lo, hi - L do
                local c = Cout(a, a + L)
                if not bc or c < bc then bi, bc, t.L = a, c, L end
            end
        end
    end
    if not bi then t.raison = "pas de raccord" return false end
    local bj = bi + t.L
    if bi == 0 and bj == N then t.raison = "boucle deja" return false end
    t.raison = string.format("periode %.2f", T / N)
    return { bi / N, bj / N }
end

hook.Add("Think", "ARK_Styles_Boucle", function()
    if not travail then
        if #file == 0 then return end
        travail = table.remove(file, 1)
        if not Commencer(travail) then
            fenetres[travail.k] = false
            travail = nil
            return
        end
    end
    local t = travail
    for _ = 1, PAR_IMAGE do
        if t.i > N then break end
        if not Echantillonner(t) then
            fenetres[t.k] = false
            travail = nil
            return
        end
        t.i = t.i + 1
    end
    if t.i > N then
        fenetres[t.k] = Conclure(t)
        local i = infos[t.k]
        if i then i.raison, i.raccord = t.raison, t.raccord end
        travail = nil
        if #file == 0 and IsValid(cs) then cs:Remove() cs = nil end
    end
end)

--- Garde le cycle d'une entité dans la fenêtre de sa séquence (joueurs et aperçu du menu). Une séquence sans
--- fenêtre est relancée à sa fin (sinon figée sur sa dernière image quand le clip n'a pas le drapeau de boucle).
--- 22/12/2026 (staff : « les animations de déplacement se relancent en boucle, saccades ») : le fondu de la couche de
--- base (ark_anims/cl_fondu.lua, FonduBase) prenait ce retour en arrière pour une RELANCE de la séquence. Il rejouait
--- alors l'ancienne phase par-dessus à plein poids pendant 0,25 s, et elle continuait au-delà de b, dans l'arrêt du clip
--- (exactement ce que la fenêtre retire). À chaque tour, la course montrait un bout d'arrêt. On lui dit le recul.
local function Reboucler(ent, nouveau, c)
    ent:SetCycle(nouveau)
    if ARK_FONDU and ARK_FONDU.Reboucle then ARK_FONDU.Reboucle(ent, c - nouveau) end
end
function S.TenirBoucle(ent, seq, relancer)
    local a, b = S.Fenetre(ent:GetModel(), seq)
    local c = ent:GetCycle()
    if a then
        if c >= b then Reboucler(ent, math.min(a + (c - b), b), c)
        elseif c < a then ent:SetCycle(a) end
    elseif relancer and c >= 0.99 then
        Reboucler(ent, 0, c)
    end
end

concommand.Add("ark_styles_boucles", function()
    local n = 0
    for k, f in pairs(fenetres) do
        n = n + 1
        local i = infos[k] or {}
        local d = i.duree or 0
        print(string.format("%-42s %5.2fs %-9s %-26s %-18s raccord fin/debut %3.0f%%",
            i.nom or k, d, i.boucle and "BOUCLE" or "sans", f and string.format("joue %.2f -> %.2f (%.2fs)", f[1], f[2], (f[2] - f[1]) * d) or "clip entier",
            i.raison or "?", (i.raccord or 0) * 100))
    end
    print(n .. " sequence(s) mesuree(s), " .. #file .. " en attente")
end)

