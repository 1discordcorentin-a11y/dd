-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/eveil/cl_eveil.lua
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
local V = E.EVEIL

CreateClientConVar("ark_matatabi_eveil_touche", tostring(V.TOUCHE_DEFAUT), true, true, "Touche du mode eveil partiel (code KEY_*)")
local cvInertie = CreateClientConVar("ark_matatabi_eveil_inertie", "1", true, false, "1 = inertie des queues du mode eveil (ressort d'affichage)")

local etats = {}
E._EveilEtats = etats

V.INERTIE = V.INERTIE or {
    course = -0.05, course_max = 22,
    virage = -0.035, virage_max = 24,
    saut = 0.045, saut_max = 22,
    raideur = 38, amorti = 0.55,
    part_base = 0.6, part_milieu = 0.45,
}

V.QUEUES_PLAFOND = V.QUEUES_PLAFOND or {
    actif = true, vmin = 60, marge = 0, descente = 15, sol = 3, levier = 35, iterations = 3, max = 150, retour = 90,
    ecart = 30, ecart_vitesse = 120, part_base = 0.6, part_milieu = 0.4, bout = 22.4,
}
local OS_BASE = { "qa0", "qb0" }
local OS_MILIEU = { "qa2", "qb2" }
local OS_MESURE = { { "qa2", "qa3", "qa4", "qa5" }, { "qb2", "qb3", "qb4", "qb5" } }

local function Corps(ply)
    local c = E.CorpsVisible and E.CorpsVisible(ply)
    if IsValid(c) then return c end
    return ply
end

local function Etat(ply)
    local s = etats[ply]
    if s then return s end
    s = { a = 0, os = {}, ressort = { p = 0, vp = 0, y = 0, vy = 0 }, corr = { 0, 0 }, ecart = 0, mesure = {} }
    etats[ply] = s
    return s
end

local function Liberer(ply)
    local s = etats[ply]
    if not s then return end
    if s.fxTrainee and s.fxTrainee:IsValid() then s.fxTrainee:StopEmission() end
    if s.fxFlam and s.fxFlam:IsValid() then s.fxFlam:StopEmission() end
    if s.fxManteau and s.fxManteau:IsValid() then s.fxManteau:StopEmission() end
    if IsValid(s.porteur) then s.porteur:Remove() end
    if IsValid(s.queues) then s.queues:Remove() end
    if IsValid(s.coque) then s.coque:Remove() end
    if IsValid(s.naruto) then s.naruto:Remove() end
    etats[ply] = nil
end

hook.Add("EntityRemoved", "ArkMatatabi_EveilRetrait", function(ent)
    if etats[ent] then Liberer(ent) end
end)

local function TeinterTete(ply, s, oui)
    local t = IsValid(ply.ARKHead) and ply.ARKHead or nil
    if oui then
        if not t or s.teteTeinte == t then return end
        local col = t:GetColor()
        if t:GetRenderMode() ~= RENDERMODE_NORMAL or col.a < 255 then return end
        s.teteTeinte, s.teteCouleur = t, Color(col.r, col.g, col.b, col.a)
        t:SetColor(V.TEINTE)
    elseif s.teteTeinte then
        local tt = s.teteTeinte
        if IsValid(tt) then
            local col = tt:GetColor()
            local a = s.teteCouleur
            if col.r == V.TEINTE.r and col.g == V.TEINTE.g and col.b == V.TEINTE.b then tt:SetColor(Color(a.r, a.g, a.b, col.a)) end
        end
        s.teteTeinte, s.teteCouleur = nil, nil
    end
end

