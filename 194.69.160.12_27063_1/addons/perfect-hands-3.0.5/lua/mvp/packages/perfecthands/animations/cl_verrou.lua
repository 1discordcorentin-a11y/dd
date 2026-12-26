-- oink.industries
-- lua source: addons/perfect-hands-3.0.5/lua/mvp/packages/perfecthands/animations/cl_verrou.lua
local P = mvp.package.Get()

-- LBDH : pendant un geste, les bras concernes gardent leur pose par rapport au buste.
-- Perfect Hands ajoute les angles du geste par-dessus l'animation en cours : des que le joueur
-- marche ou s'accroupit, le bras balance en plus et la main part ailleurs (mesure sur le maillage :
-- jusqu'a 2 000 sommets de main dans la tete ou le torse pour BOIRE, FUMER, SILENCE, APPELER...).
-- On calcule donc une fois, sur un modele de reference en idle_all_01 + geste, la matrice de chaque
-- os du bras par rapport a Spine4, et on l'impose dans BuildBonePositions. Le bras suit le buste,
-- rien d'autre. Un bras que le geste ne touche pas continue de balancer normalement.
-- ["Animation.Tete"] = true fait de meme pour le cou et la tete (gestes ou la main touche le visage
-- ou le casque), sinon la tete bouge par rapport au buste et le contact se defait.

local VB = "ValveBiped.Bip01_"

P.animations.verrous = P.animations.verrous or {}
local refs = {}

local function Reference(mdl)
    local e = refs[mdl]

    if (not IsValid(e)) then
        e = ClientsideModel(mdl, RENDERGROUP_OPAQUE)

        if (not IsValid(e)) then
            return nil
        end

        e:SetNoDraw(true)
        e:SetPos(vector_origin)
        e:SetAngles(angle_zero)
        e:ResetSequence(e:LookupSequence("idle_all_01"))
        e:SetCycle(0)
        e:SetPlaybackRate(0)

        refs[mdl] = e
    end

    return e
end

