-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_f4_current/41-f4.lua


KAVEN = KAVEN or {}
KAVEN.F4 = KAVEN.F4 or {}
local F4 = KAVEN.F4
if IsValid(F4.Panel) then F4.Panel:Remove() end
if IsValid(F4.CachedPanel) then F4.CachedPanel:Remove() end
F4.Panel, F4.CachedPanel = nil, nil
hook.Remove("Think", "kaven_f4_prepare")
hook.Remove("PostRenderVGUI", "kaven_f4_prepare")
F4.OpenRequested = false

if F4._wrap and GAMEMODE and GAMEMODE.BaseClass then
    GAMEMODE.ShowSpare1 = GAMEMODE.BaseClass.ShowSpare1
    F4._wrap = nil
end
hook.Remove("InitPostEntity", "kaven_f4_override")
local VERSION = "html-20260923-profil"
F4.Version = VERSION
local function jsString(value) return util.TableToJSON({ tostring(value or "") }):sub(2, -2) end
local function fail(message)
    MsgC(Color(240,106,90), "[KAVEN F4] " .. tostring(message) .. "\n")
    if notification then notification.AddLegacy(tostring(message), NOTIFY_ERROR, 5) end
end

function F4.Fermer()
    F4.OpenRequested = false
    local frame = F4.Panel
    F4.Panel = nil
    if not IsValid(frame) then return end
    for _,crop in pairs(frame.Models or {}) do
        if IsValid(crop.Model) then
            crop.Model.Dragging = false
            crop.Model:MouseCapture(false)
        end
    end
    frame:SetKeyboardInputEnabled(false)
    frame:SetMouseInputEnabled(false)
    frame.HoverKey = nil
    frame:KillFocus()
    if IsValid(frame.HTML) then
        frame.HTML:SetKeyboardInputEnabled(false)
        frame.HTML:SetMouseInputEnabled(false)
        frame.HTML:KillFocus()
        frame.HTML:QueueJavascript("window.KavenF4 && window.KavenF4.setVisible(false);")
        frame.HTML:QueueJavascript("window.KavenF4 && window.KavenF4.navigate('profil');")
    end
    if KAVEN.Profil and KAVEN.Profil.Cacher then KAVEN.Profil.Cacher(frame) end
    frame:SetVisible(false)
end

function F4.Destroy()
    F4.Fermer()
    if IsValid(F4.CachedPanel) then F4.CachedPanel:Remove() end
    F4.Panel, F4.CachedPanel = nil, nil
    hook.Remove("Think", "kaven_f4_prepare")
    hook.Remove("PostRenderVGUI", "kaven_f4_prepare")
    hook.Remove("PostRenderVGUI", "kaven_f4_portraits")
    if F4.Portraits and IsValid(F4.Portraits.panel) then F4.Portraits.panel:Remove() end
end

local function showPrepared(frame)
    if not IsValid(frame) or not frame.Ready then return end
    F4.OpenRequested = false



    local Menus = KAVEN.Menus
    if Menus then
        Menus.FermerAutres("f4")
        frame.MenusAvant = Menus.Ouverts("f4")
    end

    local joueur = LocalPlayer()
    frame.Equipe = IsValid(joueur) and joueur:Team() or nil
    F4.Panel = frame
    frame.F4Released = false
    frame.NextPush = RealTime() + .4
    frame:SetPaintedManually(false)
    frame:SetVisible(true)
    frame:MakePopup()
    frame:MoveToFront()
    frame:SetKeyboardInputEnabled(true)
    frame:SetMouseInputEnabled(true)
    frame.HTML:SetKeyboardInputEnabled(true)
    frame.HTML:SetMouseInputEnabled(true)
    frame.HTML:QueueJavascript("window.KavenF4 && window.KavenF4.setVisible(true);")
    frame.Push()
    if KAVEN.Profil and KAVEN.Profil.Demander then KAVEN.Profil.Demander() end
end


local function placer(panel, ent)
    if not panel.KavenCentre then ent:SetPos(vector_origin) return end
    local c = Vector(panel.KavenCentre)
    c:Rotate(ent:GetAngles())
    ent:SetPos(-c)
end

