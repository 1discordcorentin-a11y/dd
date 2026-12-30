-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_voie_fer.lua
-- ═══════════════════════════════════════════════════════════════
--  VOIE DU FER — l'aura, vue par tous
-- ═══════════════════════════════════════════════════════════════
--
-- Trois messages (sv_expert_voie_fer.lua) : l'allumage et l'entretien au PVS,
-- l'extinction en Broadcast. L'etat se relache aussi sur une preuve LOCALE :
-- porteur mort ou disparu, ou plus aucun entretien depuis V.TTL secondes.
--
-- De pres : l'eclat de depart (trois secondes), le corps et l'orbite, le son
-- d'allumage, puis une boucle tres discrete. Au-dela de PORTEE, rien n'est
-- cree ; l'aura reparait si le porteur revient a portee.

if not CLIENT then return end
local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert
X.VoieFer = X.VoieFer or {}
local V = X.VoieFer
V.Vitesse = V.Vitesse or {}
if V.Visuel and V.Visuel.Clear then V.Visuel.Clear() end
local F = { Actifs = {} }
V.Visuel = F
local A = F.Actifs

local NET = "arkaia_ken_expert_voie_fer"
local ALLUMAGE, EXTINCTION = 0, 2
local PORTEE = 2500 * 2500
local FRAIS = .8          -- un allumage plus vieux n'a plus son eclat ni son son
local ECLAT = 3           -- duree de l'eclat de depart
local BOUCLE_APRES = 1.2  -- la boucle prend le relais du son d'allumage
local TTL = V.TTL or 2.5

local PCF = "arkaia_kenexpert_voie_fer_v1.pcf"
if not (ArkParticles_LoadedPCFs and ArkParticles_LoadedPCFs[PCF]) and file.Exists("particles/" .. PCF, "GAME") then
    game.AddParticles("particles/" .. PCF)
end
local SYS_CORPS = X.Particule.Arkaia_VoieFer_body_v1
local SYS_DEPART = X.Particule.Arkaia_VoieFer_start_v1
local SYS_ORBITE = X.Particule.Arkaia_VoieFer_orbit_v1
for _, nom in ipairs({ SYS_CORPS, SYS_DEPART, SYS_ORBITE }) do PrecacheParticleSystem(nom) end
local SON_ALLUMAGE = X.Son.voiefer_activation
local SON_BOUCLE = X.Son.voiefer_boucle
local SON_FIN = X.Son.chakra_end
for _, s in ipairs({ SON_ALLUMAGE, SON_BOUCLE, SON_FIN }) do util.PrecacheSound(s) end

-- Angle de travail de l'orbite, mute en place a chaque image.
local ORIENTATION = Angle(0, 0, 0)

local function Arreter(fx)
    if fx and fx:IsValid() then fx:StopEmission(false, true) end
end

local function Attacher(p, nom)
    local fx = CreateParticleSystem(p, nom, PATTACH_ABSORIGIN_FOLLOW, 0)
    if fx and fx:IsValid() then fx:SetControlPointEntity(0, p) end
    return fx
end

--- Coupe ce qui se voit et s'entend de l'aura ; l'etat, lui, reste.
local function Masquer(st)
    if st.son then st.son:Stop(); st.son = nil end
    if st.boucle then st.boucle:Stop(); st.boucle = nil end
    Arreter(st.corps); st.corps = nil
    Arreter(st.depart); st.depart = nil
    Arreter(st.orbite); st.orbite = nil
    st.visible = false
end

local function Montrer(p, st, now)
    st.visible = true
    st.modele = p:GetModel()
    local frais = now - st.ne < FRAIS
    st.corps = Attacher(p, SYS_CORPS)
    if frais then st.depart = Attacher(p, SYS_DEPART) end
    st.orbite = CreateParticleSystemNoEntity(SYS_ORBITE, p:GetPos(), angle_zero)
    if frais and not st.sonne then
        st.sonne = true
        st.son = CreateSound(p, SON_ALLUMAGE)
        if st.son then st.son:SetSoundLevel(75); st.son:PlayEx(.85, 100) end
    end
end

