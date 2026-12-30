-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/cl_ark_combo_blend.lua
-- Fondu CORPS du lecteur de combos. Aucun dégât ni envoi réseau.
-- Une source invisible réutilisée par joueur actif, libérée à l'arrêt.
local C = ARK_COMBO
if C.ClearBlends then C.ClearBlends() end
local states = {}
local enabled = CreateClientConVar("ark_combo_blend", "1", true, false,
    "Fondu visuel des combos (0 pour comparer avec les coupures)")

-- LA SOURCE SE GARDE D'UN ENCHAINEMENT A L'AUTRE. Chaque coup enchaine
-- recreait un modele client complet du joueur (le modele aux ~12 900
-- sequences), chez chaque client qui voyait la scene, pour le detruire
-- 0,1 s plus tard. Elle est rangee ici a l'arret et reprise au coup suivant
-- si le modele n'a pas change ; invisible, reposee entierement a chaque
-- fondu (position, angle, taille, sequence, cycle) : rendu identique.
-- Rendue au bout de 10 s sans servir.
local reserve = {}
local RESERVE_DUREE = 10

local function RendreSource(ply, src)
    if not IsValid(src) then return end
    local r = reserve[ply]
    if r and IsValid(r.src) and r.src ~= src then r.src:Remove() end
    reserve[ply] = {src = src, t = CurTime()}
end

local function PrendreSource(ply, model)
    local r = reserve[ply]
    reserve[ply] = nil
    if r and IsValid(r.src) then
        if r.src:GetModel() == model then return r.src end
        r.src:Remove()
    end
    local src = ClientsideModel(model, RENDERGROUP_OTHER)
    if IsValid(src) then src:SetNoDraw(true) end
    return src
end

local function ViderReserve(ply)
    local r = reserve[ply]
    reserve[ply] = nil
    if r and IsValid(r.src) then r.src:Remove() end
end

-- Taille reposee seulement quand elle change : SetModelScale recompose les os.
local function Taille(src, scale)
    if src._arkBlendScale ~= scale then
        src:SetModelScale(scale, 0)
        src._arkBlendScale = scale
    end
end

function C.DetachBlend(ply)
    local s = states[ply]
    if not s then return end
    if ply == LocalPlayer() and (s.frames or s.warned) then
        C.LastLocalBlend = {frames = s.frames or 0, bones = s.bones or 0,
            sequence = s.clip.seq, error = s.error}
    end
    if IsValid(ply) and s.callback then ply:RemoveCallback("BuildBonePositions", s.callback) end
    if IsValid(s.source) then
        if IsValid(ply) then RendreSource(ply, s.source) else s.source:Remove() end
    end
    states[ply] = nil
end

function C.ClearBlends()
    for ply in pairs(states) do C.DetachBlend(ply) end
    for ply in pairs(reserve) do ViderReserve(ply) end
end

hook.Add("EntityRemoved", "ArkCombo_BlendReserve", function(ent, fullUpdate)
    if fullUpdate then return end
    if reserve[ent] then ViderReserve(ent) end
end)

function C.BlendFraction(clip, elapsed)
    local duration = math.Clamp(tonumber(clip.blendIn) or C.DEFAULT_BLEND, 0, 0.5)
    duration = math.min(duration, clip.dur, C.CancelTime(clip))
    if duration <= 0 then return 1 end
    local x = math.Clamp(elapsed / duration, 0, 1)
    if clip.blendCurve == "linear" then return x end
    return x * x * (3 - 2 * x)
end