-- 16/12 (FPS dans les villages) : tous les joueurs etaient examines a chaque image, meme sans aucun eveil. On cherche les
-- nouveaux eveils 10 fois par seconde (et tout de suite quand le serveur change la fin d'un eveil) ; ceux qui ont un etat
-- sont suivis a chaque image, comme avant, jusqu'a la fin de leur fondu : la couleur de la tete est donc toujours remise.
local prochaineRecherche = 0
hook.Add("EntityNetworkedVarChanged", "ArkMatatabi_EveilDebut", function(_, nom)
    if nom == V.NW_FIN then prochaineRecherche = 0 end
end)

hook.Add("Think", "ArkMatatabi_EveilEtat", function()
    local rt = RealTime()
    if rt >= prochaineRecherche then
        prochaineRecherche = rt + 0.1
        for _, ply in ipairs(player.GetAll()) do
            if not etats[ply] and V.Actif(ply) and ply:Alive() then Etat(ply) end
        end
    end
    if next(etats) == nil then return end
    local dt = FrameTime()
    for ply, s in pairs(etats) do
        -- la recharge du porteur n'a plus d'aura propre au kit : c'est l'aura de recharge commune, assombrie et
        -- filetee de noir pour lui (arkaia_matatabi_recharge, choisie par le serveur). Deux auras a la fois = pas naturel.
        local mode = V.Actif(ply)
        if not IsValid(ply) then
            Liberer(ply)
        else
            local cp = E.CorpsVisible and E.CorpsVisible(ply)
            if IsValid(cp) then
                local a, b = cp:GetColor(), ply:GetColor()
                if a.r ~= b.r or a.g ~= b.g or a.b ~= b.b then cp:SetColor(Color(b.r, b.g, b.b, a.a)) end
            end
            if mode and ply:Alive() then
                s.mode = mode
                s.a = math.min(1, s.a + dt / V.FONDU_ENTREE)

                local cj = ply:GetColor()
                TeinterTete(ply, s, mode and V.TEINTE ~= nil and cj.r == V.TEINTE.r and cj.g == V.TEINTE.g and cj.b == V.TEINTE.b)
            else
                TeinterTete(ply, s, false)
                s.a = s.a - dt / V.FONDU_SORTIE
                if s.a <= 0 then Liberer(ply) end
            end
        end
    end
end)

local function Queues(s)
    local q = s.queues
    if IsValid(q) then return q end
    q = ClientsideModel(V.MDL_QUEUES, RENDERGROUP_TRANSLUCENT)
    if not IsValid(q) then return nil end
    q:SetNoDraw(true)
    local seq = q:LookupSequence(V.SEQ_QUEUES)
    if seq and seq >= 0 then q:ResetSequence(seq) end
    q:SetPlaybackRate(0)
    s.queues = q
    s.parent = nil
    for k = 1, 2 do
        s.os[k] = q:LookupBone(OS_BASE[k])
        s.os[k + 2] = q:LookupBone(OS_MILIEU[k])
        local m = {}
        for i, nom in ipairs(OS_MESURE[k]) do m[i] = q:LookupBone(nom) or -1 end
        s.mesure[k] = m
    end
    return q
end

local function Ressort(x, v, cible, k, z, dt)
    local acc = k * (cible - x) - 2 * z * math.sqrt(k) * v
    v = v + acc * dt
    return x + v * dt, v
end

local ANG = Angle()

local function Appliquer(s, q)
    local I, P, R = V.INERTIE, V.QUEUES_PLAFOND, s.ressort
    for k = 1, 2 do
        local c = s.corr[k] or 0
        local sg = (k == 1) and -1 or 1
        local b0, b2 = s.os[k], s.os[k + 2]
        if b0 and b0 >= 0 then
            ANG.p, ANG.y, ANG.r = R.p * I.part_base + c * P.part_base, R.y * I.part_base + sg * s.ecart, 0
            q:ManipulateBoneAngles(b0, ANG)
        end
        if b2 and b2 >= 0 then
            ANG.p, ANG.y, ANG.r = R.p * I.part_milieu + c * P.part_milieu, R.y * I.part_milieu, 0
            q:ManipulateBoneAngles(b2, ANG)
        end
    end
end

local function EnDeplacement(ply, vh)
    local P = V.QUEUES_PLAFOND
    if not P.actif then return false end
    local seq = E.ProxySeq and E.ProxySeq(ply)
    if seq then return seq == V.SEQ_COURSE end
    return vh > P.vmin
end

local function HauteurTete(corps, s)
    if s.teteCorps ~= corps then
        s.teteCorps, s.teteOs = corps, corps:LookupBone("ValveBiped.Bip01_Head1") or -1
    end
    if s.teteOs >= 0 then
        local m = corps:GetBoneMatrix(s.teteOs)
        if m then return m:GetTranslation().z end
    end
    return corps:GetPos().z + 64 * corps:GetModelScale()
end

local function Plafond(ply, s, corps, q, depl, dt)
    local P = V.QUEUES_PLAFOND
    s.ecart = math.Approach(s.ecart, depl and P.ecart or 0, P.ecart_vitesse * dt)
    for k = 1, 2 do s.corr[k] = math.max(0, s.corr[k] - P.retour * dt) end
    if not depl then
        s.envTete = nil
        Appliquer(s, q)
        return
    end
    local z0 = ply:GetPos().z
    local ht = HauteurTete(corps, s) - z0
    s.envTete = math.max(ht, (s.envTete or ht) - P.descente * dt)
    local plafond, sol = z0 + s.envTete - P.marge, z0 + P.sol
    for _ = 1, P.iterations do
        Appliquer(s, q)
        q:InvalidateBoneCache()
        q:SetupBones()
        for k = 1, 2 do
            local zmax, zmin, dernier = -math.huge, math.huge, nil
            for _, b in ipairs(s.mesure[k]) do
                local m = b >= 0 and q:GetBoneMatrix(b)
                if m then
                    local z = m:GetTranslation().z
                    if z > zmax then zmax = z end
                    if z < zmin then zmin = z end
                    dernier = m
                end
            end
            if dernier then
                local z = (dernier:GetTranslation() + dernier:GetForward() * P.bout).z
                if z > zmax then zmax = z end
                if z < zmin then zmin = z end
                local c = s.corr[k]
                if zmin < sol then
                    c = c - math.deg((sol - zmin) / P.levier)
                elseif zmax > plafond then
                    c = c + math.deg((zmax - plafond) / P.levier)
                end
                s.corr[k] = math.Clamp(c, 0, P.max)
            end
        end
    end
    Appliquer(s, q)
end

local function Inertie(ply, s, corps, q)
    local I = V.INERTIE
    local R = s.ressort
    local dt = math.Clamp(FrameTime(), 0.001, 0.05)
    local cp, cy = 0, 0
    local v = ply:GetVelocity()
    local vh = math.sqrt(v.x * v.x + v.y * v.y)
    local depl = EnDeplacement(ply, vh)
    if cvInertie:GetBool() then
        local lacet = (corps == ply) and ply:GetRenderAngles().y or corps:GetAngles().y
        local vir = R.lacet and math.AngleDifference(lacet, R.lacet) / dt or 0
        R.lacet = lacet

        cp = (depl and 0 or math.Clamp(vh * I.course, -I.course_max, I.course_max))
            + math.Clamp(v.z * I.saut, -I.saut_max, I.saut_max)
        cy = math.Clamp(math.Clamp(vir, -900, 900) * I.virage, -I.virage_max, I.virage_max)
    end
    R.p, R.vp = Ressort(R.p, R.vp, cp, I.raideur, I.amorti, dt)
    R.y, R.vy = Ressort(R.y, R.vy, cy, I.raideur, I.amorti, dt)
    Plafond(ply, s, corps, q, depl, dt)
end

local function EchellesContour(coque, s, mode, ep)
    local mdl = coque:GetModel()
    s.echCache = s.echCache or {}
    local cle = mode .. "|" .. tostring(ep or "") .. "|" .. mdl
    if s.echCache[cle] then return s.echCache[cle] end
    local t, T = {}, ep or ((mode == "voile") and (V.ENV_VOILE_EPAISSEUR or 1.0) or (V.ENV_CONTOUR_EPAISSEUR or 2.2))
    for i = 0, coque:GetBoneCount() - 1 do
        local nom = string.lower(coque:GetBoneName(i) or "")
        local r, bout = V.ENV_CONTOUR_RAYON_DEFAUT or 3.0, false
        for _, e in ipairs(V.ENV_CONTOUR_RAYONS or {}) do
            if string.find(nom, e[1], 1, true) then r, bout = e[2], e[3] break end
        end
        local k = 1 + T / r
        t[i] = Vector(bout and (1 + T / (2 * r)) or 1, k, k)
    end
    s.echCache[cle] = t
    return t
end

local function GonflerCoque(coque, nb)
    local s = coque.ArkMatatabiEtat
    if not s or not s.passeCoque then return end
    if s.gonfleCoque == "contour" or s.gonfleCoque == "voile" or s.gonfleCoque == "epaisseur" then

        local t = EchellesContour(coque, s, s.gonfleCoque, s.gonfleCoque == "epaisseur" and s.epaisseurCoque or nil)
        for i = 0, nb - 1 do
            if t[i] and coque:BoneHasFlag(i, BONE_USED_BY_VERTEX_LOD0) then
                local m = coque:GetBoneMatrix(i)
                if m then
                    m:Scale(t[i])
                    coque:SetBoneMatrix(i, m)
                end
            end
        end
        return
    end
    local k = s.gonfleCoque or V.ENV_GONFLE
    local ech = s.echelleCoque
    if not ech or ech.x ~= k then ech = Vector(k, k, k) s.echelleCoque = ech end
    for i = 0, nb - 1 do
        if coque:BoneHasFlag(i, BONE_USED_BY_VERTEX_LOD0) then
            local m = coque:GetBoneMatrix(i)
            if m then
                m:Scale(ech)
                coque:SetBoneMatrix(i, m)
            end
        end
    end
end

local function Coque(s, corps)
    local c = s.coque
    local mdl = corps:GetModel()
    if IsValid(c) and c:GetModel() == mdl then return c end
    if IsValid(c) then c:Remove() end
    c = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
    if not IsValid(c) then return nil end
    c:SetNoDraw(true)
    c.ArkMatatabiEtat = s
    c:AddCallback("BuildBonePositions", GonflerCoque)
    s.coque, s.parentCoque, s.matCoque, s.osTorse = c, nil, nil, nil
    return c
end

local MATS = {}

local function PasseCoque(s, c, ep, mat, inverse)
    MATS[mat] = MATS[mat] or Material(mat)
    s.gonfleCoque, s.epaisseurCoque = "epaisseur", ep
    s.passeCoque = true
    c:InvalidateBoneCache()
    c:SetupBones()
    s.passeCoque = false

    s.osTorse = s.osTorse or c:LookupBone("ValveBiped.Bip01_Spine2") or -1
    local mt = s.osTorse >= 0 and c:GetBoneMatrix(s.osTorse)
    if mt and mt:GetScale().y < 1.02 then return end
    if inverse then render.CullMode(MATERIAL_CULLMODE_CW) end
    render.MaterialOverride(MATS[mat])
    c:DrawModel()
    render.MaterialOverride(nil)
    if inverse then render.CullMode(MATERIAL_CULLMODE_CCW) end
end

local function DessinerEnveloppe6(s, c, n)
    for _, k in ipairs(V.ENV6_COQUES) do PasseCoque(s, c, k.ep, k.mat, true) end
    PasseCoque(s, c, V.ENV6_VOILE_EP, V.ENV6[n].voile, false)
end

local cvDiag = CreateClientConVar("ark_matatabi_env_diag", "0", false, false, "1 = passe du voile en magenta opaque (diagnostic de banc)")
local function DessinerCoque(ply, s, corps)
    if not V.ENV_ACTIVE then return end

    if V.Enveloppe6 and V.Enveloppe6() == 4 then
        s.coqueV6 = nil
        return
    end
    local c = Coque(s, corps)
    if not IsValid(c) then return end
    local var = V.EnvVariante(ply)
    local mat = V.ENV_MATERIAUX[var] or V.ENV_MATERIAUX.A

    MATS[mat] = MATS[mat] or Material(mat)
    if s.parentCoque ~= corps then
        c:SetParent(corps)
        c:AddEffects(EF_BONEMERGE)
        c:SetPos(corps:GetPos())
        s.parentCoque = corps
    end
    c:SetSkin(corps:GetSkin())
    local n6 = V.Enveloppe6 and V.Enveloppe6() or 0

    if n6 > 0 and corps == ply and V.ENV6 and V.ENV6[n6] then
        s.coqueV6 = n6
        return
    end
    if n6 > 0 and V.ENV6 and V.ENV6[n6] then
        DessinerEnveloppe6(s, c, n6)
        s.coqueDessinee, s.coqueVar, s.coqueV6 = FrameNumber(), var, n6
        return
    end
    s.coqueV6 = nil

    local contour = V.ENV_CONTOUR and V.ENV_CONTOUR[var]
    if contour then
        MATS[contour] = MATS[contour] or Material(contour)
        s.gonfleCoque = V.ENV_CONTOUR_MODE == "uniforme" and V.ENV_GONFLE_CONTOUR or "contour"
        s.passeCoque = true
        c:InvalidateBoneCache()
        c:SetupBones()
        s.passeCoque = false
        render.CullMode(MATERIAL_CULLMODE_CW)
        render.MaterialOverride(MATS[contour])
        c:DrawModel()
        render.MaterialOverride(nil)
        render.CullMode(MATERIAL_CULLMODE_CCW)
    end

    if V.ENV_VOILE_ACTIF ~= false then
        s.gonfleCoque = (V.ENV_VOILE_MODE == "uniforme") and nil or "voile"
        s.passeCoque = true
        c:InvalidateBoneCache()
        c:SetupBones()
        s.passeCoque = false

        if cvDiag:GetBool() then
            MATS.diag = MATS.diag or Material("models/debug/debugwhite")
            render.SetColorModulation(1, 0, 1)
            render.MaterialOverride(MATS.diag)
            c:DrawModel()
            render.MaterialOverride(nil)
            render.SetColorModulation(1, 1, 1)
        else
            render.MaterialOverride(MATS[mat])
            c:DrawModel()
            render.MaterialOverride(nil)
        end
    end
    s.coqueDessinee, s.coqueVar = FrameNumber(), var
end

local function Trainee(ply, s, corps)
    local veut = V.ENV_TRAINEE and V.ENV_TRAINEE[V.EnvVariante(ply)] and s.mode and s.a > 0.05
        and ply:GetVelocity():Length2D() > (V.ENV_TRAINEE_VITESSE or 140)
    local fx = s.fxTrainee
    if veut then
        if not (fx and fx:IsValid()) or s.fxTraineeCorps ~= corps then
            if fx and fx:IsValid() then fx:StopEmission() end
            s.fxTrainee = CreateParticleSystem(corps, V.FX_TRAINEE, PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 36))
            s.fxTraineeCorps = corps
        end
    elseif fx then
        if fx:IsValid() then fx:StopEmission() end
        s.fxTrainee = nil
    end