--- Oublie l'aura de p. `sonore` : l'extinction s'entend (relance, chakra a sec).
local function Oublier(p, sonore)
    local st = A[p]
    if not st then return end
    A[p] = nil
    Masquer(st)
    V.Vitesse[p] = nil
    if sonore and IsValid(p) then
        local vue = LocalPlayer()
        if IsValid(vue) and vue:EyePos():DistToSqr(p:GetPos()) < PORTEE then
            sound.Play(SON_FIN, p:WorldSpaceCenter(), 65, 100, .35)
        end
    end
end
F.Oublier = Oublier

function F.Clear()
    for p in pairs(A) do Oublier(p, false) end
end

net.Receive(NET, function()
    local genre = net.ReadUInt(2)
    local p = net.ReadEntity()
    if genre == EXTINCTION then
        Oublier(p, net.ReadBool())
        return
    end
    local vitesse = net.ReadFloat()
    if not IsValid(p) then return end
    local now = CurTime()
    local st = A[p]
    if genre == ALLUMAGE or not st then
        if st then Oublier(p, false) end
        -- Un entretien sans allumage connu : le porteur vient d'entrer dans le
        -- champ, l'aura brule deja. Ni eclat ni son d'allumage.
        st = { ne = genre == ALLUMAGE and now or now - ECLAT - BOUCLE_APRES, visible = false }
        A[p] = st
    end
    st.jusqua = now + TTL
    -- La prediction du porteur suit la meme vitesse que le serveur.
    if p == LocalPlayer() then V.Vitesse[p] = vitesse end
end)

hook.Add("Think", "ArkaiaKenExpertVoieFerAura", function()
    if not next(A) then return end
    local now = CurTime()
    local vue = LocalPlayer()
    local oeil = IsValid(vue) and vue:EyePos()
    for p, st in pairs(A) do
        if not IsValid(p) or not p:Alive() or now >= st.jusqua then
            Oublier(p, false)
        else
            local pos = p:GetPos()
            -- 12/12/2026 (Toshi : « invisibilite eclaireur, on voit les auras de la transfo kenjutsu expert ») : un porteur
            -- invisible (eclaireur, staff...) ou endormi pour ce client ne trahit pas sa position.
            -- report-bug #38 (Kanban #1196), 22/12 : regle commune ARK_AuraCachee (sh_ark_core.lua). Le porteur ne garde plus
            -- sa propre aura : son corps lui est cache aussi, et l'aura seule a sa place lui faisait croire qu'on la voyait.
            -- L'orbite (CreateParticleSystemNoEntity) n'est suivie par aucune regle commune : elle tombe ici avec le reste.
            local cache
            if ARK_AuraCachee ~= nil then cache = ARK_AuraCachee(p)
            else cache = p ~= vue and (p:IsDormant() or (ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(p))) end
            local proche = not cache and oeil and oeil:DistToSqr(pos) < PORTEE
            -- Le corps a change (tenue) : l'aura accrochee a l'ancien modele est
            -- perdue, on la repose sur le nouveau (sans eclat ni son d'allumage).
            if st.visible and st.modele ~= p:GetModel() then Masquer(st) end
            if proche and not st.visible then Montrer(p, st, now)
            elseif not proche and st.visible then Masquer(st) end
            if st.visible then
                if not st.boucle and now - st.ne >= BOUCLE_APRES then
                    st.boucle = CreateSound(p, SON_BOUCLE)
                    if st.boucle then
                        st.boucle:SetSoundLevel(55)
                        st.boucle:PlayEx(0, 100)
                        st.boucle:ChangeVolume(p == vue and .025 or .01, .7)
                    end
                end
                if st.depart and now - st.ne > ECLAT then Arreter(st.depart); st.depart = nil end
                local o = st.orbite
                if o and o:IsValid() then
                    ORIENTATION.y = ((now - st.ne) * 90) % 360
                    o:SetControlPoint(0, pos)
                    o:SetControlPointOrientation(0, ORIENTATION)
                end
            end
        end
    end
end)

hook.Add("EntityRemoved", "ArkaiaKenExpertVoieFerAura", function(e, miseAJourComplete)
    if miseAJourComplete then return end
    if A[e] then Oublier(e, false) end
end)
hook.Add("PostCleanupMap", "ArkaiaKenExpertVoieFerAura", F.Clear)
hook.Add("ShutDown", "ArkaiaKenExpertVoieFerAura", F.Clear)