local function Mix(ply, count, s)
    local source, prev = s.source, s.previous
    source:SetPos(ply:GetPos())
    source:SetAngles(prev.guardWalk and Angle(0,ply:EyeAngles().y,0) or ply:GetRenderAngles() or ply:GetAngles())
    Taille(source, ply:GetModelScale())
    -- Cache verifie d'ark_anims (voir sh_ark_combo.lua) : ce mixage tourne a
    -- chaque image du fondu.
    local seq = type(prev.clip.seq) == "number" and prev.clip.seq
        or (ARK_ANIM_SeqID and ARK_ANIM_SeqID(source, prev.clip.seq) or source:LookupSequence(prev.clip.seq))
    if not seq or seq < 0 then return end
    if source:GetSequence() ~= seq then source:ResetSequence(seq) end
    source:SetPlaybackRate(0)
    source:SetCycle(prev.frozenCycle or C.Cycle(prev.clip, CurTime() - prev.start))
    source:InvalidateBoneCache()
    source:SetupBones()
    -- Capturer tous les parents avant toute écriture, puis interpoler en local.
    -- Une interpolation directe des mains en monde raccourcirait les bras.
    local a, b, mixed = s.outgoing, s.incoming, s.mixed
    for bone = 0, count - 1 do
        a[bone], b[bone], mixed[bone] = source:GetBoneMatrix(bone), ply:GetBoneMatrix(bone), nil
    end
    if prev.pose then
        local basis=Matrix();basis:SetTranslation(ply:GetPos());basis:SetAngles(Angle(0,ply:EyeAngles().y,0))
        for bone=0,count-1 do if prev.pose[bone] then a[bone]=basis*prev.pose[bone] end end
    elseif prev.guardWalk then
        local pelvis=source:LookupBone('ValveBiped.Bip01_Pelvis')
        local root=pelvis and a[pelvis]
        if root then
            local offset=root:GetTranslation()-ply:GetPos();offset.z=0
            for bone=0,count-1 do
                if a[bone] then a[bone]:SetTranslation(a[bone]:GetTranslation()-offset) end
            end
        end
    end
    local function Build(bone)
        if mixed[bone] then return mixed[bone] end
        local old, new = a[bone], b[bone]
        if not old or not new then mixed[bone] = new return new end
        local parent, base = ply:GetBoneParent(bone)
        if parent and parent >= 0 and a[parent] and b[parent] then
            base = Build(parent)
            local ai, bi = a[parent]:GetInverse(), b[parent]:GetInverse()
            if not ai or not bi then mixed[bone] = new return new end
            old, new = ai * old, bi * new
        end
        local result = Matrix()
        result:SetTranslation(LerpVector(s.alpha, old:GetTranslation(), new:GetTranslation()))
        result:SetAngles(LerpAngle(s.alpha, old:GetAngles(), new:GetAngles()))
        result:SetScale(LerpVector(s.alpha, old:GetScale(), new:GetScale()))
        if base then result = base * result end
        mixed[bone] = result
        return result
    end
    for bone = 0, count - 1 do
        local result = Build(bone)
        if result then ply:SetBoneMatrix(bone, result) end
    end
    s.frames, s.bones = (s.frames or 0) + 1, count
end

local function Anchor(ply, count, s)
    local source = s.source
    source:SetPos(ply:GetPos())
    source:SetAngles(ply:GetRenderAngles() or ply:GetAngles())
    Taille(source, ply:GetModelScale())
    local seq = ARK_ANIM_SeqID and ARK_ANIM_SeqID(source, s.anchorSequence) or source:LookupSequence(s.anchorSequence)
    if not seq or seq < 0 then return end
    if source:GetSequence() ~= seq then source:ResetSequence(seq) end
    source:SetPlaybackRate(0)
    source:SetCycle(s.anchorCycle or 0)
    source:InvalidateBoneCache()
    source:SetupBones()
    local root = ply:LookupBone("ValveBiped.Bip01_Pelvis") or 0
    local reference, current = source:GetBoneMatrix(root), ply:GetBoneMatrix(root)
    if not reference or not current then return end
    local shift = reference:GetTranslation() - current:GetTranslation()
    shift.z = 0 -- conserver flexion, saut et hauteur de l'animation
    s.anchorDistance = math.max(s.anchorDistance or 0, shift:Length())
    for bone=0,count-1 do
        local matrix = ply:GetBoneMatrix(bone)
        if matrix then
            matrix:SetTranslation(matrix:GetTranslation()+shift)
            ply:SetBoneMatrix(bone,matrix)
        end
    end
    s.anchorFrames = (s.anchorFrames or 0)+1
    if ply == LocalPlayer() then C.LastAnchor = {frames=s.anchorFrames,max=s.anchorDistance} end
end

function C.UpdateBlend(ply, clip, started, st)
    local s = states[ply]
    if s and s.model ~= ply:GetModel() then C.DetachBlend(ply) s = nil end
    if not s then
        s = {model = ply:GetModel(), outgoing = {}, incoming = {}, mixed = {}}
        states[ply] = s
    end
    local combo = ARK_COMBOS[st.name]
    s.anchorSequence = combo and combo.anchorSequence
    s.anchorCycle = combo and combo.anchorCycle
    if s.clip ~= clip or s.started ~= started or s.exiting then
        s.exiting = nil
        if st.mode == "chain" then
            s.previous = st.previous
        elseif s.clip and started <= s.started + s.clip.dur + 0.001 then
            s.previous = {clip = s.clip, start = s.started}
        else
            s.previous = nil
        end
        s.clip, s.started = clip, started
    end
    local elapsed = st.mode == "chain" and C.Elapsed(st, CurTime()) or CurTime() - started
    s.alpha = enabled:GetBool() and C.BlendFraction(clip, elapsed) or 1
    if (not s.previous or s.alpha >= 1) and not s.anchorSequence then return end
    if not IsValid(s.source) then
        s.source = PrendreSource(ply, s.model)
        if not IsValid(s.source) then return end
    end
    if not s.callback then
        s.callback = ply:AddCallback("BuildBonePositions", function(ent, count)
            if s.busy or not IsValid(s.source) then return end
            if s.exiting and C.GuardComposesExit and C.GuardComposesExit(ent) then return end
            if (not s.previous or s.alpha >= 1) and not s.anchorSequence then return end
            s.busy = true
            local ok, err = pcall(function()
                if s.previous and s.alpha < 1 then Mix(ent,count,s) end
                if s.anchorSequence then Anchor(ent,count,s) end
            end)
            s.busy = false
            if not ok then
                s.error = tostring(err)
                s.alpha = 1
                if not s.warned then ErrorNoHalt("[ark_combo] fondu : " .. tostring(err) .. "\n") end
                s.warned = true
            end
        end)
    end