end

-- Le manteau suit les hitbox et les os du modele qu'il habille, lus depuis le fil des particules. Le corps proxy a un
-- rappel Lua BuildBonePositions, interdit hors du fil principal (« Entity Lua table accessed in a thread ») : on
-- habille donc une copie cachee du modele du joueur, fusionnee aux os du modele d'animation du proxy (sans rappel).
local function PorteurManteau(ply, s, corps)
    local anim = corps ~= ply and E.AnimProxy and E.AnimProxy(ply)
    if not IsValid(anim) then return ply end
    local m, mdl = s.porteur, ply:GetModel()
    if not IsValid(m) or m:GetModel() ~= mdl then
        if IsValid(m) then m:Remove() end
        m = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(m) then return ply end
        m:SetNoDraw(true)
        s.porteur, s.porteurParent = m, nil
    end
    if s.porteurParent ~= anim then
        m:SetParent(anim)
        m:AddEffects(EF_BONEMERGE)
        m:SetPos(anim:GetPos())
        s.porteurParent = anim
    end
    return m
end

local function Manteau(ply, s, corps)
    local fx = s.fxManteau
    if s.mode and V.FX_MANTEAU then
        local cible = PorteurManteau(ply, s, corps)
        if not (fx and fx:IsValid()) or s.fxManteauCorps ~= cible then
            if fx and fx:IsValid() then fx:StopEmission() end
            s.fxManteau = CreateParticleSystem(cible, V.FX_MANTEAU, PATTACH_ABSORIGIN_FOLLOW, 0)
            s.fxManteauCorps = cible
        end
    elseif fx then
        if fx:IsValid() then fx:StopEmission() end
        s.fxManteau = nil
    end