local function configureModel(panel, path, kind)
    if not isstring(path) or path == "" then
        panel:SetVisible(false)
        return false
    end
    local width,height=math.max(panel:GetWide(),1),math.max(panel:GetTall(),1)
    if panel.KavenPath == path and panel.KavenKind == kind and panel.CamWidth == width and panel.CamHeight == height and IsValid(panel:GetEntity()) then return true end
    local changed = panel.KavenPath ~= path


    if changed and not (util.IsValidModel(path) or file.Exists(path, "GAME")) then panel:SetVisible(false) return false end
    panel.KavenPath, panel.KavenKind = path, kind
    panel.CamWidth,panel.CamHeight=width,height
    if changed then panel:SetModel(path) end
    local ent = panel:GetEntity()
    if not IsValid(ent) then return false end
    local mins, maxs = ent:GetRenderBounds()
    local human = string.StartWith(path, "models/player/") or ent:LookupBone("ValveBiped.Bip01_Head1") ~= nil
    local head
    if human then
        ent:SetupBones()
        local function bonePosition(name)
            local bone=ent:LookupBone(name)
            local matrix=bone and ent:GetBoneMatrix(bone)
            if not matrix then return end
            local position=ent:WorldToLocal(matrix:GetTranslation())
            if math.abs(position.x)<128 and math.abs(position.y)<128 and position.z>-32 and position.z<256 then return position end
        end
        head=bonePosition("ValveBiped.Bip01_Head1") or Vector(0,0,64)
        local left=bonePosition("ValveBiped.Bip01_L_Foot")
        local right=bonePosition("ValveBiped.Bip01_R_Foot")
        local feet=math.min(left and left.z or 0,right and right.z or 0,head.z-32)-4


        mins=Vector(head.x-25,head.y-25,feet)
        maxs=Vector(head.x+25,head.y+25,head.z+12)
        ent:SetRenderBounds(mins,maxs)
    end



    if not human and path:find("/c_[^/]+%.mdl$") then
        ent:SetupBones()
        local lo, hi, n = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge), 0
        for b = 0, ent:GetBoneCount() - 1 do
            local name = ent:GetBoneName(b) or ""
            local matrix = not (name:find("Bip01") or name:find("cam") or name:find("INVALID") or name:find("strap")
                or name:find("_L_") or name:find("_left")) and ent:GetBoneMatrix(b)
            if matrix then
                local q = ent:WorldToLocal(matrix:GetTranslation())
                lo = Vector(math.min(lo.x, q.x), math.min(lo.y, q.y), math.min(lo.z, q.z))
                hi = Vector(math.max(hi.x, q.x), math.max(hi.y, q.y), math.max(hi.z, q.z))
                n = n + 1
            end
        end
        if n > 1 then


            local axe = (hi.x - lo.x) >= (hi.y - lo.y) and "x" or "y"
            local long = hi[axe] - lo[axe]
            local canon
            for b = 0, ent:GetBoneCount() - 1 do
                local name = (ent:GetBoneName(b) or ""):lower()
                local matrix = (name:find("flash") or name:find("muzzle")) and not name:find("left") and ent:GetBoneMatrix(b)
                if matrix then canon = ent:WorldToLocal(matrix:GetTranslation()) break end
            end
            if canon then
                local plus = long * (long > 20 and .5 or .2)
                if math.abs(canon[axe] - hi[axe]) < math.abs(canon[axe] - lo[axe]) then lo[axe] = lo[axe] - plus else hi[axe] = hi[axe] + plus end
            end
            local marge = Vector(4, 4, 4)
            ent:SetRenderBounds(lo - marge, hi + marge)


            panel.KavenCentre = (lo + hi) * .5
            mins, maxs = lo - marge - panel.KavenCentre, hi + marge - panel.KavenCentre
        end
    else
        panel.KavenCentre = nil
    end
    local size = maxs - mins
    local center = (mins + maxs) * .5
    local look = center
    if human and kind ~= "detail" then
        look = head-Vector(0,0,8)
        panel:SetFOV(32)
        local distance=math.max(20*(width/height),18)/math.tan(math.rad(16))
        panel:SetCamPos(look + Vector(distance,0,0))
    else
        local horizontal=math.max(size.x,size.y,8)
        local vertical=math.max(size.z,8)

        local distance=math.max(horizontal,vertical*(width/height))*(panel.KavenCentre and .42 or .55)/math.tan(math.rad(17.5))
        panel:SetFOV(35)
        panel:SetCamPos(look + Vector(distance,distance*.10,distance*.025))
    end
    panel:SetLookAt(look)
    panel:SetAmbientLight(Color(170,185,190))
    panel:SetDirectionalLight(BOX_FRONT, Color(255,245,225))
    panel:SetDirectionalLight(BOX_RIGHT, Color(155,220,235))

    panel.KavenYaw = changed and (human and 12 or panel.KavenCentre and 100 or 28) or panel.KavenYaw or 12
    ent:SetAngles(Angle(0, panel.KavenYaw, 0))
    placer(panel, ent)
    panel.PaintedYaw = panel.KavenYaw
    local seq = ent:LookupSequence("idle_all_01")
    if seq and seq >= 0 then ent:ResetSequence(seq) end
    return true
end












local PORTRAIT, PORTRAIT_VERSION = 128, 1
F4.Portraits = F4.Portraits or {}
local PO = F4.Portraits
PO.rendus = PO.rendus or {}
PO.icones = PO.icones or {}
PO.echecs = PO.echecs or {}

