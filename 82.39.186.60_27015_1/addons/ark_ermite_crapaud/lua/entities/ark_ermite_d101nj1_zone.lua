-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/entities/ark_ermite_d101nj1_zone.lua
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

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Zone d'huile (Ermite)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local NW_BRULE = "ArkErm_D101Brule"
local COUCHE = "ermite_d101nj1_zone"

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Fin")
end

if CLIENT then
    function ENT:Draw() end

    local function Systeme(nom, pos)
        local p = CreateParticleSystemNoEntity(nom, pos, angle_zero)

        if p and p:IsValid() then p:SetControlPoint(1, Vector(ARK_ERMITE.D101NJ1_ZONE_CP1 or 1, 0, 0)) end
        if p and p:IsValid() and ARK_ERMITE.SuiviCamera then ARK_ERMITE.SuiviCamera(p) end
        return (p and p:IsValid()) and p or nil
    end

    -- LA FLAQUE EPOUSE LE SOL. Les sprites plats du kit (decal_huile 735 u, decal_lueur 440 u) restaient a
    -- l'horizontale : sur une pente ou un displacement, la moitie de la flaque s'enfoncait dans le terrain et
    -- l'autre flottait. La flaque et sa lueur sont donc un maillage pose point par point sur le sol (traces),
    -- avec la texture et la planche d'images des sprites (6 images sur 10 s, fondu entre deux images), la meme
    -- croissance a l'apparition et le meme fondu de fin. Un point tombe sur un mur ou un rocher : transparent.
    local GRILLE = 20
    local VIE = 10
    local IMAGES = { { 0, 0 }, { 1, 0 }, { 2, 0 }, { 3, 0 }, { 0, 1 }, { 1, 1 } }   -- planche 4 x 2
    local COUCHES = {
        { tex = "slayn/arkaia/arkaia_ermite_01/d101nj1/fx_huile", demi = 183.75, haut = 3, cle = "$translucent" },
        { tex = "slayn/arkaia/arkaia_ermite_01/d101nj1/fx_lueur", demi = 110.25, haut = 5, cle = "$additive" },
    }
    for i, c in ipairs(COUCHES) do
        c.mat = CreateMaterial("ArkErmD101Flaque" .. i, "UnlitGeneric", { ["$basetexture"] = c.tex, ["$vertexcolor"] = "1",
            ["$vertexalpha"] = "1", ["$nocull"] = "1", [c.cle] = "1" })
    end
    local flaques = {}
    local MAT, TT = Matrix(), Matrix()
    local ECH, DEC, ECH_TEX = Vector(1, 1, 1), Vector(), Vector(0.25, 0.5, 1)

    local function Construire(ent)
        local o = ent:GetPos()
        local cp1 = ARK_ERMITE.D101NJ1_ZONE_CP1 or 1
        local m = {}
        for i, c in ipairs(COUCHES) do
            local R = c.demi * cp1
            local pts = {}
            for y = 0, GRILLE do
                pts[y] = {}
                for x = 0, GRILLE do
                    local lx, ly = (x / GRILLE * 2 - 1) * R, (y / GRILLE * 2 - 1) * R
                    local tr = util.TraceLine({ start = Vector(o.x + lx, o.y + ly, o.z + 120), endpos = Vector(o.x + lx, o.y + ly, o.z - 220),
                        mask = MASK_SOLID_BRUSHONLY })
                    local z, a = 0, 0
                    if tr.Hit and not tr.StartSolid then
                        z = tr.HitPos.z - o.z
                        if math.abs(z) <= 90 then a = 255 end
                    end
                    pts[y][x] = { pos = Vector(lx, ly, z + c.haut), u = x / GRILLE, v = y / GRILLE, color = Color(255, 255, 255, a), normal = vector_up }
                end
            end
            local tris = {}
            for y = 0, GRILLE - 1 do
                for x = 0, GRILLE - 1 do
                    local p1, p2, p3, p4 = pts[y][x], pts[y][x + 1], pts[y + 1][x + 1], pts[y + 1][x]
                    tris[#tris + 1] = p1 tris[#tris + 1] = p2 tris[#tris + 1] = p3
                    tris[#tris + 1] = p1 tris[#tris + 1] = p3 tris[#tris + 1] = p4
                end
            end
            local im = Mesh()
            im:BuildFromTriangles(tris)
            m[i] = im
        end
        flaques[ent] = { meshes = m, ne = CurTime(), o = o }
    end

    local function Couche(c, im, n, a)
        if a <= 0.005 then return end
        local fr = IMAGES[n]
        DEC.x, DEC.y = fr[1] * 0.25, fr[2] * 0.5
        TT:Identity() TT:Translate(DEC) TT:Scale(ECH_TEX)
        c.mat:SetMatrix("$basetexturetransform", TT)
        c.mat:SetFloat("$alpha", a)
        render.SetMaterial(c.mat)
        im:Draw()
    end

    local DIST2 = 4500 * 4500
    hook.Add("PostDrawTranslucentRenderables", "ArkErm_D101Flaques", function(_, ciel)
        if ciel or next(flaques) == nil then return end
        local t = CurTime()
        local oeil = EyePos()
        for ent, f in pairs(flaques) do
            if not IsValid(ent) then
                for _, im in pairs(f.meshes) do im:Destroy() end
                flaques[ent] = nil
            elseif f.o:DistToSqr(oeil) < DIST2 and not ent:IsDormant() then
                local age = t - f.ne
                local croit = 0.1 + 0.9 * math.min(1, age / 0.25) ^ 0.3
                local alpha = 1
                if age > VIE * 0.9 then alpha = math.max(0, 1 - (age - VIE * 0.9) / (VIE * 0.1)) end
                if f.fin then alpha = math.min(alpha, math.max(0, 1 - (t - f.fin))) end
                if alpha > 0 then
                    local k = math.Clamp(age / VIE, 0, 0.9999) * #IMAGES
                    local n = math.floor(k) + 1
                    local w = k - (n - 1)
                    MAT:Identity() MAT:Translate(f.o) ECH.x, ECH.y = croit, croit MAT:Scale(ECH)
                    cam.PushModelMatrix(MAT)
                    for i, c in ipairs(COUCHES) do
                        Couche(c, f.meshes[i], n, alpha * (n < #IMAGES and (1 - w) or 1))
                        if n < #IMAGES then Couche(c, f.meshes[i], n + 1, alpha * w) end
                    end
                    cam.PopModelMatrix()
                end
            end
        end
    end)

    function ENT:Eteindre()
        if self.Eteinte then return end
        self.Eteinte = true
        for _, p in pairs(self.Fx or {}) do if p:IsValid() then p:StopEmission() end end
        if flaques[self] and not flaques[self].fin then flaques[self].fin = CurTime() end
    end

    function ENT:Think()
        if self:GetFin() then self:Eteindre() return end
        if self.Fx then return end
        local FX = ARK_ERMITE and ARK_ERMITE.D101NJ1_FX
        if not FX then return end
        local pos = self:GetPos()
        self.Fx = { Systeme(FX.zone_feu, pos) }
        Construire(self)
    end

    function ENT:OnRemove()
        if self:GetFin() then self:Eteindre() return end
        self.Eteinte = true
        for _, p in pairs(self.Fx or {}) do if p:IsValid() then p:StopEmissionAndDestroyImmediately() end end
    end

    local GESTE_BRULE = GESTURE_SLOT_CUSTOM
    local SEQS_BRULE = { "arkaia_m_beaten_burn_type01" }
    local VAPEUR = "arkaia_ermite_d101nj1_vapeur_corps"
    local OS_VAPEUR = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm" }
    local FONDU_ENTREE, FONDU_SORTIE, DIST_VAPEUR2 = 0.15, 0.3, 1200 * 1200
    local gestes = {}
    local function Vapeurs(e, g)
        for _, v in ipairs(g.vap) do if v[1]:IsValid() then v[1]:StopEmission() end end
        g.vap = {}
        if e == LocalPlayer() and not e:ShouldDrawLocalPlayer() then return end
        -- corps a la premiere personne : la vapeur de la tete naitrait dans l'oeil
        local soiPP = e == LocalPlayer() and ARK_CORPS_PP and ARK_CORPS_PP.Actif()
        for _, nom in ipairs(OS_VAPEUR) do
            local b = not (soiPP and nom == "ValveBiped.Bip01_Head1") and e:LookupBone(nom)
            local p = b and CreateParticleSystemNoEntity(VAPEUR, e:GetBonePosition(b) or e:WorldSpaceCenter(), angle_zero)
            if p and p:IsValid() then g.vap[#g.vap + 1] = { p, b } end
        end
    end
    local function GesteDebut(e)
        local g = gestes[e]
        if g then
            if g.sortie then g.sortie = nil Vapeurs(e, g) end
            return
        end
        local sid
        for _, s in ipairs(SEQS_BRULE) do
            local id = e:LookupSequence(s)
            if id and id >= 0 then sid = id break end
        end
        g = { t0 = -1, w = 0, vap = {} }
        if sid then g.sid, g.duree = sid, math.max(e:SequenceDuration(sid), 0.3) end
        Vapeurs(e, g)
        gestes[e] = g
    end
    local function GesteFin(e)
        local g = gestes[e]
        if g and not g.sortie then g.sortie = CurTime() for _, v in ipairs(g.vap) do if v[1]:IsValid() then v[1]:StopEmission() end end end
    end
    hook.Add("Think", "ArkErm_D101BruleGeste", function()
        if next(gestes) == nil then return end
        local t = CurTime()
        local eye = EyePos()
        for e, g in pairs(gestes) do
            if not IsValid(e) or not e:Alive() then
                for _, v in ipairs(g.vap) do if v[1]:IsValid() then v[1]:StopEmission() end end
                if IsValid(e) and g.sid then e:AnimResetGestureSlot(GESTE_BRULE) end
                gestes[e] = nil
            else
                if g.sid then
                    if g.sortie then
                        g.w = math.max(0, 1 - (t - g.sortie) / FONDU_SORTIE)
                    else
                        g.w = math.min(1, g.w + FrameTime() / FONDU_ENTREE)

                        if g.t0 < 0 or t - g.t0 >= g.duree * 0.97 then
                            e:AddVCDSequenceToGestureSlot(GESTE_BRULE, g.sid, 0, false)
                            g.t0 = t
                        end
                    end
                    e:AnimSetGestureWeight(GESTE_BRULE, g.w)
                end

                if not g.sortie and #g.vap > 0 and e:GetPos():DistToSqr(eye) < DIST_VAPEUR2 then
                    for _, v in ipairs(g.vap) do
                        local pos = e:GetBonePosition(v[2])
                        if pos and v[1]:IsValid() then v[1]:SetControlPoint(0, pos) end
                    end
                end
                if g.sortie and t - g.sortie >= FONDU_SORTIE then
                    if g.sid then e:AnimResetGestureSlot(GESTE_BRULE) end
                    gestes[e] = nil
                end
            end
        end
    end)
    ARK_ERMITE._D101Gestes = gestes

    local brules = {}

    local zonesCl = {}

    hook.Add("OnEntityCreated", "ArkErm_D101Zones", function(e) if IsValid(e) and e:GetClass() == "ark_ermite_d101nj1_zone" then zonesCl[e] = true end end)

    hook.Add("EntityRemoved", "ArkErm_D101Zones", function(e) zonesCl[e] = nil end)
    timer.Create("ArkErm_D101Brule", 0.1, 0, function()
        local FX = ARK_ERMITE and ARK_ERMITE.D101NJ1_FX
        if not FX or (next(zonesCl) == nil and next(brules) == nil) then return end
        for e, p in pairs(brules) do
            if not IsValid(e) or e:GetNW2Int(NW_BRULE, 0) <= 0 or e:IsDormant() then
                if p:IsValid() then p:StopEmission() end
                brules[e] = nil
                if IsValid(e) then GesteFin(e) else gestes[e] = nil end
            end
        end
        for z in pairs(zonesCl) do
            if IsValid(z) and not z:IsDormant() then
                for _, e in ipairs(ents.FindInSphere(z:GetPos(), 400)) do
                    if not brules[e] and e:GetNW2Int(NW_BRULE, 0) > 0 and not e:IsDormant() then
                        local p = CreateParticleSystem(e, FX.zone_touche, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
                        if p and p:IsValid() then
                            p:SetControlPoint(1, Vector(1, 0, 0))
                            brules[e] = p
                            if ARK_ERMITE.SuiviCamera then ARK_ERMITE.SuiviCamera(p) end
                            if e:IsPlayer() then GesteDebut(e) end
                        end
                    end
                end
            end
        end
    end)
    return
end

local cvPnj = GetConVar("ark_ermite_pnj")
local VEC_ZERO = Vector(0, 0, 0)

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self.Cfg = self.Cfg or {}
    self.Ne = CurTime()
    self.Dedans = {}

    local sons = self.Cfg.sons or {}
    if #sons > 0 then
        local chemin = ARK_ERMITE.CheminSon(self.Cfg.code or "d101nj1", sons[math.random(#sons)])
        self.Son = CreateSound(self, chemin)
        if self.Son then
            self.Son:SetSoundLevel(80)
            self.Son:Play()
            hook.Run("ArkErm_Son", self, chemin, "boucle")
        end
    end
    self:NextThink(CurTime())
end

local function Valide(e, lanceur)
    if not IsValid(e) or e == lanceur then return false end
    if e:IsPlayer() then return e:Alive() and not e:GetNWBool("Ark_KO", false) end
    cvPnj = cvPnj or GetConVar("ark_ermite_pnj")
    return cvPnj and cvPnj:GetBool() and (e:IsNPC() or e:IsNextBot()) and e:Health() > 0 or false
end

function ENT:Contient(e)
    local cfg = self.Cfg
    local o = self:GetPos()
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local p = e:GetPos()
    if p.z + maxs.z < o.z or p.z + mins.z > o.z + cfg.hauteur then return false end
    local rt = math.max(maxs.x - mins.x, maxs.y - mins.y) * 0.5
    local c = e:WorldSpaceCenter()
    local dx, dy = c.x - o.x, c.y - o.y
    return dx * dx + dy * dy <= (cfg.rayon + rt) ^ 2
end

local function Ralentir(e, oui)
    if ARK_RecalculateFinalSpeed then

        e.Ark_Runtime = e.Ark_Runtime or {}
        e.Ark_Runtime.SpeedLayers = e.Ark_Runtime.SpeedLayers or {}
        e.Ark_Runtime.SpeedLayers[COUCHE] = oui or nil
        ARK_RecalculateFinalSpeed(e)
    elseif e:IsPlayer() then

        if oui and not e.ArkErmD101Vit then
            e.ArkErmD101Vit = { e:GetWalkSpeed(), e:GetRunSpeed() }
            e:SetWalkSpeed(e.ArkErmD101Vit[1] * oui)
            e:SetRunSpeed(e.ArkErmD101Vit[2] * oui)
        elseif not oui and e.ArkErmD101Vit then
            e:SetWalkSpeed(e.ArkErmD101Vit[1])
            e:SetRunSpeed(e.ArkErmD101Vit[2])
            e.ArkErmD101Vit = nil
        end
    end
end

local function Compter(e, n, mult)
    local avant = e:GetNW2Int(NW_BRULE, 0)
    local apres = math.max(0, avant + n)
    e:SetNW2Int(NW_BRULE, apres)
    if avant == 0 and apres > 0 then Ralentir(e, mult) elseif avant > 0 and apres == 0 then Ralentir(e, nil) end
end

function ENT:Entrer(e, t)
    self.Dedans[e] = { prochain = t + self.Cfg.tic }
    Compter(e, 1, self.Cfg.ralenti)
end

function ENT:Sortir(e)
    if not self.Dedans[e] then return end
    self.Dedans[e] = nil
    if IsValid(e) then Compter(e, -1) end
end

function ENT:Degats(e)
    local lanceur = self:GetOwner()
    local dmg = self.Cfg.degats
    local code = self.Cfg.code or "d101nj1"
    if CombatDamage and CombatDamage.Apply then
        CombatDamage:Apply(e, dmg, "jutsu", lanceur, nil, nil, { jutsu_id = self.Cfg.jid or ("ermite_" .. code) })
    else
        local di = DamageInfo()
        di:SetDamage(dmg)
        di:SetAttacker(IsValid(lanceur) and lanceur or self)
        di:SetInflictor(self)
        di:SetDamageType(bit.bor(DMG_GENERIC, DMG_PREVENT_PHYSICS_FORCE))
        di:SetDamagePosition(e:WorldSpaceCenter())
        di:SetDamageForce(VEC_ZERO)
        local v0 = e:GetVelocity()
        e:TakeDamageInfo(di)
        if IsValid(e) and (e:IsPlayer() or e:IsNPC()) then e:SetVelocity(v0 - e:GetVelocity()) end
    end
    hook.Run("ArkErm_Degats", lanceur, e, dmg, code, "zone")
end

function ENT:Terminer()
    if self.Fini then return end
    self.Fini = true
    for e in pairs(self.Dedans) do self:Sortir(e) end
    if self.Son then
        self.Son:FadeOut(self.Cfg.fondu_son or 0.5)
        hook.Run("ArkErm_Son", self, "zone", "arret", self.Cfg.fondu_son or 0.5)
        self.Son = nil
    end
    self:SetFin(true)
    SafeRemoveEntityDelayed(self, self.Cfg.fin or 1)
end

function ENT:OnRemove()
    for e in pairs(self.Dedans) do self:Sortir(e) end
    if self.Son then self.Son:Stop() self.Son = nil end
end

function ENT:Think()
    if self.Fini then return end
    local t = CurTime()
    local lanceur = self:GetOwner()
    if not IsValid(lanceur) or (lanceur:IsPlayer() and not lanceur:Alive()) then self:Terminer() return end
    if t - self.Ne >= self.Cfg.vie then self:Terminer() return end

    local present = {}
    for _, e in ipairs(ents.FindInSphere(self:GetPos(), self.Cfg.rayon + 64)) do
        -- 19/12 : son camp (escouade, lien, joueur interdit) n'est pas ralenti
        if Valide(e, lanceur) and self:Contient(e) and not (ARK_AlliesProteges and ARK_AlliesProteges(lanceur, e)) then present[e] = true end
    end
    for e in pairs(self.Dedans) do if not present[e] then self:Sortir(e) end end
    for e in pairs(present) do if not self.Dedans[e] then self:Entrer(e, t) end end

    for e, info in pairs(self.Dedans) do
        if t >= info.prochain then
            info.prochain = info.prochain + self.Cfg.tic
            if Valide(e, lanceur) then self:Degats(e) end
        end
    end
    self:NextThink(t + 0.1)
    return true
end

