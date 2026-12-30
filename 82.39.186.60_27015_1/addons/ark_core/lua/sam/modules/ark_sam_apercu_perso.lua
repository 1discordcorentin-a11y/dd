-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_apercu_perso.lua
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

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(28, 24, 20, 245), Color(48, 40, 32, 255), Color(236, 225, 197), Color(190, 180, 160),
    Color(18, 16, 14, 255) }

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

-- ───────────────────────────────────────────────────────────────
-- SERVER : lit l'apparence d'un personnage (online OU offline) en DB
-- et l'envoie a l'admin. Pas besoin que le joueur soit connecte ni
-- dans le PVS : tout vient de ark_characters.
-- ───────────────────────────────────────────────────────────────
if SERVER then
    util.AddNetworkString("ARK_SAM_ApercuPersoData")

    -- Memes chemins que sh_characters_core : les anciens (headband/..._bc)
    -- n'existaient sur aucun item, l'apercu montrait la plaque Konoha du
    -- modele quel que soit le village.
    local FACTION_BANDEAU = {
        konoha  = "models/slayn/arkaia/naruto_head/arkaia_bandeau_konoha",
        kiri    = "models/slayn/arkaia/naruto_head/arkaia_bandeau_kiri",
        suna    = "models/slayn/arkaia/naruto_head/arkaia_bandeau_sunagakure",
        nukenin = "models/slayn/arkaia/naruto_head/arkaia_bandeau_konoha_raye",
    }

    local function canUse(ply)
        if not IsValid(ply) then return false end
        if ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply) then return true end
        return ply:IsAdmin()
    end

    function ARK_SAM_SendApercuPerso(ply, charId)
        if not canUse(ply) then return end
        charId = tonumber(charId)
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Personnage invalide.") return end
        if not ArkaiaDB or not ArkaiaDB.ArkaiaRunQuery then return end

        local q = string.format([[
            SELECT ark_char_id, ark_firstname, ark_faction,
                   ark_body_model, ark_body_skin, ark_head_model,
                   ark_hair_bodygroup, ark_hair_submat,
                   ark_eye_submat_left, ark_eye_submat_right,
                   ark_bandeau_submat, ark_skin_color, ark_scale, ark_flex_data
            FROM ark_characters WHERE ark_char_id = %d LIMIT 1;
        ]], charId)

        ArkaiaDB:ArkaiaRunQuery(q, function(rows)
            if not IsValid(ply) then return end
            local c = rows and rows[1]
            if not c then arkMsg(ply, "[ARK] Personnage introuvable.") return end

            local faction      = string.lower(tostring(c.ark_faction or "konoha"))
            local bandeau       = FACTION_BANDEAU[faction] or FACTION_BANDEAU.konoha
            local label         = string.format("%s   (%s)   #%s",
                tostring(c.ark_firstname or "?"), tostring(c.ark_faction or "?"),
                tostring(c.ark_char_id or charId))

            local flex = {}
            if c.ark_flex_data and c.ark_flex_data ~= "" then
                flex = util.JSONToTable(c.ark_flex_data) or {}
            end

            local function sendPayload(main, equipment)
                main      = main or ""
                equipment = equipment or {}
                local eqIds = {}
                for _, itemID in pairs(equipment) do
                    if itemID and itemID ~= "" then eqIds[#eqIds + 1] = tostring(itemID) end
                end

                net.Start("ARK_SAM_ApercuPersoData")
                    net.WriteString(label)
                    net.WriteString(tostring(c.ark_body_model or ""))
                    net.WriteUInt(tonumber(c.ark_body_skin) or 0, 8)
                    net.WriteString(tostring(c.ark_head_model or ""))
                    net.WriteUInt(tonumber(c.ark_hair_bodygroup) or 0, 9)
                    net.WriteFloat(tonumber(c.ark_scale) or 0.804619)
                    net.WriteString(tostring(c.ark_skin_color or ""))
                    net.WriteString(tostring(c.ark_hair_submat or ""))
                    net.WriteString(tostring(c.ark_eye_submat_left or ""))
                    net.WriteString(tostring(c.ark_eye_submat_right or ""))
                    net.WriteString(bandeau)
                    net.WriteString(tostring(c.ark_bandeau_submat or "models/ark_characters/ark_bandeau/ark_bandeau_1"))
                    local n = 0
                    for _ in pairs(flex) do n = n + 1 end
                    net.WriteUInt(n, 8)
                    for name, weight in pairs(flex) do
                        net.WriteString(tostring(name))
                        net.WriteFloat(tonumber(weight) or 0)
                    end
                    -- arme equipee (worldmodel dos) + accessoires equipes
                    net.WriteString(tostring(main))
                    net.WriteUInt(#eqIds, 8)
                    for _, id in ipairs(eqIds) do net.WriteString(id) end
                net.Send(ply)
            end

            -- Inventaire (online OU offline) -> arme principale + accessoires
            if ArkInventory and ArkInventory.Load then
                ArkInventory.Load(charId, function(inv)
                    if not IsValid(ply) then return end
                    sendPayload(inv and inv.main, inv and inv.equipment)
                end)
            else
                sendPayload(nil, nil)
            end
        end)
    end
end

-- ───────────────────────────────────────────────────────────────
-- CLIENT : reconstruit le ClientsideModel (corps + tete + submats +
-- couleur de peau + bodygroup cheveux + flexes) depuis le payload DB,
-- et l'affiche dans une fenetre 3D orbitale.
-- ───────────────────────────────────────────────────────────────
if CLIENT then

    local ApercuFrame

    local function ApplyHairBG(ent, hairBG)
        if not IsValid(ent) or not hairBG then return end
        for i = 0, ent:GetNumBodyGroups() - 1 do
            local bgName = ent:GetBodygroupName(i)
            if bgName and bgName:lower():find("headgear") then
                ent:SetBodygroup(i, ARK_BodygroupCraneNu(hairBG))
                break
            end
        end
    end

    local FALLBACK_MODEL = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"

    local function BuildPreview(p)
        -- NE PAS utiliser util.IsValidModel : faux-negatif cote client si le
        -- modele n'est pas precache (alors qu'il est parfaitement valide).
        -- On tente direct, fallback seulement si ClientsideModel echoue.
        local model = (p.body_model and p.body_model ~= "") and p.body_model or FALLBACK_MODEL

        local body = ClientsideModel(model)
        if not IsValid(body) then
            body = ClientsideModel(FALLBACK_MODEL)
            if not IsValid(body) then return nil end
        end
        body:SetNoDraw(true)
        body:SetLOD(0) -- force le niveau de detail max (sinon LOD bas = rendu degueu)
        -- L'echelle est propre a cet apercu (elle vient de la fiche, pas de
        -- l'habillage) : ARK_HabillerTete ne s'en occupe pas, on la garde ici.
        if p.scale and p.scale ~= 1 then body:SetModelScale(p.scale, 0) end

        local head = nil
        if p.head_model and p.head_model ~= "" then
            head = ClientsideModel(p.head_model, RENDERGROUP_OPAQUE)
            if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
            if IsValid(head) then
                head:SetNoDraw(true)
                head:SetLOD(0)
                head:SetParent(body)
                head:AddEffects(EF_BONEMERGE)
            else
                head = nil
            end
        end

        if IsValid(head) then
            -- Une seule porte pour bandeau, cheveux, yeux, peau et flexes : ce
            -- que la creation gagne apparait ici sans qu'on ait a y repasser.
            -- Pas de `owner` : la fiche est lue en base et le joueur peut etre
            -- hors ligne, il n'y a donc aucune pupille speciale a faire primer.
            local sm = p.subMats
            ARK_HabillerTete(head, body, {
                subMats = {
                    bandeau_base = sm.bandeau_base,
                    bandeau      = sm.bandeau,
                    hair         = sm.hair,
                    -- La fiche stocke les deux yeux separement, la porte commune
                    -- accepte la paire telle quelle.
                    eyes         = { sm.eyes_left, sm.eyes_right },
                },
                skin     = p.skin,
                flexes   = p.flexes,
                hairBG   = p.hairBG,
                bodySkin = p.body_skin,
            })

            head:InvalidateBoneCache()
            head:SetupBones()
        else
            -- Fiche sans tete separee : ARK_HabillerTete exige une tete valide,
            -- le corps resterait avec sa peau et sa coiffure d'usine.
            body:SetSkin(p.body_skin or 0)
            local skinVec = ARK_ToVector and ARK_ToVector(p.skin) or nil
            if skinVec and ARK_ApplyBodySkinColor then
                ARK_ApplyBodySkinColor(body, skinVec)
            end
            ApplyHairBG(body, p.hairBG)
        end

        local fp = { body = body, head = head, ownerIndex = -1, modelName = p.body_model }

        -- Accessoires equipes (chapeau, masque, sac, etc.)
        fp.attach = {}
        for _, id in ipairs(p.equip or {}) do
            local cfg = ArkItemConfig and ArkItemConfig[id]
            if cfg and cfg.model and cfg.model ~= "" then
                local e = ClientsideModel(cfg.model)
                if IsValid(e) then
                    e:SetNoDraw(true)
                    e:SetLOD(0)
                    fp.attach[#fp.attach + 1] = { ent = e, cfg = cfg }
                end
            end
        end

        -- Arme equipee (worldmodel dos)
        if p.main and p.main ~= "" then
            local cfg = ArkItemConfig and ArkItemConfig[p.main]
            if cfg and cfg.backModel and cfg.backModel ~= "" then
                local e = ClientsideModel(cfg.backModel)
                if IsValid(e) then
                    e:SetNoDraw(true)
                    e:SetLOD(0)
                    fp.sword = { ent = e, cfg = cfg }
                end
            end
        end

        return fp
    end

    -- Attache un accessoire sur l'os approprie du corps (mirroir du shop accessoire)
    local function DrawAttachment(body, ent, cfg, camYaw)
        if not (IsValid(ent) and IsValid(body) and cfg) then return end
        local eqType = cfg.equipable

        if eqType == "chapeau" then
            local bone = body:LookupBone("ValveBiped.Bip01_Head1")
            if not bone then return end
            local m = body:GetBoneMatrix(bone)
            if not m then return end
            local bPos, bAng = m:GetTranslation(), m:GetAngles()
            local hp = cfg.hatPos or Vector(5, 2, 0)
            local ha = cfg.hatAng or Angle(90, 0, 0)
            local f, r, u = bAng:Forward(), bAng:Right(), bAng:Up()
            local pos = bPos + f * hp.x + u * hp.y + r * hp.z
            local ang = Angle(bAng)
            ang:RotateAroundAxis(f, ha.p); ang:RotateAroundAxis(r, ha.y); ang:RotateAroundAxis(u, ha.r)
            ent:SetPos(pos); ent:SetAngles(ang); ent:DrawModel()

        elseif eqType == "sac_a_dos" then
            local bone = body:LookupBone("ValveBiped.Bip01_Spine2")
            if not bone then return end
            local m = body:GetBoneMatrix(bone)
            if not m then return end
            local bPos, bAng = m:GetTranslation(), m:GetAngles()
            local bp = cfg.backpackPos or Vector(-47, -1, 0)
            local ba = cfg.backpackAng or Angle(-90, -180, 0)
            local sc = cfg.scale or 1.0
            local f, r, u = bAng:Forward(), bAng:Right(), bAng:Up()
            local pos = bPos + f * bp.x + u * bp.y + r * bp.z
            local ang = Angle(bAng)
            ang:RotateAroundAxis(f, ba.p); ang:RotateAroundAxis(r, ba.y); ang:RotateAroundAxis(u, ba.r)
            local mat = Matrix(); mat:Scale(Vector(sc, sc, sc)); ent:EnableMatrix("RenderMultiply", mat)
            ent:SetPos(pos); ent:SetAngles(ang); ent:DrawModel()

        elseif eqType == "animal" then
            local pos = body:GetPos() + Angle(0, camYaw, 0):Right() * 20
            ent:SetPos(pos); ent:SetAngles(Angle(0, camYaw + 90, 0)); ent:DrawModel()

        else
            local offsetData = ArkAccessories and ArkAccessories.Config
                and ArkAccessories.Config["tMaskOffsets"]
                and ArkAccessories.Config["tMaskOffsets"][cfg.model]
            if not offsetData then return end
            local bone = body:LookupBone(offsetData.sBoneId or "ValveBiped.Bip01_Head1")
            if not bone then return end
            local m = body:GetBoneMatrix(bone)
            if not m then return end
            local bPos, bAng = m:GetTranslation(), m:GetAngles()
            local oP = offsetData.vecPos or Vector(0, 0, 0)
            local oA = offsetData.angAngle or Angle(0, 0, 0)
            local oS = offsetData.vecMatrix or Vector(1, 1, 1)
            local f, r, u = bAng:Forward(), bAng:Right(), bAng:Up()
            local pos = bPos + f * oP.x + u * oP.y + r * oP.z
            local ang = Angle(bAng)
            ang:RotateAroundAxis(r, oA.p); ang:RotateAroundAxis(u, oA.y); ang:RotateAroundAxis(f, oA.r)
            local mat = Matrix(); mat:Scale(oS); ent:EnableMatrix("RenderMultiply", mat)
            ent:SetPos(pos); ent:SetAngles(ang); ent:DrawModel()
        end
    end

    -- Attache l'arme (worldmodel) dans le dos (mirroir cl_kenjutsu_back)
    local function DrawSwordBack(body, ent, cfg)
        if not (IsValid(ent) and IsValid(body) and cfg) then return end
        local bone = body:LookupBone("ValveBiped.Bip01_Spine2") or body:LookupBone("ValveBiped.Bip01_Spine")
        if not bone then return end
        local m = body:GetBoneMatrix(bone)
        if not m then return end
        local pos, ang = m:GetTranslation(), m:GetAngles()
        local mp = cfg.backPos or Vector(0, 0, 0)
        local ma = cfg.backAng or Angle(0, 0, 0)
        local off = pos + ang:Forward() * mp.x + ang:Right() * mp.y + ang:Up() * mp.z
        ang:RotateAroundAxis(ang:Up(), ma.y)
        ang:RotateAroundAxis(ang:Right(), ma.p)
        ang:RotateAroundAxis(ang:Forward(), ma.r)
        if cfg.backScale then
            local mat = Matrix(); mat:Scale(Vector(cfg.backScale, cfg.backScale, cfg.backScale))
            ent:EnableMatrix("RenderMultiply", mat)
        end
        ent:SetPos(off); ent:SetAngles(ang); ent:DrawModel()
    end

    local function OpenApercu(p)
        local fp = BuildPreview(p)
        if not fp then
            chat.AddText(Color(255, 120, 120), "[Arkaïa] Aperçu impossible : modèle du personnage introuvable.")
            return
        end

        if IsValid(ApercuFrame) then ApercuFrame:Remove() end

        local sc = math.min(ScrW() / 1920, ScrH() / 1080)
        local function R(v) return math.floor(v * sc) end

        local frame = vgui.Create("DFrame")
        frame:SetSize(R(520), R(660))
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()
        frame:SetDraggable(true)
        ApercuFrame = frame

        function frame:Paint(w, h)
            draw.RoundedBox(R(10), 0, 0, w, h, _CP[1])
            draw.RoundedBox(R(10), 0, 0, w, R(50), _CP[2])
            draw.SimpleText("APERÇU PERSONNAGE", "DermaLarge", R(18), R(25),
                _CP[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.label or "", "DermaDefaultBold", R(18), R(62),
                _CP[4], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local close = vgui.Create("DButton", frame)
        close:SetSize(R(34), R(30))
        close:SetPos(frame:GetWide() - R(42), R(10))
        close:SetText("")
        function close:Paint(w, h)
            local col = self:IsHovered() and Color(200, 70, 70) or Color(120, 60, 60)
            draw.RoundedBox(R(6), 0, 0, w, h, col)
            draw.SimpleText("✕", "DermaDefaultBold", w / 2, h / 2, color_white,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        close.DoClick = function() frame:Remove() end

        local view = vgui.Create("DPanel", frame)
        view:SetPos(R(14), R(82))
        view:SetSize(frame:GetWide() - R(28), frame:GetTall() - R(96))
        view.yaw  = 0
        view.dist = R(78)

        function view:Paint(w, h)
            draw.RoundedBox(R(8), 0, 0, w, h, _CP[5])
            if not (ARK_IsFakePlayerValid and ARK_IsFakePlayerValid(fp)) then return end

            local center = Vector(0, 0, 38)
            local camPos = Vector(self.dist, 0, 44)
            local camAng = (center - camPos):Angle()
            local x, y   = self:LocalToScreen(0, 0)

            cam.Start3D(camPos, camAng, 45, x, y, w, h, 5, 4096)
                render.SuppressEngineLighting(true)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)
                -- Lumiere directionnelle (pas fullbright) -> ombrage + details visibles
                render.SetAmbientLight(0.3, 0.3, 0.3)
                render.SetModelLighting(BOX_TOP,    1.0, 1.0, 1.0)
                render.SetModelLighting(BOX_FRONT,  0.8, 0.8, 0.8)
                render.SetModelLighting(BOX_RIGHT,  0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_LEFT,   0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
                render.SetModelLighting(BOX_BACK,   0.2, 0.2, 0.2)
                ARK_DrawFakePlayer(fp, Vector(0, 0, 0), Angle(0, self.yaw, 0), "idle_all_01")
                for _, a in ipairs(fp.attach or {}) do
                    DrawAttachment(fp.body, a.ent, a.cfg, self.yaw)
                end
                if fp.sword then DrawSwordBack(fp.body, fp.sword.ent, fp.sword.cfg) end
                render.SuppressEngineLighting(false)
            cam.End3D()
        end

        function view:OnMousePressed()
            self.dragging = true
            self.lastX = gui.MouseX()
        end
        function view:OnMouseReleased() self.dragging = false end
        function view:Think()
            if self.dragging then
                if not input.IsMouseDown(MOUSE_LEFT) then self.dragging = false return end
                local mx = gui.MouseX()
                self.yaw = self.yaw + (mx - self.lastX) * 0.6
                self.lastX = mx
            end
        end
        function view:OnMouseWheeled(d)
            self.dist = math.Clamp(self.dist - d * R(8), R(40), R(170))
            return true
        end

        local hint = vgui.Create("DLabel", view)
        hint:SetText("Glisser = tourner   •   Molette = zoom")
        hint:SetFont("DermaDefault")
        hint:SetTextColor(Color(150, 140, 125))
        hint:SizeToContents()
        hint:SetPos(R(10), view:GetTall() - R(22))

        function frame:OnRemove()
            for _, a in ipairs(fp.attach or {}) do
                if IsValid(a.ent) then a.ent:Remove() end
            end
            if fp.sword and IsValid(fp.sword.ent) then fp.sword.ent:Remove() end
            if ARK_RemoveFakePlayer then ARK_RemoveFakePlayer(fp) end
            if ApercuFrame == self then ApercuFrame = nil end
        end
    end

    net.Receive("ARK_SAM_ApercuPersoData", function()
        local p = {}
        p.label      = net.ReadString()
        p.body_model = net.ReadString()
        p.body_skin  = net.ReadUInt(8)
        p.head_model = net.ReadString()
        p.hairBG     = net.ReadUInt(9)
        p.scale      = net.ReadFloat()
        p.skin       = net.ReadString()
        p.subMats = {
            hair         = net.ReadString(),
            eyes_left    = net.ReadString(),
            eyes_right   = net.ReadString(),
            bandeau      = net.ReadString(),
            bandeau_base = net.ReadString(),
        }
        local n = net.ReadUInt(8)
        local flexes = {}
        for _ = 1, n do
            local name = net.ReadString()
            flexes[name] = net.ReadFloat()
        end
        p.flexes = flexes
        p.main = net.ReadString()
        local en = net.ReadUInt(8)
        p.equip = {}
        for _ = 1, en do p.equip[#p.equip + 1] = net.ReadString() end
        OpenApercu(p)
    end)
end

command.set_category("Arkaia")

command.new("apercuperso")
    :Aliases("arkapercu", "voirperso", "previewperso")
    :SetPermission("ark_apercu_perso", "admin")
    :Help("Aperçu 3D d'un personnage (online ou offline). Sélectionne le joueur puis le personnage.")
    :AddArg("ark_steamid64", { hint = "joueur", allow_higher_target = true })
    :AddArg("ark_id_character", { hint = "personnage", allow_higher_target = true })
    :OnExecute(function(ply, steamID64, charId)
        if not SERVER then return end
        if not IsValid(ply) then arkMsg(ply, "[ARK] Commande in-game uniquement.") return end
        ARK_SAM_SendApercuPerso(ply, charId)
    end)
:End()

