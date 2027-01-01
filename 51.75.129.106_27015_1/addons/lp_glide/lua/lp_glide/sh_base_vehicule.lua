-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/sh_base_vehicule.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : code commun des bases de véhicules lp_glide
    Utilisé par :
      - lp_gl_base       (voitures, utilitaires : base Glide « base_glide_car »)
      - lp_gl_base_moto  (motos : base Glide « base_glide_motorcycle »)
    Ce fichier renvoie une fonction qui remplit la table ENT de la base
    appelante ; BaseClass est la classe Glide dont elle hérite.
    Documentation des champs ENT.LP* : voir lua/entities/lp_gl_base.lua
---------------------------------------------------------------------------]]
return function(ENT, BaseClass)
    local MODEL_TO_GLIDE = Angle(0, -90, 0)

    -- Matériau invisible utilisé pour masquer une partie d'un modèle
    local INVISIBLE = "lp_glide_invisible"
    if CLIENT then
        CreateMaterial(INVISIBLE, "UnlitGeneric", {
            ["$basetexture"] = "color/white",
            ["$alpha"] = "0",
            ["$translucent"] = "1",
        })
    end

    -- Physique du modèle tournée dans le repère Glide (mise en cache par modèle)
    local convexCache = {}

    local function RotatedConvexes(ent)
        local mdl = ent:GetModel()
        if convexCache[mdl] ~= nil then return convexCache[mdl] or nil end

        ent:PhysicsInit(SOLID_VPHYSICS)
        local phys = ent:GetPhysicsObject()
        if not IsValid(phys) then
            convexCache[mdl] = false
            return nil
        end

        local out, mins, maxs = {}, Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
        for _, convex in ipairs(phys:GetMeshConvexes() or {}) do
            local pts = {}
            for _, v in ipairs(convex) do
                local p = v.pos
                local q = Vector(p.y, -p.x, p.z)
                pts[#pts + 1] = q
                mins.x, mins.y, mins.z = math.min(mins.x, q.x), math.min(mins.y, q.y), math.min(mins.z, q.z)
                maxs.x, maxs.y, maxs.z = math.max(maxs.x, q.x), math.max(maxs.y, q.y), math.max(maxs.z, q.z)
            end
            if #pts >= 4 then out[#out + 1] = pts end
        end

        if #out == 0 then
            convexCache[mdl] = false
            return nil
        end

        convexCache[mdl] = { convexes = out, mins = mins, maxs = maxs }
        return convexCache[mdl]
    end

    -- v197 (17/11) : TROTTOIRS. Les roues de Glide montent une marche toute seules (rayon tracé vers le bas),
    -- mais la caisse physique est celle du modèle : son bas de pare-chocs, souvent à quelques unités du sol,
    -- tapait le bord du trottoir comme un mur. On relève le dessous de la caisse physique à GardeCaisse u
    -- au-dessus du sol (sol = centre des roues − rayon) : les points plus bas sont remontés à ce plancher.
    -- Le modèle visible ne change pas ; seul le dessous de la caisse invisible est aplati. Partagé client /
    -- serveur (même forme des deux côtés). 0 = désactivé ; ENT.LPGardeCaisse pour un véhicule précis.
    LPGlide = LPGlide or {}
    LPGlide.GardeCaisse = LPGlide.GardeCaisse or 13
    local function ReleverPlancher(ent, data)
        local garde = ent.LPGardeCaisse or LPGlide.GardeCaisse or 0
        local roues = ent.LPWheels
        if garde <= 0 or not roues or #roues < 3 then return data end
        local zs = 0
        for _, w in ipairs(roues) do zs = zs + w.pos[3] end
        local plancher = zs / #roues - (ent.LPWheelRadius or 15) + garde
        if plancher <= data.mins.z + 0.5 then return data end            -- caisse déjà assez haute
        local out, mins, maxs = {}, Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
        for _, convex in ipairs(data.convexes) do
            local pts, haut = {}, -1e9
            for _, p in ipairs(convex) do
                local q = Vector(p.x, p.y, math.max(p.z, plancher))
                pts[#pts + 1] = q
                haut = math.max(haut, q.z)
            end
            if haut - plancher >= 1 then                                  -- morceau entièrement sous le plancher : retiré
                out[#out + 1] = pts
                for _, q in ipairs(pts) do
                    mins.x, mins.y, mins.z = math.min(mins.x, q.x), math.min(mins.y, q.y), math.min(mins.z, q.z)
                    maxs.x, maxs.y, maxs.z = math.max(maxs.x, q.x), math.max(maxs.y, q.y), math.max(maxs.z, q.z)
                end
            end
        end
        if #out == 0 then return data end
        return { convexes = out, mins = mins, maxs = maxs, plancher = plancher }
    end
    LPGlide.ReleverPlancher = ReleverPlancher

    -- Remplace la physique de l'entité par celle du modèle tournée.
    -- Renvoie true si tout s'est bien passé.
    function ENT:LPInitRotatedPhysics()
        -- Motos : caisse physique taillée sur le gabarit de la moto
        -- (ENT.LPPhysConvex = liste de points, repère Glide) : corps au-dessus
        -- des roues prolongé vers le bas par une quille étroite entre les roues,
        -- pour que le centre de gravité bas (ENT.LPMassCenter, comme sur les
        -- motos d'origine de Glide) reste À L'INTÉRIEUR de la forme physique.
        -- (Un centre de gravité hors de la forme faisait rebondir la moto au
        -- moindre contact : chocs violents, dégâts, moteur en feu.)
        local pts = self.LPPhysConvex
        if pts then
            local mn, mx = Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
            for _, p in ipairs(pts) do
                mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
                mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
            end
            self:PhysicsDestroy()
            -- v216 : voitures (3 roues et plus) : centre de gravité de la fiche de conduite (bas : pas de retournement) ;
            -- motos et véhicules sans fiche : ENT.LPMassCenter comme avant
            local centre = self.LPMassCenter
            if SERVER and self.LPCentreGravite and #(self.LPWheels or {}) >= 3 then centre = self:LPCentreGravite(mn, mx) or centre end
            self:PhysicsInitConvex(pts, "default", centre)
            self:SetCollisionBounds(mn, mx)
            self:SetSolid(SOLID_VPHYSICS)
            self:SetMoveType(MOVETYPE_VPHYSICS)
            self:EnableCustomCollisions(true)
            return IsValid(self:GetPhysicsObject())
        end

        local brut = RotatedConvexes(self)
        local data = brut and ReleverPlancher(self, brut)              -- v197 : trottoirs
        self:PhysicsDestroy()

        if data then
            -- Centre de gravité placé par la tenue de route (lp_glide/sv_conduite.lua) : hauteur et
            -- répartition avant / arrière ; sinon le moteur le calcule d'après le volume de la caisse.
            -- v197 : calculé sur la caisse d'origine (réglages de conduite inchangés), puis gardé au-dessus du plancher.
            local centre = SERVER and self.LPCentreGravite and self:LPCentreGravite(brut.mins, brut.maxs)
            -- v216 : le centre de gravité n'est plus remonté au-dessus du plancher relevé (règle de la v197). Il reste à la
            -- hauteur de la fiche, sous la caisse comme sur les véhicules d'origine de Glide : remonté, il mettait le seuil
            -- de basculement sous l'adhérence des pneus et les véhicules étroits ou hauts se couchaient en virage.
            if centre then
                self:PhysicsInitMultiConvex(data.convexes, "default", centre)
            else
                self:PhysicsInitMultiConvex(data.convexes)
            end
            self:SetCollisionBounds(data.mins, data.maxs)
        else
            -- Secours : boîte englobante du modèle, tournée
            local mn, mx = self:OBBMins(), self:OBBMaxs()
            local a, b = Vector(mn.y, -mx.x, mn.z), Vector(mx.y, -mn.x, mx.z)
            self:PhysicsInitBox(a, b)
            self:SetCollisionBounds(a, b)
        end

        self:SetSolid(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:EnableCustomCollisions(true)

        return IsValid(self:GetPhysicsObject())
    end

    -- Tirs et traces : avec les collisions personnalisées, le moteur demande ici
    -- si une trace touche le véhicule. Sans cette fonction, il testait la forme
    -- d'origine du modèle (non tournée) : les balles traversaient la carrosserie.
    -- On teste la boîte du véhicule dans le bon sens (approximation simple).
    local IntersectRayWithOBB = util.IntersectRayWithOBB

    function ENT:TestCollision(startpos, delta, isbox, extents)
        local mins, maxs = self:OBBMins(), self:OBBMaxs()
        if isbox and extents then
            mins, maxs = mins - extents, maxs + extents
        end
        local pos, normal, fraction = IntersectRayWithOBB(startpos, delta, self:GetPos(), self:GetAngles(), mins, maxs)
        if pos then
            return { HitPos = pos, Normal = normal, Fraction = fraction }
        end
    end

    if SERVER then
        function ENT:InitializePhysics()
            self:LPInitRotatedPhysics()
        end

        -- Rapports de boîte propres au véhicule (ENT.LPGears = { [-1] = …, [0] = 0, [1] = … })
        -- Copie limitée aux clés numériques : quand une variante et son modèle
        -- définissent tous deux ENT.LPGears, l'héritage des entités (table.Inherit)
        -- ajoute une clé « BaseClass » dans la table, que Glide prenait pour un rapport.
        function ENT:GetGears()
            if not self.LPGears then return BaseClass.GetGears(self) end
            local rapports = {}
            for k, v in pairs(self.LPGears) do
                if isnumber(k) and isnumber(v) then rapports[k] = v end
            end
            return rapports
        end

        -- Échelle : démarrage refusé tant qu'elle n'est pas rangée ; sortie de la nacelle en hauteur
        function ENT:TurnOn()
            if self.LPEchelle and LPEchelle and LPEchelle.RefuserDemarrage and LPEchelle.RefuserDemarrage(self) then return end
            BaseClass.TurnOn(self)
        end

        function ENT:GetSeatExitPos(index)
            local p = self.LPEchelle and LPEchelle and LPEchelle.SortieSiege and LPEchelle.SortieSiege(self, index)
            return p or BaseClass.GetSeatExitPos(self, index)
        end

        function ENT:GetSpawnColor()
            return self.LPColor or Color(255, 255, 255)
        end

        function ENT:OnPostInitialize()
            BaseClass.OnPostInitialize(self)

            -- Motos : inertie imposée (ENT.LPInertie, repère Glide : roulis, tangage, lacet),
            -- appliquée après le SetMass de Glide. Valeurs mesurées sur une moto Glide de
            -- référence (Yamaha Xmax, 300 kg) : une caisse fine seule a trop peu
            -- d'inertie en roulis et la moto oscille.
            local phys = self:GetPhysicsObject()
            if self.LPInertie and IsValid(phys) then phys:SetInertia(self.LPInertie) end
            -- ENT.LPInertieFacteur (roulis, tangage, lacet) : multiplie l'inertie calculée par
            -- le moteur. Ex. bus : lacet réduit, sinon la longue caisse refuse de tourner.
            if self.LPInertieFacteur and IsValid(phys) then
                local i, f = phys:GetInertia(), self.LPInertieFacteur
                phys:SetInertia(Vector(i.x * f.x, i.y * f.y, i.z * f.z))
            end

            -- Photon reconnaît les véhicules par leur modèle (« No .VehicleName present,
            -- assuming … ») et leur applique la peinture d'un de SES véhicules ayant
            -- le même modèle. Une VehicleTable vide l'en empêche (comme pour les sièges).
            self.VehicleTable = {}
            if self.SetPhotonNet_HasPhoton then self:SetPhotonNet_HasPhoton(false) end
            -- Photon traite certaines entités hors véhicules Source : on les écarte d'office
            -- (Photon.RunQuarantined ignore silencieusement une entité « en quarantaine »).
            self.PhotonQuarantined = true

            self:LPAppliquerApparence()
            if self.LPDir and LPDir and LPDir.Initialiser then LPDir.Initialiser(self) end
            if self.LPFlu and LPFlu and LPFlu.Initialiser then LPFlu.Initialiser(self) end -- v210 : flèche lumineuse de toit
            -- filet de sécurité : si un addon a changé la peinture juste après l'apparition
            timer.Simple(0.5, function() if IsValid(self) then self:LPAppliquerApparence() end end)
            timer.Simple(2, function() if IsValid(self) then self:LPAppliquerApparence() end end)
            if self.LPMaterial then self:SetMaterial(self.LPMaterial) end

            -- Livrée Photon « intelligente » : remplace le matériau de carrosserie
            -- (…/skin, …/skin0 ou …/carpaint), comme le faisait Photon.
            if self.LPSmartSkin then
                for i, mat in ipairs(self:GetMaterials() or {}) do
                    if string.EndsWith(mat, "/skin") or string.EndsWith(mat, "/skin0") or string.EndsWith(mat, "/carpaint") then
                        self:SetSkin(0)
                        self:SetSubMaterial(i - 1, self.LPSmartSkin)
                        break
                    end
                end
            end

            local caches = self.LPHiddenMaterials
            if caches and #caches > 0 then
                for i, mat in ipairs(self:GetMaterials() or {}) do
                    for _, motif in ipairs(caches) do
                        if string.find(string.lower(mat), string.lower(motif), 1, true) then
                            self:SetSubMaterial(i - 1, "!" .. INVISIBLE)
                            break
                        end
                    end
                end
            end
        end

        -- Peinture et groupes de pièces d'origine du véhicule
        function ENT:LPAppliquerApparence()
            if self.LPSkin and not self.LPSmartSkin then self:SetSkin(self.LPSkin) end
            -- livrée Photon posée par matériau (EMV.SubMaterials : ex. motos W4nou)
            for idx, mat in pairs(self.LPSubMaterials or {}) do
                if isnumber(idx) and isstring(mat) then self:SetSubMaterial(idx, mat) end
            end
            for id, val in pairs(self.LPBodygroups or {}) do
                if isnumber(id) and isnumber(val) then self:SetBodygroup(id, val) end -- (ignore « BaseClass »)
            end
        end

        function ENT:CreateFeatures()
            -- Réglages moteur / suspension / adhérence (avant les roues)
            -- ENT.LPEngine (modèle) puis ENT.LPEngineVariante (variante : ex. motos plus puissantes)
            for _, reglages in ipairs({ self.LPEngine or {}, self.LPEngineVariante or {} }) do
                for key, val in pairs(reglages) do
                    if key ~= "BaseClass" then -- clé ajoutée par l'héritage des entités
                        local setter = self["Set" .. key]
                        if isfunction(setter) then
                            setter(self, val)
                        else
                            ErrorNoHalt("[LP Glide] Réglage inconnu « " .. key .. " » sur " .. self:GetClass() .. "\n")
                        end
                    end
                end
            end

            -- Puissance par catégorie (véhicules de police : LPGlide.PUISSANCE, lp_glide_init.lua) ; pas les motos
            -- v193 : puissance calibrée par véhicule (lp_glide/sh_performances.lua) ; sinon ancien multiplicateur par catégorie
            local calibre = #(self.LPWheels or {}) >= 3 and LPGlide and LPGlide.AppliquerPerformances and LPGlide.AppliquerPerformances(self)
            local puissance = not calibre and LPGlide and LPGlide.PUISSANCE and LPGlide.PUISSANCE[self.GlideCategory or ""]
            if puissance and #(self.LPWheels or {}) >= 3 then
                if puissance.couple then
                    self:SetMinRPMTorque(self:GetMinRPMTorque() * puissance.couple)
                    self:SetMaxRPMTorque(self:GetMaxRPMTorque() * puissance.couple)
                end
                if puissance.rapport then
                    self:SetDifferentialRatio(self:GetDifferentialRatio() * puissance.rapport)
                end
            end

            for _, s in ipairs(self.LPSeats or {}) do
                local seat = self:CreateSeat(s.pos, s.ang or Angle(0, 270, 0), s.exit or Vector(0, 80, 0), true)
                -- Photon 1 traite tout « véhicule » Source (nos sièges en sont) :
                -- on lui indique que ces sièges ne sont pas des véhicules Photon.
                if IsValid(seat) then
                    seat.LPGlideSeat = true
                    -- Photon reconnaît un véhicule via ent.VehicleTable en priorité :
                    -- une table vide l'empêche de deviner une config (et ses accessoires).
                    seat.VehicleTable = {}
                    timer.Simple(0.5, function()
                        if IsValid(seat) and seat.SetPhotonNet_HasPhoton then
                            seat:SetPhotonNet_HasPhoton(false)
                        end
                    end)
                end
            end

            -- Haut de la suspension : centre de la roue du modèle + la moitié
            -- de la course. Les roues Glide sont invisibles : on voit celles du modèle.
            -- v216 : la conduite (sv_conduite 2.0) pose ici la suspension et le moteur de la fiche, et donne la hauteur du
            -- haut de suspension pour que la roue reste à sa place dans le modèle (course − enfoncement au repos).
            local C = LPGlide and LPGlide.Conduite
            local haut = C and C.AvantRoues and C.AvantRoues(self)
            local demiCourse = Vector(0, 0, haut or self:GetSuspensionLength() * 0.5)
            for _, w in ipairs(self.LPWheels or {}) do
                local wheel = self:CreateWheel(w.pos + demiCourse, {
                    steerMultiplier = w.steer or 0,
                    -- roues directrices = « avant » pour la répartition de puissance
                    -- (sinon les roues d'un essieu central comptent comme avant)
                    isFrontWheel = (w.steer or 0) ~= 0,
                    isBulletProof = self.LPBulletProofWheels == true,
                })
                if IsValid(wheel) then Glide.HideEntity(wheel, true) end
            end

            self:ChangeWheelRadius(self.LPWheelRadius or 15)

            -- Échelle pivotante (EPAN) : poste de commande et places de la nacelle
            if self.LPEchelle and LPEchelle and LPEchelle.CreerSieges then LPEchelle.CreerSieges(self) end
        end

        -- L'épave reprend le modèle du véhicule : on la remet dans le bon sens.
        -- Véhicules de service sans sirène (ENT.LPSansSirene) : la touche sirène
        -- alterne seulement éteint / gyrophares, sans passer par le son.
        function ENT:ChangeSirenState(state)
            if self.LPSansSirene then
                state = math.floor(state)
                if state > 1 then state = 0 elseif state < 0 then state = 1 end
            end
            BaseClass.ChangeSirenState(self, state)
        end

        function ENT:Explode(attacker, inflictor)
            local mdl, ang = self:GetModel(), self:LocalToWorldAngles(MODEL_TO_GLIDE)
            local pos = self:WorldSpaceCenter()
            local crees = {}
            hook.Add("OnEntityCreated", "LP_Glide_Epave", function(e) crees[#crees + 1] = e end)
            -- v212 : explosion non mortelle pour les joueurs à côté (sv_explosions.lua)
            LPGlide.ExplosionEnCours = self
            if LPGlide.NoterExplosion then LPGlide.NoterExplosion(pos) end
            local ok, err = pcall(BaseClass.Explode, self, attacker, inflictor)
            LPGlide.ExplosionEnCours = nil
            hook.Remove("OnEntityCreated", "LP_Glide_Epave")

            local epave
            for _, e in ipairs(crees) do
                if IsValid(e) and e:GetClass() == "glide_gib" and e:GetModel() == mdl then
                    e:SetAngles(ang)
                    epave = e
                end
            end
            if not ok then ErrorNoHalt("[LP Glide] Explode : " .. tostring(err) .. "\n") end
            -- v176 : Glide n'a pas de hook d'explosion. LPGlide_Explosion(véhicule ou épave, position)
            -- sert à lp_incendies (chance que l'épave prenne feu).
            hook.Run("LPGlide_Explosion", IsValid(epave) and epave or self, pos)
        end
    end

    if CLIENT then
        function ENT:Initialize()
            BaseClass.Initialize(self)
            self:EnableCustomCollisions(true) -- traces côté client (impacts, prédiction)
            self.VehicleTable = {} -- Photon ne doit pas « reconnaître » ce véhicule (voir serveur)
            self.PhotonQuarantined = true -- évite l'erreur Photon « errored and has been disabled »
            -- Klaxon civil au lieu du klaxon de police par défaut de Glide (LPGlide.KLAXONS, lp_glide_init.lua)
            local klaxon = LPGlide and LPGlide.Klaxon and LPGlide.Klaxon(self)
            if klaxon then self.HornSound = klaxon end
            -- v216 : son du moteur et du turbo propres au modèle (lp_glide/cl_sons.lua)
            if LPGlide and LPGlide.Sons and LPGlide.Sons.Preparer then LPGlide.Sons.Preparer(self) end

            -- Pas de physique côté client : un objet physique client figé faisait
            -- renvoyer une vitesse nulle à GetVelocity (compteur Glide bloqué à 0).
            -- La boîte de collision tournée est transmise par le serveur.

            -- Zone d'affichage : le modèle tourné dépasse de sa boîte d'origine
            local mn, mx = self:OBBMins(), self:OBBMaxs()
            local r = math.max(mx.x, -mn.x, mx.y, -mn.y) + 40
            if self.LPEchelle then
                -- échelle déployée : elle dépasse largement le camion
                self:SetRenderBounds(Vector(-900, -900, mn.z - 20), Vector(900, 900, 900))
            else
                self:SetRenderBounds(Vector(-r, -r, mn.z - 20), Vector(r, r, mx.z + 60))
            end
            self:LPReglerCamera(mn, mx)
        end

        -- Caméra 3e personne : Glide la place depuis un « pivot » (ENT.CameraCenterOffset, 0 par défaut
        -- = origine du modèle) et trace de ce pivot vers la caméra pour ne pas traverser les murs.
        -- Nos modèles (TDM, etc.) ont leur origine AU SOL : dans un virage relevé, une bosse ou quand la
        -- caisse s'affaisse, le pivot passe sous la surface de la route, la trace part de l'intérieur du
        -- sol et Glide ramène la caméra sur le pivot → vue sous la route. On monte le pivot à mi-hauteur
        -- du véhicule et on retire la même hauteur au décalage : même cadrage, pivot hors du sol.
        function ENT:LPReglerCamera(mn, mx)
            local base = self.CameraCenterOffset
            if base and (base.x ~= 0 or base.y ~= 0 or base.z ~= 0) then return end -- réglé à la main
            local haut = (mx and mn) and (mx.z - mn.z) or 0
            local h
            if haut >= 20 then
                h = math.Clamp(mn.z + haut * 0.5, 15, 60)
            else
                h = math.Clamp((self.LPWheelRadius or 14) * 2, 15, 60)  -- boîte pas encore reçue
            end
            local co = self.CameraOffset or Vector(-230, 0, 50)
            self.CameraCenterOffset = Vector(0, 0, h)
            self.CameraOffset = Vector(co.x, co.y, co.z - h)
            self.LPCameraPivot = h
        end

        function ENT:OnRemove(fullUpdate)
            BaseClass.OnRemove(self, fullUpdate)
            self:LPRemoveVisual()
        end

        -- « Pop and bang » (ENT.LPPopsBangs = intensité, 1 = normal, 2 = agressif) :
        -- au lâcher d'accélérateur à haut régime, une rafale de détonations à
        -- l'échappement, puis quelques crépitements tant que le moteur redescend.
        -- Glide seul ne fait qu'un « pop » en sortie de rupteur. Côté client uniquement
        -- (son + flamme de Glide, aucun échange réseau) ; seulement pour le conducteur
        -- et les véhicules proches (coût négligeable).
        local POPS_DIST2 = 2500 ^ 2
        function ENT:OnUpdateMisc()
            if BaseClass.OnUpdateMisc then BaseClass.OnUpdateMisc(self) end
            local intens = self.LPPopsBangs
            if not intens or self.ExhaustPopSound == "" then return end
            if EyePos():DistToSqr(self:GetPos()) > POPS_DIST2 then return end

            local t = CurTime()
            local gaz = self:GetEngineThrottle()
            local regime = self.rpmFraction or 0
            local avant = self.lpPopGaz or 0
            self.lpPopGaz = gaz

            -- lâcher franc de l'accélérateur, moteur haut dans les tours, véhicule lancé
            if avant > 0.6 and gaz < 0.2 and regime > 0.55 and self:GetVelocity():LengthSqr() > 250 ^ 2
                and t > (self.lpPopPause or 0) then
                local n = math.random(2, 3 + intens * 2)
                local dt = 0
                for i = 1, n do
                    dt = dt + math.Rand(0.05, 0.13)
                    timer.Simple(dt, function()
                        if IsValid(self) and self:GetEngineThrottle() < 0.3 then self:DoExhaustPop() end
                    end)
                end
                self.lpPopFin = t + 0.8 + intens * 0.5 -- crépitements ensuite
                self.lpPopProchain = t + dt + 0.15
                self.lpPopPause = t + 1.2
            end

            -- crépitements pendant la descente du régime, pied levé
            if self.lpPopFin and t < self.lpPopFin and gaz < 0.2 and regime > 0.35 and t > (self.lpPopProchain or 0) then
                if math.random() < 0.45 + intens * 0.15 then self:DoExhaustPop() end
                self.lpPopProchain = t + math.Rand(0.12, 0.3)
            end
        end

        function ENT:LPRemoveVisual()
            if IsValid(self.lpVisual) then self.lpVisual:Remove() end
            for _, p in ipairs(self.lpProps or {}) do
                if IsValid(p.ent) then p.ent:Remove() end
            end
            self.lpVisual, self.lpProps, self.lpWheelMap, self.lpRestRel = nil, nil, nil, nil
        end

        function ENT:LPCreateVisual()
            if IsValid(self.lpVisual) then return self.lpVisual end

            local csm = ClientsideModel(self:GetModel(), RENDERGROUP_OPAQUE)
            if not IsValid(csm) then return end
            csm:SetNoDraw(true)
            csm.lpOwner = self
            csm:AddCallback("BuildBonePositions", function(m)
                local veh = m.lpOwner
                if IsValid(veh) then
                    veh:LPBuildWheelBones(m)
                    if veh.LPEchelle and LPEchelle and LPEchelle.Os then LPEchelle.Os(veh, m) end
                    if LPPortes and LPPortes.Os then LPPortes.Os(veh, m) end -- portes animées (bus…)
                end
            end)
            self.lpVisual = csm
            self.lpNextSync = 0

            -- Animation de repos : un véhicule Source joue la séquence « idle » de son modèle,
            -- alors qu'un modèle client démarre sur la séquence n°0. Sur certains modèles
            -- (EPAN Rytrak), la séquence 0 n'est pas « idle » et des pièces accrochées à
            -- des os sans parent (tableau de bord, marchepieds…) s'y trouvent ailleurs.
            local seq = csm:LookupSequence(self.LPSequence or "idle")
            if seq and seq >= 0 then
                csm:ResetSequence(seq)
                csm:SetCycle(0)
                csm:SetPlaybackRate(0)
            end

            -- Paramètres de pose « hauteur de roue » (ENT.LPPosesHauteur = "milieu" ou 0 à 1) :
            -- sur certains modèles (ex. EPAN Rytrak), des pièces de la cabine sont accrochées à
            -- des os pilotés par ces paramètres. Un véhicule Source les règle selon sa suspension ;
            -- laissés à leur valeur par défaut, ces pièces sortaient de leur place (invisibles).
            if self.LPPosesHauteur then
                for i = 0, csm:GetNumPoseParameters() - 1 do
                    local nom = csm:GetPoseParameterName(i)
                    if string.find(nom, "_height", 1, true) then
                        local mn, mx = csm:GetPoseParameterRange(i)
                        local f = self.LPPosesHauteur == "milieu" and 0.5 or (tonumber(self.LPPosesHauteur) or 0.5)
                        csm:SetPoseParameter(nom, mn + (mx - mn) * f)
                    end
                end
            end

            self.lpProps = {}
            for _, p in ipairs(self.LPProps or {}) do
                local e = ClientsideModel(p.model, RENDERGROUP_OPAQUE)
                if IsValid(e) then
                    e:SetNoDraw(true)
                    if isvector(p.scale) then
                        -- échelle différente par axe (ex. petits blocs noirs des motos)
                        local m = Matrix()
                        m:Scale(p.scale)
                        e:EnableMatrix("RenderMultiply", m)
                    elseif p.scale and p.scale ~= 1 then
                        e:SetModelScale(p.scale, 0)
                    end
                    if p.skin then e:SetSkin(p.skin) end
                    for _, bg in ipairs(p.bodygroups or {}) do e:SetBodygroup(bg[1], bg[2]) end
                    for idx, mat in pairs(p.submaterials or {}) do e:SetSubMaterial(tonumber(idx), mat) end
                    self.lpProps[#self.lpProps + 1] = { ent = e, pos = p.pos, ang = p.ang, suitSkin = p.suitSkin }
                end
            end

            return csm
        end

        -- Associe chaque os de roue du modèle à la roue Glide la plus proche
        function ENT:LPBuildWheelMap(csm)
            local map = {}
            local roues = {}
            for _, c in ipairs(self:GetChildren()) do
                if c:GetClass() == "glide_wheel" then roues[#roues + 1] = c end
            end

            for _, w in ipairs(self.LPWheels or {}) do
                local bone = csm:LookupBone(w.bone)
                local best, bestDist
                for _, r in ipairs(roues) do
                    local lp = r:GetLocalPos()
                    local d = (lp.x - w.pos.x) ^ 2 + (lp.y - w.pos.y) ^ 2
                    if not bestDist or d < bestDist then best, bestDist = r, d end
                end
                if bone and IsValid(best) then
                    local e = { bone = bone, wheel = best, restZ = w.mz or w.pos.z, att = w.att }
                    -- Mode « pose » : la rotation de la roue est faite par l'animation
                    -- du modèle (paramètre vehicle_wheel_xx_spin, comme dans Source) ;
                    -- on ne fait que monter/descendre l'os avec la suspension.
                    if self.LPWheelMode == "pose" and w.att then
                        local id = csm:LookupPoseParameter("vehicle_" .. w.att .. "_spin")
                        if id and id >= 0 then e.spinPose = "vehicle_" .. w.att .. "_spin"
                        else print("[LP Glide] " .. self:GetClass() .. " : pas de paramètre vehicle_" .. w.att .. "_spin dans le modèle, roue en mode os") end
                    end
                    -- Mode « axe » : on fait tourner l'os autour de SON propre axe de
                    -- roue (et non de l'axe Glide), ce qui supprime l'effet « voilé »
                    -- quand l'os du modèle n'est pas parfaitement aligné.
                    if self.LPWheelMode == "axe" then e.spinAxe = true end
                    -- Mode « centre » : comme « os », mais la roue est recentrée sur le vrai
                    -- centre de sa géométrie (os du modèle décalé par rapport à la jante :
                    -- la roue « tournait autour d'un point » en braquant).
                    if self.LPWheelMode == "centre" then e.centreMode = true end
                    map[#map + 1] = e
                end
            end

            if #map == #(self.LPWheels or {}) and #map > 0 then
                self.lpWheelMap = map
            end
        end

        -- Mode « axe » : axe et centre RÉELS de chaque roue, calculés une fois par
        -- modèle à partir de la géométrie (sommets rattachés à l'os de la roue).
        -- Centre = moyenne des sommets ; axe = direction de plus faible étendue
        -- (une roue est un disque : plus fine que large). Corrige les roues
        -- « voilées » quand l'os du modèle est de travers ou décentré.
        local CACHE_AXES, CACHE_MESHES = {}, {}

        -- boite (ENT.LPWheelCentreBoite) : centre = milieu de la boîte englobante dans le plan de la roue
        -- au lieu de la moyenne des sommets (une jante à rayons, un étrier ou un flanc plus détaillé
        -- d'un côté décalent la moyenne : la roue tourne alors autour d'un point excentré et « voile »).
        local function GeometrieRoue(modele, boneId, boite)
            CACHE_AXES[modele] = CACHE_AXES[modele] or {}
            local cleCache = boite and (boneId .. "b") or boneId
            local c = CACHE_AXES[modele][cleCache]
            if c ~= nil then return c or nil, "déjà en échec" end

            local cache = CACHE_MESHES[modele]
            if not cache then
                local meshes, bind = util.GetModelMeshes(modele, 0, 0)
                cache = { meshes = meshes or {}, bind = bind or {} }
                CACHE_MESHES[modele] = cache
            end

            local pts = {}
            for _, mesh in ipairs(cache.meshes) do
                for _, v in ipairs(mesh.verticies or {}) do
                    local best, bw = nil, 0
                    for _, wt in ipairs(v.weights or {}) do
                        if wt.weight > bw then best, bw = wt.bone, wt.weight end
                    end
                    if best == boneId then pts[#pts + 1] = v.pos end
                end
            end
            if #pts < 12 then
                CACHE_AXES[modele][cleCache] = false
                return nil, "aucun sommet rattaché à l'os (" .. #pts .. ")"
            end

            -- dédoublonnage grossier (les sommets sont répétés par triangle)
            local vus, uniques = {}, {}
            for _, p in ipairs(pts) do
                local cle = string.format("%.2f %.2f %.2f", p.x, p.y, p.z)
                if not vus[cle] then vus[cle] = true uniques[#uniques + 1] = p end
            end

            -- Sommets ramenés dans le repère de l'os grâce à la pose de référence
            -- du modèle. Le sens de la matrice n'étant pas garanti, on garde
            -- celui qui place la roue autour de l'os (distance moyenne la plus faible).
            local bp = cache.bind[boneId]
            local mat = bp and bp.matrix
            if not mat then
                CACHE_AXES[modele][cleCache] = false
                return nil, "pose de référence absente"
            end
            local candidats = { mat, mat:GetInverseTR() }
            local meilleurs, meilleurScore
            for _, M in ipairs(candidats) do
                local loc, somme = {}, 0
                for k, p in ipairs(uniques) do
                    local q = M * p
                    loc[k] = q
                    somme = somme + q:Length()
                end
                local score = somme / #uniques
                if not meilleurScore or score < meilleurScore then meilleurs, meilleurScore = loc, score end
            end

            local centre = Vector(0, 0, 0)
            for _, p in ipairs(meilleurs) do centre:Add(p) end
            centre:Div(#meilleurs)

            local xx, yy, zz, xy, xz, yz = 0, 0, 0, 0, 0, 0
            for _, p in ipairs(meilleurs) do
                local d = p - centre
                xx = xx + d.x * d.x  yy = yy + d.y * d.y  zz = zz + d.z * d.z
                xy = xy + d.x * d.y  xz = xz + d.x * d.z  yz = yz + d.y * d.z
            end
            -- plus petite valeur propre de C = plus grande de (trace·I − C) : itération de puissance
            local tr = xx + yy + zz
            local a11, a22, a33 = tr - xx, tr - yy, tr - zz
            local a12, a13, a23 = -xy, -xz, -yz
            local v = Vector(0.3, 1, 0.2)
            for _ = 1, 100 do
                v = Vector(a11 * v.x + a12 * v.y + a13 * v.z,
                           a12 * v.x + a22 * v.y + a23 * v.z,
                           a13 * v.x + a23 * v.y + a33 * v.z)
                local l = v:Length()
                if l < 1e-9 then break end
                v:Div(l)
            end

            if boite then
                -- deux directions du plan de la roue, puis milieu min/max sur chacune
                local u = v:Cross(math.abs(v.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0))
                u:Normalize()
                local w = v:Cross(u)
                local umin, umax, wmin, wmax = math.huge, -math.huge, math.huge, -math.huge
                for _, p in ipairs(meilleurs) do
                    local d = p - centre
                    local du, dw = d:Dot(u), d:Dot(w)
                    if du < umin then umin = du end
                    if du > umax then umax = du end
                    if dw < wmin then wmin = dw end
                    if dw > wmax then wmax = dw end
                end
                local corr = u * ((umin + umax) / 2) + w * ((wmin + wmax) / 2)
                print(string.format("[LP Glide]   centre recalé sur la boîte : %.2f u (moyenne des sommets excentrée)", corr:Length()))
                centre = centre + corr
            end

            c = { centre = centre, axe = v }
            CACHE_AXES[modele][cleCache] = c
            return c
        end

        -- Repli sur le mode « pose » (ou « os » si le modèle n'a pas de paramètre de rotation)
        local function ReplierRoue(csm, e)
            e.spinAxe = nil
            e.axeEchec = true
            if e.att then
                local id = csm:LookupPoseParameter("vehicle_" .. e.att .. "_spin")
                if id and id >= 0 then e.spinPose = "vehicle_" .. e.att .. "_spin" end
            end
        end

        function ENT:LPCalculerAxeRoue(csm, e, m)
            local nomOs = csm:GetBoneName(e.bone)
            local g, raison = GeometrieRoue(csm:GetModel(), e.bone, self.LPWheelCentreBoite)
            if not g then
                print("[LP Glide] " .. self:GetClass() .. " os " .. nomOs .. " : " .. raison .. ", repli.")
                ReplierRoue(csm, e)
                return
            end

            -- contrôle : axe dans le monde (os au repos) et décalage du centre
            local pivotW = m * g.centre
            local axeW = (m * (g.centre + g.axe)) - pivotW
            local alignement = math.abs(axeW:GetNormalized():Dot(self:GetRight()))
            local ecartAngle = math.deg(math.acos(math.min(1, alignement)))
            local ecartCentre = g.centre:Length()
            print(string.format("[LP Glide] %s os %s : axe réel incliné de %.1f°, centre à %.1f de l'os",
                self:GetClass(), nomOs, ecartAngle, ecartCentre))

            -- Résultat incohérent (roue introuvable ou très loin de l'os) : on n'y touche pas
            if ecartAngle > 25 or ecartCentre > 12 then
                print("[LP Glide]   -> valeurs incohérentes, repli sur l'ancien mode pour cette roue.")
                ReplierRoue(csm, e)
                return
            end

            e.pivotB = g.centre
            -- sens de l'axe : toujours vers la gauche du véhicule (même sens de rotation pour toutes les roues)
            e.axeB = axeW:Dot(self:GetRight()) > 0 and -g.axe or g.axe
            e.modelSteer = csm:LookupPoseParameter("vehicle_steer") >= 0
        end

        -- Appelé pendant le calcul des os du modèle client
        function ENT:LPBuildWheelBones(csm)
            local map = self.lpWheelMap
            if not map then return end

            -- Orientation de l'os au repos par rapport au véhicule, mémorisée
            -- UNE fois, volant droit : le paramètre « vehicle_steer » du modèle
            -- (qui anime aussi le volant) braque déjà les roues avant ; sans ce
            -- cache, le braquage du modèle s'ajoutait à celui de Glide.
            local rest = self.lpRestRel
            if not rest then
                rest = {}
                self.lpRestRel = rest
            end
            local volantDroit = math.abs(self.lpPoseSteer or 0) < 0.001

            local vehAng = self:GetAngles()
            for _, e in ipairs(map) do
                local w = e.wheel
                local m = csm:GetBoneMatrix(e.bone)
                if m and IsValid(w) and e.spinPose then
                    -- mode « pose » : seulement la hauteur de suspension
                    local dz = w:GetLocalPos().z - e.restZ
                    if self.LPAlignWheelHeight then
                        -- La pose de repos du modèle peut déjà comprimer la suspension.
                        dz = (w:GetPos() - m:GetTranslation()):Dot(self:GetUp())
                    end
                    m:SetTranslation(m:GetTranslation() + self:GetUp() * dz)
                    csm:SetBoneMatrix(e.bone, m)
                elseif m and IsValid(w) and e.spinAxe then
                    if not e.axeB and volantDroit and not e.axeEchec then
                        self:LPCalculerAxeRoue(csm, e, m)
                    end
                    if e.axeB then
                        local up = self:GetUp()
                        -- pivot et axe réels de la roue, suivant l'os (braquage du modèle inclus)
                        local pivot = m * e.pivotB
                        local axe = (m * (e.pivotB + e.axeB)) - pivot
                        local rot = Angle(0, 0, 0)
                        rot:RotateAroundAxis(axe, (e.spin or 0) * (self.LPSpinSign or 1))
                        if not e.modelSteer then
                            local r = w:GetRight()
                            local braq = math.deg(math.atan2(r:Dot(self:GetForward()), r:Dot(self:GetRight())))
                            if braq ~= 0 then rot:RotateAroundAxis(up, braq) end
                        end
                        local dz = w:GetLocalPos().z - e.restZ
                        local t = Matrix()
                        t:Translate(pivot + up * dz)
                        t:Rotate(rot)
                        t:Translate(-pivot)
                        csm:SetBoneMatrix(e.bone, t * m)
                    end
                elseif m and IsValid(w) then
                    local rel = rest[e.bone]
                    if not rel and volantDroit then
                        local _, r = WorldToLocal(vector_origin, m:GetAngles(), vector_origin, vehAng)
                        rest[e.bone] = r
                        rel = r
                    end
                    if rel then
                        -- reportée sur l'orientation réelle de la roue Glide
                        local _, a = LocalToWorld(vector_origin, rel, vector_origin, w:GetAngles())
                        m:SetAngles(a)
                        local pos = w:GetPos()
                        if e.centreMode then
                            -- Mode « centre » : l'os du modèle n'est pas au centre de sa jante. En mode « os »,
                            -- la roue tournait (rotation, braquage) autour de l'os : elle « voilait » et sortait
                            -- de l'aile en braquant. Ici elle tourne autour du centre RÉEL de sa jante (calculé
                            -- sur la géométrie), et garde au repos exactement la même place qu'en mode « os ».
                            if e.centreB == nil then
                                local g = GeometrieRoue(csm:GetModel(), e.bone, self.LPWheelCentreBoite)
                                e.centreB = (g and g.centre:Length() <= 12) and g.centre or false
                                if e.centreB then
                                    -- décalage os → centre de la jante, au repos, dans le repère du véhicule
                                    e.decalage = Vector(e.centreB)
                                    e.decalage:Rotate(rel)
                                end
                                print(string.format("[LP Glide] %s os %s : mode centre, décalage %s", self:GetClass(),
                                    csm:GetBoneName(e.bone), e.centreB and string.format("%.1f", e.centreB:Length()) or "inconnu (mode os)"))
                            end
                            if e.centreB then
                                m:SetTranslation(vector_origin)
                                local tourne = m * e.centreB -- centre de la jante vu de l'os, orientation actuelle
                                local repos = self:LocalToWorld(e.decalage) - self:GetPos()
                                pos = pos + repos - tourne
                            end
                        end
                        m:SetTranslation(pos)
                        csm:SetBoneMatrix(e.bone, m)
                    end
                end
            end
        end

        -- Recopie l'apparence de l'entité (skin, bodygroups, matériaux) sur le modèle affiché
        function ENT:LPSyncAppearance(csm)
            local t = RealTime()
            if t < (self.lpNextSync or 0) then return end
            self.lpNextSync = t + 0.2

            if csm:GetSkin() ~= self:GetSkin() then csm:SetSkin(self:GetSkin()) end
            for i = 0, self:GetNumBodyGroups() - 1 do
                local v = self:GetBodygroup(i)
                if csm:GetBodygroup(i) ~= v then csm:SetBodygroup(i, v) end
            end
            if csm:GetMaterial() ~= self:GetMaterial() then csm:SetMaterial(self:GetMaterial()) end
            for i = 0, #(self:GetMaterials() or {}) - 1 do
                local sm = self:GetSubMaterial(i)
                if csm:GetSubMaterial(i) ~= sm then csm:SetSubMaterial(i, sm) end
            end

            -- Côté client : si Photon a quand même équipé un siège, on retire ses accessoires
            for _, c in ipairs(self:GetChildren()) do
                if c:GetClass() == "prop_vehicle_prisoner_pod" then
                    c.VehicleTable = c.VehicleTable or {}
                    if istable(c.EMVProps) then
                        for _, p in pairs(c.EMVProps) do
                            if IsValid(p) then p:Remove() end
                        end
                        c.EMVProps = nil
                    end
                    c.Photon_ScanEMVProps = function() end
                    c.Photon_SetupEMVProps = function() end
                end
            end

            local map = self.lpWheelMap
            if map then
                for _, e in ipairs(map) do
                    if not IsValid(e.wheel) then
                        self.lpWheelMap = nil
                        break
                    end
                end
            end
            if not self.lpWheelMap then self:LPBuildWheelMap(csm) end
        end

        -- Dessin en deux passes, comme le moteur le fait pour un modèle normal :
        -- passe opaque (Draw) puis passe translucide (DrawTranslucent), avec les
        -- indicateurs fournis par le moteur. Dessiné une seule fois sans ces
        -- indicateurs, le modèle perdait les pièces à matériau translucide
        -- (intérieur de cabine, marchepieds… de l'EPAN ; carrosserie de certains modèles).
        -- Désactivé par défaut (aucun effet constaté sur l'EPAN, coût en plus) ;
        -- « lp_glide_deuxpasses 1 » (client) pour l'essayer sur un modèle.
        local cvLodDist = CreateClientConVar("lp_glide_lod_dist", "0", true, false,
            "Distance jusqu'à laquelle les véhicules lp_glide sont affichés en détail maximal (LOD 0)")
        local cvDeuxPasses = CreateClientConVar("lp_glide_deuxpasses", "0", false, false,
            "Dessin des véhicules lp_glide en deux passes (opaque + translucide)")

        function ENT:Draw(flags)
            local csm = self:LPCreateVisual()
            if not IsValid(csm) then
                self:DrawModel()
                return
            end

            self:LPSyncAppearance(csm)

            csm:SetPos(self:GetPos())
            csm:SetAngles(self:LocalToWorldAngles(MODEL_TO_GLIDE))

            -- Niveau de détail (LOD) : le modèle client est caché (SetNoDraw) et dessiné à la
            -- main ; le moteur choisit alors mal son niveau de détail et peut prendre un
            -- modèle simplifié même de près (pièces absentes : intérieur, marchepieds…).
            -- On impose le modèle complet de près, et on laisse le moteur décider au loin.
            local lod = (cvLodDist:GetFloat() > 0 and EyePos():DistToSqr(self:GetPos()) < cvLodDist:GetFloat() ^ 2) and 0 or -1
            if csm.lpLod ~= lod then
                csm:SetLOD(lod)
                csm.lpLod = lod
            end
            self.lpPoseSteer = self:GetSteering()
            csm:SetPoseParameter("vehicle_steer", self.lpPoseSteer * (self.LPSteerSign or 1))
            -- Rotation des roues en mode « pose » calculée à chaque image depuis la
            -- vitesse du véhicule : la valeur réseau de Glide n'arrive que 33 fois
            -- par seconde, ce qui donnait l'illusion de roues tournant à l'envers
            -- (effet stroboscopique) dès qu'on roule un peu vite.
            local map = self.lpWheelMap
            if map and map[1] then
                local vitesse = self:GetVelocity():Dot(self:GetForward())
                local rayon = math.max(self.LPWheelRadius or 15, 1)
                local delta = math.deg(vitesse / rayon) * FrameTime()
                local sens = self.LPSpinSign or 1
                for _, e in ipairs(map) do
                    if e.spinPose then
                        e.spin = ((e.spin or 0) + delta) % 360
                        csm:SetPoseParameter(e.spinPose, math.NormalizeAngle(e.spin * sens))
                    elseif e.spinAxe then
                        e.spin = ((e.spin or 0) + delta) % 360
                    end
                end
            end
            csm:InvalidateBoneCache()

            -- Accessoires d'abord : les vitres (translucides) du véhicule, dessinées
            -- ensuite, passent par-dessus ce qui est derrière elles (tableau de bord)
            -- Véhicules banalisés (ENT.LPPropsSiActif) : gyros et accessoires police
            -- (gyro magnétique, rampe, pare-soleil) visibles seulement quand les
            -- gyrophares sont allumés ; éteints, le véhicule passe incognito.
            -- v210 : flèche lumineuse de toit (os du panneau levé / rabattu avant le dessin)
            if self.LPFlu and LPFlu and LPFlu.Animer then LPFlu.Animer(self, csm) end
            local incognito = self.LPPropsSiActif and self:GetSirenState() == 0
            for _, p in ipairs(incognito and {} or self.lpProps or {}) do
                local e = p.ent
                if IsValid(e) then
                    -- pièce séparée du modèle (cabine…) : même skin que le véhicule
                    if p.suitSkin and e:GetSkin() ~= csm:GetSkin() then e:SetSkin(csm:GetSkin()) end
                    e:SetPos(csm:LocalToWorld(p.pos))
                    e:SetAngles(csm:LocalToWorldAngles(p.ang))
                    e:DrawModel()
                end
            end

            local col = self:GetColor()
            -- un accessoire dessiné juste avant peut laisser une transparence active
            render.SetBlend(1)
            if self.LPEchelle and LPEchelle and LPEchelle.Animer then LPEchelle.Animer(self, csm) end
            render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
            if cvDeuxPasses:GetBool() then csm:DrawModel(flags) else csm:DrawModel() end
            render.SetColorModulation(1, 1, 1)
            -- Équipements DIR (triflash animé, texte du PMV)
            if self.LPDir and LPDir and LPDir.Dessiner then LPDir.Dessiner(self, csm) end
            self.lpImageDessinee = FrameNumber()
        end

        -- Passe translucide : mêmes os et même position que la passe opaque de cette image
        function ENT:DrawTranslucent(flags)
            if not cvDeuxPasses:GetBool() then return end
            local csm = self.lpVisual
            if not IsValid(csm) or self.lpImageDessinee ~= FrameNumber() then return end
            local col = self:GetColor()
            render.SetBlend(1)
            render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
            csm:DrawModel(flags)
            render.SetColorModulation(1, 1, 1)
        end
    end
end

