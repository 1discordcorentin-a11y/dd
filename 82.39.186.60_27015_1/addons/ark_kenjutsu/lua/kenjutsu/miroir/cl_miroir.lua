-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/miroir/cl_miroir.lua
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

-- LE MIROIR DU SOUVERAIN, RENDU. Un seul dessin du bouclier, ou qu'il soit :
--   au repos (objet equipe, arme pas en main, ou course de chakra) : a sa place, ceinture par defaut, tout petit ;
--     le lieu, la place et la taille se reglent au gizmo de l'inventaire (MI.Editeur, fin du fichier) ;
--   degainer : il se defait de sa place dans le sable et se forme au bras gauche, de bas en haut ; ranger : l'inverse ;
--   en main : tenu au bras gauche comme Leona (sangle sur l'avant-bras), leve devant pendant la garde.
-- Plus : les quatre pierres (charge), le mur de sable de la garde (il s'amincit avec la jauge), la poussee, le dome de
-- la Couronne Imperiale (il palit a mesure qu'il encaisse, puis eclate), la vague du Sable Reflechi, les eclats.
-- OPTIMISATION.md : matrices, couleurs et sommets reutilises ; listes tenues par les dessins et les evenements reseau,
-- jamais par un balayage des joueurs a chaque image. Seules les particules (effets courts) allouent.
local MI = ARK_MIROIR

local FX = "slayn/arkaia/arkaia_miroir_souverain/"
local MAT_DOME = Material(FX .. "fx_dome")
local MAT_GRILLE = Material(FX .. "fx_grille")
local MAT_SPIRALE = Material(FX .. "fx_spirale")
local MAT_VAGUE = Material(FX .. "fx_vague")
local MAT_VAGUE_LUEUR = Material(FX .. "fx_vague_lueur")
local MAT_GRAIN = Material(FX .. "fx_grain")
local MAT_POUSSIERE = Material(FX .. "fx_poussiere")
local MAT_ONDE = Material(FX .. "fx_onde")

local ECH = 0.72                         -- $scale du modele
local R_BOUCLIER = 21.3 * ECH            -- rayon de la jante
local UP = Vector(0, 0, 1)

-- pierres (repere du modele, deja a l'echelle) : les quatre grandes s'allument avec la charge (bas, gauche, droite, haut)
local PIERRES_CHARGE = {
    Vector(4.9, 0, -19.1) * ECH, Vector(4.9, -19.1, 0) * ECH, Vector(4.9, 19.1, 0) * ECH, Vector(4.9, 0, 19.1) * ECH,
}
local PIERRES_AUTRES = {
    Vector(2.3, 0, -30.6) * ECH, Vector(2.5, 15.6, -19.75) * ECH, Vector(2.5, -15.6, -19.75) * ECH,
}

local em
local function Emetteur(pos)
    if not em then em = ParticleEmitter(pos, false) end
    if em then em:SetPos(pos) end
    return em
end

local function Lisse(k)
    k = math.Clamp(k, 0, 1)
    return k * k * (3 - 2 * k)
end

-- lacet du porteur tel qu'il est dessine (un bot rend GetAngles 0 cote client ; un modele client n'a pas
-- d'angles de rendu : ses angles tout court)
local function Lacet(e)
    local ra = e:IsPlayer() and e:GetRenderAngles()
    return (ra or e:GetAngles()).y
end
MI.Lacet = Lacet

-- ── la pose au bras gauche ───────────────────────────────────────────────────────────────────────────────────
-- Comme un vrai bouclier a sangle, son plan CONTIENT l'avant-bras ; dans ce plan, la face est tournee le plus pres
-- possible de l'avant-gauche du porteur (de l'avant en garde) et le haut reste le plus vertical possible (les pompons
-- pendent). Bras qui pend (repos) : face vers l'avant-gauche ; bras en travers du torse (garde) : face devant.
local brasPos, brasAng, angLacet, brasN = Vector(), Angle(), Angle(), Vector()
function MI.PoseBras(ply)
    local T = MI.TENUE
    local b = ply:LookupBone(T.os)
    if not b then return end
    local m = ply:GetBoneMatrix(b)
    if not m then return end
    local garde = ply:GetNWBool("ArkMiroirGarde", false)
    angLacet:SetUnpacked(0, Lacet(ply) + (garde and T.yaw_garde or T.yaw_repos), 0)
    local D = angLacet:Forward()
    local fb = ply:LookupBone(T.os_bras)
    local mf = fb and ply:GetBoneMatrix(fb)
    if mf then
        -- D sans sa part le long de l'avant-bras, calcule dans brasN (rien d'alloue)
        local F = mf:GetAngles():Forward()
        brasN:Set(F)
        brasN:Mul(-D:Dot(F))
        brasN:Add(D)
        if brasN:LengthSqr() > 0.05 then brasN:Normalize() D = brasN end
    end
    brasAng:Set(D:Angle())
    brasAng.p = brasAng.p + T.tangage
    brasPos:Set(m:GetTranslation())
    -- D et les axes rendus par Forward/Right sont neufs ou scratch : mis a l'echelle sur place
    D:Mul(T.avant)
    brasPos:Add(D)
    local R = angLacet:Right()
    R:Mul(-T.gauche)
    brasPos:Add(R)
    brasPos.z = brasPos.z + T.haut
    -- poussee du bouclier : il part devant un instant
    local a = CurTime() - ply:GetNWFloat("ArkMiroir_Poussee", 0)
    if a >= 0 and a < 0.32 then
        local k = a < 0.09 and (a / 0.09) or (1 - (a - 0.09) / 0.23)
        local f = brasAng:Forward()
        f:Mul(16 * Lisse(k))
        brasPos:Add(f)
    end
    return brasPos, brasAng
end

-- ── LES REGLAGES DU GIZMO (inventaire, clic droit « Modifier la position », MI.Editeur plus bas) ────────────────
-- Deux places, chacune {x, y, z, p, w, r, s} : « back » = le repos, dans le repere de son lieu (MI.LIEUX) ; « hand » =
-- un decalage dans le repere de MI.PoseBras, et sa taille. Le lieu choisi voyage dans back2.p, avec la MARQUE de format
-- x 1, y 2, z 3 (comme la Chastiefol) : l'editeur commun des epees n'ecrit jamais back2 pour lui, et un ancien reglage
-- sans marque (pose dans le repere des os par l'editeur commun) est ignore. Sauvegarde par le chemin commun des epees :
-- perso (par personnage, visible par tous), ou reference de tout le serveur quand c'est le staff qui regle.
local function Marque(t)
    local m = istable(t) and t.back2
    return istable(m) and tonumber(m.x) == 1 and tonumber(m.y) == 2 and tonumber(m.z) == 3
end

-- les reglages qui font autorite pour ce porteur : ceux en cours d'edition chez soi, sinon le perso, sinon le global
local function Reglages(ply)
    if ArkSwordEditing and ArkSwordEditing.itemID == MI.OBJET and ply == LocalPlayer() then return ArkSwordEditing end
    local O = ArkSwordOffsets
    if not O then return nil end
    local perso = O.GetPlayerData and O:GetPlayerData(ply, MI.OBJET)
    if Marque(perso) then return perso end
    local g = O.GlobalOffsets and O.GlobalOffsets[MI.CLASSE]
    if Marque(g) then return g end
    return nil
end
MI.Reglages = Reglages

local function LieuDe(regl) return MI.Lieu(regl and istable(regl.back2) and regl.back2.p) end
local function Echelle(v, d)
    local s = istable(v) and tonumber(v.s)
    if not s then return d end
    return math.Clamp(s, 0.1, 2)
end

-- repere d'un lieu de repos : l'os, le haut de l'os vers os_haut (il suit le corps quand on se penche), l'avant = le
-- regard du porteur a plat sans sa part le long du haut. Scratch : rien d'alloue.
local repPos, repAng, repU, repF, lacetRep = Vector(), Angle(), Vector(), Vector(), Angle()
function MI.RepereLieu(ply, L)
    local b = ply:LookupBone(L.os)
    local m = b and ply:GetBoneMatrix(b)
    if not m then return end
    repPos:Set(m:GetTranslation())
    local bh = ply:LookupBone(L.os_haut)
    local mh = bh and ply:GetBoneMatrix(bh)
    if mh then repU:Set(mh:GetTranslation()) repU:Sub(repPos) else repU:Set(UP) end
    if repU:LengthSqr() < 0.01 then repU:Set(UP) end
    repU:Normalize()
    lacetRep:SetUnpacked(0, Lacet(ply), 0)
    local F = lacetRep:Forward()
    repF:Set(repU)
    repF:Mul(-F:Dot(repU))
    repF:Add(F)
    if repF:LengthSqr() < 0.01 then repF:Set(F) end
    repF:Normalize()
    repAng:Set(repF:AngleEx(repU))
    return repPos, repAng
end

-- une place dans un repere : MEME composition que le mode "fru" du gizmo (cl_ark_gizmo3d.lua, ComputeItemTransform),
-- pour que le bouclier tombe exactement sur la poignee qu'on deplace. `v` = reglage, sinon `d` (valeurs par defaut).
local function Composer(outPos, outAng, aPos, aAng, v, d)
    local src = istable(v) and v or d
    local x, y, z = tonumber(src.x) or 0, tonumber(src.y) or 0, tonumber(src.z) or 0
    local p, w, r = tonumber(src.p) or 0, tonumber(src.w) or 0, tonumber(src.r) or 0
    local f, rt, u = aAng:Forward(), aAng:Right(), aAng:Up()
    f:Mul(x) rt:Mul(y) u:Mul(z)
    outPos:Set(aPos)
    outPos:Add(f) outPos:Add(rt) outPos:Add(u)
    outAng:Set(aAng)
    if w ~= 0 then outAng:RotateAroundAxis(outAng:Up(), w) end
    if p ~= 0 then outAng:RotateAroundAxis(outAng:Right(), p) end
    if r ~= 0 then outAng:RotateAroundAxis(outAng:Forward(), r) end
end

-- au repos : la place du lieu choisi (ceinture par defaut), avec sa taille
local reposPos, reposAng = Vector(), Angle()
function MI.PoseRepos(ply, regl)
    local L = MI.LIEUX[LieuDe(regl)]
    local aPos, aAng = MI.RepereLieu(ply, L)
    if not aPos then return end
    local v = regl and regl.back
    Composer(reposPos, reposAng, aPos, aAng, v, L)
    return reposPos, reposAng, Echelle(v, L.s)
end

-- en main : la tenue au bras (MI.PoseBras), decalee et mise a la taille du reglage « En main »
local MAIN0 = { x = 0, y = 0, z = 0, p = 0, w = 0, r = 0, s = 1 }
MI.MAIN0 = MAIN0
local mainPos, mainAng = Vector(), Angle()
function MI.PoseMain(ply, regl)
    local p, a = MI.PoseBras(ply)
    if not p then return end
    local v = regl and regl.hand
    if not istable(v) then return p, a, 1 end
    Composer(mainPos, mainAng, p, a, v, MAIN0)
    return mainPos, mainAng, Echelle(v, 1)
end

-- ── OU EST-IL ? ──────────────────────────────────────────────────────────────────────────────────────────────
-- Une place voulue par porteur : "main" (sorti), "repos" (equipe et range, ou en main pendant une course de chakra :
-- les bras partent en arriere, il retourne a sa place), nil (ni equipe ni en main). Quand elle change, il se DEFAIT la
-- ou il etait (coupe de haut en bas, le sable retombe) et se FORME la ou il va (coupe de bas en haut, le sable
-- converge), comme le « spawn » de la v2. Les instants de degainer et de ranger viennent du serveur (ArkMiroir_Sortie
-- et _Range) : tout le monde voit la meme apparition. Une course de chakra se lit sur place.
local APPARITION, DISPARITION = 0.75, 0.55
MI.APPARITION, MI.DISPARITION = APPARITION, DISPARITION
local function Voulu(ply)
    local enMain = MI.EnMain(ply)
    if enMain and not MI.CourseChakra(ply) then return "main" end
    if enMain or ply:GetNWString("ArkMainItem", "") == MI.OBJET then return "repos" end
    return nil
end

local function Transition(ply, now)
    local voulu = Voulu(ply)
    local V = ply.ArkMiroirVis
    if not V then
        if not voulu then return nil end
        V = { lieu = voulu, t = -100, prec = nil, tp = -100, vu = now }
        ply.ArkMiroirVis = V
    end
    if now - V.vu > 0.4 then
        -- pas dessine depuis un moment (hors champ) : il est deja a sa place, rien a rejouer
        V.lieu, V.t, V.prec = voulu, -100, nil
    elseif voulu ~= V.lieu then
        V.prec, V.tp = V.lieu, now
        V.lieu, V.t = voulu, now
        if voulu == "main" then
            local s = ply:GetNWFloat("ArkMiroir_Sortie", 0)
            if now - s >= 0 and now - s < APPARITION then V.t, V.tp = s, s end
        elseif V.prec == "main" then
            local r = ply:GetNWFloat("ArkMiroir_Range", 0)
            if now - r >= 0 and now - r < DISPARITION then V.t, V.tp = r, r end
        end
    end
    V.vu = now
    return V
end
MI.Transition = Transition

-- deux modeles par porteur (le repos et la main se dessinent ensemble pendant un passage, a deux tailles). La taille
-- passe par une matrice de rendu posee seulement quand elle change (jamais de SetModelScale par image : erreur n° 7 de
-- la Chastiefol, « insane lock count »).
local function Csm(ply, champ)
    local c = ply[champ]
    if not IsValid(c) then
        c = ClientsideModel(MI.MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        ply[champ] = c
    end
    return c
end
function MI.LibererModeles(ply)
    for _, k in ipairs({ "ArkMiroirCSM", "ArkMiroirCSMRepos" }) do
        local c = ply[k]
        if c and IsValid(c) then c:Remove() end
        ply[k] = nil
    end
    ply.ArkMiroirVis = nil
end
hook.Add("EntityRemoved", "ArkMiroir_Csm", function(e)
    if e.ArkMiroirCSM or e.ArkMiroirCSMRepos then MI.LibererModeles(e) end
end)

local echVec = Vector()
local function Taille(c, s)
    if c.ArkMiroirEch == s then return end
    c.ArkMiroirEch = s
    if s == 1 then c:DisableMatrix("RenderMultiply") return end
    local m = Matrix()
    echVec:SetUnpacked(s, s, s)
    m:Scale(echVec)
    c:EnableMatrix("RenderMultiply", m)
end
MI.Taille = Taille

-- dessine le modele coupe par un plan : ne garde que ce qui est sous `h` (le long du haut du bouclier, depuis son
-- centre). Le modele va de +1,27 R (etoile du haut) a -2,45 R (bout des pompons) : la coupe monte de COUPE_BAS a
-- COUPE_HAUT pour le former, et descend de l'un a l'autre pour le defaire (a -1,7 R, les pompons apparaissaient des
-- la premiere image et restaient seuls, puis disparaissaient d'un coup : vu au banc le 25/11).
local COUPE_BAS, COUPE_HAUT = -2.6, 1.4
local function DessinerCoupe(c, pos, ang, h)
    local u = ang:Up()
    local ancien = render.EnableClipping(true)
    render.PushCustomClipPlane(-u, -(u:Dot(pos) + h))
    c:DrawModel()
    render.PopCustomClipPlane()
    render.EnableClipping(ancien)
end

local cGemme, cCoeur = Color(205, 95, 255), Color(255, 230, 255)
local pTmp = Vector()
local function Pierres(c, ply, temps, garde, s)
    s = s or 1
    local max = MI.ChargeMax()
    local ch = MI.Charge(ply)
    local allumees = math.floor(ch * 4 / max + 1e-4)
    local plein = ch >= max
    render.SetMaterial(MAT_GRAIN)
    for i = 1, 4 do
        local k
        if i <= allumees then
            k = plein and (1.15 + 0.35 * math.sin(temps * 6 + i)) or (0.85 + 0.15 * math.sin(temps * 2.3 + i * 1.7))
        else
            k = 0.18
        end
        if garde then k = k + 0.15 end
        pTmp:Set(PIERRES_CHARGE[i]) pTmp:Mul(s)
        local p = c:LocalToWorld(pTmp)
        cGemme.a = math.min(255, 170 * k)
        render.DrawSprite(p, 6 * k * s, 6 * k * s, cGemme)
        cCoeur.a = math.min(255, 220 * k)
        render.DrawSprite(p, 2 * k * s, 2 * k * s, cCoeur)
    end
    if plein then
        for i = 1, #PIERRES_AUTRES do
            pTmp:Set(PIERRES_AUTRES[i]) pTmp:Mul(s)
            local p = c:LocalToWorld(pTmp)
            cGemme.a = 120
            render.DrawSprite(p, 4.5 * s, 4.5 * s, cGemme)
        end
    end
    return plein
end

-- sable en anneau autour de la jante (bouclier plein, prise dans le dos)
-- 18/12 : vecteur de travail des grains (SableAnneau, dome) ; SetPos recopie la valeur, un seul suffit.
-- Avant : un Vector neuf par grain et par image (environ 170 par image pendant un dome).
local grainPos = Vector()
local function SableAnneau(pos, ang, n, rayon, converge)
    local e = Emetteur(pos)
    if not e then return end
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
    for _ = 1, n do
        local a0 = math.Rand(0, 6.283)
        local R = rayon * math.Rand(0.9, 1.15)
        local p = e:Add(MAT_GRAIN, pos)
        if not p then return end
        local vie = converge and math.Rand(0.35, 0.6) or math.Rand(0.6, 1.0)
        p:SetDieTime(vie)
        p:SetStartSize(math.Rand(0.4, 1.0)) p:SetEndSize(0.2)
        p:SetStartAlpha(220) p:SetEndAlpha(0)
        p:SetColor(255, math.random(185, 215), math.random(110, 150))
        local t0, w = CurTime(), math.Rand(2.0, 3.2)
        local cx, cy, cz = pos.x, pos.y, pos.z
        local fx, fy, fz, rx, ry, rz, ux, uy, uz = f.x, f.y, f.z, r.x, r.y, r.z, u.x, u.y, u.z
        p:SetThinkFunction(function(pa)
            local k = (CurTime() - t0) / vie
            local a = a0 + w * k * vie
            local rad = converge and R * (1 - 0.85 * k) or R * (1 + 0.15 * k)
            local ca, sa = math.cos(a) * rad, math.sin(a) * rad
            grainPos:SetUnpacked(cx + rx * ca + ux * sa + fx * 1.5, cy + ry * ca + uy * sa + fy * 1.5, cz + rz * ca + uz * sa + fz * 1.5)
            pa:SetPos(grainPos)
            pa:SetNextThink(CurTime())
        end)
        p:SetNextThink(CurTime())
    end
end

-- grains qui se detachent (coups pares, garde brisee, dome qui eclate)
local function Poussiere(pos, n, vitesse, gravite, taille, dir)
    local e = Emetteur(pos)
    if not e then return end
    for _ = 1, n do
        local grain = math.random() < 0.7
        local p = e:Add(grain and MAT_GRAIN or MAT_POUSSIERE, pos + VectorRand() * (taille or 6))
        if not p then return end
        p:SetDieTime(math.Rand(0.6, 1.3))
        local v = VectorRand() * vitesse + UP * vitesse * 0.3
        if dir then v:Add(dir * vitesse * 1.6) end
        p:SetVelocity(v)
        p:SetGravity(Vector(0, 0, gravite or -220))
        p:SetAirResistance(60)
        if grain then
            p:SetStartSize(math.Rand(0.5, 1.2)) p:SetEndSize(0.2)
            p:SetStartAlpha(230) p:SetEndAlpha(0)
            p:SetColor(255, math.random(180, 210), math.random(100, 140))
        else
            p:SetStartSize(math.Rand(4, 8)) p:SetEndSize(math.Rand(14, 22))
            p:SetStartAlpha(60) p:SetEndAlpha(0)
            p:SetColor(205, 160, 105)
            p:SetRoll(math.Rand(0, 6)) p:SetRollDelta(math.Rand(-1, 1))
        end
    end
end
MI.Poussiere = Poussiere

-- ── LE DESSIN DU BOUCLIER (une fois par vue et par porteur) ─────────────────────────────────────────────────────
-- mode nil : entier ; "forme" (k 0..1) : il se forme de bas en haut, le sable converge ; "defait" (k 0..1) : il se
-- defait de haut en bas, le sable retombe de la coupe
local function DessinerA(c, pos, ang, s, mode, k)
    c:SetPos(pos)
    c:SetAngles(ang)
    Taille(c, s)
    local R = R_BOUCLIER * s
    if mode == "forme" then
        DessinerCoupe(c, pos, ang, COUPE_BAS * R + Lisse(k) * (COUPE_HAUT - COUPE_BAS) * R)
        if FrameTime() > 0 then SableAnneau(pos, ang, s < 0.6 and math.random(1, 2) or math.random(2, 4), R * 1.25, true) end
    elseif mode == "defait" then
        local h = COUPE_HAUT * R - k * (COUPE_HAUT - COUPE_BAS) * R
        DessinerCoupe(c, pos, ang, h)
        if FrameTime() > 0 then
            local u = ang:Up()
            u:Mul(h)
            u:Add(pos)
            Poussiere(u, s < 0.6 and 2 or 3, 40, -260, R * 0.8)
        end
    else
        c:DrawModel()
    end
end

local function PoseDe(ply, lieu, regl)
    if lieu == "main" then return MI.PoseMain(ply, regl) end
    return MI.PoseRepos(ply, regl)
end
local function ChampDe(lieu) return lieu == "main" and "ArkMiroirCSM" or "ArkMiroirCSMRepos" end

local DIST_ARME2 = 3000 * 3000            -- au-dela, le bouclier n'est plus dessine (meme distance que les equipements)
local Gardiens = {}                       -- porteurs en garde dessines a cette image : mur de sable (translucide)
-- 09/12/2026 (FPS des armes portees) : coupe-circuit replique ark_armes_portees_rapide, relu chaque seconde. Allume :
-- les memes trois lectures de la sortie (aucune n'a d'effet), la moins chere d'abord ; presque personne ne porte le
-- miroir, et ce test passe pour chaque joueur visible a chaque passage.
local cvMiroirRapide = GetConVar("ark_armes_portees_rapide")
    or CreateConVar("ark_armes_portees_rapide", "1", FCVAR_REPLICATED, "", 0, 1)
local rapideMiroir = cvMiroirRapide:GetBool()
timer.Create("ArkMiroir_Rapide", 1, 0, function() rapideMiroir = cvMiroirRapide:GetBool() end)
local PLAYER_MIROIR = FindMetaTable("Player")
local ENTITE_MIROIR = FindMetaTable("Entity")
local GetTableMiroir = FindMetaTable("Entity").GetTable

local _vus = setmetatable({}, { __mode = "k" })
hook.Add("PostPlayerDraw", "ArkMiroir_Bouclier", function(ply, flags)
    if ARK_PasseRefraction then return end
    if rapideMiroir then
        local tb = GetTableMiroir(ply)
        if not (tb and tb.ArkMiroirVis) and (PLAYER_MIROIR.GetNWString or ENTITE_MIROIR.GetNWString)(ply, "ArkMainItem", "") ~= MI.OBJET
            and not MI.EnMain(ply) then return end
    elseif not ply.ArkMiroirVis and not MI.EnMain(ply) and ply:GetNWString("ArkMainItem", "") ~= MI.OBJET then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vus, ply, flags) then return end
    if not ply:Alive() or ply:GetNoDraw() or ply:GetNWBool("ARK_InStaffMode", false) or ply.Ark_Toshi_Invisible then return end
    local now = CurTime()
    local V = Transition(ply, now)
    if not V then return end
    -- une ARME, pas un cosmetique : jamais ARK_CosmeticCulled (en mode ULTRA ou sous la « guerre fluide », des 800 a
    -- 1100 u, le bouclier disparaissait chez les autres, comme la lance de la Chastiefol, b8d142439). Seule la distance
    -- des equipements (3000 u) le coupe, au repos comme en main ; ses effets (mur, dome, vague) ne sont jamais coupes.
    if ply:GetPos():DistToSqr(EyePos()) > DIST_ARME2 then return end
    local regl = Reglages(ply)
    -- la ou il est (ou se forme)
    if V.lieu then
        local pos, ang, s = PoseDe(ply, V.lieu, regl)
        local c = pos and Csm(ply, ChampDe(V.lieu))
        if c then
            local a = now - V.t
            local forme = a >= 0 and a < APPARITION
            DessinerA(c, pos, ang, s, forme and "forme" or nil, a / APPARITION)
            -- catalyseur de lame (02/12/2026) : le bouclier formé au bras est la « lame » que suit le catalyseur équipé
            -- (marque de l'arme active lue par cl_rendu.lua ; sa taille de rendu passe par ArkCatalyseurEchelle)
            if V.lieu == "main" and not forme then
                local w = ply:GetActiveWeapon()
                if IsValid(w) and w.ArkMarquerDessin and w:GetClass() == "ark_swep_miroir" then
                    c.ArkCatalyseurEchelle = s
                    w:ArkMarquerDessin(c)
                end
            end
            if V.lieu == "main" then
                local garde = ply:GetNWBool("ArkMiroirGarde", false)
                local plein = Pierres(c, ply, now, garde, s)
                if plein and not forme and FrameTime() > 0 and math.random() < 0.6 then
                    SableAnneau(pos, ang, 1, R_BOUCLIER * s * 1.2, false)
                end
                if garde then Gardiens[ply] = now end
            end
        end
    end
    -- la ou il etait : il s'y defait
    if V.prec then
        local a = now - V.tp
        if a >= 0 and a < DISPARITION then
            local pos, ang, s = PoseDe(ply, V.prec, regl)
            local c = pos and Csm(ply, ChampDe(V.prec))
            if c then DessinerA(c, pos, ang, s, "defait", a / DISPARITION) end
        elseif a >= DISPARITION then
            V.prec = nil
        end
    end
    if not V.lieu and not V.prec then ply.ArkMiroirVis = nil end
end)

-- ── le mur de sable de la garde : une calotte devant le porteur, qui s'amincit avec la jauge ───────────────────
local MUR_MESH
local function MurMesh()
    if MUR_MESH then return MUR_MESH end
    local nl, nh = 20, 10
    local l0, l1 = math.rad(-62), math.rad(62)
    local h0, h1 = math.rad(-38), math.rad(58)
    local function P(i, j)
        local a = l0 + (l1 - l0) * i / nl
        local b = h0 + (h1 - h0) * j / nh
        local n = Vector(math.cos(b) * math.cos(a), math.cos(b) * math.sin(a), math.sin(b))
        return { pos = n, normal = n, u = i / nl * 2, v = 1 - j / nh }
    end
    local v = {}
    for i = 0, nl - 1 do
        for j = 0, nh - 1 do
            local a, b, c, d = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
            v[#v + 1] = a v[#v + 1] = b v[#v + 1] = c
            v[#v + 1] = a v[#v + 1] = c v[#v + 1] = d
        end
    end
    MUR_MESH = Mesh()
    MUR_MESH:BuildFromTriangles(v)
    return MUR_MESH
end

local matMur, angMur, echMur = Matrix(), Angle(), Vector()
local function DessinerMur(ply, now)
    local j = ply:GetNWFloat("ArkMiroir_Jauge", 1)
    local o = ply:WorldSpaceCenter()
    o.z = o.z + 4
    -- le mur suit le front de la garde (sv_miroir.lua : il tourne vers l'adversaire le plus proche)
    angMur:SetUnpacked(0, ply:GetNWFloat("ArkMiroir_GardeLacet", ply:GetRenderAngles().y), 0)
    matMur:Identity()
    matMur:SetTranslation(o)
    matMur:SetAngles(angMur)
    echMur:SetUnpacked(34, 40, 44)
    matMur:SetScale(echMur)
    local M = MurMesh()
    cam.PushModelMatrix(matMur)
        MAT_DOME:SetFloat("$alpha", 0.16 + 0.34 * j)
        render.SetMaterial(MAT_DOME)
        M:Draw()
        MAT_GRILLE:SetFloat("$alpha", (0.12 + 0.1 * math.sin(now * 5)) * (0.3 + 0.7 * j))
        render.SetMaterial(MAT_GRILLE)
        M:Draw()
    cam.PopModelMatrix()
    -- des grains glissent sur le mur
    if FrameTime() > 0 and math.random() < 0.7 then
        local e = Emetteur(o)
        if e then
            local a = math.rad(angMur.y + math.Rand(-55, 55))
            local p = e:Add(MAT_GRAIN, o + Vector(math.cos(a) * 36, math.sin(a) * 36, math.Rand(-10, 34)))
            if p then
                p:SetDieTime(math.Rand(0.4, 0.8))
                p:SetVelocity(Vector(0, 0, -math.Rand(20, 60)))
                p:SetStartSize(math.Rand(0.5, 1.1)) p:SetEndSize(0.2)
                p:SetStartAlpha(200) p:SetEndAlpha(0)
                p:SetColor(255, math.random(185, 215), math.random(110, 150))
            end
        end
    end
end

-- ── la Couronne Imperiale : dome de sable ────────────────────────────────────────────────────────────────────
local Domes = {}
local DOME_MESH
local function DomeMesh()
    if DOME_MESH then return DOME_MESH end
    local seg, ann = 48, 12
    local v = {}
    local function P(i, j)
        local a = i / seg * math.pi * 2
        local b = j / ann * math.pi / 2
        local n = Vector(math.cos(b) * math.cos(a), math.cos(b) * math.sin(a), math.sin(b))
        return { pos = n, normal = n, u = i / seg * 4, v = 1 - j / ann }
    end
    for i = 0, seg - 1 do
        for j = 0, ann - 1 do
            local a, b, c, d = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
            v[#v + 1] = a v[#v + 1] = c v[#v + 1] = b
            v[#v + 1] = a v[#v + 1] = d v[#v + 1] = c
        end
    end
    DOME_MESH = Mesh()
    DOME_MESH:BuildFromTriangles(v)
    return DOME_MESH
end

local mat = Matrix()
local echV = Vector()
local function DessinerDome(ply, D, now)
    local montee = D.montee
    local a = now - D.debut
    local h, alpha
    if D.finT then
        local k = math.Clamp((now - D.finT) / (D.rompu and 0.3 or 0.6), 0, 1)
        h = (1 - k * k) * 1.0
        alpha = 1 - k
    else
        local k = math.Clamp(a / montee, 0, 1)
        h = 1 - (1 - k) ^ 3 + math.sin(k * math.pi) * 0.08
        alpha = math.min(1, a / 0.25)
    end
    if alpha <= 0.01 then return end
    -- il palit a mesure qu'il encaisse ; un coup le fait briller un instant
    local pv = IsValid(ply) and ply:GetNWFloat("ArkMiroir_DomePV", 1) or 1
    local eclat = math.max(0, 1 - (now - (D.coup or 0)) / 0.18)
    local r = D.rayon
    mat:Identity()
    mat:SetTranslation(D.pos)
    echV:SetUnpacked(r, r, r * math.max(h, 0.02) * 0.92)
    mat:SetScale(echV)
    local M = DomeMesh()
    cam.PushModelMatrix(mat)
        MAT_DOME:SetFloat("$alpha", math.min(1, (0.35 + 0.45 * pv + 0.3 * eclat)) * alpha)
        render.SetMaterial(MAT_DOME)
        M:Draw()
        MAT_GRILLE:SetFloat("$alpha", math.min(1, (0.3 + 0.12 * math.sin(now * 3)) * (0.5 + 0.5 * pv) + 0.5 * eclat) * alpha)
        render.SetMaterial(MAT_GRILLE)
        M:Draw()
    cam.PopModelMatrix()
    -- spirale de sable au sol
    MAT_SPIRALE:SetFloat("$alpha", 0.9 * alpha)
    render.SetMaterial(MAT_SPIRALE)
    render.DrawQuadEasy(D.sol, UP, r * 2.3, r * 2.3, color_white, (now * 35) % 360)
end

local function EmettreDome(D, now, dt)
    local e = Emetteur(D.pos)
    if not e or dt <= 0 then return end
    D.acc = (D.acc or 0) + dt * (D.finT and 0 or 120)
    local r = D.rayon
    while D.acc >= 1 do
        D.acc = D.acc - 1
        -- grains qui montent le long du dome en tournant
        local a0 = math.Rand(0, 6.283)
        local p = e:Add(MAT_GRAIN, D.pos)
        if not p then break end
        local vie = math.Rand(1.0, 1.8)
        p:SetDieTime(vie)
        p:SetStartSize(math.Rand(0.6, 1.4)) p:SetEndSize(0.3)
        p:SetStartAlpha(230) p:SetEndAlpha(0)
        p:SetColor(255, math.random(180, 215), math.random(100, 150))
        local t0, cx, cy, cz, sens = CurTime(), D.pos.x, D.pos.y, D.pos.z, (math.random() < 0.5) and 1 or -1
        p:SetThinkFunction(function(pa)
            local k = (CurTime() - t0) / vie
            local b = k * 1.45
            local a = a0 + sens * k * 2.2
            local rr = r * 1.02
            grainPos:SetUnpacked(cx + math.cos(b) * math.cos(a) * rr, cy + math.cos(b) * math.sin(a) * rr, cz + math.sin(b) * rr * 0.92)
            pa:SetPos(grainPos)
            pa:SetNextThink(CurTime())
        end)
        p:SetNextThink(CurTime())
        -- un nuage sur quatre tourne au pied du dome
        if math.random() < 0.25 then
            local a1 = math.Rand(0, 6.283)
            local q = e:Add(MAT_POUSSIERE, D.pos + Vector(math.cos(a1), math.sin(a1), 0) * r * 0.98 + UP * 6)
            if q then
                q:SetDieTime(math.Rand(0.9, 1.6))
                q:SetVelocity(Vector(-math.sin(a1), math.cos(a1), 0) * math.Rand(60, 120) + UP * math.Rand(5, 30))
                q:SetAirResistance(30)
                q:SetStartSize(math.Rand(8, 14)) q:SetEndSize(math.Rand(26, 40))
                q:SetStartAlpha(55) q:SetEndAlpha(0) q:SetColor(210, 168, 112)
                q:SetRoll(math.Rand(0, 6)) q:SetRollDelta(math.Rand(-0.6, 0.6))
            end
        end
    end
end

local function EruptionDome(D)
    local e = Emetteur(D.pos)
    if not e then return end
    for i = 1, 60 do
        local a = i / 60 * 6.283
        local d = Vector(math.cos(a), math.sin(a), 0)
        local p = e:Add(i % 3 == 0 and MAT_POUSSIERE or MAT_GRAIN, D.pos + d * D.rayon * 0.9 + UP * 4)
        if not p then break end
        p:SetDieTime(math.Rand(0.8, 1.6))
        p:SetVelocity(d * math.Rand(30, 120) + UP * math.Rand(140, 320))
        p:SetGravity(Vector(0, 0, -300))
        p:SetAirResistance(40)
        if i % 3 == 0 then
            p:SetStartSize(10) p:SetEndSize(30) p:SetStartAlpha(70) p:SetEndAlpha(0) p:SetColor(200, 155, 100)
        else
            p:SetStartSize(1.4) p:SetEndSize(0.3) p:SetStartAlpha(240) p:SetEndAlpha(0) p:SetColor(255, 200, 120)
        end
    end
end

-- le dome qui cede : le sable retombe en eclats tout autour
local function DomeRompu(D)
    local e = Emetteur(D.pos)
    if not e then return end
    for i = 1, 90 do
        local a = math.Rand(0, 6.283)
        local b = math.Rand(0.05, 1.45)
        local n = Vector(math.cos(b) * math.cos(a), math.cos(b) * math.sin(a), math.sin(b))
        local nuage = i % 4 == 0
        local p = e:Add(nuage and MAT_POUSSIERE or MAT_GRAIN, D.pos + n * D.rayon)
        if not p then break end
        p:SetDieTime(math.Rand(0.7, 1.5))
        p:SetVelocity(n * math.Rand(80, 220))
        p:SetGravity(Vector(0, 0, -420))
        p:SetAirResistance(30)
        if nuage then
            p:SetStartSize(12) p:SetEndSize(36) p:SetStartAlpha(80) p:SetEndAlpha(0) p:SetColor(205, 160, 105)
        else
            p:SetStartSize(math.Rand(1.2, 2.4)) p:SetEndSize(0.4) p:SetStartAlpha(250) p:SetEndAlpha(0)
            p:SetColor(255, math.random(185, 215), math.random(110, 150))
        end
    end
end

-- ── Sable Reflechi : la vague ────────────────────────────────────────────────────────────────────────────────
-- trois murs de sable qui s'enroulent vers l'avant (crete devant le pied), un voile de sol, une lueur a la crete,
-- des nuages et des grains qui roulent au front ; au depart, un jet de sable sort du bouclier.
local Vagues = {}
local VX = Vector()
local cr, cg, cb = 255, 210, 150
local function Sommet(x, y, z, u, v, a)
    VX:SetUnpacked(x, y, z)
    mesh.Position(VX) mesh.TexCoord(0, u, v) mesh.Color(cr, cg, cb, a) mesh.AdvanceVertex()
end

-- une bande d'arc : pied (rayon rIn, hauteur zBas) -> crete (rayon rOut, hauteur zHaut)
local function Bande(o, yaw, A, rIn, rOut, zBas, zHaut, uDecal, aBas, aHaut, n)
    if rOut <= 4 then return end
    rIn = math.max(rIn, 2)
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 0, n - 1 do
        local a0 = yaw - A + 2 * A * i / n
        local a1 = yaw - A + 2 * A * (i + 1) / n
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        -- les bords du cone s'effacent
        local e0 = math.min(1, math.min(i, n - i) / 3)
        local e1 = math.min(1, math.min(i + 1, n - i - 1) / 3)
        local u0, u1 = i / n * 3 + uDecal, (i + 1) / n * 3 + uDecal
        Sommet(o.x + c0 * rIn, o.y + s0 * rIn, o.z + zBas, u0, 1, aBas * e0)
        Sommet(o.x + c0 * rOut, o.y + s0 * rOut, o.z + zHaut, u0, 0, aHaut * e0)
        Sommet(o.x + c1 * rOut, o.y + s1 * rOut, o.z + zHaut, u1, 0, aHaut * e1)
        Sommet(o.x + c1 * rIn, o.y + s1 * rIn, o.z + zBas, u1, 1, aBas * e1)
    end
    mesh.End()
end

local function DessinerVague(V, now)
    -- la vague part un peu avant l'impact serveur (vague_delai), quand le bouclier est projete devant
    local a = now - V.t0 - math.max(0, MI.A("vague_delai", 0.55) - 0.12)
    if a < 0 then return true end
    local duree = 0.9
    if a > duree + 0.45 then return false end
    local k = math.Clamp(a / duree, 0, 1)
    local portee = MI.A("vague_portee", 560)
    local A = math.rad(MI.A("vague_angle", 65))
    local rad = 30 + (portee - 30) * (1 - (1 - k) ^ 2.4)
    local fade = a > duree and (1 - (a - duree) / 0.45) or math.min(1, a / 0.12)
    local yaw = math.atan2(V.dir.y, V.dir.x)
    local o = V.pos
    local enroule = 22 + 30 * k
    render.SetMaterial(MAT_VAGUE)
    -- voile de sol : la poussiere que la vague souleve derriere elle
    Bande(o, yaw, A, rad - 170, rad - 20, 2, 26, now * 0.25, 150 * fade, 0, 22)
    -- trois murs qui s'enroulent
    for couche = 1, 3 do
        local rc = rad - (couche - 1) * 34
        local haut = (150 - couche * 28) * (1 - 0.35 * k) + 30
        Bande(o, yaw, A * (1 - 0.06 * couche), rc - 70, rc + enroule * (1.2 - 0.2 * couche), 2, haut,
            now * (0.35 + 0.15 * couche), (couche == 1 and 215 or 150) * fade, 25 * fade, 26)
    end
    -- lueur a la crete
    render.SetMaterial(MAT_VAGUE_LUEUR)
    Bande(o, yaw, A * 0.96, rad - 30, rad + enroule, 40, (125 * (1 - 0.35 * k) + 30) * 0.95, now * 0.7,
        90 * fade, 140 * fade, 26)
    -- nuages et grains au front
    if FrameTime() > 0 and a < duree then
        local e = Emetteur(o)
        if e then
            for j = 1, 12 do
                local ang = yaw + math.Rand(-A, A) * 0.95
                local d = Vector(math.cos(ang), math.sin(ang), 0)
                local nuage = j <= 4
                local p = e:Add(nuage and MAT_POUSSIERE or MAT_GRAIN, o + d * rad + UP * math.Rand(4, nuage and 50 or 110))
                if not p then break end
                p:SetDieTime(math.Rand(0.7, nuage and 1.8 or 1.1))
                p:SetVelocity(d * math.Rand(220, 480) + UP * math.Rand(30, nuage and 90 or 160))
                p:SetGravity(Vector(0, 0, nuage and -40 or -280))
                p:SetAirResistance(nuage and 140 or 80)
                if nuage then
                    p:SetStartSize(math.Rand(18, 30)) p:SetEndSize(math.Rand(55, 90)) p:SetStartAlpha(85) p:SetEndAlpha(0)
                    p:SetColor(215, 172, 118) p:SetRoll(math.Rand(0, 6)) p:SetRollDelta(math.Rand(-0.8, 0.8))
                else
                    p:SetStartSize(math.Rand(0.8, 2.0)) p:SetEndSize(0.3) p:SetStartAlpha(240) p:SetEndAlpha(0)
                    p:SetColor(255, math.random(190, 220), math.random(120, 160))
                end
            end
        end
    end
    return true
end

-- le jet de sable qui sort du bouclier au geste
local function JetBouclier(ply, dir)
    if not IsValid(ply) then return end
    local pos = MI.PoseMain(ply, Reglages(ply))
    pos = pos and Vector(pos) or (ply:GetPos() + UP * 45)
    local e = Emetteur(pos)
    if not e then return end
    for j = 1, 70 do
        local d = (dir + VectorRand() * 0.35):GetNormalized()
        local nuage = j % 4 == 0
        local p = e:Add(nuage and MAT_POUSSIERE or MAT_GRAIN, pos + d * 6)
        if not p then break end
        p:SetDieTime(math.Rand(0.4, nuage and 1.2 or 0.8))
        p:SetVelocity(d * math.Rand(300, 700))
        p:SetGravity(Vector(0, 0, -200))
        p:SetAirResistance(nuage and 160 or 60)
        if nuage then
            p:SetStartSize(8) p:SetEndSize(math.Rand(30, 50)) p:SetStartAlpha(90) p:SetEndAlpha(0) p:SetColor(215, 172, 118)
        else
            p:SetStartSize(math.Rand(0.8, 1.8)) p:SetEndSize(0.3) p:SetStartAlpha(250) p:SetEndAlpha(0)
            p:SetColor(255, math.random(195, 225), math.random(120, 160))
        end
    end
end

-- ── eclats (coup qui s'ecrase sur le dome ou la garde, poussee) ───────────────────────────────────────────────
local Eclats = {}
local cE = Color(255, 205, 140)
local function DessinerEclats(now)
    for i = #Eclats, 1, -1 do
        local E = Eclats[i]
        local a = (now - E.t0) / E.duree
        if a >= 1 then table.remove(Eclats, i)
        else
            local k = 1 - a
            cE.a = math.floor(230 * k)
            render.SetMaterial(MAT_ONDE)
            render.DrawQuadEasy(E.pos, E.dir, E.taille * (0.4 + a), E.taille * (0.4 + a), cE, 0)
            render.SetMaterial(MAT_GRAIN)
            render.DrawSprite(E.pos, E.taille * 0.5 * k, E.taille * 0.5 * k, cE)
        end
    end
end

-- 18/12 : le 2e argument (ciel 2D) est vrai dans la vue principale des que le ciel est dans le cadre (Kiri, ULTRA), et rien
-- n'etait dessine. On sort sur le ciel 3D (3e argument), sur la passe de la salle du ciel de Kiri (ARK_KIRI_RENDU), et sur le
-- 2e argument seulement vers une cible de rendu (reflet d'eau...) : meme forme que f7099d671 (16/12) et la Chastiefol (#67).
hook.Add("PostDrawTranslucentRenderables", "ArkMiroir_Effets", function(depth, sky, sky3d)
    if depth or sky3d or ARK_KIRI_RENDU or (sky and render.GetRenderTarget()) then return end
    local now = CurTime()
    local dt = FrameTime()
    for ply, t in pairs(Gardiens) do
        if not IsValid(ply) or now - t > 0.1 then Gardiens[ply] = nil
        else DessinerMur(ply, now) end
    end
    for ply, D in pairs(Domes) do
        -- filet : DOME_FIN ne part qu'aux clients qui voient le dome a cet instant (SendPVS). Il tombe donc seul a la
        -- fin de sa duree (ttl, recalee sur la fin serveur des qu'elle arrive : la duree du panel), porteur parti, ou
        -- fin serveur passee (ArkMiroir_Dome, remis a 0 quand il tombe ; lue apres 1 s, le temps que la valeur posee a
        -- la levee arrive)
        if IsValid(ply) then
            local f = ply:GetNWFloat("ArkMiroir_Dome", 0)
            if f > D.debut then D.ttl = f + 0.3 end
        end
        if not D.finT and (now > D.ttl or not IsValid(ply)
            or now - D.debut > 1 and now > ply:GetNWFloat("ArkMiroir_Dome", 0)) then
            D.finT = now
            if D.son then D.son:FadeOut(0.4) D.son = nil end
        end
        if D.finT and now - D.finT > 0.7 then
            Domes[ply] = nil
            if D.son then D.son:Stop() end
        else
            DessinerDome(ply, D, now)
            EmettreDome(D, now, dt)
        end
    end
    for i = #Vagues, 1, -1 do
        if not DessinerVague(Vagues[i], now) then table.remove(Vagues, i) end
    end
    if #Eclats > 0 then DessinerEclats(now) end
end)

-- lumieres : le dome eclaire le sol
hook.Add("Think", "ArkMiroir_Lumieres", function()
    local now = CurTime()
    for ply, D in pairs(Domes) do
        if not D.finT and IsValid(ply) then
            local d = DynamicLight(ply:EntIndex() + 7300)
            if d then
                d.pos = D.pos + UP * (D.rayon * 0.6)
                d.r, d.g, d.b = 255, 190, 120
                d.brightness = 2.2
                d.size = D.rayon * 3.2
                d.decay = 1500
                d.dietime = now + 0.2
            end
        end
    end
end)

net.Receive("ArkMiroir_Effet", function()
    local k = net.ReadUInt(4)
    local ply = net.ReadEntity()
    local pos = net.ReadVector()
    local dir = net.ReadNormal()
    local now = CurTime()
    local E = MI.EFFET_CL
    if k == E.DOME then
        local D = { pos = pos, sol = pos + UP * 1.5, debut = now, rayon = MI.A("dome_rayon", 125), montee = MI.A("montee_dome", 0.55),
            ttl = now + MI.A("dome_duree", 12) + 0.3 }
        if IsValid(ply) then
            local old = Domes[ply]
            if old and old.son then old.son:Stop() end
            D.son = CreateSound(ply, MI.SON .. "couronne_boucle.wav")
            if D.son then D.son:SetSoundLevel(80) D.son:PlayEx(0.7, 100) end
            Domes[ply] = D
        end
        EruptionDome(D)
    elseif k == E.DOME_FIN or k == E.DOME_ROMPU then
        local D = IsValid(ply) and Domes[ply]
        if D then
            D.finT = D.finT or now          -- deja tombe par le filet (boucle de dessin) : le fondu continue
            D.rompu = k == E.DOME_ROMPU
            if D.son then D.son:FadeOut(0.4) D.son = nil end
            if D.rompu then DomeRompu(D) else Poussiere(D.pos + UP * D.rayon * 0.5, 50, 160, -340, D.rayon * 0.7) end
        end
    elseif k == E.DOME_COUP then
        local D = IsValid(ply) and Domes[ply]
        if D then D.coup = now end
        Eclats[#Eclats + 1] = { pos = pos, dir = dir, t0 = now, duree = 0.45, taille = 70 }
        Poussiere(pos, 14, 90, -260, 8)
    elseif k == E.VAGUE then
        Vagues[#Vagues + 1] = { pos = Vector(pos), dir = Vector(dir), t0 = now }
        JetBouclier(ply, Vector(dir))
    elseif k == E.PARADE or k == E.PARFAITE then
        local parfaite = k == E.PARFAITE
        Eclats[#Eclats + 1] = { pos = pos, dir = dir, t0 = now, duree = parfaite and 0.6 or 0.35, taille = parfaite and 90 or 48 }
        Poussiere(pos, parfaite and 26 or 12, 110, -240, 6, parfaite and dir or nil)
    elseif k == E.BRISEE then
        -- le mur de sable vole en eclats
        Eclats[#Eclats + 1] = { pos = pos, dir = dir, t0 = now, duree = 0.5, taille = 110 }
        Poussiere(pos, 55, 150, -320, 22)
    elseif k == E.POUSSEE then
        Eclats[#Eclats + 1] = { pos = pos, dir = dir, t0 = now, duree = 0.3, taille = 60 }
        Poussiere(pos, 30, 70, -200, 10, dir)
    elseif k == E.CHARGE then
        Poussiere(pos, 26, 70, -60, 18)
    end
end)
-- memes numeros que sv_miroir.lua (MI.EFFET)
MI.EFFET_CL = { DOME = 1, DOME_FIN = 2, DOME_COUP = 3, VAGUE = 4, PARADE = 5, PARFAITE = 6, CHARGE = 7, BRISEE = 8,
    POUSSEE = 9, DOME_ROMPU = 10 }

-- ── HUD du porteur (bouclier en main) : quatre losanges (pierres), la jauge de garde, la recharge du dome ─────────
local cOr, cOrSombre, cFond = Color(240, 190, 110), Color(120, 90, 50, 160), Color(0, 0, 0, 120)
local cMauve, cBrisee, cDome = Color(205, 110, 255), Color(200, 70, 60), Color(255, 214, 140)
-- sommets du losange reutilises (HUDPaint : aucune table par image)
local LOS = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Losange(x, y, r, col)
    surface.SetDrawColor(col)
    draw.NoTexture()
    LOS[1].x, LOS[1].y = x, y - r
    LOS[2].x, LOS[2].y = x + r, y
    LOS[3].x, LOS[3].y = x, y + r
    LOS[4].x, LOS[4].y = x - r, y
    surface.DrawPoly(LOS)
end
local resteN, resteTxt = -1, ""
hook.Add("HUDPaint", "ArkMiroir_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not MI.EnMain(ply) then return end
    local cx, cy = ScrW() * 0.5, ScrH() * 0.5 + 46
    local max = MI.ChargeMax()
    local allumees = math.floor(MI.Charge(ply) * 4 / max + 1e-4)
    for i = 1, 4 do
        Losange(cx - 27 + (i - 1) * 18, cy, 5, i <= allumees and cMauve or cOrSombre)
    end
    local j = ply:GetNWFloat("ArkMiroir_Jauge", 1)
    local brisee = CurTime() < ply:GetNWFloat("ArkMiroir_Brisee", 0)
    if j < 0.999 or ply:GetNWBool("ArkMiroirGarde", false) or brisee then
        surface.SetDrawColor(cFond)
        surface.DrawRect(cx - 36, cy + 10, 72, 3)
        surface.SetDrawColor(brisee and cBrisee or cOr)
        surface.DrawRect(cx - 36, cy + 10, 72 * j, 3)
    end
    -- la reserve du dome, tant qu'il tient (au-dessus des pierres)
    if ply:GetNWFloat("ArkMiroir_Dome", 0) > CurTime() then
        local pv = math.Clamp(ply:GetNWFloat("ArkMiroir_DomePV", 1), 0, 1)
        surface.SetDrawColor(cFond)
        surface.DrawRect(cx - 36, cy - 13, 72, 4)
        surface.SetDrawColor(cDome)
        surface.DrawRect(cx - 36, cy - 13, 72 * pv, 4)
    end
    local reste = ply:GetNWFloat("ArkMiroir_DomePret", 0) - CurTime()
    if reste > 0 then
        -- le texte ne change qu'a chaque seconde : refait seulement alors
        local n = math.ceil(reste)
        if n ~= resteN then resteN, resteTxt = n, string.format("%d", n) end
        draw.SimpleText(resteTxt, "DermaDefault", cx + 46, cy, cOr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end)

-- ── L'EDITEUR DE POSITION (inventaire, clic droit « Modifier la position ») ─────────────────────────────────
-- Ouvert a la place de l'editeur commun des epees pour cet objet (registre ArkSwordEditeursPropres de
-- cl_sword_offset_editor.lua), comme la Chastiefol. Deux poignees : « Range » (dans le repere du lieu choisi dans la
-- liste « Porte » : ceinture, dos, reins, hanche droite) et « En main » (decalage sur la tenue au bras) ; la poignee
-- du centre regle la taille. Le vrai bouclier bouge en direct, un fantome montre la place qu'on ne voit pas.
local function DefautRepos(i)
    local L = MI.LIEUX[MI.Lieu(i)]
    return { x = L.x, y = L.y, z = L.z, p = L.p, w = L.w, r = L.r, s = L.s }
end

local function AncreRepos()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local p, a = MI.RepereLieu(lp, MI.LIEUX[LieuDe(ArkSwordEditing)])
    if p then return p, a end
    return lp:GetPos(), Angle(0, lp:EyeAngles().y, 0)
end
local function AncreMain()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local p, a = MI.PoseBras(lp)
    if p then return p, a end
    return lp:GetPos() + UP * 40, Angle(0, lp:EyeAngles().y, 0)
end

local fantome = nil
local function DessinerFantome(modeKey)
    local lp = LocalPlayer()
    if not IsValid(lp) or not ArkSwordEditing or ArkSwordEditing.itemID ~= MI.OBJET then return end
    -- le vrai bouclier montre deja cette place (sorti : la main ; range : le repos)
    local V = lp.ArkMiroirVis
    local vrai = V and V.lieu
    if (modeKey == "hand" and vrai == "main") or (modeKey == "back" and vrai == "repos") then return end
    local pos, ang, s = PoseDe(lp, modeKey == "hand" and "main" or "repos", ArkSwordEditing)
    if not pos then return end
    if not IsValid(fantome) then
        fantome = ClientsideModel(MI.MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(fantome) then return end
        fantome:SetNoDraw(true)
    end
    fantome:SetPos(pos)
    fantome:SetAngles(ang)
    Taille(fantome, s)
    render.SetBlend(0.55)
    fantome:DrawModel()
    render.SetBlend(1)
end

-- meme chemin que l'editeur commun : le staff pose la place de reference de tout le serveur, un joueur la sienne (par
-- personnage, visible par tous) ; "back2" porte la marque de format et le lieu choisi (p)
local function SauverReglage()
    local E = ArkSwordEditing
    if not E or E.itemID ~= MI.OBJET then return end
    local payload = util.TableToJSON({ back = E.back, hand = E.hand,
        back2 = { x = 1, y = 2, z = 3, p = LieuDe(E), w = 0, r = 0 } })
    local estStaff = ARK_STAFF and ARK_STAFF.IsStaffOrWhitelisted and ARK_STAFF.IsStaffOrWhitelisted(LocalPlayer())
    if estStaff then
        net.Start("ARK_SwordGlobal_Save")
            net.WriteString(MI.CLASSE)
            net.WriteString(payload)
        net.SendToServer()
        chat.AddText(Color(120, 220, 120), "[Position Épée] Place du Miroir du Souverain sauvegardée pour tout le monde.")
    else
        net.Start("ARK_Sword_SaveOffsets")
            net.WriteString(MI.OBJET)
            net.WriteString(payload)
        net.SendToServer()
        chat.AddText(Color(120, 220, 120), "[Position Épée] Place du Miroir du Souverain sauvegardée (perso, visible par tous).")
    end
end

function MI.Editeur()
    local G = ARK_GIZMO3D
    local lp = LocalPlayer()
    if not G or not G.Open or not IsValid(lp) then return end
    -- fermer AVANT de poser l'etat : l'onClose de la session precedente remet ArkSwordEditing a nil
    if G.IsOpen and G.IsOpen() then G.Close() end
    if ArkInventory and ArkInventory.CloseMenu and IsValid(ArkInventory.frame) then ArkInventory.CloseMenu() end

    -- chaque poignee part du reglage en vigueur (au format du bouclier), sinon de la place par defaut de son lieu
    local actuel = Reglages(lp)
    local lieu = LieuDe(actuel)
    local function Depart(v, d)
        if not istable(v) then return table.Copy(d) end
        return { x = tonumber(v.x) or d.x, y = tonumber(v.y) or d.y, z = tonumber(v.z) or d.z,
            p = tonumber(v.p) or d.p, w = tonumber(v.w) or d.w, r = tonumber(v.r) or d.r, s = tonumber(v.s) or d.s }
    end
    ArkSwordEditing = { itemID = MI.OBJET, back = Depart(actuel and actuel.back, DefautRepos(lieu)),
        hand = Depart(actuel and actuel.hand, MAIN0), back2 = { x = 1, y = 2, z = 3, p = lieu, w = 0, r = 0 } }

    local modeRepos = { key = "back", label = "Rangé", composition = "fru", freezeAnchor = true,
        defaults = DefautRepos(lieu), getAnchor = AncreRepos }
    local modeMain = { key = "hand", label = "En main", composition = "fru", freezeAnchor = true,
        defaults = table.Copy(MAIN0), getAnchor = AncreMain }
    local choix = {}
    for i, L in ipairs(MI.LIEUX) do choix[i] = { text = L.nom, value = i } end

    G.Open({
        title = "Position : Miroir du Souverain",
        sub = "Où il est porté, sa place et sa taille",
        modes = { modeRepos, modeMain },
        values = { back = ArkSwordEditing.back, hand = ArkSwordEditing.hand },
        extras = {
            fields = { { label = "Taille", field = "s", isScale = true, min = 0.15, max = 1.6, decimals = 2, step = 0.02 } },
            -- changer de lieu remet la place « Rangé » a celle du lieu (son repere change d'os)
            combo = { label = "Place :", choices = choix,
                get = function() return ArkSwordEditing and LieuDe(ArkSwordEditing) or lieu end,
                set = function(v)
                    local E = ArkSwordEditing
                    if not E or E.itemID ~= MI.OBJET then return end
                    local i = MI.Lieu(v)
                    if i == LieuDe(E) then return end
                    E.back2.p = i
                    local d = DefautRepos(i)
                    for k, val in pairs(d) do E.back[k] = val modeRepos.defaults[k] = val end
                    if G.InvalidateAnchor then G.InvalidateAnchor() end
                    if G.RefreshEntries then G.RefreshEntries() end
                end },
        },
        drawGhost = DessinerFantome,
        onSave = SauverReglage,
        onClose = function()
            if IsValid(fantome) then fantome:Remove() end
            fantome = nil
            ArkSwordEditing = nil
        end,
    })
end

ArkSwordEditeursPropres = ArkSwordEditeursPropres or {}
ArkSwordEditeursPropres[MI.OBJET] = MI.Editeur

