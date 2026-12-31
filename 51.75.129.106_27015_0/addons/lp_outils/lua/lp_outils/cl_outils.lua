-- oink.industries
-- lua source: addons/lp_outils/lua/lp_outils/cl_outils.lua
--[[-------------------------------------------------------------------------
    lp_outils : client (affichage uniquement)
    - dessin des modèles en main (vue à la première personne et monde)
    - fils du taser, étincelles sur la personne neutralisée
    - effets à l'écran de la personne neutralisée (éclair blanc, flou, tremblement)
    - indicateur au-dessus d'un joueur qui parle au mégaphone
    - lp_outils_reglage : réglage de la position des modèles en main (superadmin)
---------------------------------------------------------------------------]]
local O = LPOutils
local CT = O.Config.Taser
local CM = O.Config.Megaphone

---------------------------------------------------------------- modèles en main
local modeles = {}
local function modele(chemin)
    local m = modeles[chemin]
    if IsValid(m) then return m end
    m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    modeles[chemin] = m
    return m
end

-- repère (pos, ang) + réglage { x avant, y gauche, z haut, angles } ; le point « ancre » du modèle
-- est posé sur le repère. Renvoie la position monde du point « bouche » (modèle) si demandée.
function O.Dessiner(chemin, pos, ang, reglage, ancre, bouche)
    local m = modele(chemin)
    if not m then return end
    local a = Angle(ang.p, ang.y, ang.r)
    a:RotateAroundAxis(a:Right(), -(reglage.tangage or 0))
    a:RotateAroundAxis(a:Up(), reglage.lacet or 0)
    a:RotateAroundAxis(a:Forward(), reglage.roulis or 0)
    local F, R, U = a:Forward(), a:Right(), a:Up()
    local p = pos + F * (reglage.x or 0) - R * (reglage.y or 0) + U * (reglage.z or 0)
    if ancre then p = p - (F * ancre.x - R * ancre.y + U * ancre.z) end
    m:SetPos(p)
    m:SetAngles(a)
    m:SetupBones()
    m:DrawModel()
    if bouche then return p + F * bouche.x - R * bouche.y + U * bouche.z end
end

