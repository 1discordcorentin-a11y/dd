-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_hyuga_byakugan.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

    local detected = {}

-- Compteur de tenketsu : gros chiffres a la Chinese Rocks, avec contour.
-- L'ancien "DermaLarge" a l'echelle 0.1 se noyait dans le pseudo affiche
-- juste derriere — illisible en combat, la ou il sert.
surface.CreateFont("ArkHyuga_Tenketsu", {
    font = "Chinese Rocks Rg", size = 96, weight = 800,
    antialias = true, extended = true,
})

local colWhite = Color(255,255,255)
local colTenketsuOutline = Color(0, 0, 0, 235)
local colBlue = Color(110,170,255)
local colRed = Color(255,90,90)

-- ============================================================================
--  CE QUE LE BYAKUGAN (ET LE TENSEIGAN) PERCE (26/09/2026, Slayn : « la pupille
--  qui a la meilleure vision »). Tout ce fichier vaut pour les deux pupilles :
--  il ne teste que ARK_HyugaVisionActive.
--
--  Presque toutes les invisibilites passent par un PrePlayerDraw qui renvoie
--  true, ou par SetNoDraw. Or le contour et la radiographie redessinaient le
--  joueur par DrawModel, qui relance ces memes hooks : l'invisible disparaissait
--  aussi pour la pupille, et ses points de chakra restaient poses sur des os
--  jamais recalcules.
--
--  Pour un joueur cache, on dessine donc un FANTOME : un modele client place,
--  oriente et anime comme lui, qui ne passe par aucun hook de joueur. Le
--  contour, la silhouette et les points de chakra s'appuient dessus. Seul le
--  porteur le voit, et seulement pour les joueurs caches qu'il detecte.
--
--  Hors de vue, meme pour lui : le staff et les deux autres dimensions (Kamui,
--  Reclusion du Vide). Le serveur ne les lui envoie meme pas (sub_byakugan.lua).
--  Et un joueur a terre pendant un convoi : il n'est plus la, meme pour la pupille.
-- ============================================================================
local function HorsDeVue(p)
    return ARK_StaffCache(p)
        or p:GetNWBool("Ark_KamuiActive", false)
        or p:GetNWBool("InMugenRealm", false)
        or p:GetNWBool("Ark_ConvoiTombe", false)
end

-- Etats qui cachent un joueur a l'oeil nu par un PrePlayerDraw client, sans
-- SetNoDraw cote serveur (les autres se lisent par GetNoDraw).
local CACHES = {
    "Ark_Invisible", "Ark_EclaireurInvisible", "Ark_PalourdeInvisible",
    "Hozuki_Liquefaction_Active", "TaupeDoton_Underground", "Ark_KaraBrumeHidden",
    "Ark_IzunoInvisBlinkHidden", "Ark_KamuiIntangActive",
}
local function CacheALOeilNu(p)
    if p:GetNoDraw() then return true end
    for i = 1, #CACHES do
        if p:GetNWBool(CACHES[i], false) then return true end
    end
    return false
end

local FANTOMES_MAX = 16
local fantomes = {}   -- joueur -> ClientsideModel
local caches = {}     -- joueur -> true, releve quatre fois par seconde

local function RetirerFantome(p)
    local f = fantomes[p]
    if IsValid(f) then f:Remove() end
    fantomes[p] = nil
end

local function Fantome(p)
    local mdl = p:GetModel()
    if not mdl or mdl == "" then return nil end
    local f = fantomes[p]
    if IsValid(f) and f:GetModel() ~= mdl then
        RetirerFantome(p)
        f = nil
    end
    if not IsValid(f) then
        f = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if not IsValid(f) then return nil end
        f:SetNoDraw(true)
        f:SetMaterial("models/debug/debugwhite")
        f._ArkFantome = true
        fantomes[p] = f
    end
    return f
end

local _angFantome = Angle(0, 0, 0)
local function PoserFantome(p, f)
    local image = FrameNumber()
    if f._ArkPose == image then return end
    f._ArkPose = image
    f:SetPos(p:GetPos())
    _angFantome.y = p:EyeAngles().y
    f:SetAngles(_angFantome)
    local seq = p:GetSequence()
    if f:GetSequence() ~= seq then f:SetSequence(seq) end
    f:SetCycle(p:GetCycle())
    local s = p:GetModelScale()
    if f:GetModelScale() ~= s then f:SetModelScale(s, 0) end
    f:SetupBones()
end

--- Ce qu'il faut dessiner pour ce joueur : lui-meme, ou son fantome s'il est
--- cache a l'oeil nu.
local function Corps(p)
    if not caches[p] then return p end
    local f = Fantome(p)
    if not f then return p end
    PoserFantome(p, f)
    return f
end
-- ============================================================================
--  LA VISION ACCRUE (E, Byakugan selectionne), refaite le 28/09/2026.
--
--  L'ancienne radiographie clouait le porteur sur place, lui zoomait la camera
--  et peignait des silhouettes blanches ; le serveur n'en savait rien. C'est
--  maintenant un etat du SERVEUR (sub_byakugan.lua) : il la facture (x3
--  chakra/sec), elargit la detection (x3) et nous dit quand elle s'ouvre.
--  Ici, plus rien ne touche au mouvement ni a la camera. En vision accrue :
--    - les joueurs caches par le decor sont redessines EN ENTIER, tenue, tete,
--      coiffure et arme comprises, sous une lumiere froide de chakra ;
--    - les contours portent jusqu'au bout de la detection ;
--    - les points de chakra passent devant ces corps ;
--    - l'image se refroidit un peu et ses bords s'assombrissent.
-- ============================================================================
HYUGA_XRAY = HYUGA_XRAY or {}
HYUGA_XRAY.enabled = HYUGA_XRAY.enabled or false
HYUGA_XRAY.k = HYUGA_XRAY.k or 0   -- fondu des effets, 0 (ferme) a 1 (ouvert)

