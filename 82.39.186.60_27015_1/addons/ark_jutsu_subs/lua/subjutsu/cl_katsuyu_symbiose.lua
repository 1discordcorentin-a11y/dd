-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_katsuyu_symbiose.lua
-- ═══════════════════════════════════════════════════════════════
--  PETITES LIMACES DE SOIN — rendu client (sub_katsuyu_symbiose)
-- ═══════════════════════════════════════════════════════════════
--
-- Le serveur ne publie qu'un booleen par joueur, `ArkKatsuyuPorte` (ARK_NV,
-- BROADCAST). Ici, un ClientsideModel par porteur, NoDraw, place et dessine a
-- la main dans le PostPlayerDraw du porteur (inscrit au CATALOGUE de
-- cl_ark_dessin_joueur.lua) : matrice de l'os d'epaule, fois le decalage
-- precalcule a la creation, puis DrawModel. C'est le chemin des accessoires,
-- eprouve en jeu. (La premiere version accrochait le modele par FollowBone :
-- en jeu, aucune limace n'etait visible, 8 octobre 2026.)
--
-- Diagnostic, console client : ark_katsuyu_diag
--
--  · Qui porte : balayage ARK_FxScan a 5 Hz, condition « drapeau ET vivant »
--    (preuve locale : un mort perd sa limace meme si le reseau tarde).
--  · Creation : une file, un modele par image (SetModel est synchrone).
--  · Destruction : drapeau retombe, joueur retire, au-dela de distance_cull.
--  · A l'apparition d'une limace : la particule de soin, une fois, sur le porteur.

if not CLIENT then return end

ARK_KATSUYU = ARK_KATSUYU or {}
local NV = "ArkKatsuyuPorte"

-- Rechargement a chaud : l'ancien module rend ses modeles.
if ARK_KATSUYU.ViderRendu then ARK_KATSUYU.ViderRendu() end

local function Interne()
    return ARK_KATSUYU.Interne and ARK_KATSUYU.Interne()
end

-- Le pack peut arriver apres le Lua : conserver l'ancien rendu jusqu'au
-- prochain chargement si la miniature n'est pas encore montee chez ce client.
local configSource, presentation
local function Presentation()
    local I = Interne()
    if I ~= configSource then
        configSource, presentation = I, I
        -- IsValidModel cote client exige un precache SERVEUR, inapproprie pour
        -- cette entite purement visuelle. Verifier les compagnons montes.
        local mini = I and I.miniature and I.miniature.modele
        local base = mini and string.sub(mini, 1, -5)
        if base and file.Exists(mini, "GAME") and file.Exists(base .. ".vvd", "GAME") and file.Exists(base .. ".dx90.vtx", "GAME") then
            presentation = setmetatable(I.miniature, { __index = I })
        end
    end
    return presentation
end
ARK_KATSUYU.Presentation = Presentation

local porteurs = {}   -- [ply] = true, tenu par ARK_FxScan
local attente = {}    -- file de creation
ARK_KATSUYU.Porteurs = porteurs

-- LES LIMACES VIVENT ICI, PAS SUR LE JOUEUR. ARK_FxScan rend la main avec un
-- joueur deja parti (deconnexion) : ecrire un champ sur une entite NULL leve
-- « Tried to use a NULL entity! », et une limace rangee sur lui etait perdue
-- (son modele restait cree, jamais retire). La table garde la cle meme quand
-- le joueur n'est plus valide.
local modeles = {}    -- [ply] = ClientsideModel
local enAttente = {}  -- [ply] = true : deja dans la file

--- Ce joueur a-t-il un modele de limace cote client (lu par le repartiteur
--- de dessin, cl_ark_dessin_joueur.lua) ?
function ARK_KATSUYU.AUneLimace(ply)
    return modeles[ply] ~= nil
end

--- Le modele de limace de ce joueur cote client, ou nil (diagnostic, bancs).
function ARK_KATSUYU.ModeleDe(ply)
    return modeles[ply]
end

local function Detruire(ply)
    local m = modeles[ply]
    modeles[ply] = nil
    if m and IsValid(m) then m:Remove() end
end

local function Enfiler(ply)
    if enAttente[ply] or modeles[ply] then return end
    enAttente[ply] = true
    attente[#attente + 1] = ply
end

--- L'os de l'epaule, resolu UNE fois par (joueur, modele). `false` : absent,
--- on ne repaie jamais le rate.
local function OsEpaule(ply, nom)
    local modele = ply:GetModel()
    local c = ply._ArkKatsuyuOs
    if not c or c.modele ~= modele or c.nom ~= nom then
        c = { modele = modele, nom = nom, id = ply:LookupBone(nom) or false }
        ply._ArkKatsuyuOs = c
    end
    return c.id or nil
end

-- Meme repere pour l'arrivee et le port permanent, y compris accroupi.
-- Os caches par modele ; un seul calcul du cadre par porteur et par image.
local anatomie = { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_UpperArm",
    "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2" }
local function EpauleAnatomique(ply, I)
    local c = ply._ArkKatsuyuCadre
    local modele, taille = ply:GetModel(), ply:GetModelScale()
    if not c or c.modele ~= modele then
        c = { modele = modele, os = {}, pos = Vector(), droite = Vector(), haut = Vector(), avant = Vector(), angle = Angle() }
        for i, nom in ipairs(anatomie) do c.os[i] = ply:LookupBone(nom) or false end
        ply._ArkKatsuyuCadre = c
    end
    if c.image ~= FrameNumber() or c.taille ~= taille then
        ply:SetupBones()
        local r = c.os[1] and ply:GetBoneMatrix(c.os[1])
        local l = c.os[2] and ply:GetBoneMatrix(c.os[2])
        local bas = c.os[3] and ply:GetBoneMatrix(c.os[3])
        local haut = c.os[4] and ply:GetBoneMatrix(c.os[4])
        if not r or not l or not bas or not haut then return end
        c.droite:Set(r:GetTranslation()); c.droite:Sub(l:GetTranslation()); c.droite:Normalize()
        c.haut:Set(haut:GetTranslation()); c.haut:Sub(bas:GetTranslation()); c.haut:Normalize()
        c.avant:Set(c.haut:Cross(c.droite)); c.avant:Normalize()
        if c.avant:LengthSqr() < 0.5 then return end
        c.pos:Set(r:GetTranslation())
        c.pos:Add(c.haut * (1.4 * taille)); c.pos:Add(c.droite * (1.7 * taille))
        c.angle:Set(c.avant:AngleEx(c.haut))
        c.echelle = I.echelle * taille / I.taille_reference
        c.image, c.taille = FrameNumber(), taille
    end
    return c.pos, c.angle, c.echelle
end

function ARK_KATSUYU.Placement(ply)
    local I = Presentation()
    if not I or not IsValid(ply) then return end
    if I.anatomique then return EpauleAnatomique(ply, I) end
    local id = OsEpaule(ply, I.os)
    if not id then return end
    ply:SetupBones()
    local os = ply:GetBoneMatrix(id)
    if not os then return end
    local ratio = (ply:GetModelScale() or 1) / (tonumber(I.taille_reference) or 0.85)
    if ratio <= 0 then ratio = 1 end
    local dp, da = I.decalage_pos or {}, I.decalage_ang or {}
    -- Conserver aussi l'echelle de l'os : LocalToWorld ne la transporte pas.
    -- C'est la meme composition que os:Mul(m._decalage) dans Dessin.
    os:Translate(Vector((dp[1] or 0) * ratio, (dp[2] or 0) * ratio, (dp[3] or 0) * ratio))
    os:Rotate(Angle(da[1] or 0, da[2] or 0, da[3] or 0))
    return os:GetTranslation(), os:GetAngles(), (tonumber(I.echelle) or 0.12) * ratio
end

--- L'idle : un id n'est retenu que s'il se relit sous le meme nom (pendant le
--- chargement d'un modele, LookupSequence peut rendre un id faux).
local function SequenceIdle(m, noms)
    for _, nom in ipairs(noms or {}) do
        local id = m:LookupSequence(nom)
        if id and id >= 0 and string.lower(m:GetSequenceName(id) or "") == string.lower(nom) then
            return id
        end
    end
end

--- LA LIMACE A LA TAILLE DE SON PORTEUR. Un genin est plus petit : a taille
--- fixe, la limace lui rentrait dans le visage (8 octobre 2026). Meme rapport
--- que les accessoires (cl_accessories : GetModelScale / 0,85) : la taille ET
--- le decalage sur l'epaule suivent le porteur. Ne recalcule que si sa taille
--- change ; sinon une comparaison de nombres, rien d'alloue.
local function AppliquerTaille(m, ply, I)
    local t = ply:GetModelScale() or 1
    if m._taille == t then return end
    m._taille = t
    local ratio = t / (tonumber(I.taille_reference) or 0.85)
    if not (ratio > 0) then ratio = 1 end
    local e = (tonumber(I.echelle) or 1) * ratio
    m._echelle:SetUnpacked(e, e, e)
    m._mtx:Identity()
    m._mtx:Scale(m._echelle)
    m:EnableMatrix("RenderMultiply", m._mtx)
    local dp = I.decalage_pos or {}
    m._decalPos:SetUnpacked((dp[1] or 0) * ratio, (dp[2] or 0) * ratio, (dp[3] or 0) * ratio)
    -- Le decalage os -> limace : au dessin, une seule multiplication de
    -- matrices remplace LocalToWorld.
    m._decalage:Identity()
    m._decalage:Translate(m._decalPos)
    m._decalage:Rotate(m._decalAng)
end

local function Creer(ply)
    local I = Presentation()
    if not I or not IsValid(ply) or not ply:Alive() or not porteurs[ply] then return end
    if modeles[ply] then return end
    local os = OsEpaule(ply, I.os)
    if not os then return end
    local m = ClientsideModel(I.modele, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    m._os = os
    -- Vecteurs et matrices de CE modele, alloues une fois ici ; AppliquerTaille
    -- les remplit (OPTIMISATION.md §3 : une matrice par modele, jamais partagee).
    local da = I.decalage_ang or {}
    m._decalPos = Vector()
    m._decalAng = Angle(da[1] or 0, da[2] or 0, da[3] or 0)
    m._decalage = Matrix()
    m._echelle = Vector()
    m._mtx = m._mtx or Matrix()
    AppliquerTaille(m, ply, I)
    local seq = SequenceIdle(m, I.sequence_idle)
    if seq then
        m:ResetSequence(seq)
        m:SetPlaybackRate(tonumber(I.vitesse_anim) or 1)
    end
    m._parentModele = ply:GetModel()
    modeles[ply] = m
end

--- La particule de soin, une fois, sur le porteur dont la limace apparait.
--- Creee ici, donc arretee ici : coupee au bout de `particule_duree`, quoi
--- que le systeme fasse de lui-meme. Rien au-dela de la distance de cull.
local function ParticuleSoin(ply)
    local I = Interne()
    if not I or not IsValid(ply) then return end
    local lp = LocalPlayer()
    local d = tonumber(I.distance_cull) or 0
    if IsValid(lp) and d > 0 and ply:GetPos():DistToSqr(lp:GetPos()) > d * d then return end
    local rendu = Presentation()
    if rendu and rendu.anatomique then
        -- L'arrivee reste locale a l'epaule : une brume courte, sans recouvrir
        -- le porteur de grands symboles. Aucun emetteur permanent.
        local pos = ARK_KATSUYU.Placement(ply)
        if not pos then return end
        local em = ParticleEmitter(pos, false)
        if not em then return end
        for i = 1, 8 do
            local p = em:Add("particle/particle_smokegrenade", pos)
            if p then
                local a = i * 2.39996
                p:SetVelocity(Vector(math.cos(a)*3, math.sin(a)*3, 3+i%3))
                p:SetDieTime(0.55+i%3*0.1)
                p:SetStartAlpha(95); p:SetEndAlpha(0)
                p:SetStartSize(0.7); p:SetEndSize(2.5)
                p:SetRoll(a); p:SetRollDelta(0.15)
                p:SetColor(226,242,248); p:SetAirResistance(20); p:SetLighting(false)
            end
        end
        em:Finish()
        return
    end
    if not I.particule_pose then return end
    local fx = CreateParticleSystem(ply, I.particule_pose, PATTACH_ABSORIGIN_FOLLOW, 0)
    if not fx then return end
    timer.Simple(tonumber(I.particule_duree) or 2, function()
        if fx and fx.IsValid and fx:IsValid() then fx:StopEmission() end
    end)
end
ARK_KATSUYU.ParticuleSoin = ParticuleSoin

local function Apparition(ply)
    Enfiler(ply)
    -- L'evenement et le drapeau ARK_NV peuvent arriver dans la meme image.
    -- Pendant la division, c'est son arrivee qui declenche le soin visuel.
    timer.Simple(0.15, function()
        if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool(NV, false) then return end
        if ARK_KATSUYU.DivisionMasque and ARK_KATSUYU.DivisionMasque(ply) then return end
        ParticuleSoin(ply)
    end)
end

-- ── Qui porte une limace ──────────────────────────────────────────────────
ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
if not ARK_FxScan.RegisterCustom then
    ARK_FxScan.RegisterCustom = function(...)
        table.insert(ARK_FxScan._pending, { kind = "custom", args = { ... } })
    end
end
ARK_FxScan.RegisterCustom(
    function(ply) return ply:GetNWBool(NV, false) and ply:Alive() end,
    porteurs,
    Apparition,
    function(ply) Detruire(ply) end
)

-- ── Creation : un modele par image ────────────────────────────────────────
hook.Add("Think", "KatsuyuSymbiose_File", function()
    local ply = attente[1]
    if ply == nil then return end
    table.remove(attente, 1)
    enAttente[ply] = nil
    if IsValid(ply) then Creer(ply) end
end)

-- ── Distance, changement de modele ────────────────────────────────────────
timer.Create("KatsuyuSymbiose_Cull", 0.25, 0, function()
    if next(porteurs) == nil then return end
    local lp = LocalPlayer()
    local I = Interne()
    if not IsValid(lp) or not I then return end
    local d = tonumber(I.distance_cull) or 0
    local origine = lp:GetPos()
    for ply in pairs(porteurs) do
        if IsValid(ply) then
            local m = modeles[ply]
            if d > 0 and ply:GetPos():DistToSqr(origine) > d * d then
                if m then Detruire(ply) end
            elseif m and m._parentModele ~= ply:GetModel() then
                Detruire(ply)
                Enfiler(ply)
            elseif not m then
                Enfiler(ply)
            end
        end
    end
end)

hook.Add("EntityRemoved", "KatsuyuSymbiose_Retire", function(ent)
    if modeles[ent] then Detruire(ent) end
    enAttente[ent] = nil
end)

-- ── Le dessin (repris par le repartiteur, cl_ark_dessin_joueur.lua) ────────
-- Ressources et os caches. Le cadre anatomique est partage entre les vues.
local vu = setmetatable({}, { __mode = "k" })
function ARK_KATSUYU.Dessin(ply, flags)
    local m = modeles[ply]
    if m == nil then return end
    -- Preuve locale : un porteur mort ou sans drapeau perd sa limace ici.
    if not IsValid(m) or not ply:Alive() or not ply:GetNWBool(NV, false) then
        Detruire(ply)
        return
    end
    if ARK_KATSUYU.DivisionMasque and ARK_KATSUYU.DivisionMasque(ply) then return end
    m._appel = FrameNumber()
    -- `_sortie` : ou le dessin s'arrete (chaines constantes, aucune
    -- allocation), lu par ark_katsuyu_diag.
    if ARK_PasseRefraction then m._sortie = "refraction" return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(vu, ply, flags) then m._sortie = "deja dessinee dans cette vue" return end
    -- 16/12/2026 : la limace dit « il se fait soigner ». Un etat, pas une decoration : dans tous les modes, aussi loin que
    -- le corps (ARK_PorteCulled, ark_accessories).
    if ARK_PorteCulled and ARK_PorteCulled(ply) then m._sortie = "forme qui remplace le corps" return end
    local I = Presentation()
    if I then AppliquerTaille(m, ply, I) end
    -- L'os du porteur, monte si le moteur ne l'a pas encore fait (joueur assis,
    -- cf. cl_accessories).
    if I and I.anatomique then
        local p, a = ARK_KATSUYU.Placement(ply)
        if not p then m._sortie = "epaule indisponible" return end
        m:SetPos(p); m:SetAngles(a)
    else
        local os = ply:GetBoneMatrix(m._os)
        if not os then
            ply:SetupBones()
            os = ply:GetBoneMatrix(m._os)
        end
        if os then
            os:Mul(m._decalage)
            m:SetPos(os:GetTranslation())
            m:SetAngles(os:GetAngles())
        else
            -- Matrice indisponible pour cet os sur ce joueur : sa position reste
            -- lisible. Chemin de secours, il alloue (LocalToWorld).
            local p, a = ply:GetBonePosition(m._os)
            if not p then m._sortie = "os sans position" return end
            local wp, wa = LocalToWorld(m._decalPos, m._decalAng, p, a)
            m:SetPos(wp)
            m:SetAngles(wa)
            m._sortie = "secours GetBonePosition"
        end
    end
    if ARK_AvancerAnim then ARK_AvancerAnim(m) end
    m:SetupBones()
    m:DrawModel()
    m._dessine = FrameNumber()
end
hook.Add("PostPlayerDraw", "ArkKatsuyuSymbiose_Dessin", ARK_KATSUYU.Dessin)

function ARK_KATSUYU.ViderRendu()
    for ply in pairs(modeles) do Detruire(ply) end
    for i = #attente, 1, -1 do attente[i] = nil end
    for ply in pairs(enAttente) do enAttente[ply] = nil end
end

-- ── Diagnostic : ce que CE client sait des limaces ─────────────────────────
-- Chaque maillon de la chaine, du drapeau recu au dernier dessin : la console
-- serveur ne peut rien en savoir.
concommand.Add("ark_katsuyu_diag", function()
    local I = Interne()
    local cvMasque = GetConVar("ark_hide_cosmetics")
    local cvDist = GetConVar("ark_cosmetic_cull_dist")
    MsgN(string.format("[Katsuyu/CL] config %s | file d'attente %d | repartiteur %s | ark_hide_cosmetics %s | ark_cosmetic_cull_dist %s",
        I and "ok" or "ABSENTE", #attente,
        (ARK_DESSIN and ARK_DESSIN.repris and ARK_DESSIN.repris.ArkKatsuyuSymbiose_Dessin) and "reprend le dessin" or "dessin NON repris",
        cvMasque and cvMasque:GetString() or "?", cvDist and cvDist:GetString() or "?"))
    local lp = LocalPlayer()
    local n = 0
    for _, ply in ipairs(player.GetAll()) do
        local drapeau = ply:GetNWBool(NV, false)
        local m = modeles[ply]
        if drapeau or m or porteurs[ply] then
            n = n + 1
            local c = ply._ArkKatsuyuOs
            MsgN(string.format("  %s | drapeau %s | vivant %s | balaye %s | os %s | modele %s | distance %d",
                ply:Nick(), tostring(drapeau), tostring(ply:Alive()), tostring(porteurs[ply] == true),
                c and tostring(c.id) or "?", (m and IsValid(m)) and "oui" or "non",
                IsValid(lp) and math.floor(ply:GetPos():Distance(lp:GetPos())) or -1))
            MsgN(string.format("      dessin appele image %s | dernier dessin %s | derniere sortie : %s | matrice os %s (image %d)",
                m and tostring(m._appel) or "-", m and tostring(m._dessine) or "-",
                m and tostring(m._sortie) or "-",
                (m and m._os and ply:GetBoneMatrix(m._os)) and "ok" or "ABSENTE", FrameNumber()))
        end
    end
    if n == 0 then MsgN("  aucun porteur connu de ce client") end
end)