-- Placement « comme une arme » : le moteur tient un pistolet invisible (c_pistol à la 1re personne,
-- w_pistol vu par les autres, collés à la main comme n'importe quelle arme TFA). Le point « Ancre » de
-- notre modèle est posé sur la bouche de ce pistolet (attache « muzzle »), dans le même axe.
local function bouchePistolet(ent)
    ent:SetupBones()
    local id = ent:LookupAttachment("muzzle")
    if not id or id <= 0 then id = 1 end
    return ent:GetAttachment(id)
end

-- 1re personne : la position renvoyée par vm:GetAttachment() est « corrigée » par le moteur pour les effets
-- dessinés dans le monde (champ de vision différent) : inutilisable pour dessiner AVEC les bras. On calcule
-- donc la bouche à partir de l'os de la main (non corrigé) et du lien main → bouche du modèle, mesuré une
-- fois sur une copie du modèle de vue (pose de repos), où l'attache n'est pas corrigée.
local liens = {}
local function lienMainBouche(mdl)
    local l = liens[mdl]
    if l ~= nil then return l or nil end
    l = false
    local e = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if IsValid(e) then
        e:SetNoDraw(true)
        e:SetPos(vector_origin)
        e:SetAngles(angle_zero)
        local seq = e:LookupSequence("idle01")
        if seq and seq >= 0 then e:ResetSequence(seq) e:SetCycle(0) end
        e:SetupBones()
        local ib = e:LookupBone("ValveBiped.Bip01_R_Hand")
        local mh = ib and e:GetBoneMatrix(ib)
        local id = e:LookupAttachment("muzzle")
        local at = id and id > 0 and e:GetAttachment(id)
        if mh and at then
            local mm = Matrix()
            mm:SetTranslation(at.Pos)
            mm:SetAngles(at.Ang)
            l = mh:GetInverseTR() * mm
        end
        e:Remove()
    end
    liens[mdl] = l
    return l or nil
end

function O.DessinerVue(vm, chemin, reglage, ancre, bouche)
    vm:SetupBones()
    local lien = lienMainBouche(vm:GetModel() or "")
    local ib = lien and vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local mh = ib and vm:GetBoneMatrix(ib)
    if mh then
        local m = mh * lien
        return O.Dessiner(chemin, m:GetTranslation(), m:GetAngles(), reglage, ancre, bouche)
    end
    local at = bouchePistolet(vm)                          -- secours
    if not at then return end
    return O.Dessiner(chemin, at.Pos, at.Ang, reglage, ancre, bouche)
end

-- monde : sur la bouche du w_pistol tenu par le joueur ; posé au sol : à la place de l'entité
function O.DessinerMonde(wep, chemin, reglage, ancre, bouche)
    local p = wep:GetOwner()
    if IsValid(p) and p:IsPlayer() then
        local at = bouchePistolet(wep)
        if at then return O.Dessiner(chemin, at.Pos, at.Ang, reglage, ancre, bouche) end
        return
    end
    return O.Dessiner(chemin, wep:GetPos(), wep:GetAngles(), { x = 0, y = 0, z = 0 }, nil, bouche)
end

-- le pistolet du modèle de vue est rendu transparent (render.SetBlend(0) dans PreDrawViewModel) ;
-- les mains sont dessinées avant SWEP:PostDrawViewModel : on rend l'opacité juste avant elles
hook.Add("PreDrawPlayerHands", "LPOutils", function(_, _, _, w)
    if IsValid(w) and w.LPOutil then render.SetBlend(1) end
end)

---------------------------------------------------------------- fils du taser
local fils = {}
local FIL = Material("cable/cable2")
local NOIR = Color(30, 30, 30)
local OS_DARDS = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Pelvis" }

net.Receive("LPOutils.Fils", function()
    local att, pos, cible, touche = net.ReadEntity(), net.ReadVector(), net.ReadEntity(), net.ReadBool()
    if not IsValid(att) then return end
    local t = CurTime()
    fils[#fils + 1] = { att = att, pos = pos, cible = IsValid(cible) and cible or nil, touche = touche,
                        fin = t + (touche and CT.FilsDuree or 1.2), debut = t }
    -- étincelles à l'impact
    local ed = EffectData()
    ed:SetOrigin(pos)
    ed:SetNormal((att:EyePos() - pos):GetNormalized())
    util.Effect(touche and "StunstickImpact" or "ManhackSparks", ed, true, true)
    if #fils > 24 then table.remove(fils, 1) end
end)

-- départ des fils : bouche du modèle en main (calculée au dessin), sinon devant le joueur
local function depart(att)
    local w = att:GetActiveWeapon()
    if att == LocalPlayer() and not att:ShouldDrawLocalPlayer() then
        local f, r, u = att:EyeAngles():Forward(), att:EyeAngles():Right(), att:EyeAngles():Up()
        return att:EyePos() + f * 18 + r * 5 - u * 5
    end
    if IsValid(w) and w:GetClass() == "lp_taser" and w.LPBoucheMonde and (w.LPBoucheT or 0) > CurTime() - 0.2 then
        return w.LPBoucheMonde
    end
    return att:EyePos() + att:GetAimVector() * 20 - Vector(0, 0, 18)
end

local function arrivee(f, i)
    local c = f.cible
    if IsValid(c) and c:Alive() then
        local id = c:LookupBone(OS_DARDS[i])
        local p = id and c:GetBonePosition(id)
        if p then return p end
    end
    return f.pos + Vector(0, 0, (i - 1) * -6)
end

local function fil(a, b, tombe, ecart)
    local n = 10
    render.StartBeam(n + 1)
    for k = 0, n do
        local u = k / n
        local p = LerpVector(u, a, b) + ecart * u - Vector(0, 0, math.sin(u * math.pi) * tombe)
        render.AddBeam(p, 0.35, u * 4, NOIR)
    end
    render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "LPOutils.Fils", function(profondeur, ciel)
    if profondeur or ciel or #fils == 0 then return end
    local t = CurTime()
    render.SetMaterial(FIL)
    for i = #fils, 1, -1 do
        local f = fils[i]
        if t > f.fin or not IsValid(f.att) then
            table.remove(fils, i)
        else
            local a = depart(f.att)
            local manque = not f.touche
            local tombe = manque and math.min(40, (t - f.debut) * 60) or 3
            for k = 1, 2 do
                local b = arrivee(f, k)
                fil(a, b, tombe + a:Distance(b) * 0.02, Vector(0, 0, k == 1 and 0.6 or -0.6))
            end
        end
    end
end)