-- L'ancienne radiographie ne doit pas survivre a un rechargement du fichier.
hook.Remove("CalcView", "Hyuga_XRay_FP")
hook.Remove("CreateMove", "Hyuga_XRay_BlockMovement")
hook.Remove("Think", "Hyuga_XRay_Think")
hook.Remove("PostDrawTranslucentRenderables", "Hyuga_XRay_DrawPlayerSilhouettes")
Hyuga_XRay_CurrentFOV, Hyuga_XRay_TargetFOV = nil, nil

local SND_VISION = "slayn/arkaia/arkaia_hyuga/hyuga1.wav"
local OP_VISION = 0

local function IsByakuganSelected()
    if not ARK_COMBAT then return false end
    if not ARK_COMBAT.EquippedJutsus then return false end

    local slot = ARK_COMBAT.SelectedSlot or 0
    if slot <= 0 then return false end

    local jutsuKey = ARK_COMBAT.EquippedJutsus[slot]
    if not jutsuKey then return false end

    return jutsuKey == "sub_byakugan"
end

local function IsSameFaction(localPly, target)
    if not IsValid(localPly) or not IsValid(target) then return false end
    if localPly == target then return false end
    local myFaction = tostring(localPly:GetNWString("CharacterFaction", ""))
    local tgFaction = tostring(target:GetNWString("CharacterFaction", ""))
    if myFaction == "" or tgFaction == "" then return false end
    return myFaction == tgFaction
end

local function Demander(op)
    net.Start("ARK_Hyuga_Vision")
        net.WriteUInt(op, 2)
    net.SendToServer()
end

-- KeyPress reçoit des enums IN_* alors que le bind est un code KEY_* :
-- détection via Think + input.IsButtonDown (même pattern que le TP Mugen)
local xrayKeyHeld = false
local prochaineDemande = 0
hook.Add("Think", "Hyuga_XRay_Toggle", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if not ARK_HyugaVisionActive(ply) then
        xrayKeyHeld = false
        return
    end

    local speKey = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("pupille_special")
    if not speKey then
        xrayKeyHeld = false
        return
    end

    if ply:IsTyping() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then
        xrayKeyHeld = false
        return
    end

    if not input.IsButtonDown(speKey) then
        xrayKeyHeld = false
        return
    end
    if xrayKeyHeld then return end
    xrayKeyHeld = true
    -- appui pris par une technique en cours (sh_ark_touche_e.lua)
    if ARK_ToucheEPrise and ARK_ToucheEPrise(ply) then return end

    if not IsByakuganSelected() then
        return
    end

    -- Le serveur tranche (pupille ouverte, vivant) et renvoie l'etat.
    local now = CurTime()
    if now < prochaineDemande then return end
    prochaineDemande = now + 0.35
    Demander(OP_VISION)
end)

-- ── Les cibles de la vision accrue ──────────────────────────────────────────
--
--  Relevees dix fois par seconde, jamais par image : triees du plus proche au
--  plus loin depuis le point de vue et bornees, puis, pour les plus proches,
--  cachees ou non par le decor (deux rayons : la tete et le buste).
local DETAIL_MAX = 6    -- corps redessines en entier : un joueur complet coute cher
local HALO_MAX   = 24   -- contours en vision accrue
local cibles, nCibles = {}, 0
local masques = setmetatable({}, { __mode = "k" })     -- joueur -> cache par le decor
local distCible = setmetatable({}, { __mode = "k" })
local function PlusProche(a, b) return distCible[a] < distCible[b] end

local _trVue = { mask = MASK_OPAQUE, output = {}, filter = {} }
local function Degage(origine, point, lp, cible)
    _trVue.start, _trVue.endpos = origine, point
    _trVue.filter[1], _trVue.filter[2] = lp, cible
    util.TraceLine(_trVue)
    return not _trVue.output.Hit
end

local function RelevercCibles()
    for p in pairs(masques) do masques[p] = nil end
    nCibles = 0
    local lp = LocalPlayer()
    if IsValid(lp) then
        local origine = EyePos()
        for _, p in ipairs(detected) do
            if IsValid(p) and p ~= lp and p:Alive() and not p:IsDormant() and not HorsDeVue(p) then
                nCibles = nCibles + 1
                cibles[nCibles] = p
                distCible[p] = origine:DistToSqr(p:GetPos())
            end
        end
        for i = nCibles + 1, #cibles do cibles[i] = nil end
        if nCibles > 1 then table.sort(cibles, PlusProche) end
        if nCibles > HALO_MAX then
            for i = HALO_MAX + 1, nCibles do cibles[i] = nil end
            nCibles = HALO_MAX
        end
        for i = 1, math.min(nCibles, DETAIL_MAX) do
            local p = cibles[i]
            masques[p] = not (Degage(origine, p:EyePos(), lp, p)
                and Degage(origine, p:WorldSpaceCenter(), lp, p))
        end
    end
    for i = nCibles + 1, #cibles do cibles[i] = nil end
