-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/techniques/_forme_pilotable.lua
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

local E = ARK_MATATABI
E.FORMES = E.FORMES or {}

local NW_ON, NW_CODE, NW_SEQ, NW_T0, NW_LACET = "ArkMatForme_On", "ArkMatForme_Code", "ArkMatForme_Seq", "ArkMatForme_T0", "ArkMatForme_Lacet"
-- VITESSE ET BOITE DU NIVEAU (13/11/2026, reglables au panel) : posees une fois a l'apparition. Le client les lit
-- pour PREDIRE le meme deplacement que le serveur ; sans elles il roulait avec la vitesse du code et la boite d'un
-- joueur, et le serveur le recadrait (a-coups, blocages contre les arbres que le client ne voyait pas).
local NW_VIT, NW_BR, NW_BH = "ArkMatForme_Vit", "ArkMatForme_BoiteR", "ArkMatForme_BoiteH"
-- RESERVE DE PV VUE PAR LES CLIENTS (06/12/2026, report de Nagi : « une barre de vie et un message en haut comme Shukaku ») :
-- posee a l'apparition, mise a jour a chaque coup encaisse, remise a 0 a la fin. Lue par la barre et le bandeau (D.hud_pv).
local NW_PV, NW_PVMAX = "ArkMatForme_Pv", "ArkMatForme_PvMax"
local LIBRE = -999
E.FORME_NW = { on = NW_ON, code = NW_CODE, seq = NW_SEQ, t0 = NW_T0, lacet = NW_LACET, libre = LIBRE }

local function DefDe(ply)
    if not IsValid(ply) or not ply:GetNW2Bool(NW_ON, false) then return nil end
    return E.FORMES[ply:GetNW2String(NW_CODE, "")]
end
E.FormeDe = DefDe
-- 19/12/2026 : cote serveur, les crochets de mouvement lisaient NW_ON pour chaque commande de chaque joueur. ON = les
-- joueurs en forme, tenu aux deux seules ecritures de NW_ON (debut de la forme, nettoyage) et relu sur NW_ON au
-- rechargement. Hors de ON, DefDe rendait nil : ces crochets sortaient sans rien faire ni rien rendre.
local ON
if SERVER then
    ON = E._formeOn or setmetatable({}, { __mode = "k" })
    E._formeOn = ON
    for _, p in player.Iterator() do if p:GetNW2Bool(NW_ON, false) then ON[p] = true end end
end

local function AnimDe(D, seq) local a = D.actions and D.actions[seq] return (a and a.anim) or seq end
E.FormeAnimDe = AnimDe
local function Duree(D, seq) local s = AnimDe(D, seq) return (D.seq[s] and D.seq[s].duree) or 1 end
local function Approcher(a, b, pas)
    local d = math.AngleDifference(b, a)
    if math.abs(d) <= pas then return b end
    return a + (d > 0 and pas or -pas)
end
local function LacetVoulu(ply, actuel)
    local l = ply:GetNW2Float(NW_LACET, LIBRE)
    if l ~= LIBRE then return l end
    local v = ply:GetVelocity()
    if v:Length2DSqr() > 60 * 60 then return v:Angle().y end
    return actuel
end

local function Tourner(ply, D, actuel, dt)
    local voulu = LacetVoulu(ply, actuel)
    local vit = D.tourne
    if ply:GetNW2Float(NW_LACET, LIBRE) ~= LIBRE then
        vit = math.Clamp(math.abs(math.AngleDifference(voulu, actuel)) * 12, D.tourne, D.tourne_coup or 720)
    end
    return Approcher(actuel, voulu, vit * dt)
end

local function Ech(D) return (D and D.echelle) or 1 end

--- La boite de collision : celle du niveau (`boite_rayon`, `boite_hauteur`, panel), sinon celle du code.
local function DimBoite(D, cfg)
    local r, h = D.boite.r * Ech(D), D.boite.h * Ech(D)
    if D.boite_max then r, h = math.min(r, D.boite_max.r), math.min(h, D.boite_max.h) end
    local cr, ch = tonumber(cfg and cfg.boite_rayon), tonumber(cfg and cfg.boite_hauteur)
    if cr and cr >= 16 then r = cr end
    if ch and ch >= 72 then h = ch end
    return r, h
end
E.FormeDimBoite = DimBoite
local function Boite(ply, D, oui, cfg)
    if oui then
        local r, h = DimBoite(D, cfg)
        ply:SetNW2Float(NW_BR, r)
        ply:SetNW2Float(NW_BH, h)
        ply:SetHull(Vector(-r, -r, 0), Vector(r, r, h))
        ply:SetHullDuck(Vector(-r, -r, 0), Vector(r, r, h))
    else
        ply:SetNW2Float(NW_BR, 0)
        ply:SetNW2Float(NW_BH, 0)
        ply:ResetHull()
    end
end
--- Vitesse de la forme : celle du niveau (`vitesse`, panel), sinon celle du code. Lue des deux cotes.
local function VitesseDe(ply, D)
    local v = ply:GetNW2Float(NW_VIT, 0)
    return v > 0 and v or D.vitesse
end

-- la camera de la forme : le client la rend, le serveur y vise la sphere (meme formule, pas de copie)
function E.FormeVue(ply, ang)
    local D = DefDe(ply)
    if not D then return nil end
    local cam = D.camera
    local k = Ech(D)
    local centre = ply:GetPos() + Vector(0, 0, cam.haut * k)
    local voulu = centre - ang:Forward() * cam.recul * k + Vector(0, 0, cam.dessus * k)
    local tr = util.TraceHull({ start = centre, endpos = voulu, mins = Vector(-8, -8, -8), maxs = Vector(8, 8, 8), mask = MASK_SOLID_BRUSHONLY })
    return tr.HitPos, ang
end