local PORTRAITS_JS = [==[
(function () {
  if (window.KavenF4Portraits) return;
  var portraits = {}, prevu = false;
  function cle(e) { return (e.getAttribute('data-kaven-id') || '') + '\u0001' + (e.getAttribute('data-kaven-model') || ''); }
  function poserSur(e) {
    var p = portraits[cle(e)], img = null;
    for (var n = e.firstElementChild; n; n = n.nextElementSibling) if (n.className === 'kv-portrait') { img = n; break; }
    if (!p) { if (img) e.removeChild(img); return; }
    if (!img) {
      img = document.createElement('img');
      img.className = 'kv-portrait';
      img.alt = '';
      img.draggable = false;
      if (getComputedStyle(e).position === 'static') e.style.position = 'relative';
      e.appendChild(img);
    }
    // la boite du modele 3D d'avant : la case, bord compris ; une icone d'arme y est grandie de 14 %. En CSS (calc), pas
    // en pixels mesures : une case pas encore mise en page (section cachee) donnerait une image de taille nulle.
    var cs = getComputedStyle(e), bl = parseFloat(cs.borderLeftWidth) || 0, bt = parseFloat(cs.borderTopWidth) || 0;
    var f = p.echelle, d = (f - 1) / 2;
    var css = 'position:absolute;left:calc(' + (-bl) + 'px - (100% + ' + 2 * bl + 'px) * ' + d + ');top:calc(' + (-bt) + 'px - (100% + '
      + 2 * bt + 'px) * ' + d + ');width:calc((100% + ' + 2 * bl + 'px) * ' + f + ');height:calc((100% + ' + 2 * bt + 'px) * ' + f
      + ');max-width:none;pointer-events:none';
    if (img.kvCss !== css) { img.kvCss = css; img.style.cssText = css; }
    if (img.getAttribute('src') !== p.url) img.setAttribute('src', p.url);
  }
  function appliquer() {
    prevu = false;
    var l = document.querySelectorAll('[data-kaven-kind="card"]');
    for (var i = 0; i < l.length; i++) poserSur(l[i]);
  }
  function prevoir() { if (!prevu) { prevu = true; requestAnimationFrame(appliquer); } }
  new MutationObserver(prevoir).observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ['data-kaven-model', 'data-kaven-id'] });
  function poser(k, url, echelle) {
    var i = new Image();
    i.onload = function () {
      portraits[k] = { url: url, echelle: echelle || 1 };
      appliquer();
      if (window.kaven && typeof kaven.portrait === 'function') kaven.portrait(k);
    };
    i.src = url;
  }
  // Le meme modele sur noir et sur blanc : ce qui change d'une image a l'autre est ce qu'on voit au travers.
  function matter(k, noir, blanc) {
    var a = new Image(), b = new Image(), n = 0;
    function fin() {
      if (++n < 2) return;
      var w = a.naturalWidth, h = a.naturalHeight;
      if (!w || !h || w !== b.naturalWidth || h !== b.naturalHeight) return;
      var c = document.createElement('canvas'); c.width = w; c.height = h;
      var x = c.getContext('2d');
      x.drawImage(a, 0, 0); var A = x.getImageData(0, 0, w, h);
      x.clearRect(0, 0, w, h); x.drawImage(b, 0, 0);
      var B = x.getImageData(0, 0, w, h).data, d = A.data, pleins = 0;
      for (var i = 0; i < d.length; i += 4) {
        var al = 765 - (B[i] - d[i]) - (B[i + 1] - d[i + 1]) - (B[i + 2] - d[i + 2]);   // 3 x alpha
        if (al < 8) { d[i] = d[i + 1] = d[i + 2] = d[i + 3] = 0; continue; }
        if (al < 765) { var f = 765 / al; d[i] = Math.min(255, d[i] * f); d[i + 1] = Math.min(255, d[i + 1] * f); d[i + 2] = Math.min(255, d[i + 2] * f); }
        d[i + 3] = Math.min(255, Math.round(al / 3));
        if (d[i + 3] > 24) pleins++;
      }
      // presque rien de dessine : pas d'image, la carte garde son modele 3D
      if (pleins < w * h * 0.01) return;
      x.putImageData(A, 0, 0);
      poser(k, c.toDataURL('image/png'), 1);
    }
    a.onload = b.onload = fin;
    a.src = noir; b.src = blanc;
  }
  window.KavenF4Portraits = { poser: poser, matter: matter, nombre: function () { return Object.keys(portraits).length; } };
  prevoir();
})();
]==]


local function atelier()
    if IsValid(PO.panel) then return PO.panel end
    PO.pose = nil
    local p = vgui.Create("DModelPanel")
    p:SetPaintedManually(true)
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    p:SetPos(0, 0)
    p:SetSize(PORTRAIT, PORTRAIT)
    function p:LayoutEntity(ent)
        local yaw = self.KavenYaw or 12
        if self.PaintedYaw ~= yaw then ent:SetAngles(Angle(0, yaw, 0)) placer(self, ent) self.PaintedYaw = yaw end
    end
    PO.panel = p
    return p
end

local rtPortrait


local function capturer(p, fond, photo, verifier)
    rtPortrait = rtPortrait or GetRenderTargetEx("kaven_f4_portrait_v" .. PORTRAIT_VERSION, PORTRAIT, PORTRAIT, RT_SIZE_LITERAL,
        MATERIAL_RT_DEPTH_SEPARATE, 256, 0, IMAGE_FORMAT_BGRA8888)
    render.PushRenderTarget(rtPortrait)
    render.Clear(fond, fond, fond, 255, true, true)
    cam.Start2D()
    local ok, err = pcall(p.PaintManual, p)
    cam.End2D()
    local vide = false
    if ok and verifier then
        vide = true
        render.CapturePixels()
        for x = 6, PORTRAIT - 6, 13 do
            for y = 6, PORTRAIT - 6, 13 do
                local r, g, b = render.ReadPixel(x, y)
                if r and g and b and r + g + b > 6 then vide = false break end
            end
            if not vide then break end
        end
    end
    local png = ok and photo and not vide and render.Capture({ format = "png", x = 0, y = 0, w = PORTRAIT, h = PORTRAIT, alpha = false }) or nil
    render.PopRenderTarget()
    if not ok then MsgN("[KAVEN F4] portrait : " .. tostring(err)) end
    return png, vide
end

local function fichierPortrait(modele, fond)
    return "kaven_f4/portraits/v" .. PORTRAIT_VERSION .. "_" .. util.CRC(modele .. "|" .. (file.Size(modele, "GAME") or 0)) .. "_" .. fond .. ".png"
end



