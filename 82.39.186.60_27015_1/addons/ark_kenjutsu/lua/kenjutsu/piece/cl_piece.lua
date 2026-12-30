-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/piece/cl_piece.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
-- LA PIECE D'AVARICE, cote client : la piece dans la main, son vol pendant un pile ou face, le bras qui se leve, les
-- sons du vol. Tout se deduit de trois variables reseau du SWEP (LancerT, LancerRes, LancerNo) : chaque client rejoue
-- le meme lancer, rien d'autre ne passe sur le reseau.
local P = ARK_PIECE
if not P then return end

-- LE BRAS DU LANCER : angles AJOUTES aux os du bras droit (ManipulateBoneAngles, en local chez chaque client, comme le
-- dormeur de la Chastiefol), en fondu : l'avant-bras vient a l'horizontale devant le ventre, paume vers le haut, le
-- temps du lancer. Ils s'ajoutent a l'attente stable idle_all_01 de la piece (config `anims`, voir sh_piece).
-- Angles trouves au banc (piece_lab, outils/caler_piece.py, vue de profil) : avant-bras yaw -70 = coude plie vers
-- l'avant, roulis +90 = paume tournee vers le haut ; bras yaw -15 = coude un peu en avant.
P.POSE_LANCER = {
    { "ValveBiped.Bip01_R_UpperArm", Angle(0, -15, 0) },
    { "ValveBiped.Bip01_R_Forearm", Angle(0, -70, 90) },
    { "ValveBiped.Bip01_R_Hand", Angle(0, 0, 0) },
}
P.BRAS_SORTIE = 0.35
-- La piece a plat dans la paume, en repere de l'os de la main droite (paume vers le haut : +Right = le haut, donc y
-- negatif ; x vers les doigts). Trouve au banc.
P.PAUME = Vector(2.6, -2.0, 0.3)

local porteurs = setmetatable({}, { __mode = "k" })
P.Porteurs = porteurs

local function Doux(x)
    return x * x * (3 - 2 * x)
end

local up = Vector(0, 0, 1)
local angTmp = Angle()
local angMain = Angle()

-- repere horizontal du porteur : la piece a plat a la droite de son regard, le buste (ou le « 1 ») vers l'avant
local function RepereAPlat(ply, lacet, culbute)
    local y = ply:EyeAngles().y
    local a = Angle(0, y, 0)
    local droite = a:Right()
    local ang = droite:AngleEx(up)
    if lacet ~= 0 then ang:RotateAroundAxis(up, lacet) end
    if culbute ~= 0 then ang:RotateAroundAxis(ang:Forward(), culbute) end
    return ang
end

-- LA PIECE A DESSINER : position et angle monde selon l'instant du lancer
function P.Placer(w, ply, mainPos, mainAng, bonePos, boneAng)
    local t0 = w:GetLancerT()
    if t0 <= 0 then return mainPos, mainAng end
    local leve, duree, montre = P.Num("lancer_leve"), P.Num("lancer_duree"), P.Num("lancer_montre")
    local tv = CurTime() - t0 - leve
    if tv >= duree + montre + P.BRAS_SORTIE then return mainPos, mainAng end
    local res = w:GetLancerRes()
    -- la paume (main levee, paume vers le haut) : depart et arrivee du vol
    local paume = LocalToWorld(P.PAUME, angle_zero, bonePos, boneAng)
    if tv < 0 then
        -- la main monte : la piece passe des doigts a plat sur la paume
        local k = Doux(math.Clamp((tv + leve) / math.max(leve, 0.01), 0, 1))
        return LerpVector(k, mainPos, paume), LerpAngle(k, mainAng, RepereAPlat(ply, 0, 0))
    elseif tv < duree then
        local h, culbute, lacet = P.Vol(tv / duree, res)
        return paume + up * h, RepereAPlat(ply, lacet, culbute)
    end
    local aPlat = RepereAPlat(ply, res == P.PILE and 180 or 0, res == P.PILE and 180 or 0)
    if tv < duree + montre then return paume, aPlat end
    -- retour aux doigts
    local k = Doux(math.Clamp((tv - duree - montre) / P.BRAS_SORTIE, 0, 1))
    return LerpVector(k, paume, mainPos), LerpAngle(k, aPlat, mainAng)
end

local osMain = {}
local function OsMain(ply)
    local mdl = ply:GetModel() or ""
    local b = osMain[mdl]
    if b == nil then
        b = ply:LookupBone("ValveBiped.Bip01_R_Hand") or false
        osMain[mdl] = b
    end
    return b or nil
end

