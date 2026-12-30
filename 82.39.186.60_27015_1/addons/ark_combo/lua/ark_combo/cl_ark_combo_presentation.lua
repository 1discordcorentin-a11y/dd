-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/cl_ark_combo_presentation.lua
-- Présentation du SWEP de test uniquement. Ni dégâts, ni son prédit en double.
local C = ARK_COMBO
if C.ClearPracticePresentation then C.ClearPracticePresentation() end
local models, trails = {}, {}
local modelPath = "models/slayn/arkaia/arkaia_swordprop_katana/arkaia_swordprop_katana.mdl"
-- Milieu du manche (modèle Z=-12) placé dans le creux des doigts droits.
-- Pas de tangage artificiel : l'orientation vient de l'animation de la main.
local grip, gripAngle = Vector(3.8,0,-10.6), Angle(0,0,180)
local scale = 0.85
local trailName = "ark_combo_m1_trail"
local hasParticles = file.Exists("particles/ark_combo_m1_trail.pcf", "GAME")
local ribbonMaterial=Material("trails/laser")
local ribbonColor=Color(218,237,255,0)
if hasParticles then
    game.AddParticles("particles/ark_combo_m1_trail.pcf")
    PrecacheParticleSystem(trailName)
end
local function Equipped(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    local w = ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "weapon_ark_combo_test"
end
local function RemoveModel(ply)
    local s = models[ply]
    if s and IsValid(s.model) then s.model:Remove() end
    models[ply] = nil
end
function C.ClearPracticePresentation()
    for ply in pairs(models) do RemoveModel(ply) end
    for fx in pairs(trails) do
        if fx:IsValid() then fx:StopEmissionAndDestroyImmediately() end
        trails[fx] = nil
    end
end

-- L'ARME D'ENTRAINEMENT EST RARE, LE HOOK EST PERMANENT. PostPlayerDraw tourne
-- pour chaque joueur dessine a chaque image (et a chaque passe de halo) : on
-- tient la liste des armes d'entrainement presentes, et sans aucune on sort sur
-- une lecture de table. La liste est un sur-ensemble ; Equipped decide ensuite.
local armesTest = {}
local CLASSE_TEST = "weapon_ark_combo_test"
hook.Add("OnEntityCreated", "ArkCombo_PracticeWeapons", function(e)
    if IsValid(e) and e:GetClass() == CLASSE_TEST then armesTest[e] = true end
end)
hook.Add("EntityRemoved", "ArkCombo_PracticeWeapons", function(e, fullUpdate)
    if fullUpdate then return end
    armesTest[e] = nil
end)
for _, e in ipairs(ents.FindByClass(CLASSE_TEST)) do armesTest[e] = true end

hook.Add("PostPlayerDraw", "ArkCombo_PracticeSword", function(ply)
    if next(armesTest) == nil then return end
    if not Equipped(ply) then return end
    local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    if not bone then return end
    local matrix = ply:GetBoneMatrix(bone)
    if not matrix then return end
    local s = models[ply]
    if not s then
        s = {model = ClientsideModel(modelPath, RENDERGROUP_OPAQUE), ribbon={}}
        models[ply] = s
        if not IsValid(s.model) then return end
        s.model:SetNoDraw(true)
        s.model:SetModelScale(scale, 0)
    end
    if not IsValid(s.model) then return end
    local pos, ang = LocalToWorld(grip, gripAngle, matrix:GetTranslation(), matrix:GetAngles())
    s.model:SetPos(pos)
    s.model:SetAngles(ang)
    s.model:SetupBones()
    s.model:DrawModel()
    s.draws = (s.draws or 0) + 1
    local tip = pos + ang:Up() * (48 * scale)
    local st = ply.ArkCombo
    local clip = st and st.mode == "chain" and st.clip
    local combo = st and ARK_COMBOS[st.name]
    if clip and combo and combo.practice and CurTime() < st.expires then
        local elapsed = C.Elapsed(st, CurTime())
        if s.started ~= st.start or s.clip ~= clip then
            s.started, s.clip, s.emitted, s.previous = st.start, clip, 0, tip
            s.ribbonUntil=nil
            s.ribbonHead,s.ribbonCount=0,0
        end
        local nextEvent = s.emitted + 1
        local event = clip.hits and clip.hits[nextEvent] or (not clip.hits and nextEvent == 1 and clip)
        local eventAt = event and (event.at or event.hitAt)
        if event and elapsed > eventAt + 0.08 then
            s.emitted = nextEvent -- ne pas bloquer les suivants si une image a sauté
        elseif combo.trailStyle=="ribbon" and event and elapsed>=event.swingAt then
            s.emitted=nextEvent
            s.ribbonUntil=CurTime()+.14
            s.trails=(s.trails or 0)+1
        elseif hasParticles and event and elapsed >= event.swingAt then
            s.emitted = nextEvent
            local fx = CreateParticleSystemNoEntity(trailName, tip, ang)
            if fx and fx:IsValid() then
                fx:SetControlPoint(0, s.previous or tip)
                fx:SetControlPoint(1, tip)
                trails[fx] = {owner = ply, expires = CurTime() + 0.35,
                    followsUntil = CurTime() + 0.12, state = s, clip = clip}
                s.trails = (s.trails or 0) + 1
            end
        end
        s.previous = tip
        if s.ribbonUntil and CurTime()<=s.ribbonUntil and CurTime()~=(s.ribbonSampleTime or -1) then
            s.ribbonSampleTime=CurTime()
            s.ribbonHead=((s.ribbonHead or 0)%12)+1
            s.ribbonCount=math.min(12,(s.ribbonCount or 0)+1)
            local point=s.ribbon[s.ribbonHead] or {}
            s.ribbon[s.ribbonHead]=point
            point.pos,point.time=tip,CurTime()
        end
    end
    s.tip = tip
end)

-- Ruban court dans le monde, avec test de profondeur normal. Douze points
-- maximum par combattant, disparition en 90 ms, aucune particule autonome.
hook.Add("PostDrawTranslucentRenderables","ArkCombo_BladeRibbon",function(depth,skybox)
    if depth or skybox then return end
    if next(models)==nil then return end
    render.SetMaterial(ribbonMaterial)
    local now=CurTime()
    for ply,s in pairs(models) do
        if Equipped(ply) and ply.ArkCombo and s.clip==ply.ArkCombo.clip then
            for n=1,(s.ribbonCount or 0)-1 do
                local ai=((s.ribbonHead-n)%12)+1
                local bi=((s.ribbonHead-n-1)%12)+1
                local a,b=s.ribbon[ai],s.ribbon[bi]
                if a and b and now-b.time<.09 then
                    local fade=math.Clamp(1-(now-b.time)/.09,0,1)
                    ribbonColor.a=150*fade
                    render.DrawBeam(b.pos,a.pos,1.5*fade,0,1,ribbonColor)
                end
            end
        end
    end
end)

hook.Add("Think", "ArkCombo_PracticePresentationCleanup", function()
    for ply in pairs(models) do if not Equipped(ply) then RemoveModel(ply) end end
    for fx, t in pairs(trails) do
        if not fx:IsValid() then
            trails[fx] = nil
        elseif not Equipped(t.owner) or CurTime() >= t.expires then
            fx:StopEmissionAndDestroyImmediately()
            trails[fx] = nil
        elseif CurTime() <= t.followsUntil and t.state.clip == t.clip and t.state.tip then
            fx:SetControlPoint(1, t.state.tip)
        end
    end
end)
hook.Add("ShutDown", "ArkCombo_PracticePresentationCleanup", C.ClearPracticePresentation)
concommand.Add("ark_combo_fx_status", function()
    local s = models[LocalPlayer()]
    print(string.format("[M1 FX] epee=%s dessins=%d trainees=%d pcf=%s",
        tostring(s and IsValid(s.model) or false), s and s.draws or 0,
        s and s.trails or 0, tostring(hasParticles)))
end)