---------------------------------------------------------------- personnes neutralisées : arcs électriques
local function tase(ply) return LPReddition and ply:GetNW2Int("LP_Reddition", 0) == LPReddition.TASE end

timer.Create("LPOutils.Arcs", 0.25, 0, function()
    if not LPReddition then return end
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local t, ep = CurTime(), moi:EyePos()
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Int("LP_Reddition", 0) == LPReddition.TASE and not p:IsDormant()
            and t - p:GetNW2Float("LP_RedditionDebut", 0) < 5 and p:GetPos():DistToSqr(ep) < 1500 * 1500 then
            local ed = EffectData()
            ed:SetEntity(p)
            ed:SetMagnitude(2)
            ed:SetScale(1)
            util.Effect("TeslaHitboxes", ed, true, true)
            if math.random() < 0.5 then
                local id = p:LookupBone(OS_DARDS[math.random(1, 2)])
                local pos = id and p:GetBonePosition(id)
                if pos then
                    local e2 = EffectData()
                    e2:SetOrigin(pos)
                    e2:SetMagnitude(1)
                    e2:SetScale(1)
                    e2:SetRadius(2)
                    util.Effect("Sparks", e2, true, true)
                end
            end
        end
    end
end)

---------------------------------------------------------------- écran de la personne neutralisée
local debutTase = 0
hook.Add("RenderScreenspaceEffects", "LPOutils.Tase", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or not tase(moi) then debutTase = 0 return end
    local t = CurTime()
    local d0 = moi:GetNW2Float("LP_RedditionDebut", t)
    if debutTase ~= d0 then
        debutTase = d0
        util.ScreenShake(moi:GetPos(), 4, 25, math.max(1, moi:GetNW2Float("LP_RedditionFin", t) - t - 1), 64)
    end
    local fin = moi:GetNW2Float("LP_RedditionFin", t)
    local k = math.Clamp((fin - t) / math.max(0.1, fin - d0), 0, 1)
    DrawMotionBlur(0.15, 0.85 * k, 0.01)
    local impulsion = (t * 19) % 1 < 0.3 and 1 or 0
    DrawColorModify({
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.03 * impulsion * k,
        ["$pp_colour_brightness"] = 0.04 * impulsion * k, ["$pp_colour_contrast"] = 1,
        ["$pp_colour_colour"] = 1 - 0.6 * k, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    })
end)

hook.Add("HUDPaint", "LPOutils.Tase", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or not tase(moi) then return end
    local t = CurTime()
    local e = t - moi:GetNW2Float("LP_RedditionDebut", t)
    if e < 0.6 then                                       -- éclair blanc de la décharge
        surface.SetDrawColor(255, 255, 255, 230 * (1 - e / 0.6))
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end
end)

---------------------------------------------------------------- mégaphone : indicateur au-dessus de la tête
local ARC = Color(240, 200, 60)
hook.Add("PostPlayerDraw", "LPOutils.Megaphone", function(p)
    if not p:IsSpeaking() then return end
    local w = p:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "lp_megaphone" then return end
    local pos = p:GetPos() + Vector(0, 0, p:OBBMaxs().z + 12)
    local v = p:VoiceVolume() or 0
    cam.Start3D2D(pos, Angle(0, EyeAngles().y - 90, 90), 0.12)
        draw.NoTexture()
        surface.SetDrawColor(ARC.r, ARC.g, ARC.b, 255)
        surface.DrawRect(-34, -8, 16, 16)
        surface.DrawPoly({ { x = -18, y = -8 }, { x = -4, y = -20 }, { x = -4, y = 20 }, { x = -18, y = 8 } })
        for i = 1, 3 do
            local r = 8 + i * 9
            local a = (v * 4 > i * 0.33) and 255 or 70
            surface.SetDrawColor(ARC.r, ARC.g, ARC.b, a)
            local px, py
            for k = -6, 6 do
                local ang2 = math.rad(k * 7)
                local x, y = math.cos(ang2) * r, math.sin(ang2) * r
                if px then surface.DrawLine(px, py, x, y) surface.DrawLine(px, py + 1, x, y + 1) end
                px, py = x, y
            end
        end
    cam.End3D2D()
end)

---------------------------------------------------------------- mégaphone : voix « haut-parleur »
local function aLeMegaphone(p)
    local w = p:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "lp_megaphone"