end

    -- Tables reutilisees d'une image a l'autre : le contour les lit dans la
    -- meme image, rien n'a besoin d'etre recree.
    local halosBleus, halosRouges = {}, {}

    hook.Add("PreDrawTranslucentRenderables", "HyugaByakugan_Halos", function(bDepth, bSky)
    -- Les passes profondeur/skybox ne demandent pas de contours.
    if bDepth or bSky then return end
        local ply = LocalPlayer()
        if not ARK_HyugaVisionActive(ply) then return end
        if not CustomOutline then return end

        local nb, nr = 0, 0
        if HYUGA_XRAY.enabled then
            -- Vision accrue : les cibles relevees, deja triees et bornees. La
            -- portee est celle que le serveur a appliquee a la detection.
            for i = 1, nCibles do
                local target = cibles[i]
                if IsValid(target) and target:Alive() then
                    local corps = Corps(target)
                    if IsSameFaction(ply, target) then
                        nb = nb + 1
                        halosBleus[nb] = corps
                    else
                        nr = nr + 1
                        halosRouges[nr] = corps
                    end
                end
            end
        elseif #detected > 0 then
            local vr = ply:GetNWFloat("Hyuga_VisionRange", 0)
            if vr <= 0 then vr = 3000 end
            local haloMaxSqr = vr * vr
            local myPos = ply:GetPos()

            for _, target in ipairs(detected) do
                if IsValid(target) and target:IsPlayer() and target:Alive() and not HorsDeVue(target)
                    and myPos:DistToSqr(target:GetPos()) <= haloMaxSqr then
                    -- Un joueur cache se voit par son fantome (voir plus haut).
                    local corps = Corps(target)
                    if IsSameFaction(ply, target) then
                        nb = nb + 1
                        halosBleus[nb] = corps
                    else
                        nr = nr + 1
                        halosRouges[nr] = corps
                    end
                end
            end
        end
        for i = nb + 1, #halosBleus do halosBleus[i] = nil end
        for i = nr + 1, #halosRouges do halosRouges[i] = nil end

        CustomOutline.AddOutline(halosBleus, colBlue, "Hyuga.Allies")
        CustomOutline.AddOutline(halosRouges, colRed, "Hyuga.Enemies")
    end)

    -- Quatre fois par seconde : qui, parmi les detectes, est cache a l'oeil nu.
    -- Les fantomes des autres partent ; tout part quand la pupille se ferme.
    timer.Create("Hyuga_Byakugan_Caches", 0.25, 0, function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not ARK_HyugaVisionActive(lp) then
            if next(fantomes) or next(caches) then
                for p in pairs(fantomes) do RetirerFantome(p) end
                caches = {}
            end
            return
        end
        local nouveaux, n = {}, 0
        for _, p in ipairs(detected) do
            if n >= FANTOMES_MAX then break end
            if IsValid(p) and p:Alive() and not HorsDeVue(p) and CacheALOeilNu(p) then
                nouveaux[p] = true
                n = n + 1
            end
        end
        for p in pairs(fantomes) do
            if not nouveaux[p] then RetirerFantome(p) end
        end
        caches = nouveaux
    end)

    hook.Add("EntityRemoved", "Hyuga_Byakugan_Fantomes", function(ent)
        if fantomes[ent] then RetirerFantome(ent) end
        caches[ent] = nil
    end)

    net.Receive("HYUGA_BYAKUGAN_DETECT", function()
        detected = {}
        local count = net.ReadUInt(16)
        for i = 1, count do
            local ent = net.ReadEntity()

            if IsValid(ent) and (ent:IsPlayer() or ent.GetClass and ent:GetClass() == "player") then
                table.insert(detected, ent)
            end
        end
    end)

    local mat = Material("sprites/light_ignorez")
    local SIZE = 7
    local COLOR_OPEN  = Color(255,255,255,230)
    local COLOR_CLOSED = Color(110,160,255,255)

    local TenketsuChains = {

        {"ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1"},

        {"ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand"},

        {"ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand"},

        {"ValveBiped.Bip01_Spine", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot"},

        {"ValveBiped.Bip01_Spine", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot"},
    }

    local function GetGlobalClosedRatio(target)
        local closed = target:GetNWInt("Hyuga_ClosedCount", 0)
        return closed / 361
    end

    local _lerpColorOut = Color(255,255,255,255)
    local function LerpColor(t, a, b)
        t = math.Clamp(t or 0, 0, 1)
        _lerpColorOut.r = Lerp  (t, a.r, b.r)
        _lerpColorOut.g = Lerp(t, a.g, b.g)
        _lerpColorOut.b = Lerp(t, a.b, b.b)
        _lerpColorOut.a = Lerp(t, a.a or 255, b.a or 255)
        return _lerpColorOut
    end

    local _boneCache = {}
    local function CachedLookupBone(ent, boneName)
        local mdl = ent:GetModel()
        if not mdl then return nil end
        if not _boneCache[mdl] then _boneCache[mdl] = {} end
        if _boneCache[mdl][boneName] == nil then
            _boneCache[mdl][boneName] = ent:LookupBone(boneName) or false
        end
        local v = _boneCache[mdl][boneName]
        return v ~= false and v or nil
    end

    local function GetLODPoints(target, origine)
        local d = origine:DistToSqr(target:GetPos())

        if d > 500000 then return 1 end
        if d > 200000 then return 2 end
        return 3
    end

    local _bonePosCache = {}
    local _bonePosFrame = -1
    local function GetCachedBonePos(target, bone)
        local frame = FrameNumber()
        if frame ~= _bonePosFrame then
            _bonePosCache = {}
            _bonePosFrame = frame
        end
        -- Un fantome n'a pas d'index d'entite (tous a -1) : pas de cache pour lui.
        if target._ArkFantome then return target:GetBonePosition(bone) end
        local key = target:EntIndex() * 10000 + bone
        local cached = _bonePosCache[key]
        if cached then return cached end
        local pos = target:GetBonePosition(bone)
        _bonePosCache[key] = pos
        return pos
    end

    local function DrawTenketsuLine(target, bone1, bone2, color, points)
        local pos1 = GetCachedBonePos(target, bone1)
        local pos2 = GetCachedBonePos(target, bone2)
        if not pos1 or not pos2 then return end

        if points == 1 then
            render.DrawSprite(pos1, SIZE, SIZE, color)
        else
            local invMax = 1 / math.max(points - 1, 1)
            for i = 0, points - 1 do
                local pos = LerpVector(i * invMax, pos1, pos2)
                render.DrawSprite(pos, SIZE, SIZE, color)
            end
        end
    end

    local _vDeguise = Vector(0, 0, 0)
    local _angDeguise = Angle(0, 0, 90)
    local SmoothClosed = SmoothClosed or {}

    local function GetSmoothClosed(ply)
        local real = ply:GetNWInt("Hyuga_ClosedCount", 0)
        SmoothClosed[ply] = SmoothClosed[ply] or real
        SmoothClosed[ply] = Lerp(FrameTime() * 6, SmoothClosed[ply], real)
        return SmoothClosed[ply]
    end

    -- Repli quand le serveur n'a detecte personne (19/12) : la liste des joueurs a portee (plus 400 u de marge)
    -- est refaite 10 fois par seconde au lieu de parcourir tous les joueurs a chaque image. Les memes tests
    -- (portee exacte, vue, vivant) restent faits a chaque image sur ces candidats.
    local _candidats, _candidatsT = {}, 0
    local function CandidatsRepli(ply, myPos, vr)
        local now = RealTime()
        if now < _candidatsT then return _candidats end
        _candidatsT = now + 0.1
        local lim = (vr + 400) * (vr + 400)
        local n = 0
        for _, p in player.Iterator() do
            if p ~= ply and myPos:DistToSqr(p:GetPos()) <= lim then
                n = n + 1
                _candidats[n] = p
            end
        end
        for i = #_candidats, n + 1, -1 do _candidats[i] = nil end
        return _candidats
    end

    --- Les points de chakra de chaque joueur detecte, dans la portee de vision.
    --- Comptee depuis le point de vue : pendant la projection du regard, c'est
    --- la ou le regard se trouve qu'on lit le chakra.
    local function DessinerTenketsu(ply)
        local vr = ply:GetNWFloat("Hyuga_VisionRange", 0)
        if vr <= 0 then vr = 3000 end
        local TENKETSU_MAX_DIST_SQR = vr * vr

        local myPos = EyePos()

        cam.Start3D()
        render.SetMaterial(mat)

        local targets = detected
        if not targets or #targets == 0 then targets = CandidatsRepli(ply, myPos, vr) end

        local avant = EyeAngles():Forward()
        local ax, ay, az = avant.x, avant.y, avant.z
        for _, target in ipairs(targets) do
            if not IsValid(target) or not target:IsPlayer() or target == ply or not target:Alive() then continue end

            if HorsDeVue(target) then continue end
            local tp = target:GetPos()
            if myPos:DistToSqr(tp) > TENKETSU_MAX_DIST_SQR then continue end
            -- a plus de 200 u derriere le plan de l'oeil, rien de lui ne peut etre a l'ecran
            if (tp.x - myPos.x) * ax + (tp.y - myPos.y) * ay + (tp.z - myPos.z) * az < -200 then continue end
            local color = IsSameFaction(ply, target) and colBlue or colRed
            local points = GetLODPoints(target, myPos)
            -- Les points de chakra d'un joueur cache se lisent sur son fantome :
            -- ses propres os ne sont plus recalcules quand il n'est pas dessine.
            local corps = Corps(target)
            for _, chain in ipairs(TenketsuChains) do
                for i = 1, #chain - 1 do
                    local bone1 = CachedLookupBone(corps, chain[i])
                    local bone2 = CachedLookupBone(corps, chain[i+1])
                    if bone1 and bone2 then
                        DrawTenketsuLine(corps, bone1, bone2, color, points)
                    end
                end
            end

            local closedCount = math.Round(GetSmoothClosed(target))
            if closedCount > 0 then
                local openCount = 361 - closedCount
                local pos = target:EyePos() + Vector(0,0,20)

                cam.End3D()

                -- Echelle divisee par deux et police trois fois plus grande :
                -- le chiffre passe devant le pseudo au lieu de se perdre
                -- dedans. Contour noir pour tenir sur n'importe quel fond.
                cam.Start3D2D(pos, Angle(0, ply:EyeAngles().y - 90, 90), 0.05)
                    draw.SimpleTextOutlined(openCount .. "/361", "ArkHyuga_Tenketsu",
                        0, 0, colWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                        3, colTenketsuOutline)
                cam.End3D2D()

                cam.Start3D()
                render.SetMaterial(mat)
            end
            -- LA PUPILLE VOIT SOUS LE DEGUISEMENT : le chakra n'est pas celui du
            -- visage emprunte (vol d'apparence).
            if target:GetNWBool("Ark_VolApparence_Active", false) then
                _vDeguise:Set(target:EyePos())
                _vDeguise.z = _vDeguise.z + (closedCount > 0 and 36 or 20)
                _angDeguise.y = ply:EyeAngles().y - 90
                cam.End3D()
                cam.Start3D2D(_vDeguise, _angDeguise, 0.035)
                    draw.SimpleTextOutlined("DÉGUISEMENT", "ArkHyuga_Tenketsu",
                        0, 0, colRed, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                        3, colTenketsuOutline)
                cam.End3D2D()
                cam.Start3D()
                render.SetMaterial(mat)
            end
        end
        cam.End3D()
    end

    hook.Add("PostDrawOpaqueRenderables","HYUGA_Tenketsu_Draw",function(depth,_,sky3d)
        -- Ni la passe de profondeur ni la skybox : les points n'y ont rien a faire.
        -- Le ciel 3D est le TROISIEME argument : le deuxieme vaut vrai dans la
        -- vue principale (ciel 2D, constate le 30/09) et masquait les points.
        if depth or sky3d then return end
        local ply = LocalPlayer()
        if not ARK_HyugaVisionActive(ply) then return end

        -- En vision accrue, la radiographie les dessine APRES les corps.
        if HYUGA_XRAY.enabled then return end

        DessinerTenketsu(ply)
    end)

-- ── La radiographie ─────────────────────────────────────────────────────────

-- Lumiere des corps vus a travers le decor : un cube d'ambiance fixe, froid,
-- lisible meme dans un recoin sombre, et qui distingue d'un coup d'oeil ce que
-- la pupille montre de ce que l'oeil voit.
local LUMIERE_COTE = { 0.62, 0.68, 0.82 }
local LUMIERE_HAUT = { 1.05, 1.08, 1.16 }
local LUMIERE_BAS  = { 0.26, 0.30, 0.40 }

local nomsCibleRendu = setmetatable({}, { __mode = "k" })
--- Faux pendant les vues de l'eau (reflet, refraction) : la radiographie ne
--- vaut que pour l'image principale.
local function VuePrincipale()
    local rt = render.GetRenderTarget()
    if not rt then return true end
    local nom = nomsCibleRendu[rt]
    if not nom then
        nom = string.lower(rt:GetName() or "")
        nomsCibleRendu[rt] = nom
    end
    return not string.find(nom, "water", 1, true)
end

--- Un joueur en entier : le corps (ses hooks posent tenue, peau, accessoires),
--- puis ce que le moteur dessine a part : la tete, la coiffure et l'arme. Sans
--- elles, le corps sortait du mur decapite.
local function DessinerEnEntier(p)
    p:DrawModel()
    local tete = p.ARKHead
    if IsValid(tete) and not tete:GetNoDraw() then
        local rendu = tete.RenderOverride
        if rendu then rendu(tete, STUDIO_RENDER) else tete:DrawModel() end
        local poil = tete.ArkCheveux
        if IsValid(poil) and not poil:GetNoDraw() then
            rendu = poil.RenderOverride
            if rendu then rendu(poil, STUDIO_RENDER) else poil:DrawModel() end
        end
    end
    local arme = p:GetActiveWeapon()
    if IsValid(arme) and not arme:GetNoDraw() then
        if arme.DrawWorldModel then arme:DrawWorldModel(STUDIO_RENDER) else arme:DrawModel() end
    end
end

local function Radiographie(bDepth, bSky)
    if bDepth or bSky then return end
    if not HYUGA_XRAY.enabled then return end
    if not VuePrincipale() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not ARK_HyugaVisionActive(lp) then return end

    local n = math.min(nCibles, DETAIL_MAX)
    local aDessiner = false
    for i = 1, n do
        if masques[cibles[i]] then
            aDessiner = true
            break
        end
    end

    if aDessiner then
        -- Les cosmetiques ne se dessinent qu'une fois par vue : ce passage en
        -- ouvre une neuve, sinon les corps sortiraient nus de derriere le mur.
        if ARK_DESSIN and ARK_DESSIN.NouvelleVue then ARK_DESSIN.NouvelleVue() end

        -- La plage de profondeur ramenee devant le decor : les corps passent a
        -- travers les murs mais gardent leurs faces dans l'ordre (un bras
        -- derriere le torse reste derriere). IgnoreZ melangerait tout, c'est
        -- pourquoi l'ancienne version devait tout peindre en blanc uni.
        local plage = render.DepthRange ~= nil
        if plage then render.DepthRange(0, 0.5) else cam.IgnoreZ(true) end
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(LUMIERE_COTE[1], LUMIERE_COTE[2], LUMIERE_COTE[3])
        render.SetModelLighting(BOX_TOP, LUMIERE_HAUT[1], LUMIERE_HAUT[2], LUMIERE_HAUT[3])
        render.SetModelLighting(BOX_BOTTOM, LUMIERE_BAS[1], LUMIERE_BAS[2], LUMIERE_BAS[3])

        for i = 1, n do
            local p = cibles[i]
            if masques[p] and IsValid(p) and p:Alive() and not p:IsDormant() then
                local corps = Corps(p)
                if corps ~= p then
                    -- Joueur invisible : son fantome, spectral, teinte de chakra.
                    render.SetColorModulation(0.72, 0.86, 1)
                    corps:DrawModel()
                    render.SetColorModulation(1, 1, 1)
                else
                    DessinerEnEntier(p)
                end
            end
        end

        render.SuppressEngineLighting(false)
        if plage then render.DepthRange(0, 1) else cam.IgnoreZ(false) end
    end

    -- Les points de chakra, APRES les corps : ils passent devant eux.
    DessinerTenketsu(lp)
end

-- ── L'image : un peu plus froide, les bords assombris ───────────────────────
local TEINTE = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local function Teinte()
    local k = HYUGA_XRAY.k
    if k <= 0.005 then return end
    TEINTE["$pp_colour_colour"]     = 1 - 0.32 * k
    TEINTE["$pp_colour_contrast"]   = 1 + 0.06 * k
    TEINTE["$pp_colour_brightness"] = -0.02 * k
    TEINTE["$pp_colour_addb"]       = 0.018 * k
    DrawColorModify(TEINTE)
end

-- Seize bandes empilees par bord, sans texture de degrade : le recouvrement
-- fait le fondu, et les coins, couverts deux fois, s'assombrissent d'eux-memes.
local VIGNETTE_PAS = 16
local function Vignette()
    local k = HYUGA_XRAY.k
    if k <= 0.005 then return end
    local w, h = ScrW(), ScrH()
    surface.SetDrawColor(6, 10, 20, 14 * k * (0.9 + 0.1 * math.sin(RealTime() * 1.7)))
    local bh, bw = h * 0.2, w * 0.14
    for i = 1, VIGNETTE_PAS do
        local f = i / VIGNETTE_PAS
        local eh, ew = bh * f, bw * f
        surface.DrawRect(0, 0, w, eh)
        surface.DrawRect(0, h - eh, w, eh)
        surface.DrawRect(0, 0, ew, h)
        surface.DrawRect(w - ew, 0, ew, h)
    end
end

-- ── Ouverture, fondu, fermeture ─────────────────────────────────────────────
--
--  Rien de tout ca ne tourne pupille fermee : les hooks sont poses a
--  l'ouverture et retires quand le fondu de fermeture est fini.
local HooksVision

local function Fondu()
    local lp = LocalPlayer()
    if HYUGA_XRAY.enabled and not (IsValid(lp) and lp:Alive() and ARK_HyugaVisionActive(lp)) then
        -- Pupille fermee ou mort : le serveur coupe aussi de son cote.
        HYUGA_XRAY.enabled = false
    end
    local cible = HYUGA_XRAY.enabled and 1 or 0
    local k = HYUGA_XRAY.k
    if k == cible then
        if cible == 0 then HooksVision(false) end
        return
    end
    HYUGA_XRAY.k = math.Approach(k, cible, FrameTime() * (cible > k and 3.5 or 4.5))
end

HooksVision = function(on)
    if on then
        hook.Add("Think", "Hyuga_Vision_Fondu", Fondu)
        hook.Add("RenderScreenspaceEffects", "Hyuga_Vision_Teinte", Teinte)
        hook.Add("HUDPaintBackground", "Hyuga_Vision_Vignette", Vignette)
        hook.Add("PostDrawTranslucentRenderables", "Hyuga_Vision_Radiographie", Radiographie)
        timer.Create("Hyuga_Vision_Cibles", 0.1, 0, RelevercCibles)
        RelevercCibles()
        return
    end
    hook.Remove("Think", "Hyuga_Vision_Fondu")
    hook.Remove("RenderScreenspaceEffects", "Hyuga_Vision_Teinte")
    hook.Remove("HUDPaintBackground", "Hyuga_Vision_Vignette")
    hook.Remove("PostDrawTranslucentRenderables", "Hyuga_Vision_Radiographie")
    timer.Remove("Hyuga_Vision_Cibles")
    for i = 1, #cibles do cibles[i] = nil end
    nCibles = 0
    for p in pairs(masques) do masques[p] = nil end
end

-- ============================================================================
--  LA PROJECTION DU REGARD (touche dediee, T par defaut)
--
--  Le regard quitte le corps et se promene a travers les murs, jusqu'a la
--  portee que donne le serveur. Le corps reste sur place : ses touches de
--  deplacement pilotent le regard, la souris l'oriente, et il ne frappe plus.
--  Le depart part de la camera de jeu en fondu (regle des cinematiques). Le
--  retour — la touche a nouveau, un coup recu, la pupille qui se ferme, la
--  mort — passe par un CLIGNEMENT (ARK_CINE.Cligner) : il cache le raccord
--  mieux qu'un travelling.
--
--  Le regard ne s'arrete jamais DANS la matiere : un mur se traverse d'un coup
--  (voile blanc bref), un mur trop epais ou le vide hors de la carte
--  l'arretent net. Une camera plantee dans un bloc plein ferait dessiner au
--  moteur n'importe quoi, voire la carte entiere.
-- ============================================================================
local REGARD = {
    actif = false, retour = false,
    pos = Vector(), vel = Vector(), ang = Angle(), corpsAng = Angle(),
    debut = 0, portee = 0, vitesse = 900,
    f = 0, s = 0, u = 0, vite = false,
    envoiT = 0, envoiPos = Vector(),
    voile = 0,
    touches = "", texteDist = "", distM = -1,
}
local OP_REGARD, OP_POSITION = 1, 2
local ENTREE = 0.35          -- fondu de depart depuis la camera de jeu (s)
local CLIGNEMENT = 0.4       -- duree du clignement de retour (s)
local EPAISSEUR_MAX = 384    -- au-dela, un mur arrete le regard
local PAS_SONDE = 12
local BOUTONS_CORPS = bit.bor(IN_ATTACK, IN_ATTACK2, IN_JUMP, IN_DUCK, IN_SPEED, IN_WALK,
    IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT, IN_USE, IN_RELOAD)

local band, bnot, sqrt, cos, sin, rad = bit.band, bit.bnot, math.sqrt, math.cos, math.sin, math.rad

local function Lisse(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

local function Solide(v)
    return band(util.PointContents(v), CONTENTS_SOLID) ~= 0
end

local function NomTouche(bind, defaut)
    local k = input.LookupBinding(bind)
    if not k then return defaut end
    k = string.upper(k)
    if k == "SPACE" then return "ESPACE" end
    if k == "SHIFT" then return "MAJ" end
    return k
end

--- Les touches du joueur (ZQSD ou WASD selon ses reglages), lues une fois
--- au depart.
local function TexteTouches()
    local code = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("hyuga_regard")
    local nom = code and input.GetKeyName(code)
    local retour = nom and string.upper(nom) or "T"
    return NomTouche("+forward", "Z") .. " " .. NomTouche("+moveleft", "Q") .. " "
        .. NomTouche("+back", "S") .. " " .. NomTouche("+moveright", "D") .. "  déplacer     "
        .. NomTouche("+jump", "ESPACE") .. " / " .. NomTouche("+duck", "CTRL")
        .. "  monter, descendre     " .. NomTouche("+speed", "MAJ") .. "  plus vite     "
        .. retour .. "  revenir"
end

-- ── La camera du regard ─────────────────────────────────────────────────────
local _vue = { origin = Vector(), angles = Angle(), fov = 90, drawviewer = true }
local function VueRegard(ply, origin, angles, fov)
    if ply ~= LocalPlayer() or not REGARD.actif then return end
    local o, a = _vue.origin, _vue.angles
    local w = Lisse((CurTime() - REGARD.debut) / ENTREE)
    -- Au depart, fondu depuis la vue qu'ArkCam aurait donnee a cette image.
    local base = w < 1 and ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, angles, fov) or nil
    if base then
        local bo, p = base.origin, REGARD.pos
        o.x = bo.x + (p.x - bo.x) * w
        o.y = bo.y + (p.y - bo.y) * w
        o.z = bo.z + (p.z - bo.z) * w
        a:Set(LerpAngle(w, base.angles, REGARD.ang))
        _vue.fov = Lerp(w, base.fov or fov, fov)
    else
        o:Set(REGARD.pos)
        a:Set(REGARD.ang)
        _vue.fov = fov
    end
    -- Le porteur voit son propre corps s'il se retourne.
    _vue.drawviewer = true
    return _vue
end

-- La souris oriente le regard ; le corps garde l'angle du depart.
local cvSens, cvPitch, cvYaw
local function SourisRegard(cmd, x, y)
    if not REGARD.actif then return end
    if not REGARD.retour then
        cvSens = cvSens or GetConVar("sensitivity")
        cvPitch = cvPitch or GetConVar("m_pitch")
        cvYaw = cvYaw or GetConVar("m_yaw")
        local sens = cvSens and cvSens:GetFloat() or 3
        local a = REGARD.ang
        a.p = math.Clamp(a.p + y * (cvPitch and cvPitch:GetFloat() or 0.022) * sens, -89, 89)
        a.y = math.NormalizeAngle(a.y - x * (cvYaw and cvYaw:GetFloat() or 0.022) * sens)
    end
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    cmd:SetViewAngles(REGARD.corpsAng)
    return true
end

-- Les touches du corps pilotent le regard ; le corps, lui, ne bouge plus.
local function CorpsImmobile(cmd)
    if not REGARD.actif then return end
    if not REGARD.retour then
        REGARD.f = (cmd:KeyDown(IN_FORWARD) and 1 or 0) - (cmd:KeyDown(IN_BACK) and 1 or 0)
        REGARD.s = (cmd:KeyDown(IN_MOVERIGHT) and 1 or 0) - (cmd:KeyDown(IN_MOVELEFT) and 1 or 0)
        REGARD.u = (cmd:KeyDown(IN_JUMP) and 1 or 0) - (cmd:KeyDown(IN_DUCK) and 1 or 0)
        REGARD.vite = cmd:KeyDown(IN_SPEED)
    end
    cmd:ClearMovement()
    cmd:SetButtons(band(cmd:GetButtons(), bnot(BOUTONS_CORPS)))
    cmd:SetViewAngles(REGARD.corpsAng)
end

local HooksRegard

local function FinRegard()
    if not REGARD.actif or REGARD.retour then return end
    REGARD.retour = true
    REGARD.vel:Zero()
    REGARD.f, REGARD.s, REGARD.u = 0, 0, 0
    -- Les paupieres sont closes a 35 % du clignement (ARK_CINE) : la vue
    -- revient au corps a cet instant, dans le noir.
    local ferme = 0
    if ARK_CINE and ARK_CINE.Cligner then
        ARK_CINE.Cligner(CLIGNEMENT, 0)
        ferme = CLIGNEMENT * 0.35 + 0.02
    end
    timer.Create("Hyuga_Regard_Retour", ferme, 1, function()
        REGARD.actif, REGARD.retour = false, false
        HooksRegard(false)
    end)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(SND_VISION, 55, 70, 0.3) end
end

local function DebutRegard()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    timer.Remove("Hyuga_Regard_Retour")
    REGARD.actif, REGARD.retour = true, false
    REGARD.pos:Set(lp:EyePos())
    REGARD.vel:Zero()
    local ea = lp:EyeAngles()
    REGARD.ang:Set(ea)
    REGARD.ang.r = 0
    REGARD.corpsAng:Set(ea)
    REGARD.debut = CurTime()
    REGARD.f, REGARD.s, REGARD.u, REGARD.vite = 0, 0, 0, false
    REGARD.envoiT = 0
    REGARD.envoiPos:Set(REGARD.pos)
    REGARD.voile = 0
    REGARD.distM = -1
    REGARD.touches = TexteTouches()
    lp:EmitSound(SND_VISION, 60, 140, 0.4)
    HooksRegard(true)
end

-- ── Le vol du regard ────────────────────────────────────────────────────────
local _trVol = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
local _sonde, _precedent = Vector(), Vector()

local function VolRegard()
    if not REGARD.actif then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not ARK_HyugaVisionActive(lp) then
        FinRegard()
        return
    end
    if REGARD.retour then return end
    local dt = FrameTime()
    if dt <= 0 then return end

    -- Direction voulue dans le repere du regard ; monter et descendre suivent
    -- l'axe du monde. Calcul en scalaires : Angle:Forward() alloue.
    local a = REGARD.ang
    local p, y = rad(a.p), rad(a.y)
    local cp, sp, cy, sy = cos(p), sin(p), cos(y), sin(y)
    local f, s, u = REGARD.f, REGARD.s, REGARD.u
    local wx = cp * cy * f + sy * s
    local wy = cp * sy * f - cy * s
    local wz = -sp * f + u
    local l = sqrt(wx * wx + wy * wy + wz * wz)
    if l > 0 then
        local k = REGARD.vitesse * (REGARD.vite and 2 or 1) / l
        wx, wy, wz = wx * k, wy * k, wz * k
    end
    local vel = REGARD.vel
    local lissage = math.min(1, dt * 7)
    vel.x = vel.x + (wx - vel.x) * lissage
    vel.y = vel.y + (wy - vel.y) * lissage
    vel.z = vel.z + (wz - vel.z) * lissage

    local pos = REGARD.pos
    _precedent:Set(pos)
    local libreAvant = not Solide(pos)
    local dx, dy, dz = vel.x * dt, vel.y * dt, vel.z * dt
    local pas = sqrt(dx * dx + dy * dy + dz * dz)
    if pas > 0.01 then
        local tr = _trVol.output
        _trVol.start:Set(pos)
        local fin = _trVol.endpos
        fin.x, fin.y, fin.z = pos.x + dx, pos.y + dy, pos.z + dz
        util.TraceLine(_trVol)
        if tr.Hit and not tr.StartSolid then
            -- Un mur : on le traverse d'un coup s'il n'est pas trop epais.
            local nx, ny, nz = dx / pas, dy / pas, dz / pas
            local hp = tr.HitPos
            local sorti = false
            for d = PAS_SONDE, EPAISSEUR_MAX, PAS_SONDE do
                _sonde.x, _sonde.y, _sonde.z = hp.x + nx * d, hp.y + ny * d, hp.z + nz * d
                if not Solide(_sonde) then
                    sorti = true
                    break
                end
            end
            if sorti then
                pos.x, pos.y, pos.z = _sonde.x + nx * 6, _sonde.y + ny * 6, _sonde.z + nz * 6
                if Solide(pos) then pos:Set(_sonde) end
                REGARD.voile = 1
            else
                -- Trop epais, ou le vide hors de la carte : on s'arrete contre.
                pos.x, pos.y, pos.z = hp.x - nx * 6, hp.y - ny * 6, hp.z - nz * 6
                vel:Zero()
            end
        else
            pos:Set(fin)
        end
    end

    -- Jamais plus loin que la portee, comptee depuis les yeux du corps.
    local oeil = lp:EyePos()
    local ox, oy, oz = pos.x - oeil.x, pos.y - oeil.y, pos.z - oeil.z
    local d2 = ox * ox + oy * oy + oz * oz
    local portee = REGARD.portee
    if d2 > portee * portee and d2 > 0 then
        local k = portee / sqrt(d2)
        pos.x, pos.y, pos.z = oeil.x + ox * k, oeil.y + oy * k, oeil.z + oz * k
    end
    -- Et jamais arrete dans la matiere.
    if libreAvant and Solide(pos) then pos:Set(_precedent) end

    REGARD.voile = math.max(0, REGARD.voile - dt * 3.5)

    -- Le serveur ajoute ce point au PVS du porteur : cinq fois par seconde au
    -- plus, et seulement quand le regard a bouge.
    local now = CurTime()
    if now >= REGARD.envoiT and pos:DistToSqr(REGARD.envoiPos) > 576 then
        REGARD.envoiT = now + 0.2
        REGARD.envoiPos:Set(pos)
        net.Start("ARK_Hyuga_Vision", true)
            net.WriteUInt(OP_POSITION, 2)
            net.WriteVector(pos)
        net.SendToServer()
    end
end

-- ── L'interface du regard ───────────────────────────────────────────────────
-- Geometrie a l'echelle ScrH/1080, comme les polices ArkUI_* qui s'y posent.
local function S(v) return math.max(1, math.floor(v * ScrH() / 1080)) end
local colTexte, colOmbre, colAccent = Color(232, 238, 246), Color(0, 0, 0, 180), Color(150, 205, 255)

local function VoileRegard()
    local v = REGARD.voile
    if v <= 0.01 then return end
    surface.SetDrawColor(226, 236, 255, 235 * v)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end

local function Ecrire(txt, police, x, y, col)
    draw.SimpleText(txt, police, x + 1, y + 1, colOmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, police, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function AideRegard()
    if not REGARD.actif or REGARD.retour then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local UI = ARK_UI   -- charge apres cet addon : lu au dessin
    -- La distance en metres ; le texte n'est refait que quand elle change.
    local m = math.floor(sqrt(REGARD.pos:DistToSqr(lp:EyePos())) * 0.01905 + 0.5)
    local maxM = math.max(1, math.floor(REGARD.portee * 0.01905 + 0.5))
    if m ~= REGARD.distM then
        REGARD.distM = m
        REGARD.texteDist = m .. " m / " .. maxM .. " m"
    end
    local cx, y = ScrW() * 0.5, ScrH() - S(250)
    Ecrire("PROJECTION DU REGARD", "ArkUI_BodyB", cx, y, colAccent)
    y = y + S(22)
    local bw, bh = S(220), S(3)
    surface.SetDrawColor(0, 0, 0, 140)
    surface.DrawRect(cx - bw * 0.5, y, bw, bh)
    surface.SetDrawColor(colAccent.r, colAccent.g, colAccent.b, 230)
    surface.DrawRect(cx - bw * 0.5, y, bw * math.min(1, m / maxM), bh)
    y = y + S(18)
    Ecrire(REGARD.texteDist, "ArkUI_Small", cx, y, UI and UI.TEXT or colTexte)
    y = y + S(24)
    Ecrire(REGARD.touches, "ArkUI_Tiny", cx, y, UI and UI.MUTED or colTexte)
end

-- LA CAMERA DE JEU SE RETIRE PENDANT LA PROJECTION. La priorite -32768 passee
-- a hook.Add plus bas est ignoree par le module de hooks du serveur : selon
-- l'ordre des hooks, c'etait la camera de jeu (ark_core, cl_ark_camera.lua) qui
-- gagnait, et la vue restait sur le corps. Elle cede la vue ET la souris aux
-- modules inscrits ici (meme modele que le Mouchard Aburame).
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.HyugaRegard = function(ply) return ply == LocalPlayer() and REGARD.actif end

HooksRegard = function(on)
    if on then
        -- Avant ArkCam, comme les cinematiques (ARK_CINE).
        hook.Add("CalcView", "Hyuga_Regard_Vue", VueRegard, -32768)
        hook.Add("InputMouseApply", "Hyuga_Regard_Souris", SourisRegard, -32768)
        hook.Add("CreateMove", "Hyuga_Regard_Corps", CorpsImmobile)
        hook.Add("Think", "Hyuga_Regard_Vol", VolRegard)
        hook.Add("HUDPaintBackground", "Hyuga_Regard_Voile", VoileRegard)
        hook.Add("HUDPaint", "Hyuga_Regard_Aide", AideRegard)
        return
    end
    hook.Remove("CalcView", "Hyuga_Regard_Vue")
    hook.Remove("InputMouseApply", "Hyuga_Regard_Souris")
    hook.Remove("CreateMove", "Hyuga_Regard_Corps")
    hook.Remove("Think", "Hyuga_Regard_Vol")
    hook.Remove("HUDPaintBackground", "Hyuga_Regard_Voile")
    hook.Remove("HUDPaint", "Hyuga_Regard_Aide")
end

--- La touche de projection (ark_keybindings, « hyuga_regard »).
local prochainRegard = 0
function ARK_HyugaRegard_Basculer()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not ARK_HyugaVisionActive(lp) then return end
    local now = CurTime()
    if now < prochainRegard then return end
    prochainRegard = now + 0.35
    Demander(OP_REGARD)
end

net.Receive("ARK_Hyuga_VisionEtat", function()
    local accrue = net.ReadBool()
    local regard = net.ReadBool()
    local portee = net.ReadFloat()
    local vitesse = net.ReadFloat()
    local depart = regard and (not REGARD.actif or REGARD.retour)

    if accrue ~= HYUGA_XRAY.enabled then
        HYUGA_XRAY.enabled = accrue
        local lp = LocalPlayer()
        -- La projection a son propre son de depart.
        if IsValid(lp) and not depart then
            lp:EmitSound(SND_VISION, 60, accrue and 118 or 84, 0.45)
        end
        if accrue then HooksVision(true) end
    end

    REGARD.portee, REGARD.vitesse = portee, vitesse
    if depart then
        DebutRegard()
    elseif not regard and REGARD.actif then
        FinRegard()
    end
end)

-- Rechargement a chaud en pleine vision : ses hooks sont remis en place. Une
-- projection en cours, elle, ne survit pas (son etat vivait dans l'ancien
-- fichier) : ses hooks partent.
if HYUGA_XRAY.enabled or HYUGA_XRAY.k > 0 then HooksVision(true) end
HooksRegard(false)
timer.Remove("Hyuga_Regard_Retour")

