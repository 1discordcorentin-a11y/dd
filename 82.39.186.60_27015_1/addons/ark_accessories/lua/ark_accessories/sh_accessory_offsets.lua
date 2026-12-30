-- oink.industries
-- lua source: addons/ark_accessories/lua/ark_accessories/sh_accessory_offsets.lua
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

-- API shared des offsets accessoires : pos + ang + scale.
-- Priorité de résolution : perso (par SteamID64+model) > global
-- (par model) > tMaskOffsets hardcodé (fallback). Mirror des
-- systèmes katana/sword pour cohérence.
-- ───────────────────────────────────────────────────────────────

ArkAccessoryOffsets = ArkAccessoryOffsets or {}

-- [modelPath] = { pos = {x,y,z}, ang = {p,w,r}, scale = {x,y,z}, bone = "..." }
ArkAccessoryOffsets.GlobalOffsets = ArkAccessoryOffsets.GlobalOffsets or {}

-- [sid64] = { [modelPath] = { pos, ang, scale, bone } }
ArkAccessoryOffsets.PlayerOffsets = ArkAccessoryOffsets.PlayerOffsets or {}

local UNIT_COMPONENTS = {x = 1, y = 1, z = 1}
local function ToVec(t, cache, key)
    if not t then return nil end
    local x, y, z = t.x or 0, t.y or 0, t.z or 0
    local old = cache and cache[key]
    if old and old.x == x and old.y == y and old.z == z then return old.value end
    local value = Vector(x, y, z)
    if cache then
        old = old or {}; cache[key] = old
        old.x, old.y, old.z, old.value = x, y, z, value
    end
    return value
end

local function ToAng(t, cache, key)
    if not t then return nil end
    local p, y, r = t.p or 0, t.w or 0, t.r or 0
    local old = cache and cache[key]
    if old and old.p == p and old.y == y and old.r == r then return old.value end
    local value = Angle(p, y, r)
    if cache then
        old = old or {}; cache[key] = old
        old.p, old.y, old.r, old.value = p, y, r, value
    end
    return value
end

local function HardcodeFallback(modelPath)
    local t = ArkAccessories and ArkAccessories.Config and ArkAccessories.Config["tMaskOffsets"]
    return t and t[modelPath] or nil
end

-- Retourne pos (Vector), ang (Angle), scale (Vector), bone (string) effectifs
-- en cascade perso > global > hardcodé. Si aucun ne match, renvoie nil.
-- Cache optionnel reserve au rendu : ses vecteurs sont en lecture seule.
-- Sans cache, les editeurs continuent de recevoir leurs propres valeurs.
--
-- `dos` (optionnel) : résolution pour un objet porté AU DOS (sac, cape, jarre,
-- chapeau rangé), que dessine ark_items et non ark_accessories. Elle ne lit que
-- les réglages marqués `dos` (posés par l'éditeur sur l'objet réellement
-- dessiné) et n'a PAS de repli tMaskOffsets : ses entrées de capes et de jarres
-- décrivent un autre placement, et y retomber déplacerait l'objet chez tout le
-- monde. Sans réglage elle rend nil : le rendu garde la config de l'objet.
-- Hors `dos`, un réglage marqué est ignoré : les deux rendus ne composent pas
-- de la même façon, un même chiffre placerait l'objet ailleurs.
local Reancrer   -- plus bas : l'os le plus proche, cote client

local function Resoudre(self, ply, modelPath, cache, dos)

    -- SteamID64 est immuable pour la durée de vie de l'entité : on le mémorise pour
    -- éviter l'appel C par accessoire par joueur par frame (ply reste nil-safe).
    local sid = nil
    if IsValid(ply) then
        sid = ply._ArkAccSid
        -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel, sinon ses reglages
        -- perso restaient introuvables jusqu'a sa reconnexion (06/12/2026)
        if not sid then sid = ply:SteamID64() if sid ~= "0" then ply._ArkAccSid = sid end end
    end
    local perso = sid and self.PlayerOffsets[sid] and self.PlayerOffsets[sid][modelPath] or nil
    if perso and (perso.dos == true) ~= dos then perso = nil end
    local glob = self.GlobalOffsets[modelPath]
    if glob and (glob.dos == true) ~= dos then glob = nil end

    if perso then
        local pos = ToVec(perso.pos, cache, "pos")
        local ang = ToAng(perso.ang, cache, "ang")
        local bone = perso.bone

        -- LA TAILLE SE CASCADE, PAS SEULEMENT LA POSITION. Un offset perso
        -- sauvé avant l'arrivée du scale (ou jamais retaillé) n'en porte pas :
        -- lui poser 1/1/1 écrasait la taille GLOBALE choisie par le staff —
        -- « la position se sauvegarde pour tout le monde, pas la taille ». En
        -- l'absence de scale perso, on hérite du global, puis du hardcodé.
        local sc = ToVec(perso.scale, cache, "scale")
        if not sc then
            sc = glob and ToVec(glob.scale, cache, "scale") or nil
        end
        if not sc and not dos then
            local hard = HardcodeFallback(modelPath)
            sc = hard and hard.vecMatrix or nil
        end
        sc = sc or ToVec(UNIT_COMPONENTS, cache, "scale")

        if pos and ang and bone and bone ~= "" then
            return pos, ang, sc, bone
        end
    end

    if glob then
        local pos = ToVec(glob.pos, cache, "pos")
        local ang = ToAng(glob.ang, cache, "ang")
        local sc  = ToVec(glob.scale or UNIT_COMPONENTS, cache, "scale")
        local bone = glob.bone
        if pos and ang and bone and bone ~= "" then
            return pos, ang, sc, bone
        end
    end

    if dos then return nil end

    local hard = HardcodeFallback(modelPath)
    if hard then
        local pos = hard.vecPos or Vector(0, 0, 0)
        local ang = hard.angAngle or Angle(0, 0, 0)
        local sc  = hard.vecMatrix or Vector(1, 1, 1)
        local bone = hard.sBoneId or "ValveBiped.Bip01_Head1"
        return pos, ang, sc, bone
    end

    return nil
