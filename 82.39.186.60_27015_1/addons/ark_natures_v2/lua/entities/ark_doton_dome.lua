-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_doton_dome.lua
-- ark_doton_dome (29/11/2026) : HIDEN DOTON V2 « Prison de terre » : l'ARENE. Prototype local, rien n'est pousse ni publie.
-- Entite invisible (le rendu est fait par ark_doton/cl_hiden_dome.lua) qui porte :
--   * la PAROI SOLIDE du dome ferme : maillage de collision en demi-sphere (rayon H.DOME.R_COL, jupe sous le sol), le meme au serveur et
--     au client (prediction du mouvement), solide seulement apres le choc des 2 moities ; aucun joint dans la collision ;
--   * le deroulement serveur apres le lancement (le cast du lanceur finit tout de suite : il n'est jamais retenu ni bloque) : choc,
--     joueurs a cheval sur la paroi ramenes du cote le plus proche, grondement, EXPLOSION (degats a tous les joueurs dedans sauf le
--     lanceur, petit soulevement), puis retrait.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Doton : dome (arene)"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local function DOME() return ARK_DOTON and ARK_DOTON.HIDEN and ARK_DOTON.HIDEN.DOME end

-- Arkaia : la paroi n'enferme que ceux que la technique peut prendre (ARK_DOTON.Enfermable, rempli par le raccord : cibles valides et
-- allies du lanceur, sans immunite aux controles). Les autres (mode staff, immunises, autre monde...) la traversent : le serveur les
-- marque (NW2, ArkDotonDomeLibre = ce dome), le client lit la meme marque, la prediction du mouvement reste juste.
-- Accroche au premier dome cree (ENT:Initialize), jamais au chargement : en mode 0 (kit absent), aucun crochet ShouldCollide.
-- Arkaia 14/12 (joueurs plantes en masse a l'evenement du pays neutre, 12/12 et 14/12) : ShouldCollide doit rendre la meme reponse
-- pour une paire tant que CollisionRulesChanged n'a pas ete appele (wiki GMod), sinon la physique plante. Le crochet lisait la marque
-- NW2, qui change chez le client des qu'elle arrive du reseau (immunite aux controles gagnee dans le dome, mort, mode staff), sans
-- aucun CollisionRulesChanged cote client. Il lit maintenant la liste du dome (ArkLibres), changee seulement dans MarquerLibres
-- (serveur) et dans le Think du client, chaque fois suivie de CollisionRulesChanged (meme regle que ark_nt_collision).
local function AccrocherLibres()
    if ARK_DOTON_DOME_ACCROCHE then return end
    ARK_DOTON_DOME_ACCROCHE = true
    hook.Add("ShouldCollide", "ArkDotonDomeLibre", function(a, b)
        local dome, p
        if a:GetClass() == "ark_doton_dome" then dome, p = a, b
        elseif b:GetClass() == "ark_doton_dome" then dome, p = b, a
        else return end
        local l = dome.ArkLibres
        if l and l[p] then return false end
    end)
end

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Solide")
    -- 18/12 : heure de pose et duree du dome ferme, pour l'image d'un joueur arrive apres la pose (voir ENT:Think client)
    self:NetworkVar("Float", 0, "Debut")
    self:NetworkVar("Float", 1, "Duree")
end

function ENT:ConstruireCollision()
    local D = DOME()
    if not D then return false end
    if D.Appliquer then D.Appliquer() end      -- taille (ark_doton_hiden_rayon, repliquee) : meme paroi au serveur et au client
    local verts = {}
    -- Arkaia 07/12 (optimisation) : paroi 24 x 8 (408 triangles) au lieu de 32 x 10 (672). PhysicsFromMesh 13-16 ms -> 7,5-9 ms par
    -- dome au serveur, 14 -> 8,5 ms au client (banc natures, 3 lanceurs). Au milieu d'une facette la paroi passe ~19 u sous la
    -- sphere de collision au lieu de ~11 u (rayon 1 405) : on s'arrete jusqu'a ~8 u plus tot a l'interieur, coque visible inchangee.
    for i, p in ipairs(D.MailleCollision(24, 8)) do verts[i] = { pos = Vector(p[1], p[2], p[3]) } end
    self:PhysicsFromMesh(verts)
    self:EnableCustomCollisions(true)
    self:SetMoveType(MOVETYPE_NONE)
    local ph = self:GetPhysicsObject()
    if IsValid(ph) then ph:EnableMotion(false) end
    local R = D.R_COL + 10
    self:SetCollisionBounds(Vector(-R, -R, -D.JUPE - 10), Vector(R, R, R))
    return true
end

function ENT:Initialize()
    self:DrawShadow(false)
    self.ArkLibres = {}      -- Arkaia 14/12 : joueurs que la paroi laisse passer (voir AccrocherLibres)
    AccrocherLibres()
    self:SetCustomCollisionCheck(true)      -- Arkaia : ShouldCollide (ArkDotonDomeLibre)
    -- Arkaia 07/12 (optimisation) : au client, la paroi (PhysicsFromMesh, ~10 ms de C++) n'est plus construite a l'arrivee de l'entite,
    -- dans l'image deja chargee du lancement (3 domes lances ensemble : 30 ms dans la meme image) ; elle l'est 0,15 s apres, un dome
    -- par image (ENT:Think). Elle ne sert qu'une fois le dome solide (SOLID_NONE jusque-la : ni trace ni mouvement ne la voient, ferme
    -- a 2,1 s), et le passage au solide la construit toujours si elle manque : meme paroi, prete avant d'etre utile. Serveur inchange.
    if SERVER then self:ConstruireCollision() else self.ArkColA = CurTime() + 0.15 end
    self:SetSolid(SOLID_NONE)            -- pas encore ferme
    if CLIENT then
        local D = DOME()
        local R = (D and D.R or 1500) + 200
        self:SetRenderBounds(Vector(-R, -R, -200), Vector(R, R, R))
    end
