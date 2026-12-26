-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/cl_corps.lua
-- ============================================================
-- LBDH Réanimation - Client : corps allongé, caméra du médecin,
-- masquage du nom au-dessus des joueurs à terre. Les gestes et
-- accessoires du soin sont dans cl_soins.lua.
-- ============================================================

local cfg = LBDH_REA.Config
local A = LBDH_REA.Anims

-- ------------------------------------------------------------
-- Son propre corps allongé en vue à la première personne
-- ------------------------------------------------------------

local OS_BRAS = {
    "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_R_UpperArm",
}
local ANGLE_BRAS = Angle(0, 270, 0)
local DECALAGE_CORPS = Vector(0, 0, 4)

-- Le faux corps était gardé dans une variable locale au fichier. À chaque
-- rechargement à chaud du Lua client, ce fichier est ré-exécuté avec une
-- variable neuve : l'ancien ClientsideModel restait dans le monde, figé à sa
-- dernière position et toujours dessiné. En se remettant à terre au même
-- endroit on voyait donc deux corps superposés, dont un membre dépassait
-- (« pourquoi y'a un pied en trop », 25/09). On le range dans LBDH_REA, qui
-- survit au rechargement, et on nettoie l'ancien dès le chargement.
if IsValid(LBDH_REA.Corps) then LBDH_REA.Corps:Remove() end
LBDH_REA.Corps = nil

local function ConstruireCorps(modele)
    local ent = ClientsideModel(modele)
    if not IsValid(ent) then return end

    for i = 1, #OS_BRAS do
        local os = ent:LookupBone(OS_BRAS[i])
        if os then ent:ManipulateBoneAngles(os, ANGLE_BRAS) end
    end

    local tete = ent:LookupBone("ValveBiped.Bip01_Head1")
    if tete then ent:ManipulateBoneScale(tete, vector_origin) end

    ent:SetNoDraw(true)

    return ent
end

local function Soigne(ply)
    return ply:GetNW2Bool("LBDH_Rea_AuSol", false) and IsValid(ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL))
end

local function MettreAJourCorps(ply)
    -- pendant le soin, c'est le vrai modèle qui est dessiné (caméra dans ses yeux) : pas de faux corps
    if not cfg.MontrerCorps or not ply:GetNW2Bool("LBDH_Rea_AuSol", false) or not ply:Alive() or ply:ShouldDrawLocalPlayer() or Soigne(ply) then
        -- retiré, pas seulement caché : un modèle client laissé en place est un
        -- corps de plus dès que quelque chose le redessine
        if IsValid(LBDH_REA.Corps) then LBDH_REA.Corps:Remove() end
        LBDH_REA.Corps = nil
        return
    end

    local modele = ply:GetModel()
    local corps = LBDH_REA.Corps

    if not IsValid(corps) or corps:GetModel() ~= modele then
        if IsValid(corps) then corps:Remove() end
        corps = ConstruireCorps(modele)
        LBDH_REA.Corps = corps
        if not IsValid(corps) then return end
    end

    local yeux = ply:EyeAngles()

    if math.abs(yeux.p) > 25 then
        ply:SetEyeAngles(Angle(math.Clamp(yeux.p, -25, 25), yeux.y, 0))
    end

    local seq = LBDH_REA.Sequence(corps, LBDH_REA.AnimAuSol(ply))
    if seq < 0 then
        corps:SetNoDraw(true)
        return
    end

    -- Le décalage doit être pris dans le repère du CORPS (cap seul), pas dans
    -- celui du REGARD : ply:GetForward() suit aussi le pitch, donc le faux corps
    -- avançait et s'enfonçait dans le sol dès qu'on levait ou baissait les yeux,
    -- alors que sa rotation, elle, ne tenait compte que du cap.
    local cap = Angle(0, ply:GetAngles().y, 0)

    corps:SetNoDraw(false)
    corps:SetAngles(Angle(0, cap.y + 10, 0))
    corps:ResetSequence(seq)
    corps:SetCycle(ply:GetCycle())
    corps:SetPos(ply:GetPos() + DECALAGE_CORPS + cap:Forward() * 12 + cap:Right() * 12)
end

local teteCachee = false

