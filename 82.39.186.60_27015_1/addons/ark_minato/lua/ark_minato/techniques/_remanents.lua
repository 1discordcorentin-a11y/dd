-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_remanents.lua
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

local E = ARK_MINATO
E.NET_REMANENT = "ArkMin_Remanent"

if SERVER then
    util.AddNetworkString(E.NET_REMANENT)

    function E.Remanent(ply, pos, lacet, seq, rate, off, duree)
        if not IsValid(ply) then return end
        net.Start(E.NET_REMANENT)
            net.WriteEntity(ply)
            net.WriteVector(pos)
            net.WriteFloat(lacet)
            net.WriteString(seq)
            net.WriteFloat(rate or 1)
            net.WriteFloat(off or 0)
            net.WriteFloat(CurTime())
            net.WriteFloat(duree or 0.25)
        local rf = RecipientFilter()
        rf:AddPVS(pos)
        net.Send(rf)
    end
    return
end

local R = {
    allonge = 1.3,
    fondu = 0.13, courbe = 1.6,
    entree = 0.03,
    pic = 0.30, pic_duree = 0.12,

    coul = { 0.97, 1.0, 0.12 },
    coul2 = { 0.80, 0.84, 0.12 },
    coul_tex = { 1.0, 0.97, 0.40 },
    a_plat = 0.46, a_halo = 0.50, a_tex = 0.14,
    lueur = 0.30, lueur_l = 62, lueur_h = 104,
    trainee = true, trainee_duree = 0.09, trainee_vmin = 160, trainee_larg = 6, trainee_a = 0.85,
    coul_trainee = { 1.0, 1.0, 0.45 },
    max = 9,

}
E.REM_CFG = R
local function Cfg() return E.REM_CFG or R end