local function portraitModele(modele, rendre)
    local r = PO.rendus[modele]
    if r ~= nil then return r end
    local fn, fb = fichierPortrait(modele, "n"), fichierPortrait(modele, "b")
    local n, b = file.Read(fn, "DATA"), file.Read(fb, "DATA")
    if n and b and #n > 0 and #b > 0 then
        r = { noir = util.Base64Encode(n, true), blanc = util.Base64Encode(b, true) }
        PO.rendus[modele] = r
        return r
    end
    if not rendre then return nil end
    local p = atelier()
    p:SetVisible(true)




    if PO.pose ~= modele then
        if not configureModel(p, modele, "card") then PO.rendus[modele] = false return false end
        PO.pose, PO.poses = modele, 0
    end
    PO.poses = PO.poses + 1
    if PO.poses <= 3 then capturer(p, 0) return nil, true end
    local vide
    n, vide = capturer(p, 0, true, true)
    if vide then
        if PO.poses >= 8 then PO.rendus[modele], PO.pose = false, nil return false end
        return nil, true
    end
    b = n and capturer(p, 255, true)


    if not (n and b) then
        PO.echecs[modele] = (PO.echecs[modele] or 0) + 1
        if PO.echecs[modele] >= 3 then PO.rendus[modele], PO.pose = false, nil return false end
        return nil, true
    end
    PO.pose = nil
    file.CreateDir("kaven_f4")
    file.CreateDir("kaven_f4/portraits")
    file.Write(fn, n)
    file.Write(fb, b)
    r = { noir = util.Base64Encode(n, true), blanc = util.Base64Encode(b, true) }
    PO.rendus[modele] = r
    return r, true
end


local function iconeDe(id)
    local icone = KAVEN.F4IconeFichier and KAVEN.F4IconeFichier(id)
    if icone and PO.icones[icone] ~= false then return icone end
end



local function traiterPortraits()
    local frame = F4.CachedPanel
    local f = IsValid(frame) and frame.PortraitsFile
    if not f or #f == 0 then
        hook.Remove("PostRenderVGUI", "kaven_f4_portraits")
        if IsValid(PO.panel) then PO.panel:Remove() end
        PO.panel = nil
        return
    end
    if not frame.BrowserReady or not IsValid(frame.HTML) or gui.IsGameUIVisible() then return end
    local rendu, envois = false, 0
    while #f > 0 and envois < 4 do
        local e = f[1]
        local icone = iconeDe(e.id)
        local r, vientDEtreRendu
        if not icone then r, vientDEtreRendu = portraitModele(e.modele, not rendu) end
        if vientDEtreRendu then rendu = true end

        if not icone and r == nil then break end
        table.remove(f, 1)
        frame.PortraitsEnFile[e.cle] = nil
        if icone then
            local b64 = PO.icones[icone]
            if not b64 then
                local octets = file.Read(icone, "DATA")
                b64 = octets and #octets > 0 and util.Base64Encode(octets, true) or false
                PO.icones[icone] = b64
            end
            if b64 then
                frame.PortraitsEnvoyes[e.cle] = "icone"
                frame.HTML:QueueJavascript("window.KavenF4Portraits&&KavenF4Portraits.poser(" .. jsString(e.cle) .. ",'data:image/png;base64," .. b64 .. "',1.14);")
                envois = envois + 1
            end
        elseif r then
            frame.PortraitsEnvoyes[e.cle] = "modele"
            frame.HTML:QueueJavascript("window.KavenF4Portraits&&KavenF4Portraits.matter(" .. jsString(e.cle)
                .. ",'data:image/png;base64," .. r.noir .. "','data:image/png;base64," .. r.blanc .. "');")
            envois = envois + 1
        end
    end
end