end

-- déclic au début et à la fin de chaque prise de parole au mégaphone (entendu autour du parleur)
hook.Add("PlayerStartVoice", "LPOutils.Megaphone", function(p)
    if IsValid(p) and aLeMegaphone(p) then p:EmitSound(CM.Sons.On, 70, 100, 0.6) end
end)
hook.Add("PlayerEndVoice", "LPOutils.Megaphone", function(p)
    if IsValid(p) and aLeMegaphone(p) then p:EmitSound(CM.Sons.Off, 65, 100, 0.6) end
end)

timer.Remove("LPOutils.MegaphoneVoix")   -- retire l'ancien filtre lors d'un rechargement Lua

---------------------------------------------------------------- diagnostic de la vue à la 1re personne
-- lp_outils_diag (console, taser ou mégaphone en main) : modèle des bras, animation, attaches
concommand.Add("lp_outils_diag", function()
    local lp = LocalPlayer()
    local w = IsValid(lp) and lp:GetActiveWeapon()
    local vm = IsValid(lp) and lp:GetViewModel()
    print("[lp_outils] diagnostic " .. (O.Version or "?"))
    print("  arme : " .. (IsValid(w) and w:GetClass() or "aucune") .. "  modèle de vue attendu : " .. (IsValid(w) and tostring(w.ViewModel) or "-"))
    if not IsValid(vm) then print("  pas de modèle de vue") return end
    local function sur(f, ...) local ok, v = pcall(f, ...) if ok and v ~= nil then return tostring(v) end return "(rien)" end
    local seq = vm:GetSequence()
    print("  modèle de vue : " .. sur(vm.GetModel, vm) .. "  séquence " .. sur(vm.GetSequence, vm)
        .. " (" .. sur(vm.GetSequenceName, vm, seq or 0) .. ")  avancement " .. sur(vm.GetCycle, vm)
        .. "  vitesse " .. sur(vm.GetPlaybackRate, vm) .. "  os " .. sur(vm.GetBoneCount, vm))
    local h = lp:GetHands()
    print("  mains : " .. (IsValid(h) and (sur(h.GetModel, h) .. "  parent " .. sur(h.GetParent, h)) or "aucune"))
    vm:SetupBones()
    local id = vm:LookupAttachment("muzzle")
    local at = id and id > 0 and vm:GetAttachment(id)
    local e, a = EyePos(), EyeAngles()
    if at then
        local lpos = WorldToLocal(at.Pos, at.Ang, e, a)
        print(string.format("  attache muzzle n°%d : devant %.1f  gauche %.1f  haut %.1f (par rapport aux yeux)", id, lpos.x, lpos.y, lpos.z))
    else
        print("  attache muzzle : introuvable")
    end
    local lien = lienMainBouche(vm:GetModel() or "")
    local ib = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = ib and vm:GetBoneMatrix(ib)
    if m and lien then
        local mb = m * lien
        local lpos = WorldToLocal(mb:GetTranslation(), mb:GetAngles(), e, a)
        print(string.format("  bouche recalculée : devant %.1f  gauche %.1f  haut %.1f", lpos.x, lpos.y, lpos.z))
    else
        print("  bouche recalculée : impossible (lien main → bouche introuvable)")
    end
    if m then
        local lpos = WorldToLocal(m:GetTranslation(), m:GetAngles(), e, a)
        print(string.format("  os main droite : devant %.1f  gauche %.1f  haut %.1f", lpos.x, lpos.y, lpos.z))
    else
        print("  os main droite : introuvable")
    end
    local seqs = {}
    for i, n in pairs(vm:GetSequenceList() or {}) do seqs[#seqs + 1] = i .. "=" .. n end
    print("  séquences : " .. table.concat(seqs, ", "))
end)

---------------------------------------------------------------- réglage (superadmin)
-- lp_outils_reglage : déplace le modèle en main en direct, puis « Copier » donne la ligne à mettre
-- dans lp_outils/sh_config.lua (Config.Taser.Vue, .Monde, Config.Megaphone.Vue, .Monde).
local CHAMPS = {
    { "x", "Avant / arrière", -12, 12 }, { "y", "Gauche / droite", -12, 12 }, { "z", "Haut / bas", -12, 12 },
    { "tangage", "Tangage (°)", -180, 180 }, { "lacet", "Lacet (°)", -180, 180 }, { "roulis", "Roulis (°)", -180, 180 },
}

-- vue de l'extérieur pendant le réglage (client seulement, rien n'est envoyé au serveur)
local vueExterieure = false
hook.Add("CalcView", "LPOutils.Reglage", function(ply, pos, ang, fov)
    if not vueExterieure then return end
    -- caméra devant et à droite du joueur, tournée vers sa main droite
    local plat = Angle(0, ang.y, 0)
    local origine = pos + plat:Forward() * 55 + plat:Right() * 28 - Vector(0, 0, 8)
    local vise = pos + plat:Right() * 6 - Vector(0, 0, 14)
    return { origin = origine, angles = (vise - origine):Angle(), fov = fov, drawviewer = true }
end)