if CLIENT then
    local etats = {}
    local VIDE = function() end

    -- LA TETE ET LES ACCESSOIRES. Le corps est cache par RenderOverride, mais la tete et les pieces en bonemerge sont des
    -- modeles a part, restes a la place du joueur (au sol, sous la bete). m.pieces : piece -> etait-elle deja cachee ?
    -- Le timer ARK_FixHeadFloating rallume la tete toutes les 2 s : les pieces connues sont re-verifiees a chaque image
    -- (sans allocation), la recherche par GetChildren reste a 5 Hz, comme PrendreGreffes. Les cosmetiques dessines en
    -- PostPlayerDraw (chapeau, masque, accessoires, arme de dos) passent tous par ARK_CosmeticCulled, qui lit le drapeau.
    local PIECES_PERIODE = 0.2
    local function NotePiece(m, c)
        if IsValid(c) and not c:IsWeapon() and m.pieces[c] == nil then m.pieces[c] = c:GetNoDraw() end
    end
    local function CacherPieces(ply, m)
        local t = CurTime()
        if t >= (m.tPieces or 0) then
            m.tPieces = t + PIECES_PERIODE
            ply.ArkCosmetiquesCaches = true
            NotePiece(m, ply.ARKHead)
            NotePiece(m, ply.ArkEveilTete)
            for _, c in ipairs(ply:GetChildren()) do
                if c:IsEffectActive(EF_BONEMERGE) and not c.ArkMatatabiGreffe then NotePiece(m, c) end
            end
            -- celles que le corps de remplacement porte encore (entree de la forme) reviennent au joueur juste apres
            local p = E._ProxyActifs and E._ProxyActifs[ply]
            if p and p.greffes then
                for c in pairs(p.greffes) do NotePiece(m, c) end
            end
        end
        for c in pairs(m.pieces) do
            if not IsValid(c) then m.pieces[c] = nil
            elseif not c:GetNoDraw() then c:SetNoDraw(true) end
        end
    end
    local function RendrePieces(ply, m)
        if IsValid(ply) then ply.ArkCosmetiquesCaches = nil end
        for c, etaitCachee in pairs(m.pieces) do
            -- ne pas rendre visible ce qui etait deja cache, ni une tete cachee expres
            if IsValid(c) and not etaitCachee and not (IsValid(ply) and c == ply.ARKHead and ply:GetNWBool("Ark_HideHead", false)) then
                c:SetNoDraw(false)
            end
            m.pieces[c] = nil
        end
    end

    local sortants = {}
    local function Retirer(ply)
        local m = etats[ply]
        if m then
            local Rt = m.D and m.D.retrait
            RendrePieces(ply, m)
            if m.D and m.D.SurRetraitClient and IsValid(m.cs) then m.D.SurRetraitClient(m.cs) end
            if Rt and IsValid(m.cs) and IsValid(ply) and ply:Alive() then
                sortants[#sortants + 1] = { cs = m.cs, t0 = CurTime(), d = Rt.duree, smin = Rt.echelle_min * Ech(m.D), s0 = m.cs:GetModelScale() }
            elseif IsValid(m.cs) then m.cs:Remove() end
            if IsValid(ply) and ply.RenderOverride == VIDE then ply.RenderOverride = nil end
            etats[ply] = nil
        end
    end
    E.FormeModele = function(ply) local m = etats[ply] return m and m.cs end

    local function MatEnt(cs)
        local M = Matrix()
        M:SetTranslation(cs:GetPos())
        M:SetAngles(cs:GetAngles())
        return M
    end
    local function Quat(M, sc)
        local m00, m01, m02 = M:GetField(1, 1) / sc, M:GetField(1, 2) / sc, M:GetField(1, 3) / sc
        local m10, m11, m12 = M:GetField(2, 1) / sc, M:GetField(2, 2) / sc, M:GetField(2, 3) / sc
        local m20, m21, m22 = M:GetField(3, 1) / sc, M:GetField(3, 2) / sc, M:GetField(3, 3) / sc
        local tr = m00 + m11 + m22
        if tr > 0 then
            local s = math.sqrt(tr + 1) * 2
            return 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
        elseif m00 > m11 and m00 > m22 then
            local s = math.sqrt(1 + m00 - m11 - m22) * 2
            return (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
        elseif m11 > m22 then
            local s = math.sqrt(1 + m11 - m00 - m22) * 2
            return (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
        end
        local s = math.sqrt(1 + m22 - m00 - m11) * 2
        return (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
    end
    local MF = Matrix()
    local function Melanger(A, B, a)
        local sa = A:GetForward():Length()
        local sb = B:GetForward():Length()
        if not (sa > 1e-4 and sb > 1e-4) then return B end       -- 17/12 : os à l'échelle 0 = division par zéro, matrice invalide
        local w1, x1, y1, z1 = Quat(A, sa)
        local w2, x2, y2, z2 = Quat(B, sb)
        if w1 * w2 + x1 * x2 + y1 * y2 + z1 * z2 < 0 then w2, x2, y2, z2 = -w2, -x2, -y2, -z2 end
        local w, x, y, z = Lerp(a, w1, w2), Lerp(a, x1, x2), Lerp(a, y1, y2), Lerp(a, z1, z2)
        local n = math.sqrt(w * w + x * x + y * y + z * z)
        w, x, y, z = w / n, x / n, y / n, z / n
        local sc = Lerp(a, sa, sb)
        MF:SetField(1, 1, (1 - 2 * (y * y + z * z)) * sc) MF:SetField(1, 2, (2 * (x * y - z * w)) * sc) MF:SetField(1, 3, (2 * (x * z + y * w)) * sc)
        MF:SetField(2, 1, (2 * (x * y + z * w)) * sc) MF:SetField(2, 2, (1 - 2 * (x * x + z * z)) * sc) MF:SetField(2, 3, (2 * (y * z - x * w)) * sc)
        MF:SetField(3, 1, (2 * (x * z - y * w)) * sc) MF:SetField(3, 2, (2 * (y * z + x * w)) * sc) MF:SetField(3, 3, (1 - 2 * (x * x + y * y)) * sc)
        MF:SetTranslation(LerpVector(a, A:GetTranslation(), B:GetTranslation()))
        return MF
    end

    local function Capturer(cs, m, duree)
        if not duree or duree <= 0 then m.fondu = nil return end
        local n = cs:GetBoneCount()
        if not n or n <= 0 then return end
        local inv = MatEnt(cs):GetInverseTR()
        local snap = {}
        for i = 0, n - 1 do
            local b = cs:GetBoneMatrix(i)
            if b then snap[i] = inv * b end
        end
        m.fondu = { t0 = CurTime(), d = duree, snap = snap, cav = m.cavLocal and { m.cavLocal[1], m.cavLocal[2] } }
    end
    local function PoidsFondu(m)
        local f = m.fondu
        if not f then return 1 end
        local a = (CurTime() - f.t0) / f.d
        if a >= 1 then return 1 end
        return a * a * (3 - 2 * a)
    end
    local function AppliquerFondu(cs, m)
        local f = m.fondu
        if not f then return end
        local a = PoidsFondu(m)
        if a >= 1 then m.fondu = nil return end
        local M = MatEnt(cs)
        for i, s in pairs(f.snap) do
            local cur = cs:GetBoneMatrix(i)
            if cur then cs:SetBoneMatrix(i, Melanger(M * s, cur, a)) end
        end
    end

    local function Rappel(cs, D, m)
        if not (D.fondu or D.ConstruireOs) then return end
        cs.ArkMatFormeCadre = m
        cs:AddCallback("BuildBonePositions", function(ent, nb)
            local mm = ent.ArkMatFormeCadre
            if not mm then return end
            if D.ConstruireOs then D.ConstruireOs(ent, mm) end
            AppliquerFondu(ent, mm)
        end)
    end
    local function Animer(m, D, cs, seq, debut, boucle)
        if seq ~= m.seq then
            if D.fondu and m.seq then Capturer(cs, m, D.fondu[seq] or D.fondu.defaut) end
            local id = cs:LookupSequence(seq)
            if id and id >= 0 then cs:ResetSequence(id) cs:SetPlaybackRate(0) end
            m.seq = seq
        end
        local c = (CurTime() - debut) / Duree(D, seq)
        local cyc = boucle and (c % 1) or math.Clamp(c, 0, 1)
        cs:SetCycle(cyc)
        return cyc
    end

    local candidats, prochainScan = {}, 0
    local function Rescanner()
        prochainScan = CurTime() + 0.2
        for p in pairs(candidats) do candidats[p] = nil end
        for _, p in player.Iterator() do if p:GetNW2Bool(NW_ON, false) then candidats[p] = true end end   -- 19/12/2026 : sans copie
    end
    hook.Add("EntityNetworkedVarChanged", "ArkMatForme_Actifs", function(ent, nom, _, val)
        if nom == NW_ON and val and IsValid(ent) and ent:IsPlayer() then candidats[ent] = true end
    end)
    local function Traiter(ply, ft)
        local D = DefDe(ply)
        local m = etats[ply]
        if m and (not D or m.code ~= D.code) then Retirer(ply) m = nil end
        if not (D and ply:Alive() and not ply:IsDormant()) then
            if m then Retirer(ply) end
            return
        end
        if not m then
            local cs = ClientsideModel(D.modele, RENDERGROUP_OPAQUE)
            if not IsValid(cs) then return end
            cs:DrawShadow(true)
            cs:CreateShadow()
            local b = D.bornes or { Vector(-600, -400, -60), Vector(400, 400, 600) }
            cs:SetRenderBounds(b[1] * Ech(D), b[2] * Ech(D))
            -- 19/12 : incarnation (statue Gedō) : il sort de sa bouche déjà à sa taille, sans croissance (comme Saiken)
            local cr = D.croissance and not ply:GetNW2Bool("ArkMatatabiIncarne", false)
            m = { code = D.code, D = D, cs = cs, lacet = ply:EyeAngles().y, nait = cr and CurTime() or nil, pieces = {} }
            cs:SetModelScale((cr and D.croissance.echelle_min or 1) * Ech(D), 0)
            etats[ply] = m
            Rappel(cs, D, m)
        end

        if ply.RenderOverride ~= VIDE then ply.RenderOverride = VIDE end
        CacherPieces(ply, m)
        local cs = m.cs
        local vb = ply:GetVelocity()
        vb.z = 0
        m.lacet = Tourner(ply, D, m.lacet, ft)
        cs:SetPos(ply:GetPos())
        m.ang = m.ang or Angle()
        m.ang.y = m.lacet
        cs:SetAngles(m.ang)
        local impose, t0 = ply:GetNW2String(NW_SEQ, ""), ply:GetNW2Float(NW_T0, 0)
        local seq, debut, boucle
        local defi = impose ~= "" and D.actions[impose]
        local sol = ply:IsOnGround()
        local L = D.loco

        if m.sol == false and sol and L.atterrissage then m.atterri = CurTime() end
        m.sol = sol
        if defi and defi.maintien then
            seq, debut, boucle = AnimDe(D, impose), t0, true
        elseif impose ~= "" and CurTime() - t0 < Duree(D, impose) then
            seq, debut, boucle = AnimDe(D, impose), t0, false
        else
            local voulu = vb:Length2D() > 60 and L.course or L.idle
            if not sol and L.chute then voulu = L.chute
            elseif m.atterri and L.atterrissage and CurTime() - m.atterri < Duree(D, L.atterrissage) and vb:Length2D() <= 60 then
                voulu = L.atterrissage
            end
            if voulu ~= m.loco then m.loco, m.locoT0 = voulu, (voulu == L.atterrissage and m.atterri) or CurTime() end
            seq, debut, boucle = m.loco, m.locoT0, m.loco ~= L.atterrissage
        end
        if D.substitut and D.substitut[seq] then seq = D.substitut[seq] end
        local Cr = D.croissance
        if Cr and m.nait then
            local a = math.Clamp((CurTime() - m.nait) / Cr.duree, 0, 1)
            local e = 1 - (1 - a) * (1 - a) * (1 - a)
            cs:SetModelScale(Lerp(e, Cr.echelle_min, 1) * Ech(D), 0)
            if a >= 1 then m.nait = nil end
        end
        local cyc = Animer(m, D, cs, seq, debut, boucle)
        if D.SurModeleClient then D.SurModeleClient(ply, m, cs, seq, cyc) end
    end
    hook.Add("Think", "ArkMatForme_Client", function()
        local ft = FrameTime()
        for i = #sortants, 1, -1 do
            local o = sortants[i]
            local a = (CurTime() - o.t0) / o.d
            if not IsValid(o.cs) or a >= 1 then
                if IsValid(o.cs) then o.cs:Remove() end
                table.remove(sortants, i)
            else
                o.cs:SetModelScale(Lerp(a * a, o.s0, o.smin), 0)
                o.cs:FrameAdvance(0)
            end
        end
        if CurTime() >= prochainScan then Rescanner() end
        for ply in pairs(candidats) do if IsValid(ply) then Traiter(ply, ft) else candidats[ply] = nil end end
        for ply in pairs(etats) do
            if not IsValid(ply) then Retirer(ply) elseif not candidats[ply] then Traiter(ply, ft) end
        end
    end)

    -- LANCEE DEPUIS LA BARRE DE JUTSUS, la forme n'a pas l'arme du kit en main (dont le CalcView portait la vue) :
    -- la camera de jeu (ark_core) se retire et la vue de la forme est rendue ici, tant que la forme est la.
    local function FormeAffichee(ply)
        if not IsValid(ply) or not ply:GetNW2Bool(NW_ON, false) then return false end
        local w = ply:GetActiveWeapon()
        return not (IsValid(w) and w.ArkMatatabiCode)
    end
    ARK_CAM_CEDE = ARK_CAM_CEDE or {}
    ARK_CAM_CEDE.ArkMatForme = function(ply) return ply == LocalPlayer() and FormeAffichee(ply) end
    hook.Add("CalcView", "ArkMatForme_Vue", function(ply, pos, ang, fov)
        if LAB and LAB.actif then return end
        if ply ~= LocalPlayer() or not FormeAffichee(ply) then return end
        local o, a = E.FormeVue(ply, ang)
        if not o then return end
        local D = DefDe(ply)
        if D and D.SecousseVue then o, a = D.SecousseVue(o, a) end
        return { origin = o, angles = a, fov = (D and D.FovVue and D.FovVue(fov)) or fov, drawviewer = true }
    end)

    -- BARRE DE VIE ET BANDEAU, COMME SHUKAKU (06/12/2026, Nagi : « une barre de vie et un message en haut comme Shukaku »).
    -- D.hud_pv = { nom, titre, sous_titre, couleur } : la barre de la reserve en bas de l'ecran du pilote, le bandeau en haut
    -- de l'ecran de TOUT le serveur tant qu'une forme qui en porte un est pilotee. Meme dessin que Shukaku
    -- (ark_jutsu_subs/lua/autorun/sub_shukaku_invoc.lua), polices propres (pas d'ordre de chargement a respecter).
    surface.CreateFont("ArkMatForme_PvNb", { font = "Trebuchet MS", size = 26, weight = 800, antialias = true, extended = true })
    surface.CreateFont("ArkMatForme_PvNom", { font = "Trebuchet MS", size = 40, weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkMatForme_Titre", { font = "Chinese Rocks Rg", size = 42, weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkMatForme_SousTitre", { font = "Chinese Rocks Rg", size = 22, weight = 400, antialias = true, extended = true })
    local NOIR, FOND = Color(0, 0, 0, 200), Color(20, 20, 20, 220)
    local function Teinte(c, a) return Color(c[1], c[2], c[3], a) end

    local lisse = 1
    hook.Add("HUDPaint", "ArkMatForme_Pv", function()
        local ply = LocalPlayer()
        local D = DefDe(ply)
        local H = D and D.hud_pv
        local maxi = H and ply:GetNW2Int(NW_PVMAX, 0) or 0
        if maxi <= 0 then lisse = 1 return end
        local pv = math.Clamp(ply:GetNW2Int(NW_PV, 0), 0, maxi)
        local ratio = pv / maxi
        lisse = Lerp(FrameTime() * 5, lisse, ratio)
        local coul = H.couleur or { 214, 139, 0 }
        local w, h = ScrW() * 0.4, 32
        local x, y = ScrW() / 2 - w / 2, ScrH() * 0.88
        draw.RoundedBox(8, x - 3, y - 3, w + 6, h + 6, NOIR)
        draw.RoundedBox(6, x, y, w, h, FOND)
        local lw = math.floor(w * lisse)
        if lw > 4 then
            draw.RoundedBox(4, x + 2, y + 2, lw - 4, h - 4, Teinte(coul, 240))
            if lw > 8 then draw.RoundedBox(2, x + 4, y + 3, lw - 8, (h - 4) * 0.35, Color(255, 255, 255, 60)) end
        end
        local vw = math.floor(w * ratio)
        if vw > 0 and vw < lw - 4 then draw.RoundedBox(4, x + 2 + vw, y + 2, lw - vw - 4, h - 4, Color(255, 80, 40, 180)) end
        draw.SimpleText(string.Comma(pv) .. " / " .. string.Comma(maxi), "ArkMatForme_PvNb", ScrW() / 2, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(H.nom or D.nom, "ArkMatForme_PvNom", ScrW() / 2, y - 28, Teinte(coul, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)

    -- le bandeau : recherche des formes pilotees 2 fois par seconde (comme Shukaku), pas a chaque image
    local bandeau, prochain = nil, 0
    hook.Add("HUDPaint", "ArkMatForme_Bandeau", function()
        if CurTime() >= prochain then
            prochain = CurTime() + 0.5
            bandeau = nil
            for _, p in ipairs(player.GetAll()) do
                local D = DefDe(p)
                if D and D.hud_pv and D.hud_pv.titre and p:GetNW2Int(NW_PVMAX, 0) > 0 then bandeau = D.hud_pv break end
            end
        end
        if not bandeau then return end
        local coul = bandeau.couleur or { 214, 139, 0 }
        local titre, sous = bandeau.titre, bandeau.sous_titre or ""
        surface.SetFont("ArkMatForme_Titre")
        local tw, th = surface.GetTextSize(titre)
        surface.SetFont("ArkMatForme_SousTitre")
        local sw, sh = surface.GetTextSize(sous)
        local l, cx, y = math.max(tw, sw), ScrW() / 2, 6
        draw.RoundedBox(4, cx - l / 2 - 20, y, l + 40, th + sh + 16, Color(0, 0, 0, 120))
        local ty = y + 6
        surface.SetFont("ArkMatForme_Titre")
        surface.SetTextColor(0, 0, 0, 150) surface.SetTextPos(cx - tw / 2 + 2, ty + 2) surface.DrawText(titre)
        surface.SetTextColor(coul[1], coul[2], coul[3], 255) surface.SetTextPos(cx - tw / 2, ty) surface.DrawText(titre)
        if sous ~= "" then
            local sy = ty + th + 4
            surface.SetFont("ArkMatForme_SousTitre")
            surface.SetTextColor(0, 0, 0, 100) surface.SetTextPos(cx - sw / 2 + 1, sy + 1) surface.DrawText(sous)
            surface.SetTextColor(255, 60, 60, 210) surface.SetTextPos(cx - sw / 2, sy) surface.DrawText(sous)
        end
    end)
end

hook.Add("SetupMove", "ArkMatForme_Mouvement", function(ply, mv)
    if SERVER and not ON[ply] then return end
    local D = DefDe(ply)
    if not D then
        -- client : la boite predite revient a celle d'un joueur avec la forme
        if CLIENT and ply.ArkMatBoiteCl then ply.ArkMatBoiteCl = nil ply:ResetHull() end
        return
    end
    if CLIENT then
        local r, h = ply:GetNW2Float(NW_BR, 0), ply:GetNW2Float(NW_BH, 0)
        local cle = r > 0 and (r * 10000 + h) or nil
        if cle and ply.ArkMatBoiteCl ~= cle then
            ply.ArkMatBoiteCl = cle
            ply:SetHull(Vector(-r, -r, 0), Vector(r, r, h))
            ply:SetHullDuck(Vector(-r, -r, 0), Vector(r, r, h))
        end
    end

    if SERVER then ply.ArkMatFormeDuck = bit.band(mv:GetButtons(), IN_DUCK) ~= 0 end
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    local kv = VitesseDe(ply, D) * math.sqrt(Ech(D))
    mv:SetMaxClientSpeed(kv)
    mv:SetMaxSpeed(kv)
    local sq, t0 = ply:GetNW2String(NW_SEQ, ""), ply:GetNW2Float(NW_T0, 0)
    local a = D.actions[sq]
    if not a or (not a.maintien and CurTime() - t0 >= Duree(D, sq)) then return end
    local ta = CurTime() - t0

    local el = a.elan
    if a.elans then
        el = nil
        for _, e in ipairs(a.elans) do if ta >= e[1] and ta <= e[2] then el = e break end end
    end
    local stop = false
    if el and el[5] then
        local l0 = ply:GetNW2Float(NW_LACET, LIBRE)
        local fw = Angle(0, l0 ~= LIBRE and l0 or ply:EyeAngles().y, 0):Forward()
        local o = ply:GetPos()
        for _, e in ipairs(player.GetAll()) do
            if e ~= ply and e:Alive() then
                local v = e:GetPos() - o
                v.z = 0
                local d = v:Length()
                if d < el[5] * Ech(D) and d > 1 and v:Dot(fw) / d > 0.5 then stop = true break end
            end
        end

        if not stop and el[6] then
            for _, e in ipairs(ents.FindInSphere(o, el[5] * Ech(D))) do
                if e ~= ply and (e:IsNPC() or e:IsNextBot()) then
                    local v = e:GetPos() - o
                    v.z = 0
                    local d = v:Length()
                    if d < el[5] * Ech(D) and d > 1 and v:Dot(fw) / d > 0.5 then stop = true break end
                end
            end
        end
    end
    if el and not stop and ta >= el[1] and ta <= el[2] then
        local l = ply:GetNW2Float(NW_LACET, LIBRE)
        local f = Angle(0, l ~= LIBRE and l or ply:EyeAngles().y, 0):Forward() * el[3] * Ech(D)
        local vz = el[4] and el[4] * math.sqrt(Ech(D))
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
        mv:SetVelocity(Vector(f.x, f.y, vz and (ta < (el[1] + el[2]) * 0.5 and vz or mv:GetVelocity().z) or math.min(mv:GetVelocity().z, 0)))
        return
    end
    if a.gel then
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

local S = {}
E.Forme = S
local Pas

if SERVER then
    local function Pos3(t, i) return Vector(t[i], t[i + 1], t[i + 2]) end

    function S.Trajet(c, seq, t, col)
        local tr = c.D.trajets and c.D.trajets[AnimDe(c.D, seq)]
        if not tr then return nil end
        local f = math.Clamp(t * 30, 0, #tr - 1)
        local a, b = math.floor(f), math.min(math.floor(f) + 1, #tr - 1)
        local v = LerpVector(f - a, Pos3(tr[a + 1], col), Pos3(tr[b + 1], col)) * Ech(c.D)
        v:Rotate(Angle(0, c.lacet, 0))
        return c.ply:GetPos() + v
    end
    local function DistSegment(p, a, b)
        local ab = b - a
        local l2 = ab:LengthSqr()
        local t = l2 > 0 and math.Clamp((p - a):Dot(ab) / l2, 0, 1) or 0
        return p:Distance(a + ab * t)
    end

    function S.Frapper(c, e, dmg, cle, reaction)
        local deja = c.cumul[e] or 0
        local d = math.min(dmg, c.cfg.plafond - deja)
        if d <= 0 then return false end
        if c:Toucher(e, { degats = d, cle = cle, recul = 0, haut = 0 }) then
            c.cumul[e] = deja + d
            S.Reagir(c, e, reaction)
            return true
        end
        return false
    end

    function S.Reagir(c, e, reaction)
        if not reaction then return end
        if c.D.Reaction then c.D.Reaction(c, e, reaction) elseif E.Reaction then E.Reaction(c, e, reaction) end
    end

    function S.Son(c, wav, ent, niveau, hauteur)
        ent = IsValid(ent) and ent or c.ply
        local chemin = E.CheminSon(c.def.dossier_sons or c.code, wav)
        -- 06/12 nuit : portee selon la taille pour les autres joueurs, niveau d'origine pour le pilote (sv_moteur.lua)
        E.SonPortee(chemin, ent, nil, niveau or 95, hauteur or 100, 1, c.echelle or Ech(c.D), c.ply)
        hook.Run(E.PREFIXE .. "_Son", ent, chemin, "jouer")
    end
    function S.SonPos(c, wav, pos, niveau, hauteur)
        local chemin = E.CheminSon(c.def.dossier_sons or c.code, wav)
        E.SonPortee(chemin, nil, pos, niveau or 95, hauteur or 100, 1, c.echelle or Ech(c.D), c.ply)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
    end

    function S.Point(c, avant, haut, gauche)
        local a = c.action
        local v = Vector(avant or 0, gauche or 0, haut or 0) * Ech(c.D)
        v:Rotate(Angle(0, (a and a.lacet) or c.lacet, 0))
        return c.ply:GetPos() + v
    end
    local function DistCapsule(p, e)
        local a = e:GetPos()
        local h = e:OBBMaxs().z
        local z = math.Clamp(p.z, a.z, a.z + h)
        return math.max(0, Vector(p.x - a.x, p.y - a.y, p.z - z):Length() - 16)
    end

    local function CoupPfx(c, a, cle)
        a.coupPfx = a.coupPfx or {}
        if a.coupPfx[cle] then return end
        a.coupPfx[cle] = true
        if ARK_POSTFX then

            local def = c.D and c.D.actions and c.D.actions[a.seq]

            if def and def.sans_pfx_commun and def.sans_pfx_commun() then return end
            ARK_POSTFX.Declencher("coup_geant", c.ply:GetPos() + Angle(0, a.lacet or c.ply:EyeAngles().y, 0):Forward() * 200 * (c.D and c.D.echelle or 1), 2200, c.ply,
                def and def.pfx_force and { force = def.pfx_force } or nil)
        end
    end
    local function TesterBoites(c, a, def, b, k)
        local cle = a.seq .. "_b" .. k .. "_" .. math.floor(a.t0 * 100)
        local k = Ech(c.D)
        local r = (b.rayon or 45) * k
        local pts = {}
        for i, ct in ipairs(b.centres) do pts[i] = S.Point(c, ct[1], ct[2] or 0) end
        local centre = pts[1]
        for _, e in ipairs(c:Cibles(centre, 700 * k)) do
            if not c.touches[cle .. "_" .. e:EntIndex()] then
                local mieux
                for i, ct in ipairs(b.centres) do
                    local p = pts[i]
                    local d
                    if b.cylindre then local q = e:GetPos() d = math.max(0, Vector(p.x - q.x, p.y - q.y, 0):Length() - 16)
                    elseif k > 2 then

                        local q = e:GetPos()
                        local dz = math.max(0, math.abs(p.z - (q.z + 36)) - 60 * k)
                        d = math.max(0, Vector(p.x - q.x, p.y - q.y, dz):Length() - 16)
                    else d = DistCapsule(p, e) end
                    if d <= (ct[4] and ct[4] * k or r) then
                        local dmg = c.cfg.degats[ct[3] or b.degats or a.seq] or 0
                        if not mieux or dmg > mieux then mieux = dmg end
                    end
                end
                if mieux then
                    local ok
                    if mieux > 0 then ok = S.Frapper(c, e, mieux, cle, b.reaction)
                    else ok = c:Toucher(e, { degats = 0, cle = cle, recul = 0, haut = 0 }) if ok then S.Reagir(c, e, b.reaction) end end
                    if ok then
                        c:Journal("touche %s boite %d img %.1f degats %d", a.seq, k, (CurTime() - a.t0) * 30, mieux)
                        if b.SurTouche then b.SurTouche(c, e) end
                        if not b.sans_impact and c.D.SurTouche then c.D.SurTouche(c, e, a.seq, k, (e:WorldSpaceCenter() - c.ply:GetPos()):GetNormalized()) end
                    end
                end
            end
        end
    end
    function S.Zone(c, centre, rayon, dmg, cle, reaction)
        local n = 0
        for _, e in ipairs(c:Cibles(centre + Vector(0, 0, 40), rayon * Ech(c.D))) do
            if S.Frapper(c, e, dmg, cle, reaction) then n = n + 1 end
        end
        return n
    end
    function S.Sol(pos, filtre)
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 200), endpos = pos - Vector(0, 0, 2000), filter = filtre, mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or pos
    end
    local function Diffuser(c)
        local ply = c.ply
        ply:SetNW2String(NW_SEQ, c.action and c.action.seq or "")
        ply:SetNW2Float(NW_T0, c.action and c.action.t0 or 0)
        ply:SetNW2Float(NW_LACET, (c.action and c.action.lacet) or LIBRE)
    end

    function S.LacetVise(c)
        local D, ply = c.D, c.ply
        local vise = ply:EyeAngles().y
        if D.auto_visee == false then return vise end
        local o = ply:GetPos()
        local mieux, score
        for _, e in ipairs(c:Cibles(o + Vector(0, 0, 40), (D.portee_visee or 700) * Ech(D))) do
            local v = e:GetPos() - o
            local d = math.abs(math.AngleDifference(v:Angle().y, vise))
            if d <= (D.cone_visee or 60) and (not score or d < score) then mieux, score = v:Angle().y, d end
        end
        return mieux or vise
    end
    function S.Jouer(c, seq, o)
        o = o or {}

        local t = CurTime() - (o.decalage or 0)
        local def = c.D.actions[seq] or {}
        c.action = { seq = seq, t0 = t, fin = def.maintien and math.huge or (t + Duree(c.D, seq)),
                     lacet = o.viser and (def.sans_visee and c.ply:EyeAngles().y or S.LacetVise(c)) or o.lacet,
                     impact = false, tir = false, sons = 1, ev = {} }
        Diffuser(c)
        c:Journal("action %s (%.2f s)", seq, Duree(c.D, seq))
        if c.D.SurJouer then c.D.SurJouer(c, seq) end
    end
    local function FinAction(c)
        local a = c.action
        c.action = nil
        local def = a and c.D.actions[a.seq]
        if def and def.suite and (not def.suite_si or def.suite_si(c)) then S.Jouer(c, def.suite, { lacet = a.lacet }) return end
        Diffuser(c)
    end
    S.FinAction = FinAction
    local function TesterSegment(c, a, def, t, k)
        local D = c.D
        local seg = def.segment or D.segment
        local pas = {}
        local t0 = a.lastT or (t - FrameTime())
        for i = 0, 3 do
            local ti = Lerp(i / 3, t0, t)
            pas[#pas + 1] = { S.Trajet(c, a.seq, ti, seg[1]), S.Trajet(c, a.seq, ti, seg[2]) }
        end
        if not pas[1][1] then return end
        local r = (def.rayon or c.cfg.rayon_segment) * Ech(c.D)
        local milieu = (pas[#pas][1] + pas[#pas][2]) * 0.5
        local portee = pas[#pas][1]:Distance(pas[#pas][2]) * 0.5 + r + 200
        local cle = a.seq .. "_" .. k .. "_" .. math.floor(a.t0 * 100)
        for _, e in ipairs(c:Cibles(milieu, portee)) do
            if not c.touches[cle .. "_" .. e:EntIndex()] then
                local c0 = e:GetPos()
                for _, s in ipairs(pas) do
                    local haut = math.max(s[1].z, s[2].z)
                    local kz = Ech(c.D)
                    if haut >= c0.z - 40 * kz and math.min(s[1].z, s[2].z) <= c0.z + 90 * kz
                        and DistSegment(c0, Vector(s[1].x, s[1].y, c0.z), Vector(s[2].x, s[2].y, c0.z)) <= r then
                        local dmg = c.cfg.degats[def.degats or a.seq] or 60
                        if S.Frapper(c, e, dmg, cle, def.reaction) then
                            c:Journal("touche %s %d t %.2f", a.seq, k, t)
                            if D.SurTouche then D.SurTouche(c, e, a.seq, k, (s[2] - s[1]):GetNormalized()) end
                        end
                        break
                    end
                end
            end
        end
    end

    Pas = function(c)
        local ply, D = c.ply, c.D
        local t = CurTime()
        if D.SurPas then D.SurPas(c, t) end
        c.lacet = Tourner(ply, D, c.lacet, t - (c.dernierPas or t))
        local dt = t - (c.dernierPas or t)
        c.dernierPas = t

        local sol = ply:IsOnGround()
        local sa = D.loco.son_atterrissage
        if c.sol == false and sol and sa then S.Son(c, sa[1], ply, 85, sa[2]) end
        c.sol = sol

        local duck = ply.ArkMatFormeDuck == true or c.garde_forcee == true
        if c.duck and not duck and c.action and D.garde and c.action.seq == D.garde then FinAction(c) end
        c.duck = duck
        c.garde_tenue = duck
        if duck and not c.action and D.garde and sol then S.Jouer(c, D.garde, { lacet = c.lacet }) end
        local a = c.action
        if a then
            local def = D.actions[a.seq] or {}
            local ta = t - a.t0
            local sons = D.sons_seq and D.sons_seq[a.seq]
            while sons and sons[a.sons] and ta >= sons[a.sons][1] do
                S.Son(c, sons[a.sons][2], ply, 95, sons[a.sons][3])
                a.sons = a.sons + 1
            end
            for k, w in ipairs(def.touches or {}) do
                if ta >= w[1] and ta <= w[1] + w[2] then
                    CoupPfx(c, a, "t" .. k)
                    TesterSegment(c, a, def, ta, k)
                end
            end

            for k, b in ipairs(def.boites or {}) do
                if ta >= b[1] and ta <= b[2] then
                    CoupPfx(c, a, "b" .. k)
                    TesterBoites(c, a, def, b, k)
                end
            end

            for k, ev in ipairs(def.evenements or {}) do
                if not a.ev[k] and ta >= ev[1] then
                    a.ev[k] = true
                    local ok, err = pcall(ev[2], c, a, def)
                    if not ok then ErrorNoHalt("[ArkMatatabi] forme " .. a.seq .. " : " .. tostring(err) .. "\n") end
                    if c.action ~= a then return end
                end
            end
            a.lastT = ta
            if def.impact and not a.impact and ta >= def.impact then
                a.impact = true
                if D.SurImpact then D.SurImpact(c, a.seq, def) end
            end
            if def.tir and not a.tir and ta >= def.tir then
                a.tir = true
                if D.SurTir then D.SurTir(c, a.seq, def) end
            end
            if c.suivant and def.action and ta >= def.action then
                local s = c.suivant
                c.suivant = nil
                S.Jouer(c, s, { viser = true })
                return
            end
            if t >= a.fin then
                if a.seq == D.mort then c:Fin("forme vaincue", true) return end
                FinAction(c)
            end
        else
            local L = D.loco
            if ply:GetVelocity():Length2D() > 60 and L.pas and L.son_pas then
                local d = Duree(D, L.course)
                local avant = (c.courseT or 0) % d
                c.courseT = (c.courseT or 0) + dt
                local apres = c.courseT % d
                for _, p in ipairs(L.pas) do
                    if (avant < p and apres >= p) or (apres < avant and (p > avant or p <= apres)) then
                        c:Son(L.son_pas, ply, L.niveau_pas or 85)

                        if ARK_POSTFX then ARK_POSTFX.Declencher("pas_geant", ply:GetPos(), 1800, ply) end
                    end
                end
            else
                c.courseT = 0
            end
        end
    end
end

function E.FormePilotable(D)
    E.FORMES[D.code] = D
    for _, f in ipairs(D.pcf or {}) do game.AddParticles("particles/" .. f .. ".pcf") end
    for _, s in pairs(D.fx or {}) do PrecacheParticleSystem(s) end
    local function Vue(ply, pos, ang, fov)
        if not (CLIENT and E.FormeVue) then return nil end
        local o, a = E.FormeVue(ply, ang)
        if o and D.SecousseVue then o, a = D.SecousseVue(o, a) end
        if o then return o, a, (D.FovVue and D.FovVue(fov)) or fov end
    end
    if CLIENT then
        E.Definir(D.code, { nom = D.nom, systemes = {}, modeles = { D.modele }, gel = true, fin_arme = true, niveaux = { [1] = {} },
                            CalcView = Vue })
        return
    end
    E.Definir(D.code, {
        nom = D.nom, pcf = D.pcf and D.pcf[1], systemes = {}, sons = D.sons, modeles = { D.modele }, gel = true, fin_arme = true,
        -- chien de garde : 600 s, ou D.duree_max (0 = aucun, forme sans fin : Nibi, 06/12/2026 ; sv_moteur.lua)
        duree_max = D.duree_max or 600, commun = D.commun, niveaux = D.niveaux, CalcView = Vue,

        Verifier = function(ply, cfg)
            if not (cfg and cfg.incarne) and not ply:IsOnGround() then return false, "pas au sol" end
            local r, h = DimBoite(D, cfg)
            local tr = util.TraceHull({ start = ply:GetPos() + Vector(0, 0, 4), endpos = ply:GetPos() + Vector(0, 0, 4),
                mins = Vector(-r, -r, 0), maxs = Vector(r, r, h), filter = player.GetAll(), mask = MASK_PLAYERSOLID_BRUSHONLY })
            if tr.StartSolid or tr.Hit then return false, "pas de place" end
            return true
        end,

        Lancer = function(ctx)
            local ply, cfg = ctx.ply, ctx.cfg
            -- 19/12 : INCARNATION (statue Gedō, cfg.incarne, ARK_MATATABI.Incarner) : le joueur sort de la bouche de la statue
            -- DÉJÀ transformé, comme Saiken : ni sol exigé (il vient d'être posé), ni anim du lanceur, ni entrée.
            local inc = cfg.incarne == true
            if not inc and not ply:IsOnGround() then ctx:Fin("pas au sol") return end

            local r, h = DimBoite(D, cfg)
            local tr = util.TraceHull({ start = ply:GetPos() + Vector(0, 0, 4), endpos = ply:GetPos() + Vector(0, 0, 4),
                mins = Vector(-r, -r, 0), maxs = Vector(r, r, h), filter = player.GetAll(), mask = MASK_PLAYERSOLID_BRUSHONLY })
            if tr.StartSolid or tr.Hit then ctx:Fin("pas de place") return end
            ctx.D, ctx.cumul, ctx.lacet, ctx.pv = D, {}, ply:EyeAngles().y, cfg.pv or 1000
            ctx.echelle = Ech(D)
            local Ap = D.apparition
            ctx:Geler(true)

            if Ap.anim_lanceur and not inc then ctx:Anim(Ap.anim_lanceur, false, Ap.vitesse_lanceur or 1, { fin = 0.05 }) end
            if D.SurDebut and not inc then D.SurDebut(ctx) end
            local tl = inc and 0 or Ap.t_lanceur
            ctx:Verrouiller(tl + 0.3)
            ctx:Apres(tl, function(c)
                ply:SetNW2String(NW_CODE, D.code)
                ON[ply] = true
                ply:SetNW2Bool(NW_ON, true)
                ply:SetNW2Float(NW_VIT, tonumber(cfg.vitesse) or D.vitesse)
                Boite(ply, D, true, cfg)
                c.vue = { ply:GetViewOffset(), ply:GetViewOffsetDucked(), ply:GetStepSize(), ply:GetWalkSpeed(), ply:GetRunSpeed(),
                          ply:GetCollisionGroup() }
                ply:SetViewOffset(Vector(0, 0, D.vue_h * Ech(D)))
                ply:SetViewOffsetDucked(Vector(0, 0, D.vue_h * Ech(D)))
                ply:SetStepSize(40 * math.sqrt(Ech(D)))
                ply:SetWalkSpeed(VitesseDe(ply, D) * math.sqrt(Ech(D)))
                ply:SetRunSpeed(VitesseDe(ply, D) * math.sqrt(Ech(D)))

                ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)
                if not inc then S.Jouer(c, Ap.seq, { lacet = c.lacet, decalage = Ap.decalage }) end
                c:StopAnim(0.1)
                c:Geler(false)
                c.pilote = true
                if D.SurApparition then D.SurApparition(c) end
                c:Repeter(0.01, Pas)
                ply:SetNW2Int(NW_PVMAX, math.max(0, math.ceil(c.pv or 0)))
                ply:SetNW2Int(NW_PV, math.max(0, math.ceil(c.pv or 0)))
                -- 06/12/2026 (Nagi : « faire en sorte quil nest pas de limite juste 50K HP ») : `duree_forme` du niveau,
                -- 0 = sans fin (fin a 0 PV de reserve, par Recharger, la mort ou le K.O.). Les formes qui n'en ont pas
                -- (Chute ecrasante) gardent leur `duree`.
                local duree = tonumber(cfg.duree_forme ~= nil and cfg.duree_forme or cfg.duree) or 0
                if duree > 0 then c:Apres(duree, function(cc) cc:Fin("fin de la forme", true) end) end
            end)
        end,

        Action = function(ctx, quoi)
            if not ctx.pilote then return end
            local a = ctx.action
            local t = CurTime()
            if a and a.seq == D.mort then return end
            local T = D.techniques or {}
            local ply = ctx.ply
            local maj = ply:KeyDown(IN_SPEED) or ctx.maj_forcee == true
            ctx.maj_forcee = nil

            local function Technique(seq)
                if not seq or a or not ply:IsOnGround() then return end
                ctx.rech = ctx.rech or {}
                if t < (ctx.rech[seq] or 0) then return end
                -- recharge du niveau (`recharge_<technique>`, panel), sinon celle du code
                ctx.rech[seq] = t + (tonumber(ctx.cfg and ctx.cfg["recharge_" .. seq]) or (D.recharges or {})[seq] or 6)
                S.Jouer(ctx, seq, { viser = true })
            end
            if quoi == "primaire" then
                if not ply:IsOnGround() then return end
                if maj and T.maj_primaire then Technique(T.maj_primaire) return end
                if not a then S.Jouer(ctx, D.combo[1], { viser = true }) return end

                local suivant
                if D.combo_suite then
                    suivant = D.combo_suite[a.seq]
                    if isfunction(suivant) then suivant = suivant(ctx) end
                else
                    for i, s in ipairs(D.combo) do if a.seq == s then suivant = D.combo[i + 1] break end end
                end
                if suivant then
                    local def = D.actions[a.seq]
                    if def.action and t - a.t0 >= def.action then S.Jouer(ctx, suivant, { viser = true }) else ctx.suivant = suivant end
                end
            elseif quoi == "secondaire" or quoi == "recharger" then
                local seq = quoi == "secondaire" and T.secondaire or T.recharger
                if quoi == "recharger" and maj and T.maj_recharger then seq = T.maj_recharger end
                Technique(seq)
            elseif quoi == "special" then

                Technique(T.special)
            elseif quoi == "garde" then

                ctx.garde_tenue = true
                if D.garde and not a and ply:IsOnGround() then S.Jouer(ctx, D.garde, { lacet = ctx.lacet }) end
            elseif quoi == "garde_fin" then
                ctx.garde_tenue = false
                if a and D.garde and a.seq == D.garde then S.FinAction(ctx) end
            elseif quoi == "saut" then
                if not D.sauts or a or t < (ctx.rSaut or 0) or not ply:IsOnGround() then return end
                ctx.rSaut = t + (D.sauts.recharge or 1.2)
                S.Jouer(ctx, ctx.ply:GetVelocity():Length2D() > 60 and D.sauts.avant or D.sauts.sur_place, {})
            elseif quoi == "renvoi" then
                ctx:Fin("fin de la forme", true)
            end
        end,

        Nettoyer = function(ctx)
            local ply = ctx.ply
            if not IsValid(ply) then return end
            ply:SetNW2Bool(NW_ON, false)
            ON[ply] = nil
            ply:SetNW2Bool("ArkMatatabiIncarne", false)
            ply:SetNW2String(NW_SEQ, "")
            ply:SetNW2Float(NW_LACET, LIBRE)
            ply:SetNW2Float(NW_VIT, 0)
            ply:SetNW2Int(NW_PVMAX, 0)
            ply:SetNW2Int(NW_PV, 0)
            Boite(ply, D, false)
            if ctx.vue then
                ply:SetViewOffset(ctx.vue[1])
                ply:SetViewOffsetDucked(ctx.vue[2])
                ply:SetStepSize(ctx.vue[3])
                ply:SetWalkSpeed(ctx.vue[4])
                ply:SetRunSpeed(ctx.vue[5])
                ply:SetCollisionGroup(ctx.vue[6] or COLLISION_GROUP_PLAYER)
                if D.SurFin then pcall(D.SurFin, ctx, ply:GetPos()) end
            end
        end,
    })
end

if not SERVER then return end

hook.Add("KeyPress", "ArkMatForme_Touches", function(ply, key)
    local c = ply[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.FORMES[c.code] then return end
    local def = E.Techniques[c.code]
    local T = c.D and c.D.techniques
    if key == IN_RELOAD then def.Action(c, (T and T.recharger) and "recharger" or "renvoi")
    elseif key == IN_JUMP then def.Action(c, "saut")
    elseif key == IN_USE then
        -- Maj + Utiliser rendait la forme humaine meme quand Utiliser porte une
        -- technique : Maj ne sert a rien dans la forme, les joueurs le gardent
        -- enfonce par reflexe, et leur sphere les « detransformait » (27/11/2026).
        -- Quand Recharger rend deja la forme humaine, Utiliser ne fait QUE sa
        -- technique ; la sortie par Maj + Utiliser ne reste qu'aux formes dont
        -- Recharger porte une technique.
        if T and T.special and (not ply:KeyDown(IN_SPEED) or not T.recharger) then def.Action(c, "special") else def.Action(c, "renvoi") end
    end
end)

-- la reserve de la forme encaisse a la place du pilote. Sur le serveur, tous les degats passent par
-- ARK_PreDamageAbsorb (CombatDamage et moteur) ; EntityTakeDamage ne sert que hors core (labo).
local function Encaisser(c, montant)
    local ad = c.action and c.D.actions[c.action.seq]
    if ad and ad.garde then
        if c.D.garde_touche then S.Jouer(c, c.D.garde_touche, { lacet = c.lacet }) end
        if c.D.son_garde then S.Son(c, c.D.son_garde, c.ply, 90) end
        c:Journal("garde : coup bloque")
        return
    end
    c.pv = (c.pv or 0) - montant
    c.ply:SetNW2Int(NW_PV, math.max(0, math.ceil(c.pv)))
    if c.pv <= 0 then
        c.suivant = nil
        if c.D.mort and not (c.action and c.action.seq == c.D.mort) then S.Jouer(c, c.D.mort, { lacet = c.lacet })
        elseif not c.D.mort then c:Fin("forme vaincue", true) end
    end
end
-- ESQUIVE DE LA FORME (13/11/2026) : `esquive` du niveau, en pourcent, reglable au panel. La reserve encaisse AVANT
-- l'esquive du core (CombatDamage), qui ne jouait donc jamais pour la bete : l'esquive se decide ici, sur les memes
-- coups que celle du core (pas sur les degats sur la duree), et la precision de l'attaquant la reduit pareil.
local TYPES_ESQUIVABLES = { taijutsu = true, kenjutsu = true, jutsu = true, physical = true }
function E.FormeEsquive(c, attaquant, typeDegats)
    local pct = tonumber(c.cfg and c.cfg.esquive) or 0
    if pct <= 0 or not TYPES_ESQUIVABLES[typeDegats or "jutsu"] then return false end
    local chance = math.Clamp(pct / 100, 0, 0.95)
    if IsValid(attaquant) and attaquant:IsPlayer() then
        chance = chance * (1 - math.Clamp(attaquant.Ark_EquipDodgePrecision01 or 0, 0, 1))
    end
    if math.random() >= chance then return false end
    if IsValid(attaquant) and attaquant:IsPlayer() then
        net.Start("ARK_ShowDamageNumber")
            net.WriteFloat(0)
            net.WriteString("sharingan_dodge")
            net.WriteVector(c.ply:GetPos() + Vector(0, 0, 40))
            net.WriteBool(false)
            net.WriteBool(false)
        net.Send(attaquant)
    end
    c:Journal("esquive")
    return true
end

hook.Add("ARK_PreDamageAbsorb", "ArkMatForme_Reserve", function(ent, montant, attaquant, _, typeDegats)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    local c = ent[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.FORMES[c.code] then return end
    if E.FormeEsquive(c, attaquant, typeDegats) then return true end
    if (tonumber(montant) or 0) > 0 then Encaisser(c, tonumber(montant)) end
    return true
end)

hook.Add("EntityTakeDamage", "ArkMatForme_Reserve", function(ent, dmg)
    if CombatDamage or not ent:IsPlayer() then return end
    local c = ent[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.FORMES[c.code] then return end

    local ad = c.action and c.D.actions[c.action.seq]
    if ad and ad.garde and dmg:GetDamage() > 0 then
        dmg:SetDamage(0)
        if c.D.garde_touche then S.Jouer(c, c.D.garde_touche, { lacet = c.lacet }) end
        if c.D.son_garde then S.Son(c, c.D.son_garde, ent, 90) end
        c:Journal("garde : coup bloque")
        return
    end
    c.pv = (c.pv or 0) - dmg:GetDamage()
    ent:SetNW2Int(NW_PV, math.max(0, math.ceil(c.pv)))
    dmg:SetDamage(0)
    if c.pv <= 0 then
        c.suivant = nil
        if c.D.mort and not (c.action and c.action.seq == c.D.mort) then S.Jouer(c, c.D.mort, { lacet = c.lacet })
        elseif not c.D.mort then c:Fin("forme vaincue", true) end
    end
end)