local function demanderPortrait(frame, id, modele)
    if not isstring(id) or not isstring(modele) or id == "" or modele == "" then return end
    local cle = id .. "\1" .. modele
    local deja = frame.PortraitsEnvoyes[cle]
    if deja == "icone" or frame.PortraitsEnFile[cle] then return cle end
    if (deja == "modele" or PO.rendus[modele] == false) and not iconeDe(id) then return cle end
    frame.PortraitsEnFile[cle] = true
    frame.PortraitsFile[#frame.PortraitsFile + 1] = { cle = cle, id = id, modele = modele }
    hook.Add("PostRenderVGUI", "kaven_f4_portraits", traiterPortraits)
    return cle
end



local function portraitsDAvance(frame, payload)
    local sections = istable(payload) and payload.sections
    if not istable(sections) then return end
    for _, nom in ipairs({ "metiers", "entites", "armement" }) do
        for _, row in ipairs(istable(sections[nom]) and sections[nom] or {}) do
            if istable(row) then demanderPortrait(frame, row.id, row.model) end
        end
    end
end

function F4.Prepare()
    if IsValid(F4.CachedPanel) then return F4.CachedPanel end
    if not KAVEN.F4WebParts or not KAVEN.F4Data then fail("Les fichiers du menu F4 sont incomplets. Reconnecte-toi au serveur.") return end




    local frame = vgui.Create("EditablePanel")
    F4.CachedPanel = frame
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:SetVisible(false)
    frame.Models = {}

    frame.PortraitsFile, frame.PortraitsEnFile, frame.PortraitsEnvoyes, frame.PortraitsAffiches = {}, {}, {}, {}
    frame:SetKeyboardInputEnabled(false)
    frame:SetMouseInputEnabled(false)


    function frame:Paint() end
    local html = vgui.Create("DHTML", frame)
    frame.HTML = html


    html:SetPos(0,0)
    html:SetSize(ScrW(),ScrH())
    html:SetAllowLua(false)
    html:SetKeyboardInputEnabled(false)
    html:SetMouseInputEnabled(false)

    local function active() return IsValid(frame) and F4.Panel == frame end

    local function run(code)
        if IsValid(html) then html:QueueJavascript(code) end
    end
    local function push()
        if not frame.BrowserReady or not (active() or frame.Warming) then return end
        local ok, payload = pcall(KAVEN.F4Data.Snapshot)
        if not ok then fail(payload) return end
        local encoded = util.TableToJSON(payload)
        if encoded and encoded ~= frame.LastPayload then
            frame.LastPayload = encoded
            frame.DernierPayload = payload
            if frame.Ready then portraitsDAvance(frame, payload) end
            run("window.KavenF4 && window.KavenF4.receive(" .. encoded .. ");")
            if KAVEN.Profil and KAVEN.Profil.EnvoyerMiniatures then KAVEN.Profil.EnvoyerMiniatures(frame) end
        end
    end
    frame.Push = push
    local function primeDocument()
        if not frame.BrowserReady or not frame.Warming then return end
        push()
        run("window.KavenF4 && window.KavenF4.setVisible(true);")
        run("Promise.resolve(document.fonts && document.fonts.ready).then(function(){if(!window.KavenF4)return;KavenF4.refreshLayout();requestAnimationFrame(function(){requestAnimationFrame(function(){if(window.kaven)kaven.presentable("..frame.WarmTicket..",innerWidth,innerHeight);});});});")
    end
    function frame:BeginWarmup()
        self.Ready=false self.Warming=true self.LayoutReady=false self.Presentable=false
        self.WarmTicket=(self.WarmTicket or 0)+1
        self.WarmPaints=0 self.WarmDeadline=RealTime()+30
        self:SetPaintedManually(true)
        self:SetKeyboardInputEnabled(false) self:SetMouseInputEnabled(false)
        html:SetKeyboardInputEnabled(false) html:SetMouseInputEnabled(false)
        self:SetSize(ScrW(),ScrH()) html:SetSize(ScrW(),ScrH())
        self:SetVisible(true)
        primeDocument()
        hook.Add("PostRenderVGUI","kaven_f4_prepare",function()
            if not IsValid(self) or not IsValid(html) then
                hook.Remove("PostRenderVGUI","kaven_f4_prepare") return
            end
            if not system.HasFocus() then self.WarmDeadline=RealTime()+30 end
            if RealTime()>self.WarmDeadline then
                local requested=F4.OpenRequested
                F4.Destroy()
                if requested then fail("Le F4 n'a pas terminé son chargement. Réessaie dans un instant.") end
                return
            end


            local width,height=ScrW(),ScrH()
            local target=GetRenderTargetEx("kaven_f4_prepare_v6",1,1,RT_SIZE_FULL_FRAME_BUFFER,MATERIAL_RT_DEPTH_SEPARATE,256,0,IMAGE_FORMAT_BGRA8888)
            html:Think() html:UpdateHTMLTexture()
            render.PushRenderTarget(target,0,0,width,height)
            render.Clear(0,0,0,0,true,true)
            cam.Start2D()
            local ok,err=pcall(self.PaintManual,self)
            cam.End2D()
            render.PopRenderTarget()
            if not ok then F4.Destroy() fail(err) return end
            if self.Presentable and self.LayoutReady and html:GetHTMLMaterial() then
                self.WarmPaints=self.WarmPaints+1
                if self.WarmPaints>=3 then
                    self.Warming=false self.Ready=true
                    self:SetVisible(false)
                    run("window.KavenF4 && window.KavenF4.setVisible(false);")
                    hook.Remove("PostRenderVGUI","kaven_f4_prepare")
                    portraitsDAvance(self, self.DernierPayload)
                    if F4.OpenRequested then showPrepared(self) end
                end
            else self.WarmPaints=0 end
        end)
    end
    local function scroll(delta)
        if not active() then return end
        run("window.KavenF4 && window.KavenF4.scroll(" .. (-48 * math.Clamp(tonumber(delta) or 0, -10, 10)) .. ");")
    end
    local function addModel(key)
        local crop = vgui.Create("DPanel", frame)
        crop:SetPaintBackground(false)
        crop:SetKeyboardInputEnabled(false)
        crop:SetMouseInputEnabled(true)
        local model = vgui.Create("DModelPanel", crop)
        crop.Model = model





        function model:Paint(w, h)
            local kind = self.KavenKind
            local icone = kind == "card" and KAVEN.F4Icone and KAVEN.F4Icone(self.RowID)
            if not icone then return baseclass.Get("DModelPanel").Paint(self, w, h) end
            local c = self:GetColor()

            local cote = math.floor(math.min(w, h) * 1.14)
            surface.SetDrawColor(c.r, c.g, c.b, 255)
            surface.SetMaterial(icone)
            surface.DrawTexturedRect(math.floor((w - cote) / 2), math.floor((h - cote) / 2), cote, cote)
        end
        model:SetPaintBackgroundEnabled(false)
        model:SetKeyboardInputEnabled(false)
        model:SetMouseInputEnabled(true)
        function model:LayoutEntity(ent)
            if self.Dragging then self.KavenYaw = self.DragYaw + (gui.MouseX() - self.DragX) * .6 end
            local yaw = self.KavenYaw or 12
            if self.PaintedYaw ~= yaw then ent:SetAngles(Angle(0,yaw,0)) placer(self, ent) self.PaintedYaw = yaw end
            if self.KavenKind == "detail" then self:RunAnimation() end
        end
        function model:OnMousePressed(button)
            if not active() or button ~= MOUSE_LEFT then return end
            if self.KavenKind == "detail" then
                self.Dragging, self.DragX, self.DragYaw = true, gui.MouseX(), self.KavenYaw or 0
                self:MouseCapture(true)
            elseif self.KavenKind == "avatar" then
                run("window.KavenF4 && window.KavenF4.navigate('profil');")
            elseif self.RowID and self.KavenKind == "card" and not frame.DetailOpen then
                run("window.KavenF4 && window.KavenF4.select(" .. jsString(self.RowID) .. ");")
            end
        end
        function model:OnMouseReleased()
            self.Dragging = false
            self:MouseCapture(false)
        end
        function model:OnMouseWheeled(delta) scroll(delta) return true end
        function crop:OnMouseWheeled(delta) scroll(delta) return true end
        frame.Models[key] = crop
        return crop
    end
    local function place(panel,x,y,w,h)
        if panel.KavenX ~= x or panel.KavenY ~= y then
            panel:SetPos(x,y) panel.KavenX,panel.KavenY=x,y
        end
        if panel.KavenW ~= w or panel.KavenH ~= h then
            panel:SetSize(w,h) panel.KavenW,panel.KavenH=w,h
        end
    end


    frame.NavInputs = {}
    local navigation = {profil=true,metiers=true,entites=true,armement=true,boutique=true,regles=true,discord=true,workshop=true}
    local function inside(rect,x,y)
        return rect and x >= rect.x and y >= rect.y and x < rect.x+rect.w and y < rect.y+rect.h
    end
    local function hitRect(rect)
        if not istable(rect) then return end
        local x,y,w,h=tonumber(rect.x),tonumber(rect.y),tonumber(rect.w),tonumber(rect.h)
        if not x or not y or not w or not h or x~=x or y~=y or w~=w or h~=h then return end
        local right,bottom=math.min(ScrW(),x+w),math.min(ScrH(),y+h)
        x,y=math.max(0,x),math.max(0,y)
        if right<=x or bottom<=y then return end
        return {id=rect.id,x=x,y=y,w=right-x,h=bottom-y}
    end
    local function cardAt(x,y)
        for _,rect in ipairs(frame.CardHits or {}) do
            if inside(rect,x,y) then return rect.id end
        end
    end
    local function inputPanel()
        local panel=vgui.Create("DPanel",frame)
        panel:SetPaintBackground(false)
        panel:SetKeyboardInputEnabled(false)
        panel:SetMouseInputEnabled(true)
        panel:SetZPos(10)
        function panel:OnMouseWheeled(delta) if self:IsVisible() then scroll(delta) end return true end
        return panel
    end
    local function layoutInputs(hits,detailOpen)
        hits=istable(hits) and hits or {}
        frame.CardHits={}
        local viewport=not detailOpen and hitRect(hits.scroll)
        frame.ScrollHit=viewport
        if viewport then
            if not IsValid(frame.ScrollInput) then
                frame.ScrollInput=inputPanel()
                function frame.ScrollInput:OnMousePressed(button)
                    if not active() or not self:IsVisible() or button~=MOUSE_LEFT then return end
                    local id=cardAt(gui.MouseX(),gui.MouseY())
                    if id then run("window.KavenF4 && window.KavenF4.select(" .. jsString(id) .. ");") end
                end
            end
            place(frame.ScrollInput,math.floor(viewport.x),math.floor(viewport.y),math.floor(viewport.w),math.floor(viewport.h))
            frame.ScrollInput:SetVisible(true)
            for i,rect in ipairs(istable(hits.cards) and hits.cards or {}) do
                if i>200 then break end
                local clean=hitRect(rect)
                if clean and isstring(clean.id) and #clean.id<=200 then frame.CardHits[#frame.CardHits+1]=clean end
            end
        elseif IsValid(frame.ScrollInput) then frame.ScrollInput:SetVisible(false) end
        local shown={}
        for _,rect in ipairs(istable(hits.nav) and hits.nav or {}) do
            local clean=hitRect(rect)
            if clean and navigation[clean.id] then
                local id=clean.id
                local panel=frame.NavInputs[id]
                if not IsValid(panel) then
                    panel=inputPanel()
                    panel:SetCursor("hand")
                    function panel:OnMousePressed(button)
                        if active() and self:IsVisible() and button==MOUSE_LEFT then
                            run("window.KavenF4 && window.KavenF4.navigate(" .. jsString(id) .. ");")
                        end
                    end
                    frame.NavInputs[id]=panel
                end
                panel.Hit=clean
                place(panel,math.floor(clean.x),math.floor(clean.y),math.ceil(clean.w),math.ceil(clean.h))
                panel:SetVisible(true)
                shown[id]=true
            end
        end
        for id,panel in pairs(frame.NavInputs) do if not shown[id] then panel:SetVisible(false) panel.Hit=nil end end
    end
    local function updateHover()
        local x,y=gui.MouseX(),gui.MouseY()
        local kind,id="",""
        for nav,panel in pairs(frame.NavInputs) do
            if inside(panel.Hit,x,y) then kind,id="nav",nav break end
        end
        if id=="" and inside(frame.ScrollHit,x,y) then
            local card=cardAt(x,y)
            if card then kind,id="card",card end
        end
        local key=kind..":"..id
        if key~=frame.HoverKey then
            frame.HoverKey=key
            if IsValid(frame.ScrollInput) then frame.ScrollInput:SetCursor(kind=="card" and "hand" or "arrow") end
            run("window.KavenF4 && window.KavenF4.hover(" .. jsString(kind) .. "," .. jsString(id) .. ");")
        end
    end
    local function layout(json)
        if not (active() or frame.Warming) then return end
        if not isstring(json) or #json > 131072 then return end
        local parsed = util.JSONToTable(json)
        if not istable(parsed) then return end
        if frame.Warming then
            local viewport=parsed.viewport
            if not istable(viewport) or viewport.w~=ScrW() or viewport.h~=ScrH() then return end
            frame.LayoutReady=frame.LastPayload~=nil
        end
        local rects = parsed.rects or parsed
        if not istable(rects) then return end
        frame.DetailOpen = parsed.detailOpen == true
        layoutInputs(parsed.hits,parsed.detailOpen)
        local shown = {}
        local stage = false
        for index, rect in ipairs(rects) do
            if index > 100 then break end
            if istable(rect) and isstring(rect.id) and isstring(rect.model) then
                local kind = rect.kind
                if kind == "stage" and KAVEN.Profil and KAVEN.Profil.Placer then
                    local x,y,w,h = tonumber(rect.x),tonumber(rect.y),tonumber(rect.w),tonumber(rect.h)
                    if x and y and w and h and w > 8 and h > 8 and w < 8000 and h < 8000 then
                        local ok,err = pcall(KAVEN.Profil.Placer,frame,{x=x,y=y,w=w,h=h,model=rect.model},place)
                        if ok then stage = true else ErrorNoHalt("[KAVEN F4] scène du profil : " .. tostring(err) .. "\n") end
                    end
                elseif kind == "detail" or kind == "card" or kind == "avatar" then
                    local x,y,w,h = tonumber(rect.x),tonumber(rect.y),tonumber(rect.w),tonumber(rect.h)

                    local portrait = kind == "card" and demanderPortrait(frame, rect.id, rect.model)
                    local natif = not (portrait and frame.PortraitsAffiches[portrait])
                    if natif and x and y and w and h and w > 0 and h > 0 and w < 8000 and h < 8000 then
                        local clip = istable(rect.clip) and rect.clip or rect
                        local cx,cy = math.max(0,tonumber(clip.x) or x,x), math.max(0,tonumber(clip.y) or y,y)
                        local right = math.min(ScrW(),x+w,(tonumber(clip.x) or x)+(tonumber(clip.w) or w))
                        local bottom = math.min(ScrH(),y+h,(tonumber(clip.y) or y)+(tonumber(clip.h) or h))
                        if right > cx and bottom > cy then
                            local key = kind .. ":" .. rect.id
                            local crop = frame.Models[key]
                            if not IsValid(crop) then crop = addModel(key) end
                            place(crop,math.floor(cx),math.floor(cy),math.ceil(right-cx),math.ceil(bottom-cy))
                            place(crop.Model,math.floor(x-cx),math.floor(y-cy),math.ceil(w),math.ceil(h))
                            crop.Model.RowID = rect.id
                            if configureModel(crop.Model,rect.model,kind) then
                                local dimmed = kind == "card" and frame.DetailOpen
                                if crop.KavenDimmed ~= dimmed then
                                    crop.KavenDimmed = dimmed
                                    crop.Model:SetColor(dimmed and Color(136,148,152) or Color(255,255,255))
                                    crop:SetMouseInputEnabled(not dimmed)
                                    crop.Model:SetMouseInputEnabled(not dimmed)
                                end
                                if not crop.KavenShown then
                                    crop:SetVisible(true)
                                    crop.Model:SetVisible(true)
                                    crop.Model:SetCursor(kind == "detail" and "sizewe" or "hand")
                                    crop:SetZPos(kind == "detail" and 30 or 20)
                                    crop.KavenShown = true
                                end
                                crop.LastShown = RealTime()
                                shown[key] = true
                            else crop:SetVisible(false) crop.KavenShown=false end
                        end
                    end
                end
            end
        end
        if not stage and KAVEN.Profil and KAVEN.Profil.Cacher then KAVEN.Profil.Cacher(frame) end
        local count,hidden=0,{}
        for key,crop in pairs(frame.Models) do
            count=count+1
            if not shown[key] then
                if IsValid(crop) then
                    if crop.KavenShown then
                        crop:SetVisible(false) crop.KavenShown=false
                        if crop.Model.Dragging then crop.Model.Dragging=false crop.Model:MouseCapture(false) end
                    end
                    hidden[#hidden+1]={key=key,crop=crop}
                else frame.Models[key]=nil end
            end
        end

        if count>64 then
            table.sort(hidden,function(a,b) return (a.crop.LastShown or 0)<(b.crop.LastShown or 0) end)
            for i=1,math.min(count-64,#hidden) do
                local entry=hidden[i]
                entry.crop:Remove()
                frame.Models[entry.key]=nil
            end
        end
    end
    function html:ConsoleMessage(message)
        message = tostring(message)
        if string.find(message,"[dc]",1,true) or string.find(message,"Error",1,true) then
            MsgN("[KAVEN F4 HTML] " .. tostring(message))
        end
    end
    function html:OnDocumentReady()
        self:AddFunction("kaven","ready",function()
            if not IsValid(frame) then return end
            if frame.BrowserReady then return end
            frame.BrowserReady = true
            frame.LastPayload = nil
            primeDocument()
        end)
        self:AddFunction("kaven","presentable",function(ticket,width,height)
            if frame.Warming and ticket==frame.WarmTicket and width==ScrW() and height==ScrH() then
                frame.Presentable=true
            end
        end)
        self:AddFunction("kaven","close",function() if active() then F4.Fermer() end end)
        self:AddFunction("kaven","layout",layout)

        self:AddFunction("kaven","portrait",function(cle)
            if not isstring(cle) or #cle > 600 then return end
            frame.PortraitsAffiches[cle] = true
            for _,crop in pairs(frame.Models) do
                local m = IsValid(crop) and crop.KavenShown and crop.Model
                if m and m.KavenKind == "card" and (m.RowID or "") .. "\1" .. (m.KavenPath or "") == cle then
                    crop:SetVisible(false) crop.KavenShown=false
                end
            end
        end)
        self:QueueJavascript(PORTRAITS_JS)
        self:AddFunction("kaven","action",function(id,model)
            if not active() or not isstring(id) or #id > 200 then return end
            if frame.NextAction and frame.NextAction > RealTime() then return end
            frame.NextAction = RealTime() + .6
            local ok,result,message = pcall(KAVEN.F4Data.Act,id,model)
            if not ok or result == false then
                run("window.KavenF4 && window.KavenF4.showError(" .. jsString(ok and (message or "Action indisponible.") or result) .. ");")
            else
                surface.PlaySound("garrysmod/ui_click.wav")
            end
            frame.LastPayload = nil
            push()
        end)
        self:AddFunction("kaven","link",function(name)
            if not active() or not isstring(name) then return end


            if name == "boutique" and KAVEN.Boutique and KAVEN.Boutique.Ouvrir then
                KAVEN.Boutique.Ouvrir({}, "menu_f4")
                return
            end
            local payload = KAVEN.F4Data.Snapshot()
            local url = payload.links and payload.links[name]
            if isstring(url) and string.match(url,"^https://") then gui.OpenURL(url) end
        end)


        self:AddFunction("kaven","favoris",function(json)
            if not IsValid(frame) or not isstring(json) or #json > 16384 or not KAVEN.F4Data.EcrireFavoris then return end
            local liste = util.JSONToTable(json)
            if istable(liste) then KAVEN.F4Data.EcrireFavoris(liste) end
        end)
        run("if (window.KavenF4 && window.kaven) window.kaven.ready();")
    end
    function frame:OnKeyCodePressed(key)
        if not active() then return end
        if key == KEY_ESCAPE then run("window.KavenF4 && window.KavenF4.escape();") end
        if key == KEY_F4 and self.F4Released then F4.Fermer() end
    end
    function frame:Think()
        if not (active() or self.Warming) then return end
        if ScrW() ~= self:GetWide() or ScrH() ~= self:GetTall() then
            if active() then F4.Fermer() F4.OpenRequested=true end
            self:BeginWarmup()
        end
        if RealTime() > (self.NextPush or 0) then self.NextPush = RealTime() + .4 push() end
        if not active() then return end



        local joueur = LocalPlayer()
        if self.Equipe ~= nil and IsValid(joueur) and joueur:Team() ~= self.Equipe then F4.Fermer() return end

        if self.MenusAvant and RealTime() > (self.NextMenus or 0) then
            self.NextMenus = RealTime() + .25
            if KAVEN.Menus and KAVEN.Menus.Nouveau("f4", self.MenusAvant) then F4.Fermer() return end
        end
        if self.Ready then updateHover() end

        if not input.IsKeyDown(KEY_F4) then self.F4Released = true end
        if self.F4Released and input.IsKeyDown(KEY_F4) then F4.Fermer() end
    end
    function frame:OnRemove()
        if F4.Panel == self then F4.Panel = nil end
        if F4.CachedPanel == self then F4.CachedPanel = nil F4.OpenRequested=false end
        hook.Remove("Think", "kaven_f4_prepare")
        hook.Remove("PostRenderVGUI", "kaven_f4_prepare")
    end


    html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.F4WebParts) or table.concat(KAVEN.F4WebParts))
    frame:BeginWarmup()
    return frame
end

function F4.Ouvrir()
    if IsValid(F4.Panel) or F4.OpenRequested then F4.Fermer() return end
    local frame = F4.Prepare()
    if not IsValid(frame) then return end
    F4.OpenRequested=true
    if frame:GetWide()~=ScrW() or frame:GetTall()~=ScrH() then frame:BeginWarmup() end
    if frame.Ready then showPrepared(frame) end
end

local function install()
    if DarkRP then
        DarkRP.openF4Menu = function() if not IsValid(F4.Panel) and not F4.OpenRequested then F4.Ouvrir() end end
        DarkRP.closeF4Menu = F4.Fermer
        DarkRP.toggleF4Menu = F4.Ouvrir
    end
    timer.Simple(3, function()

        if KAVEN.F4 == F4 and F4.Version == VERSION and IsValid(LocalPlayer()) then
            (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("f4", function() if KAVEN.F4 == F4 and not IsValid(F4.Panel) then F4.Prepare() end end)
        end
    end)
end
install()
hook.Add("InitPostEntity","kaven_f4_html",install)
hook.Add("ShutDown","kaven_f4_html",F4.Destroy)
concommand.Add("kaven_f4",function() F4.Ouvrir() end)
concommand.Add("kaven_f4_version",function() MsgN("[KAVEN F4] " .. VERSION) end)
concommand.Add("kaven_f4_reload",function()
    F4.Destroy()
    local path = KAVEN.F4ClientPath or ((GAMEMODE and GAMEMODE.FolderName or "darkrp") .. "/gamemode/client/")
    local files = file.Find(path .. "40-f4-*.lua","LUA")
    table.sort(files)
    KAVEN.F4WebParts = {}
    for _,name in ipairs(files) do include(path .. name) end
    include(path .. "41-f4.lua")
    for _,name in ipairs({"sh_profil.lua","42-profil-images.lua","42-profil.lua"}) do
        if file.Exists(path .. name,"LUA") then include(path .. name) end
    end
    KAVEN.F4.Ouvrir()
end)