local function Descendants(e, racine, out)
    out[#out + 1] = racine

    for b = 0, e:GetBoneCount() - 1 do
        if (e:GetBoneParent(b) == racine) then
            Descendants(e, b, out)
        end
    end

    return out
end

-- { chest = os du buste, os = { { bone, rel }, ... } } ; nil si le geste ne touche aucun bras
function P.animations.GetVerrou(mdl, id)
    P.animations.verrous[mdl] = P.animations.verrous[mdl] or {}

    local cache = P.animations.verrous[mdl][id]

    if (cache ~= nil) then
        return cache or nil
    end

    local data = P.animations.Get(id)
    local e = Reference(mdl)

    if (not data or not IsValid(e)) then
        return nil
    end

    for b = 0, e:GetBoneCount() - 1 do
        e:ManipulateBoneAngles(b, angle_zero)
    end

    for boneName, angles in pairs(data) do
        if (isangle(angles)) then
            local bone = e:LookupBone(boneName)

            if (bone) then
                e:ManipulateBoneAngles(bone, angles)
            end
        end
    end

    e:InvalidateBoneCache()
    e:SetupBones()

    local chest = e:LookupBone(VB .. "Spine4")
    local mChest = chest and e:GetBoneMatrix(chest)

    if (not mChest) then
        P.animations.verrous[mdl][id] = false
        return nil
    end

    local inv = mChest:GetInverseTR()
    local liste = {}

    for _, cote in ipairs({ "R", "L" }) do
        local touche = false

        for boneName in pairs(data) do
            if (string.find(boneName, VB .. cote .. "_", 1, true)) then
                touche = true
                break
            end
        end

        local clavicule = e:LookupBone(VB .. cote .. "_Clavicle")

        if (touche and clavicule) then
            Descendants(e, clavicule, liste)
        end
    end

    if (data["Animation.Tete"]) then
        local cou = e:LookupBone(VB .. "Neck1")

        if (cou) then
            Descendants(e, cou, liste)
        end
    end

    local verrou = { chest = chest, os = {} }

    for _, bone in ipairs(liste) do
        local m = e:GetBoneMatrix(bone)

        if (m) then
            verrou.os[#verrou.os + 1] = { bone = bone, rel = inv * m }
        end
    end

    P.animations.verrous[mdl][id] = (#verrou.os > 0) and verrou or false

    return P.animations.verrous[mdl][id] or nil
end

-- Os « inscriptibles ». Le moteur ne prepare pas toujours tous les os : un trace qui
-- touche le joueur (GetEyeTrace dans le CalcView de la 3e personne), une ombre, un LOD
-- lointain ne calculent que les os de leur masque (zones de touche, sommets du LOD).
-- BuildBonePositions est alors appele avec les doigts hors masque, et SetBoneMatrix sur
-- un tel os affiche « SetBoneMatrix: Bone is unwriteable ». Cette erreur n'est PAS levee
-- (pcall ne l'arrete pas) : elle s'affiche a chaque passe. Aucune fonction Lua ne dit si
-- un os est inscriptible.
-- Un os hors masque n'est pas non plus recalcule : il garde exactement sa derniere
-- valeur (celle du moteur, ou celle qu'on y a ecrite). On retient donc, par os, la
-- derniere valeur connue et l'image ou on l'a su « frais » (recalcule ou ecrit) :
-- - valeur changee depuis : le moteur l'a recalcule -> prepare, on peut ecrire ;
-- - valeur identique : prepare seulement si on l'a su frais dans cette meme image ;
-- - jamais vu : on l'observe d'abord, sans ecrire.
-- La passe d'affichage, qui recalcule les doigts, les verrouille comme avant.
local function Position(m)
    local t = m:GetTranslation()
    return t.x, t.y, t.z
end

local function Inscriptible(vu, image, x, y, z)
    if (not vu) then
        return false
    end

    if (x ~= vu.x or y ~= vu.y or z ~= vu.z) then
        return true
    end

    return vu.frais == image
end

local function Retenir(vus, bone, x, y, z, frais)
    local vu = vus[bone] or {}
    vu.x, vu.y, vu.z, vu.frais = x, y, z, frais
    vus[bone] = vu
end

function P.animations.Verrouiller(ply)
    local id = ply.mvp_phands_animationID
    local progres = ply.mvp_phands_animation_progress

    if (not id or not progres) then
        ply.mvp_phands_lbdh_vus = nil -- geste fini : on repartira d'observations neuves
        return
    end

    local verrou = P.animations.GetVerrou(ply:GetModel(), id)

    if (not verrou) then
        ply.mvp_phands_lbdh_vus = nil
        return
    end

    local chest = ply:GetBoneMatrix(verrou.chest)

    if (not chest) then
        return
    end

    local vus = ply.mvp_phands_lbdh_vus

    if (not vus) then
        vus = {}
        ply.mvp_phands_lbdh_vus = vus
    end

    local image = FrameNumber()

    for _, os in ipairs(verrou.os) do
        local courant = ply:GetBoneMatrix(os.bone)

        if (not courant) then
            continue
        end

        local x, y, z = Position(courant)

        -- pas prepare dans cette passe (ou jamais vu) : on n'y ecrit pas
        if (not Inscriptible(vus[os.bone], image, x, y, z)) then
            if (not vus[os.bone]) then
                Retenir(vus, os.bone, x, y, z, -1)
            end

            continue
        end

        -- tout debut du geste : on suit l'os sans encore l'ecrire
        if (progres < 0.02) then
            Retenir(vus, os.bone, x, y, z, image)
            continue
        end

        local cible = chest * os.rel

        -- pendant la montee du geste, on suit la meme progression que les angles
        if (progres < 0.995) then
            local m = Matrix()
            m:SetAngles(LerpAngle(progres, courant:GetAngles(), cible:GetAngles()))
            m:SetTranslation(LerpVector(progres, courant:GetTranslation(), cible:GetTranslation()))
            cible = m
        end

        ply:SetBoneMatrix(os.bone, cible)
        x, y, z = Position(ply:GetBoneMatrix(os.bone) or cible)
        Retenir(vus, os.bone, x, y, z, image)
    end
end