end

function ArkAccessoryOffsets:GetEffective(ply, modelPath, cache, dos)
    if not modelPath or modelPath == "" then return nil end
    dos = dos == true
    local pos, ang, sc, bone = Resoudre(self, ply, modelPath, cache, dos)
    -- Rendu seulement (cache fourni), jamais les objets de dos : ils ont leurs
    -- propres regles d'os (cl_hats_system.lua, OsDos).
    if CLIENT and cache and not dos and not cache.sansReancrage and pos and ang and bone and Reancrer then
        pos, ang, bone = Reancrer(ply, pos, ang, bone, cache)
    end
    return pos, ang, sc, bone
end

-- RENDU D'UN ACCESSOIRE PORTE : GetRenderCache puis GetEffective, refaits seulement quand un reglage, le calage de base
-- ou le modele du porteur change (17/12/2026, FPS en foule : tout etait resolu de nouveau par accessoire et par image).
-- Un reglage recu du serveur remplace la table entiere, jamais un champ : comparer les tables suffit. `modele` = le
-- modele du porteur, `sid` = son SteamID64 deja connu (ply._ArkAccSid) ou nil. Vecteurs en lecture seule.
function ArkAccessoryOffsets:Rendu(ply, modelPath, cache, modele, sid)
    local persos = self.PlayerOffsets[sid or ply:SteamID64() or ""]
    local perso, glob, base = persos and persos[modelPath] or nil, self.GlobalOffsets[modelPath], HardcodeFallback(modelPath)
    local m = cache.memo
    if m and m.perso == perso and m.glob == glob and m.base == base and m.modele == modele
        and (not m.jusqua or RealTime() < m.jusqua) then
        return m.pos, m.ang, m.ech, m.os
    end
    local pos, ang, ech, os = self:GetEffective(ply, modelPath, self:GetRenderCache(ply, modelPath, cache))
    local r = cache.reancre
    m = m or {}
    cache.memo = m
    m.perso, m.glob, m.base, m.modele = perso, glob, base, modele
    m.jusqua = r and r.attente and r.attente > RealTime() and r.attente or nil   -- T-pose pas encore lue : on reessaie a cette heure-la, comme Reancrer
    m.pos, m.ang, m.ech, m.os = pos, ang, ech, os
    return pos, ang, ech, os
end

