-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/cl_faussaire.lua









KvnFx = KvnFx or {}
local F = KvnFx
local OP = F.OP
local C = F.Config


local filePortraits = {}
local rtPortrait

local function mettreEnFile(modele, l, h, rappel)
    filePortraits[#filePortraits + 1] = { modele = modele, l = l or 312, h = h or 400, rappel = rappel }
end


local function fondPhoto(l, h)
    cam.Start2D()
        surface.SetDrawColor(214, 222, 230)
        surface.DrawRect(0, 0, l, h)
        for i = 0, 20 do
            local a = 40 - i * 2
            surface.SetDrawColor(236, 241, 245, a)
            local r = l * 0.2 + i * l * 0.03
            draw.NoTexture()
            surface.DrawRect(l / 2 - r, h * 0.12, r * 2, h * 0.5)
        end
    cam.End2D()
end

local function photographier(tache)
    local ent = ClientsideModel(tache.modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then tache.rappel(nil) return end
    ent:SetNoDraw(true)
    ent:SetPos(Vector(0, 0, 0))
    ent:SetAngles(Angle(0, 0, 0))
    local seq = ent:LookupSequence("idle_all_01")
    if seq and seq >= 0 then ent:ResetSequence(seq) ent:SetCycle(0.1) end
    ent:SetupBones()
    local tete = ent:LookupBone("ValveBiped.Bip01_Head1")
    local pt = tete and ent:GetBonePosition(tete) or Vector(0, 0, 64)
    if pt == ent:GetPos() then pt = Vector(0, 0, 64) end
    local vise = pt + Vector(0, 0, -3.5)
    local camPos = vise + Vector(70, 0, 3)
    local l, h = tache.l, tache.h

    rtPortrait = rtPortrait or GetRenderTargetEx("kvn_fx_portrait", 512, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 2, 0, IMAGE_FORMAT_RGBA8888)
    render.PushRenderTarget(rtPortrait, 0, 0, l, h)
        render.Clear(214, 222, 230, 255, true, true)
        fondPhoto(l, h)
        local largeur = 18.5
        local fov = math.deg(2 * math.atan((largeur / 2) / 70))
        cam.Start3D(camPos, (vise - camPos):Angle(), fov, 0, 0, l, h, 5, 400)
            render.SuppressEngineLighting(true)
            render.SetLightingOrigin(pt)
            render.ResetModelLighting(0.32, 0.33, 0.35)
            render.SetModelLighting(BOX_FRONT, 0.95, 0.93, 0.9)
            render.SetModelLighting(BOX_TOP, 0.55, 0.55, 0.56)
            render.SetModelLighting(BOX_LEFT, 0.45, 0.45, 0.48)
            render.SetModelLighting(BOX_RIGHT, 0.7, 0.68, 0.66)
            render.SetLocalModelLights()
            ent:DrawModel()
            render.SuppressEngineLighting(false)
        cam.End3D()
        local brut = render.Capture({ format = "jpeg", quality = 90, x = 0, y = 0, w = l, h = h })
    render.PopRenderTarget()
    ent:Remove()
    tache.rappel(brut and ("data:image/jpeg;base64," .. string.gsub(util.Base64Encode(brut), "\n", "")) or nil)
end

hook.Add("PostRender", "KvnFx_Portraits", function()
    local tache = table.remove(filePortraits, 1)
    if not tache then return end
    local ok, err = pcall(photographier, tache)
    if not ok then ErrorNoHalt("[Kaven Faussaire] portrait : " .. tostring(err) .. "\n") tache.rappel(nil) end
end)


local cachePortraits = {}
function F.Portrait(modele, rappel, l, h)
    if not modele or modele == "" then rappel(nil) return end
    local cle = modele .. "|" .. (l or 312) .. "x" .. (h or 400)
    if cachePortraits[cle] then rappel(cachePortraits[cle]) return end
    util.PrecacheModel(modele)
    mettreEnFile(modele, l, h, function(d)
        if d then cachePortraits[cle] = d end
        rappel(d)
    end)
end



local fabriques = {}
local CARTE_L, CARTE_H = 1024, 646

function F.TextureCarte(nom, donnees, rappel)
    if not F.PageHTML then rappel(nil) return end
    local rt = GetRenderTargetEx("kvn_fx_carte_" .. nom, CARTE_L, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGBA8888)
    local mat = CreateMaterial("kvn_fx_carte_" .. nom .. "_m", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 })
    if IsValid(fabriques[nom]) then fabriques[nom]:Remove() end
    local h = vgui.Create("DHTML")
    fabriques[nom] = h
    h:SetSize(1240, 782)
    h:SetPos(-5000, -5000)
    h:SetPaintedManually(true)
    h:SetMouseInputEnabled(false)
    h:SetKeyboardInputEnabled(false)
    h:SetAllowLua(false)
    local fini = false
    local function copier()
        if fini or not IsValid(h) then return end
        fini = true
        h:UpdateHTMLTexture()
        local m = h:GetHTMLMaterial()
        if not m then rappel(nil) h:Remove() return end
        local tex = m:GetTexture("$basetexture")
        local u1, v1 = 1240 / tex:Width(), 782 / tex:Height()
        hook.Add("PostRender", "KvnFx_Carte_" .. nom, function()
            hook.Remove("PostRender", "KvnFx_Carte_" .. nom)
            render.PushRenderTarget(rt)
                render.Clear(0, 0, 0, 0, true)
                cam.Start2D()
                    render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
                    surface.SetMaterial(m)
                    surface.SetDrawColor(255, 255, 255)
                    surface.DrawTexturedRectUV(0, 0, CARTE_L, CARTE_H, 0, 0, u1, v1)
                    render.OverrideBlend(false)
                cam.End2D()
            render.PopRenderTarget()
            if IsValid(h) then h:Remove() end
            rappel(mat, CARTE_L / CARTE_L, CARTE_H / 1024)
        end)
    end
    h:AddFunction("gmod", "action", function(n)
        if n == "carte_prete" then timer.Simple(0.35, copier) end
    end)
    h:AddFunction("gmod", "son", function() end)
    h.OnDocumentReady = function(self)
        self:RunJavascript("document.documentElement.style.zoom=1;KP.carte(" .. util.TableToJSON(donnees) .. ")")
        timer.Simple(4, copier)
    end
    h:SetHTML(F.PageHTML())
end


F.MaCouverture = F.MaCouverture or nil
local ecartHorloge = 0

local function carteDepuis(t, rappel)
    F.Portrait(t.photo_modele or (LocalPlayer():GetModel()), function(photo)
        local d = table.Copy(t)
        d.photo = photo
        d.face = "recto"
        rappel(d)
    end)
end

F.Recevoir[OP.COUVERTURE] = function(t)
    ecartHorloge = (t.maintenant or os.time()) - os.time()
    if not t.active then
        F.MaCouverture = nil
        F.MaCarte = nil
        return
    end
    F.MaCouverture = t

    local moi = LocalPlayer()
    t.photo_modele = IsValid(moi) and moi:GetModel() or nil
    if KvnCarte then return end
    timer.Simple(0.5, function()
        moi = LocalPlayer()
        if not IsValid(moi) then return end
        t.photo_modele = moi:GetModel()
        carteDepuis(t, function(d)
            F.TextureCarte("moi", d, function(mat, u1, v1) F.MaCarte = mat and { mat = mat, u1 = u1, v1 = v1 } or nil end)
        end)
    end)
end

F.Recevoir[OP.PRESSING] = function(t)
    F.DernierPressing = t
    hook.Run("KvnFx_Pressing", t)
end


surface.CreateFont("KvnFx.Pastille", { font = "Kaven Texte Fort", size = math.max(14, math.floor(ScrH() / 1080 * 16)), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnFx.PastilleT", { font = "Kaven Texte Moyen", size = math.max(14, math.floor(ScrH() / 1080 * 16)), weight = 400, antialias = true, extended = true })
hook.Add("HUDPaint", "KvnFx_Pastille", function()
    local c = F.MaCouverture
    if not c or not c.fin then return end
    local reste = c.fin - (os.time() + ecartHorloge)
    if reste < 0 then return end
    local nom = (string.match(c.prenoms or "", "^[^,]+") or "") .. " " .. (c.nom or "")
    local t = string.format("%02d:%02d", math.floor(reste / 60), reste % 60)
    surface.SetFont("KvnFx.Pastille")
    local w1 = surface.GetTextSize(nom)
    surface.SetFont("KvnFx.PastilleT")
    local w2 = surface.GetTextSize(t)
    local k = math.max(0.8, ScrH() / 1080)
    local pad, gap = 12 * k, 10 * k
    local w, h = pad * 2 + w1 + gap + w2 + 16 * k, 30 * k
    local x, y = ScrW() / 2 - w / 2, 10 * k
    draw.RoundedBox(h / 2, x, y, w, h, Color(20, 30, 36, 200))
    local urgent = reste < 300
    draw.RoundedBox(4 * k, x + pad, y + h / 2 - 4 * k, 8 * k, 8 * k, urgent and Color(240, 106, 90) or Color(224, 138, 111))
    draw.SimpleText(nom, "KvnFx.Pastille", x + pad + 16 * k, y + h / 2, Color(244, 247, 243), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(t, "KvnFx.PastilleT", x + w - pad, y + h / 2, urgent and Color(248, 170, 150) or Color(190, 204, 208), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)


local vue
F.Recevoir[OP.CARTE_VUE] = function(t)
    local de = Entity(tonumber(t.de) or 0)
    local carte = t.carte or {}
    carteDepuis(carte, function(d)
        F.TextureCarte("vue", d, function(mat, u1, v1)
            if not mat then return end
            vue = { mat = mat, u1 = u1, v1 = v1, debut = RealTime(), de = IsValid(de) and de:Nick() or "Quelqu'un" }
            surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
        end)
    end)
end

hook.Add("HUDPaint", "KvnFx_CarteVue", function()
    if not vue then return end
    local t = RealTime() - vue.debut
    if t > 7 then vue = nil return end
    local a = math.Clamp(t / 0.25, 0, 1) * math.Clamp((7 - t) / 0.4, 0, 1)
    local k = ScrH() / 1080
    local w = 520 * k
    local h = w * 782 / 1240
    local x, y = ScrW() / 2 - w / 2, ScrH() - h - 120 * k + (1 - a) * 40 * k
    draw.RoundedBox(22 * k, x - 2, y + 8 * k, w + 4, h, Color(0, 0, 0, 90 * a))
    surface.SetMaterial(vue.mat)
    surface.SetDrawColor(255, 255, 255, 255 * a)
    surface.DrawTexturedRectUV(x, y, w, h, 0, 0, vue.u1, vue.v1)
    draw.SimpleTextOutlined(vue.de .. " te montre ses papiers", "KvnFx.Pastille", ScrW() / 2, y - 18 * k, Color(244, 247, 243, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(7, 17, 21, 180 * a))
end)


hook.Add("InitPostEntity", "KvnFx_Demarrer", function()
    timer.Simple(3.5, function() F.Envoyer(OP.PRESSING_DEMANDE, {}) end)
end)