-- Pendant qu'il réanime (ou qu'on le soigne), le joueur voit depuis les yeux
-- de son modèle avec son corps dessiné : on réduit sa tête à zéro (casque
-- compris), sinon il voit l'intérieur de son casque. Manipulation locale,
-- invisible aux autres.
local function MettreAJourTete(moi)
    local cacher = (moi:GetNW2String("LBDH_Rea_Anim", "") == A.reanimer or Soigne(moi)) and not moi:ShouldDrawLocalPlayer()
    if cacher == teteCachee then return end

    local os_ = moi:LookupBone("ValveBiped.Bip01_Head1")
    if os_ then moi:ManipulateBoneScale(os_, cacher and vector_origin or Vector(1, 1, 1)) end

    teteCachee = cacher
end

hook.Add("Think", "LBDH_Rea_Client", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    MettreAJourCorps(moi)
    MettreAJourTete(moi)
end)

-- ------------------------------------------------------------
-- Regard libre du blessé pendant qu'on le soigne : son cap est tenu par le
-- serveur (le médecin est posé par rapport à lui), la souris ne tourne donc
-- que la caméra, dans un cône autour du corps, pour voir le médecin à sa
-- droite. Les mouvements de souris sont lus bruts dans CreateMove.
-- ------------------------------------------------------------

local m_yaw, m_pitch, sensibilite = GetConVar("m_yaw"), GetConVar("m_pitch"), GetConVar("sensitivity")
-- cônes du regard libre : blessé soigné (large), médecin qui soigne (autour de ses mains)
local CONES = {
    blesse  = { yaw = 110, min = -40, max = 65 },
    medecin = { yaw = 55, min = 10, max = 75 },
}

LBDH_REA.Regard = nil -- Angle courant du regard libre, nil hors soin

local function Verrouille(moi)
    if moi:GetNW2String("LBDH_Rea_Anim", "") == A.reanimer then return "medecin" end
    if moi:GetNW2Bool("LBDH_Rea_AuSol", false) and IsValid(moi:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)) then return "blesse" end
end

hook.Add("CreateMove", "LBDH_Rea_RegardLibre", function(cmd)
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    local role = Verrouille(moi)
    if not role then
        LBDH_REA.Regard = nil
        LBDH_REA.RegardEcart = nil
        return
    end

    -- Le regard est un ÉCART (souris) par rapport au centre imposé par le serveur : quand
    -- le centre tourne (glissade du médecin vers sa place), le regard tourne avec lui.
    local cone = CONES[role]
    local centre = moi:GetNW2Float("LBDH_Rea_Yaw", moi:EyeAngles().y)
    local centreP = role == "medecin" and moi:GetNW2Float("LBDH_Rea_Tangage", LBDH_REA.SoinsDonnees.tangage) or 0
    local ecart = LBDH_REA.RegardEcart or Angle(0, 0, 0)
    local sens = sensibilite and sensibilite:GetFloat() or 1

    ecart.y = math.Clamp(ecart.y - cmd:GetMouseX() * (m_yaw and m_yaw:GetFloat() or 0.022) * sens, -cone.yaw, cone.yaw)
    ecart.p = ecart.p + cmd:GetMouseY() * (m_pitch and m_pitch:GetFloat() or 0.022) * sens
    ecart.p = math.Clamp(centreP + ecart.p, cone.min, cone.max) - centreP

    LBDH_REA.RegardEcart = ecart
    LBDH_REA.Regard = Angle(centreP + ecart.p, math.NormalizeAngle(centre + ecart.y), 0)
end)

-- ------------------------------------------------------------
-- Caméra : le médecin qui réanime voit depuis les yeux de son modèle
-- (il voit ses bras et la seringue sur le blessé) ; le blessé soigné
-- regarde librement autour de lui.
-- ------------------------------------------------------------

hook.Add("CalcView", "LBDH_Rea_Vue", function(ply, pos, angles, fov)
    if ply:ShouldDrawLocalPlayer() then return end

    local soigne = Soigne(ply)
    if not soigne and ply:GetNW2String("LBDH_Rea_Anim", "") ~= A.reanimer then return end

    -- yeux du vrai modèle (celui sur lequel le médecin travaille), corps dessiné ;
    -- regard libre (souris) dans un cône pour le blessé comme pour le médecin.
    -- Blessé : caméra avancée de 8 u dans le sens du regard, sinon sa propre
    -- poitrine passe sous le plan proche (grands triangles sombres).
    local yeux = ply:GetAttachment(ply:LookupAttachment("eyes"))
    local origine = yeux and yeux.Pos or pos

    if LBDH_REA.Regard then
        angles = Angle(LBDH_REA.Regard.p, LBDH_REA.Regard.y, 0)
    end

    if soigne then
        -- caméra un peu au-dessus et devant le visage (repère du corps, pas du regard) :
        -- en baissant les yeux on voit sa poitrine et la compresse sans la traverser
        local corps = Angle(0, ply:GetNW2Float("LBDH_Rea_Yaw", ply:EyeAngles().y), 0)
        origine = origine + corps:Forward() * 6 + Vector(0, 0, 5)
    end

    return {
        origin = origine,
        angles = angles,
        fov = fov,
        drawviewer = true,
    }
end)

