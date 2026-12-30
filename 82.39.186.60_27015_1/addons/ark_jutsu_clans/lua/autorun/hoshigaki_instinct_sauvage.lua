-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/hoshigaki_instinct_sauvage.lua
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

if SERVER then include("ark_sv_blocs/autorun/hoshigaki_instinct_sauvage.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/hoshigaki_instinct_sauvage.lua, plus envoyee aux joueurs

if CLIENT then
    local instinctActive = false
    local instinctDistance = 1500
    -- Seuil de PV de CETTE technique : fallback client, ecrase par la valeur envoyee par
    -- le serveur (buffs.health_percent de la config, override panel compris).
    local instinctHealthPercent = 1.0

    local S = ScrH() / 1080
    surface.CreateFont("ARK_HoshiInstinct_HP", { font = "Poppins SemiBold", size = math.max(11, 13 * S), weight = 600, antialias = true })

    -- Geometrie de la barre : ne depend que de S, calculee une fois au chargement (ce rendu
    -- tourne chaque frame pour chaque joueur en portee, 20-50 cibles en guerre).
    local BAR_W    = math.floor(140 * S)
    local BAR_H    = math.floor(15 * S)
    local BAR_RAD  = math.floor(5 * S)
    local BAR_YOFF = BAR_H + math.floor(9 * S)
    local BAR_HALF = BAR_W / 2
    local BAR_MID  = BAR_H / 2
    local ACC_X    = math.floor(BAR_W * 0.15)
    local ACC_W    = math.floor(BAR_W * 0.7)
    local ACC_YOFF = BAR_H + math.floor(2 * S)
    local ACC_H    = math.max(2, math.floor(3 * S))

    -- Couleurs scratch mutees en place, UNE par site de draw (OPTIMISATION.md §2) :
    -- draw.RoundedBox / draw.SimpleTextOutlined lisent la couleur immediatement, la
    -- reutilisation d'une frame a l'autre est sure et evite 5 Color() par cible et par frame.
    local COL_BG   = Color(10, 10, 12, 255)
    local COL_FILL = Color(0, 0, 40, 255)
    local COL_TXT  = Color(255, 255, 255, 255)
    local COL_OUT  = Color(0, 0, 0, 255)
    local COL_ACC  = Color(210, 30, 40, 255)

    -- Cache d'os par (modele, nom) : LookupBone par nom est un scan lineaire, interdit par
    -- frame. Cle = modele (la Metamorphose change le modele du porteur, une cible peut aussi
    -- en changer), jamais l'entite seule.
    -- Anti-empoisonnement (§2 transpose aux os) : pendant la fenetre de chargement d'un modele
    -- client, LookupBone repond sur un placeholder. On ne memorise un id que si le nom de l'os
    -- correspond vraiment, et on ne memorise un rate (false) que si le modele est reellement
    -- charge (GetBoneCount > 1) ; sinon on repond nil SANS cacher, le prochain essai repaye.
    local HEAD_BONE = "ValveBiped.Bip01_Head1"
    local HEAD_BONE_LOWER = HEAD_BONE:lower()
    local _boneCache = {}
    local function CachedHeadBone(ent)
        local mdl = ent:GetModel()
        if not mdl then return nil end
        local cached = _boneCache[mdl]
        if cached ~= nil then
            return cached ~= false and cached or nil
        end
        local id = ent:LookupBone(HEAD_BONE)
        if id then
            local name = ent:GetBoneName(id)
            if isstring(name) and name:lower() == HEAD_BONE_LOWER then
                _boneCache[mdl] = id
                return id
            end
            return nil  -- placeholder en cours de chargement : pas de cache
        end
        if ent:GetBoneCount() > 1 then
            _boneCache[mdl] = false  -- modele charge et sans cet os : ne plus re-payer le rate
        end
        return nil
    end

    net.Receive("Ark_HoshigakiInstinct_Toggle", function()
        local ply = net.ReadEntity()
        local active = net.ReadBool()
        local dist = net.ReadFloat()
        local hpPct = net.ReadFloat()  -- seuil de PV de la technique (buffs.health_percent)

        if not IsValid(ply) or ply ~= LocalPlayer() then return end

        instinctActive = active
        -- Le message de desactivation envoie des zeros : on ne garde les reglages que sur
        -- l'activation, pour ne pas ecraser le seuil avec un 0 parasite.
        if active then
            instinctDistance = dist
            instinctHealthPercent = hpPct
        end
    end)

    -- Anti double-rendu : les visions "predateur" du clan (Instinct Sauvage +
    -- Metamorphose) peuvent etre actives en meme temps et appeler ce rendu sur la meme
    -- frame. On memorise les cibles deja tracees pour la frame en cours : chaque barre
    -- n'est dessinee qu'une fois, quelles que soient les portees et les seuils demandes.
    local drawnFrame   = -1
    local drawnTargets = {}

    -- Rendu partage des barres de vie "predateur" : pas de nom de joueur, et filtrage par
    -- portee + seuil de PV FOURNIS PAR L'APPELANT (chaque technique passe ses propres
    -- valeurs de config, aucun seuil en dur ici). Proprietaire du rendu = ce fichier ;
    -- la Metamorphose appelle la meme fonction (aucune duplication de code de rendu).
    --   distance      : portee max en unites
    --   healthPercent : ratio de PV au-dessus duquel la cible n'est pas affichee
    --                   (1 = tous les ennemis vivants, 0.5 = seulement sous la moitie)
    function ARK_HOSHI_DrawPredatorBars(distance, healthPercent)
        distance = tonumber(distance) or 0
        if distance <= 0 then return end

        -- Pas de seuil transmis = aucun filtre de PV (comportement le plus large).
        local threshold = math.Clamp(tonumber(healthPercent) or 1, 0, 1)

        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then return end

        local frame = FrameNumber()
        if drawnFrame ~= frame then
            drawnFrame = frame
            table.Empty(drawnTargets)
        end

        local myPos      = lp:GetPos()
        local maxDistSqr = distance * distance

        for _, ply in ipairs(player.GetAll()) do
            if ply == lp then continue end
            if not ply:Alive() then continue end

            local idx = ply:EntIndex()
            if drawnTargets[idx] then continue end  -- deja dessine cette frame par l'autre technique

            -- Distance AVANT le GetNW du mode staff : on ne paie pas un lookup reseau par
            -- joueur connecte hors portee. GetPos est garde pour le repli de position de tete.
            local pos  = ply:GetPos()
            local dist = pos:DistToSqr(myPos)
            if dist > maxDistSqr then continue end

            if ARK_StaffCache(ply) then continue end  -- pas de barre sur le staff

            local currentHP = ply:GetNWInt("Ark_HP", 0)
            local maxHP = ply:GetNWInt("Ark_MaxHP", 100)
            if maxHP <= 0 then maxHP = 100 end
            local frac = math.Clamp(currentHP / maxHP, 0, 1)
            if frac > threshold then continue end  -- au-dessus du seuil de la technique : invisible

            -- GetBonePosition et GetPos rendent chacun un Vector frais : on le decale en place
            -- plutot que d'en allouer deux de plus par cible (tete + 16, ou pieds + 72 + 16).
            local headBone = CachedHeadBone(ply)
            local headPos = headBone and ply:GetBonePosition(headBone) or nil
            if headPos then
                headPos.z = headPos.z + 16
            else
                headPos = pos
                headPos.z = headPos.z + 88
            end
            local scr = headPos:ToScreen()
            if not scr.visible then continue end

            drawnTargets[idx] = true

            local a = math.floor(math.Clamp(1 - (math.sqrt(dist) / distance), 0.35, 1) * 255)

            local isKO = ply:GetNWBool("Ark_KO", false)

            -- Pas de nom affiche : juste une barre de vie propre au-dessus de la tete.
            local x    = scr.x - BAR_HALF
            local yBar = scr.y - BAR_YOFF

            -- barre HP (fond + remplissage teinte vert->rouge)
            COL_BG.a = math.floor(a * 0.85)
            draw.RoundedBox(BAR_RAD, x, yBar, BAR_W, BAR_H, COL_BG)
            local fillW = math.floor((BAR_W - 2) * frac)
            if fillW > 0 then
                COL_FILL.r = math.floor(255 * math.Clamp(2 * (1 - frac), 0, 1))
                COL_FILL.g = math.floor(210 * math.Clamp(2 * frac, 0, 1))
                COL_FILL.a = a
                draw.RoundedBox(BAR_RAD, x + 1, yBar + 1, fillW, BAR_H - 2, COL_FILL)
            end

            -- Texte "cur / max" memorise sur le joueur : les PV ne changent pas a chaque frame,
            -- la concat ne se refait qu'a la variation d'une des deux valeurs.
            if ply._ArkHoshiHPCur ~= currentHP or ply._ArkHoshiHPMax ~= maxHP then
                ply._ArkHoshiHPCur = currentHP
                ply._ArkHoshiHPMax = maxHP
                ply._ArkHoshiHPStr = currentHP .. " / " .. maxHP
            end
            COL_TXT.a = a
            COL_OUT.a = a
            draw.SimpleTextOutlined(ply._ArkHoshiHPStr, "ARK_HoshiInstinct_HP", scr.x, yBar + BAR_MID,
                COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUT)

            -- liseret rouge sous la barre (accent predateur ; clignote si la cible est a terre)
            local accentA = isKO and (150 + math.floor(math.sin(CurTime() * 8) * 100)) or math.floor(a * 0.9)
            COL_ACC.a = math.Clamp(accentA, 0, 255)
            draw.RoundedBox(0, x + ACC_X, yBar + ACC_YOFF, ACC_W, ACC_H, COL_ACC)
        end
    end

    -- L'Instinct Sauvage passe son propre seuil (buffs.health_percent : 1 = tous les ennemis
    -- a portee depuis le 13/11/2026, reglable au panel) et sa propre portee.
    hook.Add("HUDPaint", "ARK_HoshigakiInstinct_Wallhack", function()
        if not instinctActive then return end
        ARK_HOSHI_DrawPredatorBars(instinctDistance, instinctHealthPercent)
    end)
end