local MAT_PLAT = CreateMaterial("arkmin_remanent_plat2", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$translucent"] = 1, ["$model"] = 1 })
local MAT_HALO = CreateMaterial("arkmin_remanent_halo2", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$additive"] = 1, ["$model"] = 1 })
local MAT_LUEUR = Material("sprites/light_glow02_add")

local MAT_TRAINEE = CreateMaterial("arkmin_remanent_trainee3", "UnlitGeneric", {
    ["$basetexture"] = "sprites/laserbeam", ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
local COL = Color(255, 255, 255, 255)
local Z = Vector(0, 0, 1)

local vivants = {}
local reserve = {}
E._Remanents = vivants
E._RemanentsCrees = 0

local function Prendre(mdl, groupe)
    local r = reserve[mdl]
    while r and #r > 0 do
        local c = table.remove(r)
        if IsValid(c) then return c end
    end
    local c = ClientsideModel(mdl, groupe or RENDERGROUP_TRANSLUCENT)
    if not IsValid(c) then return end
    E._RemanentsCrees = E._RemanentsCrees + 1
    c:SetNoDraw(true)
    return c
end

local function Rendre(c)
    if not IsValid(c) then return end
    c:SetNoDraw(true)
    c:SetParent(NULL)
    c:RemoveEffects(EF_BONEMERGE)
    c.RenderOverride = nil
    c.ArkMinRem = nil
    local mdl = c:GetModel() or ""
    local r = reserve[mdl]
    if not r then r = {} reserve[mdl] = r end
    if #r < 6 then r[#r + 1] = c else c:Remove() end
end

local sondes, infos = {}, {}
local function InfoSeq(seq)
    local i = infos[seq]
    if i ~= nil then return i end
    local K = ARK_AA and ARK_AA.Config
    for _, mdl in ipairs((K and K.MODELES_ANIM) or {}) do
        local s = sondes[mdl]
        if s == nil then
            s = ClientsideModel(mdl, RENDERGROUP_OTHER)
            if IsValid(s) then s:SetNoDraw(true) else s = false end
            sondes[mdl] = s
        end
        if s and IsValid(s) then
            local id = s:LookupSequence(seq)
            if id and id >= 0 then
                i = { mdl = mdl, dur = math.max(s:SequenceDuration(id), 0.01) }
                break
            end
        end
    end
    infos[seq] = i or false
    return i or false
end

local function Greffes(ent)
    local vues, out = {}, {}
    local function Ajouter(g)
        if IsValid(g) and not vues[g] and not g:IsWeapon() and (g:GetModel() or "") ~= "" then vues[g] = true out[#out + 1] = g end
    end
    Ajouter(ent.ARKHead)
    Ajouter(ent.ArkEveilTete)
    for _, g in ipairs(ent:GetChildren()) do if g:IsEffectActive(EF_BONEMERGE) then Ajouter(g) end end
    return out
end

local ANG = Angle(0, 0, 0)
local function Poser(r, t)
    ANG.y = r.lacet
    r.anim:SetPos(r.pos) r.anim:SetAngles(ANG)
    r.corps:SetPos(r.pos) r.corps:SetAngles(ANG)
    if r.anim:GetSequence() ~= r.sid then r.anim:ResetSequence(r.sid) end
    r.anim:SetPlaybackRate(0)
    r.anim:SetCycle(math.Clamp(((t - r.t0) * r.rate + r.off) / r.dur, 0, 1))
    r.anim:InvalidateBoneCache()
    r.corps:InvalidateBoneCache()
end

local function Carte(r)
    r.anim:SetupBones()
    r.corps:SetupBones()
    local nb = r.corps:GetBoneCount() or 0
    if nb <= 0 then return end
    local map, loc, par, n = {}, {}, {}, 0
    for i = 0, nb - 1 do
        local ia = r.anim:LookupBone(r.corps:GetBoneName(i) or "")
        map[i] = ia or -1
        if ia then n = n + 1 end
    end
    local m0 = r.corps:GetBoneMatrix(0)
    if n == 0 or not m0 then return end
    for i = 0, nb - 1 do
        local pi = r.corps:GetBoneParent(i)
        par[i] = pi
        local l = Matrix()
        local mi = r.corps:GetBoneMatrix(i) or m0
        if pi >= 0 then l:Set(r.corps:GetBoneMatrix(pi) or m0) l:InvertTR() l:Mul(mi) else l:Set(mi) end
        loc[i] = l
    end
    r.nb, r.loc, r.par, r.nv = nb, loc, par, {}
    for i = 0, nb - 1 do r.nv[i] = Matrix() end
    r.map = map
    return true
end

local function ConstruireOs(corps, nb)
    local r = corps.ArkMinRem
    if not r or not r.map or not IsValid(r.anim) then return end
    r.anim:SetupBones()
    local map, par, loc, nv = r.map, r.par, r.loc, r.nv
    if nb > r.nb then nb = r.nb end
    for i = 0, nb - 1 do
        local m = nv[i]
        local ia = map[i]
        local a = ia >= 0 and r.anim:GetBoneMatrix(ia)
        if a then m:Set(a) elseif par[i] >= 0 then m:Set(nv[par[i]]) m:Mul(loc[i]) end
        pcall(corps.SetBoneMatrix, corps, i, m)
    end

    if E.KunaiFermerPoing and corps.ArkMinPoingJoueur then E.KunaiFermerPoing(corps) end
end

local function Alpha(r, t)
    local C = r.cfg
    local dt = t - r.t0
    local a = math.Clamp(dt / C.entree, 0, 1)
    if C.pic > 0 and dt < C.pic_duree then a = a * (1 + C.pic * (1 - math.max(dt, 0) / C.pic_duree)) end
    local fin = r.t0 + r.duree
    if t > fin then a = a * math.Clamp(1 - (t - fin) / r.fondu, 0, 1) ^ C.courbe end
    return a
end

local function Dessiner(ent, a, C)
    C = C or Cfg()
    local ct, cp, ch = C.coul_tex, C.coul, C.coul2
    render.SetBlend(math.min(C.a_tex * a, 1))
    render.SetColorModulation(ct[1], ct[2], ct[3])
    ent:DrawModel()
    render.MaterialOverride(MAT_PLAT)
    render.SetColorModulation(cp[1], cp[2], cp[3])
    render.SetBlend(math.min(C.a_plat * a, 1))
    ent:DrawModel()
    render.MaterialOverride(MAT_HALO)
    render.SetColorModulation(ch[1], ch[2], ch[3])
    render.SetBlend(math.min(C.a_halo * a, 1))
    ent:DrawModel()
    render.MaterialOverride(nil)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
end

local function Effets(r, a, t)
    local C = r.cfg
    if C.lueur > 0 then
        local ch = C.coul2
        local k = math.min(C.lueur * a, 1) * 255
        COL.r, COL.g, COL.b, COL.a = ch[1] * k, ch[2] * k, ch[3] * k, 255
        local s = r.echelle
        render.SetMaterial(MAT_LUEUR)
        render.DrawSprite(r.pos + Z * (44 * s), C.lueur_l * s, C.lueur_h * s, COL)
    end
    if not (C.trainee and r.iMain) then return end
    local m = r.corps:GetBoneMatrix(r.iMain)
    if not m then return end
    local tr = r.tr
    local p = m:GetTranslation()
    local n = #tr
    if n == 0 or t > tr[n].t + 0.001 then
        if n >= 8 then table.remove(tr, 1) n = n - 1 end
        tr[n + 1] = { p = p, t = t }
        n = n + 1
    end

    local d = C.trainee_duree
    local i0 = n
    while i0 > 1 and t - tr[i0 - 1].t <= d do
        local u, v = tr[i0 - 1], tr[i0]
        if v.t - u.t <= 0 or u.p:Distance(v.p) / (v.t - u.t) < C.trainee_vmin then break end
        i0 = i0 - 1
    end
    if n - i0 < 1 then return end
    local cp = C.coul_trainee or C.coul2
    render.SetMaterial(MAT_TRAINEE)
    render.StartBeam(n - i0 + 1)
    for i = i0, n do
        local f = 1 - math.Clamp((t - tr[i].t) / d, 0, 1)
        local k = math.min(C.trainee_a * a, 1) * f
        COL.r, COL.g, COL.b, COL.a = 255 * cp[1], 255 * cp[2], 255 * cp[3], 255 * k
        render.AddBeam(tr[i].p, C.trainee_larg * r.echelle * (0.35 + 0.65 * f), f, COL)
    end
    render.EndBeam()
end

local function Retirer(k)
    local r = vivants[k]
    if not r then return end
    table.remove(vivants, k)
    for _, g in ipairs(r.greffes) do Rendre(g) end
    Rendre(r.kunai)
    Rendre(r.corps)
    Rendre(r.anim)
end

local function Creer(ply, pos, lacet, seq, rate, off, t0, duree)
    local info = InfoSeq(seq)
    local mdl = ply:GetModel()
    if not info or not mdl or mdl == "" then return end
    local anim = Prendre(info.mdl, RENDERGROUP_OTHER)
    local corps = Prendre(mdl, RENDERGROUP_TRANSLUCENT)
    if not IsValid(anim) or not IsValid(corps) then Rendre(anim) Rendre(corps) return end
    local sid = anim:LookupSequence(seq)
    if not sid or sid < 0 then Rendre(anim) Rendre(corps) return end
    if E.ProxyCopierApparence then E.ProxyCopierApparence(ply, corps) end
    corps:SetModelScale(ply:GetModelScale() or 1)
    corps.GetPlayerColor = function() return IsValid(ply) and ply.GetPlayerColor and ply:GetPlayerColor() or Vector(1, 1, 1) end
    corps:SetRenderBounds(Vector(-120, -120, -40), Vector(120, 120, 140))
    corps.ArkMinPoingJoueur = ply
    local C = Cfg()

    local t = CurTime()
    local pleines = 0
    for _, v in ipairs(vivants) do if t < v.t0 + v.duree then pleines = pleines + 1 end end
    if #vivants >= C.max and pleines > 0 then
        for _, v in ipairs(vivants) do
            if t < v.t0 + v.duree then v.duree = math.max(t - v.t0, 0) v.fondu = math.min(v.fondu, 0.05) break end
        end
    end
    local iMain = corps:LookupBone("ValveBiped.Bip01_R_Hand")
    local r = { ply = ply, anim = anim, corps = corps, greffes = {}, pos = pos, lacet = lacet, sid = sid, dur = info.dur,
        rate = rate, off = off, t0 = t0, duree = duree * C.allonge, fondu = C.fondu, cfg = C, iMain = iMain, tr = {},
        echelle = ply:GetModelScale() or 1 }
    corps.ArkMinRem = r
    if not corps.ArkMinRemCb then corps:AddCallback("BuildBonePositions", ConstruireOs) corps.ArkMinRemCb = true end
    for _, g in ipairs(Greffes(ply)) do
        local cg = Prendre(g:GetModel(), RENDERGROUP_TRANSLUCENT)
        if IsValid(cg) then
            if E.ProxyCopierApparence then E.ProxyCopierApparence(g, cg) end
            cg:SetModelScale(g:GetModelScale() or 1)
            cg:SetParent(corps)
            cg:AddEffects(EF_BONEMERGE)
            cg.RenderOverride = function(self) if r.a and r.a > 0 then Dessiner(self, r.a, r.cfg) end end
            r.greffes[#r.greffes + 1] = cg
        end
    end
    local K = E.KUNAI_HIRAI
    if K and K.modele then
        local kn = Prendre(K.modele, RENDERGROUP_TRANSLUCENT)
        if IsValid(kn) then
            kn:SetModelScale(K.echelle_main or 0.46, 0)
            kn.RenderOverride = function(self)
                if not (r.a and r.a > 0 and r.map) then return end
                local p, an = E.KunaiPrisePoing and E.KunaiPrisePoing(corps)
                -- une position sans angle faisait planter SetAngles a chaque image (28/10)
                if not (p and an) then return end
                self:SetPos(p) self:SetAngles(an) self:SetupBones()
                Dessiner(self, r.a, r.cfg)
            end
            r.kunai = kn
        end
    end
    corps.RenderOverride = function(self)
        if not r.map then return end
        local t2 = CurTime()
        Poser(r, t2)
        self:SetupBones()
        local a = r.a or 0
        Dessiner(self, a, r.cfg)
        if a > 0 then Effets(r, a, t2) end
    end
    vivants[#vivants + 1] = r
    Poser(r, CurTime())
end

hook.Add("Think", "ArkMin_Remanents", function()
    if #vivants == 0 then return end
    local mes = E._RemanentsMesure
    local s0 = mes and SysTime()
    local t = CurTime()
    for k = #vivants, 1, -1 do
        local r = vivants[k]
        if not IsValid(r.ply) or not IsValid(r.corps) or not IsValid(r.anim) or t >= r.t0 + r.duree + r.fondu then
            Retirer(k)
        else
            r.a = Alpha(r, t)
            Poser(r, t)
            if not r.map and Carte(r) then
                r.corps:SetNoDraw(false)
                for _, g in ipairs(r.greffes) do g:SetNoDraw(false) end
                if IsValid(r.kunai) then r.kunai:SetNoDraw(false) end
            end
        end
    end
    if mes then
        local d = SysTime() - s0
        mes.n = mes.n + 1 mes.s = mes.s + d mes.max = math.max(mes.max, d) mes.vivants = math.max(mes.vivants, #vivants)
    end
end)

net.Receive(E.NET_REMANENT, function()
    local ply = net.ReadEntity()
    local pos, lacet, seq = net.ReadVector(), net.ReadFloat(), net.ReadString()
    local rate, off, t0, duree = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    if IsValid(ply) then Creer(ply, pos, lacet, seq, rate, off, t0, duree) end
end)