end

function ENT:Draw() end

if CLIENT then
    -- prediction : la paroi devient solide chez le client en meme temps qu'au serveur
    function ENT:Think()
        local s = self:GetSolide()
        -- paroi construite 0,15 s apres l'arrivee, un seul dome par image (voir ENT:Initialize)
        if not self.ArkColTentee and CurTime() >= (self.ArkColA or 0) and ARK_DOTON_DOME_COL_IMG ~= FrameNumber() then
            self.ArkColTentee = true
            ARK_DOTON_DOME_COL_IMG = FrameNumber()
            if not IsValid(self:GetPhysicsObject()) then self:ConstruireCollision() end
        end
        -- 18/12 : l'image du dome n'existe que chez qui a recu l'effet au lancer (hors PVS, ou effet ecarte de loin : rien) ; la
        -- paroi, elle, est solide pour tous : mur invisible pour un joueur arrive apres la pose. Une fois le dome ferme, s'il n'a pas
        -- d'image ici, on la cree dans son etat du moment (heure de pose du serveur), sans les effets de sortie.
        if s and not self.ArkImageVue then
            self.ArkImageVue = true
            local D = DOME()
            if D and D.Creer and D.DOMES and self:GetDebut() > 0 then
                local pos, deja = self:GetPos(), false
                for _, m in ipairs(D.DOMES) do
                    if not m.eclate and m.s and (m.s - pos):Length2D() < 200 then deja = true break end
                end
                if not deja then D.Creer(pos, self:GetAngles().y, self:GetDuree(), self:GetDebut()) end
            end
        end
        if s ~= self._solide then
            self._solide = s
            if s then
                self.ArkColTentee = true
                if not IsValid(self:GetPhysicsObject()) then self:ConstruireCollision() end
                self:SetSolid(SOLID_VPHYSICS)
            else
                self:SetSolid(SOLID_NONE)
            end
        end
        -- Arkaia 14/12 : la marque NW2 du serveur n'est relue qu'ici ; la liste lue par ShouldCollide change ici, puis
        -- CollisionRulesChanged (jamais un changement de reponse sans lui : plantage de la physique du client)
        local l, change = self.ArkLibres, false
        if not l then l = {} self.ArkLibres = l end
        for _, p in player.Iterator() do
            local libre = p:GetNW2Entity("ArkDotonDomeLibre") == self or nil
            if l[p] ~= libre then l[p] = libre change = true end
        end
        for p in pairs(l) do if not IsValid(p) then l[p] = nil end end
        if change then self:CollisionRulesChanged() end
        self:SetNextClientThink(CurTime() + 0.05)
        return true
    end
    return
end

-- ── serveur ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
-- o : { c = contexte du cast (pour Toucher / journal), lanceur, duree, degats, degats_dehors, souffle, sons = { { t, fn } ... } }
function ENT:Demarrer(o)
    self.o = o
    self.t0 = CurTime()
    self:SetDebut(self.t0)
    self:SetDuree(o.duree or 0)
    self.te = DOME().T.ferme + o.duree
    self.evts = o.sons or {}
    table.sort(self.evts, function(a, b) return a[1] < b[1] end)
    self:NextThink(CurTime())
end

-- Arkaia : marque ceux que la paroi laisse passer (voir ShouldCollide plus haut) ; relu toutes les 0,5 s tant que le dome est ferme
function ENT:MarquerLibres()
    local E = ARK_DOTON
    if not (E and E.Enfermable) then return end
    local lanceur = self.o and self.o.lanceur
    -- Arkaia 14/12 : la liste du dome (lue par ShouldCollide) change ici, puis CollisionRulesChanged ; la marque NW2 la porte au client
    local l, change = self.ArkLibres, false
    if not l then l = {} self.ArkLibres = l end
    for _, p in ipairs(player.GetAll()) do
        local libre = not E.Enfermable(lanceur, p)
        local marque = p:GetNW2Entity("ArkDotonDomeLibre") == self
        if libre ~= marque then
            p:SetNW2Entity("ArkDotonDomeLibre", libre and self or NULL)
        end
        libre = libre or nil
        if l[p] ~= libre then l[p] = libre change = true end
    end
    for p in pairs(l) do if not IsValid(p) then l[p] = nil end end
    if change then self:CollisionRulesChanged() end