concommand.Add("lp_outils_reglage", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:IsSuperAdmin() then return end
    local f = vgui.Create("DFrame")
    f:SetTitle("lp_outils : position des modèles en main")
    f:SetSize(440, 460)
    f:SetPos(ScrW() - 460, 80)
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.OnRemove = function() vueExterieure = false end
    local choix = vgui.Create("DComboBox", f)
    choix:Dock(TOP)
    choix:DockMargin(0, 0, 0, 6)
    local cibles = {
        { "Taser : vue (1re personne)", CT.Vue, "Taser.Vue", CT.Monde },
        { "Taser : monde (vu par les autres)", CT.Monde, "Taser.Monde", CT.Vue },
        { "Mégaphone : vue (1re personne)", CM.Vue, "Megaphone.Vue" },
        { "Mégaphone : monde (vu par les autres)", CM.Monde, "Megaphone.Monde" },
    }
    local actuel = cibles[1]
    local lier = vgui.Create("DCheckBoxLabel", f)
    lier:Dock(TOP)
    lier:DockMargin(0, 0, 0, 4)
    lier:SetText("Taser : appliquer les mêmes valeurs à la vue et au monde")
    lier:SetValue(false)
    local ext = vgui.Create("DCheckBoxLabel", f)
    ext:Dock(TOP)
    ext:DockMargin(0, 0, 0, 8)
    ext:SetText("Me voir de l'extérieur (pour régler « monde »)")
    ext:SetValue(false)
    ext.OnChange = function(_, v) vueExterieure = v end
    local curseurs = {}
    for _, c in ipairs(CHAMPS) do
        local sl = vgui.Create("DNumSlider", f)
        sl:Dock(TOP)
        sl:SetText(c[2])
        sl:SetMinMax(c[3], c[4])
        sl:SetDecimals((c[1] == "x" or c[1] == "y" or c[1] == "z") and 1 or 0)
        sl.OnValueChanged = function(_, v)
            v = math.Round(v, 2)
            actuel[2][c[1]] = v
            if actuel[4] and lier:GetChecked() then actuel[4][c[1]] = v end
        end
        curseurs[c[1]] = sl
    end
    local function charger(i)
        actuel = cibles[i]
        for k, sl in pairs(curseurs) do sl:SetValue(actuel[2][k] or 0) end
    end
    for i, c in ipairs(cibles) do choix:AddChoice(c[1], i, i == 1) end
    choix.OnSelect = function(_, _, _, i) charger(i) end
    charger(1)
    local function ligne(r, nom)
        return string.format("%s = { x = %s, y = %s, z = %s, tangage = %s, lacet = %s, roulis = %s },",
            nom, r.x or 0, r.y or 0, r.z or 0, r.tangage or 0, r.lacet or 0, r.roulis or 0)
    end
    local copier = vgui.Create("DButton", f)
    copier:Dock(BOTTOM)
    copier:SetTall(30)
    copier:SetText("Copier les lignes de configuration (vue + monde)")
    copier.DoClick = function()
        local objet = string.match(actuel[3], "^(%a+)%.")
        local C = objet == "Taser" and CT or CM
        local texte = "        " .. ligne(C.Vue, "Vue  ") .. "\n        " .. ligne(C.Monde, "Monde")
        SetClipboardText(texte)
        print("[lp_outils] Config." .. objet .. " :\n" .. texte)
        notification.AddLegacy("Copié : à coller dans Config." .. objet .. " (lp_outils/sh_config.lua)", NOTIFY_GENERIC, 5)
    end
end)