end

-- Guard is the incoming pose on recovery. Compose the outgoing attack after
-- that pose, independently of callback registration order.
function C.ApplyGuardExitBlend(ply,count)
    local s=states[ply]
    if not s or not s.exiting or not s.previous or s.alpha>=1 or s.busy or not IsValid(s.source) then return end
    s.busy=true
    local ok,err=pcall(Mix,ply,count,s)
    s.busy=false
    if not ok then
        s.error=tostring(err);s.alpha=1
        if not s.warned then ErrorNoHalt('[ark_combo] sortie vers garde : '..s.error..'\n') end
        s.warned=true
    end
end

function C.BeginExitBlend(ply, st)
    local s = states[ply]
    local combo = ARK_COMBOS[st.name]
    if not enabled:GetBool() or not s or not s.callback or not IsValid(s.source)
        or not combo or not ply:Alive() then return false end
    local reaction=combo.reaction and st.mode=="timeline"
    if not reaction then
        if not combo.practice or st.mode~="chain" then return false end
        local w = ply:GetActiveWeapon()
        if not IsValid(w) or w:GetClass() ~= "weapon_ark_combo_test" then return false end
    end
    local clip=reaction and s.clip or st.clip
    local elapsed=reaction and CurTime()-s.started or C.Elapsed(st,CurTime())
    s.previous = {clip = clip, start = s.started,
        frozenCycle = C.Cycle(clip, elapsed)}
    s.reactionExit=reaction
    s.exiting = CurTime()
    s.exitDuration = clip.blendOut or 0.16
    s.alpha = 0
    return true
end

function C.UpdateExitBlend(ply)
    local s = states[ply]
    if not s or not s.exiting then return end
    local w = not s.reactionExit and ply:GetActiveWeapon()
    if not ply:Alive() or (not s.reactionExit and (not IsValid(w) or w:GetClass() ~= "weapon_ark_combo_test")) then
        C.DetachBlend(ply) return
    end
    local x = math.Clamp((CurTime()-s.exiting) / s.exitDuration, 0, 1)
    s.alpha = x*x*(3-2*x)
    if x >= 1 then C.DetachBlend(ply) else ply:InvalidateBoneCache() end
end

local prochainTriReserve = 0
hook.Add("Think", "ArkCombo_BlendCleanup", function()
    -- Les sources rangees qui n'ont pas resservi depuis 10 s sont rendues.
    if next(reserve) ~= nil and CurTime() >= prochainTriReserve then
        prochainTriReserve = CurTime() + 1
        for ply, r in pairs(reserve) do
            if not IsValid(ply) or not IsValid(r.src) or CurTime() - r.t > RESERVE_DUREE then ViderReserve(ply) end
        end
    end
    for ply in pairs(states) do
        if not IsValid(ply) then C.DetachBlend(ply)
        elseif not ply.ArkCombo then
            if states[ply].exiting then C.UpdateExitBlend(ply) else C.DetachBlend(ply) end
        end
    end
end)
hook.Add("ShutDown", "ArkCombo_BlendCleanup", C.ClearBlends)

-- Lecture seule ; permet de distinguer un lecteur chargé d'un fondu réellement
-- exécuté par Source. Aucun message automatique pendant les coups.
concommand.Add("ark_combo_blend_status", function()
    local s = C.LastLocalBlend
    if not s then print("[ark_combo] aucun fondu termine observe") return end
    print(string.format("[ark_combo] dernier fondu : %d passages, %d os, %s, erreur=%s",
        s.frames, s.bones, s.sequence, s.error or "aucune"))
    if C.LastAnchor then print(string.format("[ark_combo] ancrage : %d passages, correction max %.1f unites",
        C.LastAnchor.frames,C.LastAnchor.max)) end
end)