-- ── L'ACCESSOIRE SUIT LA PARTIE DU CORPS OU IL EST POSE (07/11/2026) ──────────
--
-- Report « les cosmetiques bougent au lieu de rester fixes » (course chakra).
-- L'editeur regle un accessoire en T-POSE, sur l'os que le joueur choisit. Des
-- lunettes accrochees au BASSIN puis remontees de 30 unites tombaient pile sur
-- le visage... dans cette pose seulement : des que le buste se penche (course,
-- combat, emotes), elles restaient alignees sur le bassin et decollaient de la
-- tete. Ce n'est ni le reseau ni un retard d'image, c'est le mauvais os.
--
-- Au rendu, un accessoire pose a plus de SEUIL unites de son os est re-ancre sur
-- l'os du tronc ou de la tete le plus proche de l'endroit ou il se trouve dans la
-- T-pose (sequence « reference », celle de l'editeur). Le calcul se fait dans
-- cette meme pose : en T-pose, le rendu est identique au pixel pres ; ailleurs,
-- l'objet suit enfin la bonne partie du corps. Rien n'est reecrit en base :
-- l'editeur rouvre sur le reglage du joueur, tel qu'il l'a enregistre.
--
-- Seuls le tronc et la tete recoivent : un objet de ceinture ne part jamais avec
-- une cuisse, une babiole de bras reste sur le bras s'il est pose pres de lui.
if CLIENT then
    local SEUIL = 12                -- unites (echelle des reglages : corps a 0.85)
    local ECHELLE_REGLAGE = 0.85    -- cl_accessories : decalage x (taille du corps / 0.85)
    local K = 1 / ECHELLE_REGLAGE
    local OS_TRONC = {
        "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Neck1",
        "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine1",
        "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Pelvis",
    }
    -- Tous les os qu'on peut choisir a l'editeur (cl_accessory_offsets.lua, BONES).
    local OS_EDITEUR = {
        "ValveBiped.Bip01_R_Clavicle", "ValveBiped.Bip01_L_Clavicle",
        "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_UpperArm",
        "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_L_Forearm",
        "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Hand",
        "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_L_Thigh",
        "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_L_Calf",
        "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Foot",
    }

    -- [modele du joueur] = { os = { [nom] = { pos, ang } } } en T-pose, a l'echelle 1 ;
    -- { echec = RealTime() } tant que le modele ne repond pas (nouvel essai 5 s plus tard).
    local POSES = {}

    local function PoseReference(modele)
        local p = POSES[modele]
        if p and p.os then return p.os end
        if p and RealTime() < p.echec then return nil end
        local csm = ClientsideModel(modele, RENDERGROUP_OTHER)
        if not IsValid(csm) then
            POSES[modele] = { echec = RealTime() + 5 }
            return nil
        end
        csm:SetNoDraw(true)
        local squelette = nil
        local seq = csm:LookupSequence("reference")
        if seq and seq >= 0 then
            csm:SetPos(vector_origin)
            csm:SetAngles(angle_zero)
            csm:ResetSequence(seq)
            csm:SetCycle(0)
            csm:SetPlaybackRate(0)
            -- Un modele jamais dessine ne pose pas ses os seul (fiche « ClientsideModel
            -- invisible : InvalidateBoneCache + SetupBones »).
            csm:InvalidateBoneCache()
            csm:SetupBones()
            local function Lire(nom)
                local id = csm:LookupBone(nom)
                local m = id and csm:GetBoneMatrix(id)
                if m then squelette = squelette or {}; squelette[nom] = { pos = m:GetTranslation(), ang = m:GetAngles(), tronc = false } end
            end
            for _, nom in ipairs(OS_TRONC) do Lire(nom) end
            for _, nom in ipairs(OS_TRONC) do if squelette and squelette[nom] then squelette[nom].tronc = true end end
            for _, nom in ipairs(OS_EDITEUR) do Lire(nom) end
        end
        csm:Remove()
        -- Modele sans T-pose : on ne sait pas re-ancrer, on garde le reglage tel quel.
        POSES[modele] = squelette and { os = squelette } or { echec = (seq and seq >= 0) and (RealTime() + 5) or math.huge }
        return squelette
    end

    --- pos, ang, os a dessiner. Memorise par accessoire (cache du rendu) : le calcul ne
    --- refait rien tant que le reglage et le modele du joueur ne changent pas.
    Reancrer = function(ply, pos, ang, bone, cache)
        if pos.x * pos.x + pos.y * pos.y + pos.z * pos.z <= SEUIL * SEUIL then return pos, ang, bone end
        if not IsValid(ply) then return pos, ang, bone end
        local modele = ply:GetModel()
        local r = cache.reancre
        if r and r.modele == modele and r.os == bone
            and r.px == pos.x and r.py == pos.y and r.pz == pos.z
            and r.ap == ang.p and r.ay == ang.y and r.ar == ang.r then
            if r.attente and RealTime() >= r.attente then r = nil   -- T-pose pas encore lue : reessayer
            else return r.pos or pos, r.ang or ang, r.os2 or bone end
        end
        r = { modele = modele, os = bone, px = pos.x, py = pos.y, pz = pos.z, ap = ang.p, ay = ang.y, ar = ang.r }
        cache.reancre = r

        local ref = modele and PoseReference(modele)
        local B = ref and ref[bone]
        if not B then
            if not ref then r.attente = RealTime() + 5 end
            return pos, ang, bone
        end

        -- Ou se trouve l'accessoire dans la T-pose, a l'echelle 1.
        local wPos, wAng = LocalToWorld(pos * K, ang, B.pos, B.ang)
        local dChoisi = pos:Length() * K
        local meilleur, dMeilleur
        for nom, o in pairs(ref) do
            if o.tronc then
                local d = wPos:Distance(o.pos)
                if not dMeilleur or d < dMeilleur then meilleur, dMeilleur = nom, d end
            end
        end
        -- Re-ancre seulement si un os du tronc est franchement plus proche.
        if not meilleur or meilleur == bone or dMeilleur >= dChoisi * 0.5 then return pos, ang, bone end

        local N = ref[meilleur]
        local lPos, lAng = WorldToLocal(wPos, wAng, N.pos, N.ang)
        lPos:Mul(ECHELLE_REGLAGE)
        r.pos, r.ang, r.os2 = lPos, lAng, meilleur
        return lPos, lAng, meilleur
    end

    --- Diagnostic (console) : quel os chaque accessoire du joueur local suit vraiment.
    concommand.Add("ark_accessoires_ancrage", function()
        local lp = LocalPlayer()
        local t = IsValid(lp) and ArkAccessories and ArkAccessories.tModels and ArkAccessories.tModels[lp:SteamID64()]
        if not t then print("[Accessoires] aucun accessoire porte.") return end
        for modele, d in pairs(t) do
            local r = d._ArkOffsetsCache and d._ArkOffsetsCache.reancre
            print(("[Accessoires] %s : %s"):format(modele,
                r and r.os2 and (r.os .. " -> " .. r.os2 .. " (re-ancre)") or "os du reglage"))
        end
    end)
end

function ArkAccessoryOffsets:SetPlayerOffset(sid, modelPath, data)
    if not sid or not modelPath then return end
    self.PlayerOffsets[sid] = self.PlayerOffsets[sid] or {}
    self.PlayerOffsets[sid][modelPath] = data
end

function ArkAccessoryOffsets:GetPlayerOffset(sid, modelPath)
    return sid and self.PlayerOffsets[sid] and self.PlayerOffsets[sid][modelPath] or nil
end

function ArkAccessoryOffsets:ClearPlayer(sid)
    if not sid then return end
    self.PlayerOffsets[sid] = nil
end

function ArkAccessoryOffsets:SetGlobalOffset(modelPath, data)
    if not modelPath then return end
    self.GlobalOffsets[modelPath] = data
end

-- Placements livres avec les modeles : accessibles aux editeurs et au rendu dos.
-- La cascade et le re-ancrage ci-dessus restent inchanges.
function ArkAccessoryOffsets:GetDefault(modelPath, dos)
    local defaults = ArkAccessoryDefaults and ArkAccessoryDefaults[dos and "back" or "attached"]
    return defaults and defaults[modelPath] or nil
end

local MaskDefaultCache = setmetatable({}, { __mode = "k" })
function ArkAccessoryOffsets:GetMaskDefault(modelPath, ply)
    local defaults = ArkAccessoryDefaults and ArkAccessoryDefaults.masks
    local d = defaults and defaults[modelPath]
    if not d or not d.baseOffset or not IsValid(ply) then return d end
    local ratio = ply:GetModelScale() / 0.85
    if math.abs(ratio - 1) < 0.00001 then return d end
    local byScale = MaskDefaultCache[d]
    if not byScale then byScale = {} MaskDefaultCache[d] = byScale end
    if not byScale[ratio] then
        local p, b, s = d.pos, d.baseOffset, d.scale
        byScale[ratio] = { pos = {
            x=p.x*ratio+b.x*(ratio-1),y=p.y*ratio+b.y*(ratio-1),z=p.z*ratio+b.z*(ratio-1) },
            ang=d.ang,scale={x=s.x*ratio,y=s.y*ratio,z=s.z*ratio},bone=d.bone }
    end
    return byScale[ratio]
end

function ArkAccessoryOffsets:GetDefaultVectors(modelPath, dos, cache)
    local d = self:GetDefault(modelPath, dos)
    if not d then return nil end
    return ToVec(d.pos, cache, "basepos"), ToAng(d.ang, cache, "baseang"),
        ToVec(d.scale, cache, "basescale"), d.bone
end

-- Une origine technique loin du mesh ne doit pas faire quitter l'os naturel
-- deja mesure. Meme regle pour les apercus et apres une sauvegarde du calage.
-- Un reglage sur un autre os conserve le re-ancrage existant sans changement.
-- Os naturel : le cache est rendu avec `sansReancrage` (17/12/2026) ; avant, nil le disait aussi, mais trois objets
-- etaient alors recrees par accessoire et par image.
function ArkAccessoryOffsets:GetRenderCache(ply, modelPath, cache)
    if not cache then return nil end
    cache.sansReancrage = nil
    local d = self:GetDefault(modelPath, false)
    if not d then return cache end
    local sid = IsValid(ply) and (ply._ArkAccSid or ply:SteamID64())
    local personal = sid and self.PlayerOffsets[sid]
    local configured = (personal and personal[modelPath]) or self.GlobalOffsets[modelPath]
    if not configured or configured.bone == d.bone then
        cache.reancre = nil
        cache.sansReancrage = true
    end
    return cache
end