end

local function Flammeches(ply, s, corps)
    local n6 = V.Enveloppe6 and V.Enveloppe6() or 0
    local veut = V.ENV_ACTIVE and s.mode and s.a > 0.05 and V.ENV6 and V.ENV6[n6] and V.ENV6[n6].flammeches
    local fx = s.fxFlam
    if veut then
        if not (fx and fx:IsValid()) or s.fxFlamCorps ~= corps then
            if fx and fx:IsValid() then fx:StopEmission() end
            s.fxFlam = CreateParticleSystem(corps, V.FX_FLAMMECHES, PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
            s.fxFlamCorps = corps
        end
    elseif fx then
        if fx:IsValid() then fx:StopEmission() end
        s.fxFlam = nil
    end
end

local function Dessiner(ply, s)
    local corps = Corps(ply)
    if not IsValid(corps) then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() and corps == ply then return end
    if corps:GetNoDraw() and corps == ply then return end
    Trainee(ply, s, corps)
    Flammeches(ply, s, corps)
    Manteau(ply, s, corps)

    local q = Queues(s)
    if not IsValid(q) then return end

    if corps ~= ply and not corps:GetNoDraw() then corps:SetupBones() end
    if s.parent ~= corps then
        q:SetParent(corps)
        q:AddEffects(EF_BONEMERGE)
        q:SetPos(corps:GetPos())
        s.parent = corps
    end
    q:SetCycle((CurTime() / V.DUREE_SEQ_QUEUES) % 1)
    Inertie(ply, s, corps, q)
    q:InvalidateBoneCache()
    q:SetupBones()
    render.SetBlend(math.Clamp(s.a, 0, 1))
    DessinerCoque(ply, s, corps)
    q:DrawModel()
    render.SetBlend(1)
end

local HALO_ENV = Color(110, 200, 255)
local LISTE_ENV = {}
local HALO6 = Color(0, 66, 128)
hook.Add("PreDrawHalos", "ArkMatatabi_AuraContour", function()
    for ply, s in pairs(etats) do

        local h6 = s.coqueV6 and V.ENV6 and V.ENV6[s.coqueV6] and V.ENV6[s.coqueV6].halo
        if h6 and IsValid(ply) and s.a > 0 and s.mode and s.coqueDessinee == FrameNumber() then
            local corps = Corps(ply)
            if IsValid(corps) and not (ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() and corps == ply) then
                local k = math.Clamp(s.a, 0, 1)
                HALO6.r, HALO6.g, HALO6.b = h6.couleur.r * k, h6.couleur.g * k, h6.couleur.b * k
                halo.Add(IsValid(ply.ARKHead) and { corps, ply.ARKHead } or { corps }, HALO6, h6.flou, h6.flou, h6.passes, true, false)
            end
        end

        if IsValid(ply) and s.a > 0 and s.mode and IsValid(s.coque) and s.coqueDessinee == FrameNumber()
            and V.ENV_HALO and V.ENV_HALO[s.coqueVar or ""] then
            local k = math.Clamp(s.a, 0, 1)
            HALO_ENV.r, HALO_ENV.g, HALO_ENV.b = 60 * k, 140 * k, 235 * k
            LISTE_ENV[1] = s.coque
            halo.Add(LISTE_ENV, HALO_ENV, 4, 4, 2, true, false)
            LISTE_ENV[1] = nil
        end
    end
end)

local function CopierOs(c, nb)
    local s = c.ArkMatatabiEtat7
    local src = s and s.osSource
    if not IsValid(src) or not s.osMap then return end
    local map = s.osMap
    for i = 0, nb - 1 do
        local j = map[i]
        if j and j >= 0 then
            local m = src:GetBoneMatrix(j)
            if m then c:SetBoneMatrix(i, m) end
        end
    end
end

local function CoqueNaruto(s)
    local c = s.naruto
    if IsValid(c) then return c end
    c = ClientsideModel(V.MDL_NARUTO, RENDERGROUP_TRANSLUCENT)
    if not IsValid(c) then return nil end
    c:SetNoDraw(true)

    c.ArkMatatabiGreffe = true
    c.RenderOverride = function() end
    c.ArkMatatabiEtat7 = s
    c:AddCallback("BuildBonePositions", CopierOs)
    c:SetRenderBounds(Vector(-160, -160, -60), Vector(160, 160, 220))
    s.naruto, s.osSource, s.osMap, s.osNaruto = c, nil, nil, nil
    return c
end

local cvDiag7 = CreateClientConVar("ark_matatabi_env7_diag", "0", false, false, "1 = journal par image de l'enveloppe 4 (banc)")
local cvSonde7 = CreateClientConVar("ark_matatabi_env7_sonde", "0", false, false, "Enveloppe 4 : 1 = faces avant seules, 2 = faces arriere seules (banc)")
ARK_ENV7_DIAG = ARK_ENV7_DIAG or { seq = 0, anneau = {} }
local D7
local function D7Rec(ply)
    if ply ~= LocalPlayer() or not cvDiag7:GetBool() then return nil end
    local f = FrameNumber()
    if not D7 or D7.f ~= f then D7 = { f = f, ro = 0, ppd = 0, vues = 0, ev = {} } end
    return D7
end
local function R7(ply, txt)
    local r = D7Rec(ply)
    if r then r.ev[#r.ev + 1] = txt end
end
local function NomCorps(ply, e)
    if not IsValid(e) then return "nil" end
    if e == ply then return "joueur" end
    local _, _, cp = E.ProxyDiag and E.ProxyDiag(ply)
    if e == cp then return "proxy" end
    return tostring(e)
end

local function DessinerNaruto(ply, s, corps)
    if not s or not s.mode or s.a <= 0 or not V.ENV_ACTIVE then R7(ply, "mode/a") return end
    if not (V.Enveloppe6 and V.Enveloppe6() == 4) or not IsValid(corps) then R7(ply, "env/corps") return end
    local c = CoqueNaruto(s)
    if not IsValid(c) then R7(ply, "coque") return end
    if not c:GetNoDraw() then c:SetNoDraw(true) end
    if IsValid(c:GetParent()) then c:SetParent(nil) end
    if c:IsEffectActive(EF_BONEMERGE) then c:RemoveEffects(EF_BONEMERGE) end
    if s.osSource ~= corps or s.osModele ~= corps:GetModel() then
        local map = {}
        for i = 0, c:GetBoneCount() - 1 do map[i] = corps:LookupBone(c:GetBoneName(i) or "") or -1 end
        s.osSource, s.osModele, s.osMap = corps, corps:GetModel(), map
        s.osNaruto = s.osNaruto or c:LookupBone("ValveBiped.Bip01_Spine2") or -1
        R7(ply, "source->" .. NomCorps(ply, corps))
    end
    c:SetPos(corps:GetPos())
    s.dessinCoque = true
    c:InvalidateBoneCache()
    c:SetupBones()
    local mc = s.osNaruto >= 0 and c:GetBoneMatrix(s.osNaruto)
    local jb = s.osMap[s.osNaruto] or -1
    local mb = jb >= 0 and corps:GetBoneMatrix(jb)
    local d2 = (mc and mb) and mc:GetTranslation():DistToSqr(mb:GetTranslation()) or -1
    if not mc or not mb or d2 > 144 then
        s.dessinCoque = false
        R7(ply, string.format("spine2(d=%.1f)", d2 >= 0 and math.sqrt(d2) or -1))
        return
    end

    local k, A = math.Clamp(s.a, 0, 1), V.NARUTO_ALPHA
    local sonde = cvSonde7:GetInt()
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    if sonde ~= 1 then
        render.CullMode(MATERIAL_CULLMODE_CW)
        render.SetBlend(k * A.dos)
        c:DrawModel()
        render.CullMode(MATERIAL_CULLMODE_CCW)
    end
    if sonde ~= 2 then
        render.SetBlend(k * A.face)
        c:DrawModel()
    end
    render.SetBlend(1)
    render.OverrideBlend(false)
    s.dessinCoque = false
    R7(ply, "OK(" .. NomCorps(ply, corps) .. ",sonde=" .. sonde .. ")")
end

local NON_VISIBLE = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local function Noter(ply, s, corps, flags, origine)
    if s.dessinCoque then R7(ply, origine .. ":induit") return end
    if flags and bit.band(flags, NON_VISIBLE) ~= 0 then R7(ply, origine .. ":ombre") return end
    s.vus = s.vus or {}
    s.vus[corps] = true
end

function E.EveilApresCorps(ply, corps, flags)
    if not IsValid(ply) or not IsValid(corps) then return end
    local s = etats[ply]
    if not s or not s.mode then return end
    local r = D7Rec(ply)
    if r then r.ro = r.ro + 1 end
    Noter(ply, s, corps, flags, "ro")
end

hook.Add("PostPlayerDraw", "ArkMatatabi_Env6Joueur", function(ply, flags)
    local s = etats[ply]
    if not s or not s.mode or not V.ENV_ACTIVE then return end
    local n6 = V.Enveloppe6 and V.Enveloppe6() or 0
    if n6 == 4 then
        local r = D7Rec(ply)
        if r then r.ppd = r.ppd + 1 end
        Noter(ply, s, ply, flags, "ppd")
        return
    end
    if n6 <= 0 or not (V.ENV6 and V.ENV6[n6]) or Corps(ply) ~= ply then return end
    local c = s.coque
    if not IsValid(c) or s.parentCoque ~= ply or s.ppdImage == FrameNumber() then return end
    s.ppdImage = FrameNumber()
    render.SetBlend(math.Clamp(s.a, 0, 1))
    DessinerEnveloppe6(s, c, n6)
    render.SetBlend(1)
    s.coqueDessinee = FrameNumber()
end)

hook.Add("PostDrawTranslucentRenderables", "ArkMatatabi_EveilDessin", function(profondeur, ciel)
    if ciel or profondeur then return end
    for ply, s in pairs(etats) do
        if IsValid(ply) and s.a > 0 then
            Dessiner(ply, s)

            if s.vus and next(s.vus) then
                local r = D7Rec(ply)
                if r then r.vues = r.vues + 1 end
                for corps in pairs(s.vus) do
                    if IsValid(corps) then DessinerNaruto(ply, s, corps) end
                end
                s.vus = {}
            end
        end
    end
end)

hook.Add("PostRender", "ArkMatatabi_Env7Diag", function()
    if not cvDiag7:GetBool() then return end
    local ply = LocalPlayer()
    local s = IsValid(ply) and etats[ply]
    if not s or not s.mode then return end
    local r = D7Rec(ply)
    if not r then return end
    local cv = E.CorpsVisible and E.CorpsVisible(ply)
    local aff, pnd = nil, nil
    if E.ProxyDiag then aff, pnd = E.ProxyDiag(ply) end
    local G = ARK_ENV7_DIAG
    G.seq = G.seq + 1
    G.anneau[G.seq % 120] = string.format("f=%d cv=%s aff=%s pnd=%s masque=%s jnd=%s sdlp=%s a=%.2f mode=%s ro=%d ppd=%d vues=%d src=%s | %s",
        r.f, NomCorps(ply, cv), tostring(aff), tostring(pnd), tostring(E.JoueurMasque and E.JoueurMasque(ply)),
        tostring(ply:GetNoDraw()), tostring(ply:ShouldDrawLocalPlayer()), s.a, tostring(V.Actif(ply)), r.ro, r.ppd, r.vues,
        NomCorps(ply, s.osSource), table.concat(r.ev, " "))
    D7 = nil
end)

-- ── JOURNAL DE LA TETE (13/11/2026, « la tete disparait et reapparait en boucle ») ─────────────────────────────────
-- ark_matatabi_debug_tete 1 : a chaque changement, la console note l'heure, le joueur, le porteur de sa tete
-- (joueur, corps de remplacement, autre), si elle est cachee (GetNoDraw), le corps visible et la posture jouee.
-- Pour un joueur en mode eveil seulement. Le crochet n'existe que pendant que la convar vaut 1 : rien ne coute
-- quand le journal est coupe.
local cvTete = CreateClientConVar("ark_matatabi_debug_tete", "0", false, false, "1 = journal de la tete en mode eveil (console)")
local teteVu = setmetatable({}, { __mode = "k" })
local function JournalTete()
    local t = CurTime()
    for _, ply in ipairs(player.GetAll()) do
        local head = ply.ARKHead
        if V.Actif(ply) and IsValid(head) then
            local parent = head:GetParent()
            local corps = E.CorpsVisible and E.CorpsVisible(ply)
            local porteur = (parent == ply and "joueur") or (IsValid(corps) and parent == corps and "corps")
                or (IsValid(parent) and ("autre:" .. parent:GetClass())) or "aucun"
            local nd = head:GetNoDraw()
            local seq = E.ProxySeq and E.ProxySeq(ply) or "-"
            local v = teteVu[ply]
            if not v or v.porteur ~= porteur or v.nd ~= nd or v.seq ~= seq then
                print(string.format("[ArkMatatabi tete %.3f] %s : porteur=%s cachee=%s corps=%s posture=%s marque=%s",
                    t, ply:Nick(), porteur, tostring(nd), tostring(IsValid(corps)), tostring(seq), tostring(IsValid(head.ArkGreffeProxy))))
                v = v or {}
                v.porteur, v.nd, v.seq = porteur, nd, seq
                teteVu[ply] = v
            end
        end
    end
end
local function ArmerJournalTete()
    if cvTete:GetBool() then hook.Add("Think", "ArkMatatabi_JournalTete", JournalTete)
    else hook.Remove("Think", "ArkMatatabi_JournalTete") end
end
cvars.AddChangeCallback("ark_matatabi_debug_tete", ArmerJournalTete, "ArkMatatabi_JournalTete")
ArmerJournalTete()