-- ------------------------------------------------------------
-- Nom / métier au-dessus de la tête : masqués pour les joueurs à terre
-- ------------------------------------------------------------

local function NomMasque(ent)
    return cfg.MasquerNomAuSol and LBDH_REA.EstAuSol(ent)
end

local function EnvelopperDarkRP()
    local meta = FindMetaTable("Player")
    if not meta.drawPlayerInfo then return end

    -- garder la vraie origine SUR la classe, une seule fois (rechargement à chaud)
    meta.LBDH_Rea_drawPlayerInfo = meta.LBDH_Rea_drawPlayerInfo or meta.drawPlayerInfo
    local origine = meta.LBDH_Rea_drawPlayerInfo

    meta.drawPlayerInfo = function(self, ...)
        if NomMasque(self) then return end
        return origine(self, ...)
    end

    if meta.drawWantedInfo then
        meta.LBDH_Rea_drawWantedInfo = meta.LBDH_Rea_drawWantedInfo or meta.drawWantedInfo
        local origineWanted = meta.LBDH_Rea_drawWantedInfo

        meta.drawWantedInfo = function(self, ...)
            if NomMasque(self) then return end
            return origineWanted(self, ...)
        end
    end
end

hook.Add("InitPostEntity", "LBDH_Rea_NomMasque", EnvelopperDarkRP)
timer.Simple(0, EnvelopperDarkRP)

hook.Add("HUDDrawTargetID", "LBDH_Rea_NomMasque", function()
    if NomMasque(LocalPlayer():GetEyeTrace().Entity) then return false end
end)

hook.Add("HUDDrawPlayerInfo", "LBDH_Rea_NomMasque", function(ent)
    if NomMasque(ent) then return false end
end)

-- ------------------------------------------------------------
-- Diagnostic : « lbdh_rea_corps » en console, allongé. Liste tout ce qui
-- porte le même modèle que vous autour de vous, pour savoir d'où sort un
-- membre en trop : notre faux corps, le vrai modèle dessiné par un autre
-- addon, ou un cadavre resté au sol.
-- ------------------------------------------------------------

concommand.Add("lbdh_rea_corps", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    local mien = moi:GetModel()
    local pos = moi:GetPos()

    MsgN("---- LBDH Réanimation : corps autour de vous ----")
    MsgN(string.format("à terre = %s   ShouldDrawLocalPlayer() = %s   modèle = %s",
        tostring(moi:GetNW2Bool("LBDH_Rea_AuSol", false)), tostring(moi:ShouldDrawLocalPlayer()), mien))

    local c = LBDH_REA.Corps
    if IsValid(c) then
        MsgN(string.format("faux corps : %s  à %.0f u  dessiné = %s  séquence = %s",
            c:GetModel(), c:GetPos():Distance(pos), tostring(not c:GetNoDraw()), tostring(c:GetSequenceName(c:GetSequence()))))
    else
        MsgN("faux corps : aucun")
    end

    local n = 0
    for _, e in ipairs(ents.FindInSphere(pos, 300)) do
        if IsValid(e) and e ~= moi then
            local m = e:GetModel()
            local rag = string.find(e:GetClass(), "ragdoll", 1, true)
            if m == mien or rag then
                n = n + 1
                -- index négatif = entité purement cliente (ClientsideModel)
                MsgN(string.format("  %-22s %-18s à %3.0f u  index=%d  dessiné=%s  %s",
                    e:GetClass(), e:IsPlayer() and e:Nick() or "", e:GetPos():Distance(pos),
                    e:EntIndex(), tostring(not e:GetNoDraw()), tostring(m)))
            end
        end
    end

    MsgN(n == 0 and "  rien d'autre à moins de 300 u" or ("  -> " .. n .. " corps ou cadavre(s) autour de vous"))
    MsgN("------------------------------------------------")
end)