end

-- retire : appele par OnRemove (entite en cours de retrait : liste et regles de collision laissees telles quelles)
function ENT:Liberer(retire)
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Entity("ArkDotonDomeLibre") == self then p:SetNW2Entity("ArkDotonDomeLibre", NULL) end
    end
    if retire or not (self.ArkLibres and next(self.ArkLibres)) then return end
    for p in pairs(self.ArkLibres) do self.ArkLibres[p] = nil end
    self:CollisionRulesChanged()
end

function ENT:OnRemove() self:Liberer(true) end

function ENT:Fermer()
    local D = DOME()
    local C = self:GetPos()
    self:MarquerLibres()      -- Arkaia
    self.t_libres = CurTime() + 0.5
    -- joueurs a cheval sur la paroi : ramenes du cote le plus proche (jamais coinces dans la roche)
    -- Arkaia : sauf ceux qui la traversent (rien ne les coince)
    for _, p in ipairs(player.GetAll()) do
        if p:Alive() and p:GetNW2Entity("ArkDotonDomeLibre") ~= self then
            local q = p:GetPos()
            local d = Vector(q.x - C.x, q.y - C.y, 0)
            local r = d:Length()
            local h = q.z - C.z
            if h < D.R_COL and math.abs(r - D.R_COL) < 48 and r > 1 then
                local cible = (r < D.R_COL) and (D.R_COL - 64) or (D.R_COL + 64)
                local np = C + d * (cible / r)
                p:SetPos(Vector(np.x, np.y, q.z + 2))
                p:SetVelocity(-p:GetVelocity())
                hook.Run("ArkErm_Debug", string.format("dome : %s ramene de %.0f a %.0f u du centre", p:Nick(), r, cible))
            end
        end
    end
    self:SetSolid(SOLID_VPHYSICS)
    self:SetSolide(true)
end

-- dans le dome ferme : distance horizontale < paroi, et au-dessous de la voute
function ENT:Dedans(e)
    local D = DOME()
    local C = self:GetPos()
    local q = e:GetPos()
    local r = Vector(q.x - C.x, q.y - C.y, 0):Length()
    local h = q.z - C.z
    return h > -60 and r * r + math.max(h, 0) ^ 2 < D.R_COL * D.R_COL
end

function ENT:Exploser()
    local o = self.o
    local c = o.c
    local C = self:GetPos()
    self:SetSolide(false)
    self:SetSolid(SOLID_NONE)
    self:Liberer()      -- Arkaia
    local touches = 0
    if c then
        -- tous les joueurs DANS le dome (lanceur exclu par Cibles) : degats lourds, petit soulevement, chute ; dehors pres du dome : 40 %
        for _, e in ipairs(c:Cibles(C + Vector(0, 0, 60), o.souffle)) do
            local dedans = self:Dedans(e)
            local ok = c:Toucher(e, { degats = dedans and o.degats or o.degats_dehors, cle = "hiden_dome_explo", recul = dedans and 120 or 180,
                                      haut = dedans and 260 or 170, recul_entier = true, depuis = C })
            if ok then
                touches = touches + 1
                e.ArkDotonHidenChute = CurTime() + 3
                timer.Simple(0.4, function()
                    if IsValid(e) and e:Alive() and ARK_DOTON and ARK_DOTON.Reaction then ARK_DOTON.Reaction(c, e, "chute") end
                end)
                hook.Run("ArkErm_Debug", string.format("dome : explosion touche %s (%s, %d)", e:IsPlayer() and e:Nick() or e:GetClass(),
                    dedans and "dedans" or "dehors", dedans and o.degats or o.degats_dehors))
            end
        end
    end
    hook.Run("ArkErm_Debug", "dome : explosion, " .. touches .. " cible(s) touchee(s)")
    SafeRemoveEntityDelayed(self, 0.1)
end

function ENT:Think()
    if not self.o then self:NextThink(CurTime() + 0.1) return true end
    local t = CurTime() - self.t0
    while self.evts[1] and self.evts[1][1] <= t do
        local ev = table.remove(self.evts, 1)
        local ok, err = pcall(ev[2], self)
        if not ok then ErrorNoHalt("[ArkDoton dome] " .. tostring(err) .. "\n") end
    end
    if not self.ferme and t >= DOME().T.ferme then
        self.ferme = true
        self:Fermer()
    elseif self.ferme and not self.explose and CurTime() >= (self.t_libres or 0) then
        self.t_libres = CurTime() + 0.5      -- Arkaia : mode staff, immunite, mort... changent pendant le dome
        self:MarquerLibres()
    end
    if not self.explose and t >= self.te then
        self.explose = true
        self:Exploser()
    end
    if t > self.te + 5 then self:Remove() end
    self:NextThink(CurTime())
    return true
end