function P.Dessiner(w)
    local ply = w:GetOwner()
    if not IsValid(ply) then
        w:DrawModel()
        return
    end
    porteurs[ply] = w
    local b = OsMain(ply)
    if not b then
        w:DrawModel()
        return
    end
    local m = ply:GetBoneMatrix(b)
    if not m or ply == LocalPlayer() then
        -- premiere personne : le corps n'a pas toujours prepare sa pose avant l'arme
        ply:SetupBones()
        m = ply:GetBoneMatrix(b)
    end
    if not m then return end
    local bp, ba = m:GetTranslation(), m:GetAngles()
    -- ArkPoseMain tourne l'angle qu'on lui donne SUR PLACE : il recoit une copie, `ba` reste l'os de la main
    angMain:Set(ba)
    local pos, ang, taille = w:ArkPlacementMain(ply, bp, angMain)
    pos, ang = P.Placer(w, ply, pos, ang, bp, ba)
    w:SetRenderOrigin(pos)
    w:SetRenderAngles(ang)
    w:ArkPoserTaille(w, (w.ModelScale or 1) * (taille or 1))
    w:DrawModel()
end

-- ── le bras et les sons ─────────────────────────────────────────────────────
local function OsBras(ply, s)
    local mdl = ply:GetModel()
    if s.mdl == mdl then return end
    if s.mdl then
        for i, b in pairs(s.ids) do if b then ply:ManipulateBoneAngles(b, s.avant[i]) end end
    end
    s.mdl, s.ids, s.avant = mdl, {}, {}
    for i, e in ipairs(P.POSE_LANCER) do
        local b = ply:LookupBone(e[1])
        s.ids[i] = b or false
        s.avant[i] = b and ply:GetManipulateBoneAngles(b) or Angle()
    end
end

local etats = setmetatable({}, { __mode = "k" })
P.EtatsBras = etats

hook.Add("Think", "ArkPiece_Bras", function()
    if next(porteurs) == nil and next(etats) == nil then return end
    local now = CurTime()
    local dt = FrameTime()
    for ply, w in pairs(porteurs) do
        local actif = IsValid(ply) and IsValid(w) and ply:GetActiveWeapon() == w and ply:Alive()
        local t0 = actif and w:GetLancerT() or 0
        local leve = P.Num("lancer_leve")
        local veut = actif and t0 > 0 and now >= t0 and now < t0 + P.DureeLancer()
        local s = etats[ply]
        if veut and not s and IsValid(ply) then
            s = { k = 0 }
            etats[ply] = s
        end
        if s and not IsValid(ply) then
            -- 18/12 : joueur parti en plein lancer : son etat est oublie (OsBras sur une entite NULL coupait le Think
            -- a chaque image, avant le menage)
            etats[ply] = nil
        elseif s then
            OsBras(ply, s)
            if veut then
                s.k = math.min(s.k + dt / math.max(leve, 0.05), 1)
            else
                s.k = math.max(s.k - dt / P.BRAS_SORTIE, 0)
            end
            local x = Doux(s.k)
            for i, e in ipairs(P.POSE_LANCER) do
                local b = s.ids[i]
                if b then
                    local a, v = e[2], s.avant[i]
                    angTmp:SetUnpacked(v.p + a.p * x, v.y + a.y * x, v.r + a.r * x)
                    ply:ManipulateBoneAngles(b, angTmp)
                end
            end
            if s.k <= 0 and not veut then etats[ply] = nil end
        end

        -- sons du vol, une fois par lancer et par etape
        if actif and t0 > 0 then
            local no = w:GetLancerNo()
            if w._arkSonNo ~= no then
                w._arkSonNo, w._arkSonEtape = no, 0
            end
            local tv = now - t0 - leve
            if w._arkSonEtape == 0 and tv >= 0 and tv < 0.3 then
                w._arkSonEtape = 1
                ply:EmitSound(P.SONS.pichenette, 60, 178, 0.5)
            elseif w._arkSonEtape <= 1 and tv >= P.Num("lancer_duree") and tv < P.Num("lancer_duree") + 0.3 then
                w._arkSonEtape = 2
                ply:EmitSound(P.SONS.rattrape, 58, 125, 0.4)
            end
        end
        if not IsValid(ply) or not IsValid(w) or ply:GetActiveWeapon() ~= w then porteurs[ply] = nil end
    end
    -- un porteur sorti de la liste (arme rangee, joueur parti) finit son fondu
    for ply, s in pairs(etats) do
        if not porteurs[ply] then
            if not IsValid(ply) then
                etats[ply] = nil
            else
                s.k = math.max(s.k - dt / P.BRAS_SORTIE, 0)
                local x = Doux(s.k)
                for i, e in ipairs(P.POSE_LANCER) do
                    local b = s.ids and s.ids[i]
                    if b then
                        local a, v = e[2], s.avant[i]
                        angTmp:SetUnpacked(v.p + a.p * x, v.y + a.y * x, v.r + a.r * x)
                        ply:ManipulateBoneAngles(b, angTmp)
                    end
                end
                if s.k <= 0 then etats[ply] = nil end
            end
        end
    end
end)

