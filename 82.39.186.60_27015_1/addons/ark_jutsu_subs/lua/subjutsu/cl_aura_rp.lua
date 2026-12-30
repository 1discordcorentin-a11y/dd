-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_aura_rp.lua
-- Pression de chakra (sub_aura_rp), rendu. Repris du prototype de Toshi (Auras RP v35) le 19/12/2026 : seuls changent
-- l'arret des deux crochets tant que personne n'a d'aura (A.AuMoinsUne) et la palette, posee par le serveur d'apres le clan.
-- Aura RP v34. Une onde de vent au sol par battement. Les poussées fortes font
-- monter le chakra, éclairent le décor et déplacent l'air. Aucun effet de jeu.
local A = ARK_AURA_RP
local M_COMP, M_MASQUE
local VQ = Vector()
local Z = Vector(0, 0, 1)
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex

local function Materiaux()
    if M_COMP ~= nil then return M_COMP end
    local ok = file.Exists("shaders/fxc/ark_aurarp_ps30.vcs", "GAME")
    M_COMP = CreateMaterial("ArkAuraRP_Comp2", "screenspace_general", {
        ["$pixshader"] = "ark_aurarp_ps30", ["$vertexshader"] = "ark_aurarp_vs30",
        ["$basetexture"] = "_rt_FullFrameFB", ["$texture1"] = "_rt_FullFrameFB1", ["$texture2"] = "ark_aura_rp/bruit_aura",
        ["$texture3"] = "_rt_FullFrameFB1",
        ["$linearread_basetexture"] = "1", ["$linearread_texture1"] = "1", ["$linearread_texture2"] = "1", ["$linearread_texture3"] = "1",
        ["$linearwrite"] = "1", ["$ignorez"] = "1", ["$cull"] = "0", ["$depthtest"] = "0",
        ["$c0_x"] = "0", ["$c0_y"] = "0", ["$c0_z"] = "0", ["$c0_w"] = "0", ["$c1_x"] = "0", ["$c1_y"] = "0", ["$c1_z"] = "0", ["$c1_w"] = "0",
        ["$c2_x"] = "0", ["$c2_y"] = "0", ["$c2_z"] = "0", ["$c2_w"] = "0", ["$c3_x"] = "0", ["$c3_y"] = "0", ["$c3_z"] = "0", ["$c3_w"] = "0" })
    if not ok or not M_COMP or M_COMP:IsError() then
        print("[Aura RP] shader ark_aurarp_ps30 absent : aura non dessinée")
        M_COMP = false
        return false
    end
    M_COMP:SetTexture("$basetexture", render.GetScreenEffectTexture(0))
    M_COMP:SetTexture("$texture1", render.GetScreenEffectTexture(1))
    -- v2 : le brouillard ne codait rien (masque lu 253 255 253 au centre) -> facteur de face par l'éclairage : ambiance verte (masque)
    -- + lumière directionnelle ROUGE venant de la caméra (rouge = N.V : 1 de face, 0 de biais)
    M_MASQUE = CreateMaterial("ArkAuraRP_Masque2", "VertexLitGeneric", { ["$basetexture"] = "vgui/white", ["$color"] = "[1 1 1]" })
    print("[Aura RP] shader pret (ark_aurarp_ps30)")
    return M_COMP
end

-- pulsations : battements irréguliers (~1,35 par seconde comme le clip), montée rapide 0,16 s puis descente lente ;
-- environ un battement sur quatre plus fort (bouffée). Rend ~0..1,8.
local function H(n) return (math.sin(n * 12.9898 + 4.1414) * 43758.5453) % 1 end
-- Une seule horloge pour la lumière, le vent et les traits d'air.
function A.Battement(j, graine)
    local tj = (j + (H(j + graine) - 0.5) * 0.26) * A.PERIODE
    local g4 = math.floor(j / 4)
    return j == 0 and 0.23 or tj, j == 0 or j % 4 == 1 + math.floor(H(g4 * 0.71 + graine + 5) * 3)
end
function A.Pulsation(t, graine)
    local k = math.floor(t / A.PERIODE)
    local v = 0
    for j = math.max(0, k - 2), k + 1 do
        local tj, fort = A.Battement(j, graine)
        local dt = t - tj
        if dt >= 0 then
            local amp = fort and (1.55 + 0.30 * H(j + graine)) or (0.49 + 0.35 * H(j * 1.7 + graine + 17))
            local attaque = fort and 0.092 or 0.13
            local x = dt / attaque
            local e = x < 1 and x * x * (3 - 2 * x) or math.exp(-(dt - attaque) / (fort and 0.285 or 0.325))
            v = math.max(v, amp * e)
        end
    end
    return v
end

-- La phase du front est mesurée sur la même durée que l'anneau.
function A.Souffle(t, graine)
    local k = math.floor(t / A.PERIODE)
    for j = math.max(0, k - 1), k + 1 do
        local tj, fort = A.Battement(j, graine)
        local dt = t - tj
        if fort and dt >= 0 then
            local suivant = A.Battement(j + 1, graine)
            local phase = dt / (0.65 * math.min(suivant - tj, 0.70))
            if phase < 1 then return phase end
        end
    end
    return 0
end

-- enveloppe : 0 -> 1 en FONDU_DEBUT (avec une première bouffée), 1 -> 0 en FONDU_FIN après la fin
local function Enveloppe(ply, ct)
    local t0 = ply:GetNW2Float("ArkAuraRP_T0", 0)
    if t0 <= 0 or ct < t0 then return 0, 0 end
    local fin = ply:GetNW2Float("ArkAuraRP_Fin", 0)
    local t = ct - t0
    local e = math.Clamp(t / A.FONDU_DEBUT, 0, 1)
    e = e * e * (3 - 2 * e)
    if fin > 0 then
        local r = ct - fin
        if r >= A.FONDU_FIN then return 0, t end
        if r > 0 then local k = 1 - r / A.FONDU_FIN e = e * k * k end
    end
    return e, t
end

local function Lanceurs(ct)
    local L = {}
    local eye = EyePos()
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Float("ArkAuraRP_T0", 0) > 0 and not p:IsDormant() and p:Alive() then
            local e, t = Enveloppe(p, ct)
            if e > 0 then
                local d = eye:Distance(p:GetPos())
                if d < A.DIST_MAX then L[#L + 1] = { p = p, e = e, t = t, d = d } end
            end
        end
    end
    table.sort(L, function(a, b) return a.d < b.d end)
    return L
end

-- Salve de particules de vent. Chaque particule déroule sa courbe dans
-- l'espace, se soulève et se dissipe. Aucun disque ni décalque au sol.
local M_VOL=Material("ark_aura_rp/vent_leve")
local emissions=setmetatable({},{__mode="k"})
local function PlanSol(point,n)
    local x=n:Cross(math.abs(n.z)<0.9 and Z or Vector(1,0,0))
    x:Normalize()
    return {o=point,x=x,y=n:Cross(x),n=n}
end
local function PointVent(g,x,y,h,u,v,c,a)
    VQ:SetUnpacked(g.o.x+g.x.x*x+g.y.x*y+g.n.x*h,
        g.o.y+g.x.y*x+g.y.y*y+g.n.y*h,g.o.z+g.x.z*x+g.y.z*y+g.n.z*h)
    PO(VQ) TC(0,u,v) CO(c.r,c.g,c.b,a) AV()
end
local function CreerBouffee(pied,t0,j,graine,fort,palette)
    local angle=H(graine+j*3.1)*math.pi*2
    local vent=palette.vent
    local tete={r=math.floor(174+vent.r*.315),g=math.floor(174+vent.g*.315),b=math.floor(174+vent.b*.315)}
    local paquet={j=j,t0=t0,plan=pied,particules={},tete=tete}
    local nb=fort and 6 or 4
    local main=H(graine+11.7*j)>.5 and 1 or -1
    local ech=fort and 1 or .79
    for i=1,nb+2 do
        local s=angle+i*7.7
        local b,q,k=H(s),H(s+2),H(s+9)
        local petit=i>nb
        local sens=petit and -main or main
        local a=angle+math.pi*2*((i-1)%nb+0.38*(b-.5)+(petit and .42+(i-nb-1)*(nb*.5-1) or 0))/nb
        paquet.particules[i]={
            fin=petit, angle=a, sens=sens,
            retard=(i==1 and 0 or .082*q)+(petit and .09 or 0),
            vie=petit and .79 or .90+.09*k,
            ouverture=(petit and .64 or 1.25)*(.76+.57*q),
            echelle=petit and .57+.23*k or .84+.21*b,
            torsion=(.37+.44*k)*sens,
            hauteur=ech*((petit and 25 or 15)+13*q),
            largeur=(petit and 4+4*b or 13+9*k)*ech,
            roule=(b-.5)*1.5, amplitude=petit and 84 or 150+40*b,
            seg=petit and 9 or 17, decal=q,
        }
    end
    return paquet
end
local function Rafale(g,p,age,R,alpha,c0,c1)
    local leve=1-(1-age)^2.5
    local evasion=1-(1-age)^1.55
    local rise=math.sin(age*math.pi*.84)
    local rayon=16+evasion*(R*p.echelle-16)
    local sommet=4+leve*7+p.hauteur*rise
    local rotation=p.angle+p.torsion*age
    local ep=p.largeur*(.36+.84*math.sin(math.pi*age)^.62)
    local baseAL=alpha*p.amplitude*math.min(1,age*10)*(1-age^1.66)^1.5
    local ox,oy,oz,ix,iy,iz,ta,oa
    for k=0,p.seg do
        local t=k/p.seg
        local phase=t*math.pi
        -- La pointe dépasse le sillage en montant. Les extrémités d'une même
        -- volute n'ont ni la même hauteur, ni le même rayon, ni la même pente.
        local phi=rotation+p.sens*(t-.5)*p.ouverture*(.57+.56*leve)
        local cs,sn=math.cos(phi),math.sin(phi)
        local ventre=math.sin(phase)
        local courbe=math.sin(t*4.45-1.6*age+p.decal*2)
        local r=rayon*(.75+.27*t+.069*ventre)+4.8*rise*courbe
        local hauteur=sommet*(.56+.55*t)+rise*(5*courbe+4.4*ventre*p.roule)
        local e=ep*(.48+.55*ventre)
        local pente=.18+p.roule+.77*math.sin(t*2.85+.9*age)
        local dr=e*math.sin(pente)
        local dz=e*math.cos(pente)
        local z0=math.max(2.9,hauteur-dz)
        local z1=math.max(3.1,hauteur+dz)
        local xb,yb=(r-dr)*cs,(r-dr)*sn
        local xh,yh=(r+dr)*cs,(r+dr)*sn
        local ae=math.floor(math.Clamp(baseAL*(.77+.22*ventre),0,255))
        if k>0 then
            PointVent(g,ix,iy,iz,ta,0,c0,oa)
            PointVent(g,xb,yb,z0,t,0,c0,ae)
            PointVent(g,xh,yh,z1,t,1,c1,ae)
            PointVent(g,ox,oy,oz,ta,1,c1,oa)
        end
        ix,iy,iz,ox,oy,oz,ta,oa=xb,yb,z0,xh,yh,z1,t,ae
    end
end
local function DessinerVent(paquet,u,R,force,palette)
    local n=0
    for _,p in ipairs(paquet.particules) do
        p.age=(u-p.retard)/p.vie
        if p.age>0 and p.age<1 then n=n+p.seg end
    end
    if n==0 or force<=.001 then return end
    render.SetMaterial(M_VOL)
    mesh.Begin(MATERIAL_QUADS,n)
    for _,p in ipairs(paquet.particules) do
        if p.age>0 and p.age<1 then
            Rafale(paquet.plan,p,p.age,R,force,p.fin and palette.vent or palette.ton,paquet.tete)
        end
    end
    mesh.End()
end
local function Anneaux(L)
    local ply=L.p
    local pos=ply:GetPos()
    local t,graine=L.t,ply:EntIndex()*3.7
    local k=math.floor(t/A.PERIODE)
    for j=k+1,math.max(0,k-1),-1 do
        local tj,fort=A.Battement(j,graine)
        local dt=t-tj
        if dt>=0 then
            local vie=math.min(0.70,A.Battement(j+1,graine)-tj)
            if dt>=vie then return end
            local ancien=emissions[ply]
            local t0=ply.GetNW2Float and ply:GetNW2Float("ArkAuraRP_T0",0) or 0
            local palette=A.Palette(ply)
            if not ancien or ancien.t0~=t0 or ancien.j~=j then
                local tr=util.TraceLine({start=pos+Z*10,endpos=pos-Z*60,filter=ply,mask=MASK_SOLID_BRUSHONLY})
                if not tr.Hit or tr.HitNormal.z<0.53 then return end
                ancien=CreerBouffee(PlanSol(tr.HitPos,tr.HitNormal),t0,j,graine,fort,palette)
                emissions[ply]=ancien
            end
            local force=(j==0 and math.min(1,L.e*3) or L.e)
            DessinerVent(ancien,dt/vie,A.ANNEAU_RAYON*(fort and 1.22 or 1),force,palette)
            return
        end
    end
end


local function QuadEcran()
    local sw, sh = ScrW(), ScrH()
    local ex, ey = 1 + 8 / sw, 1 + 8 / sh
    local u0, v0, u1, v1 = -4 / sw, -4 / sh, 1 + 4 / sw, 1 + 4 / sh     -- débord (bords MSAA)
    mesh.Begin(MATERIAL_QUADS, 1)
    VQ:SetUnpacked(-ex, -ey, 0) PO(VQ) TC(0, u0, v1) CO(255, 255, 255, 255) AV()
    VQ:SetUnpacked(ex, -ey, 0) PO(VQ) TC(0, u1, v1) CO(255, 255, 255, 255) AV()
    VQ:SetUnpacked(ex, ey, 0) PO(VQ) TC(0, u1, v0) CO(255, 255, 255, 255) AV()
    VQ:SetUnpacked(-ex, ey, 0) PO(VQ) TC(0, u0, v0) CO(255, 255, 255, 255) AV()
    mesh.End()
end

local function DessinerCorps(ply)
    ply:DrawModel()
    local fait = { [ply] = true }
    local t = ply.ARKHead                -- tête greffée Arkaïa (ClientsideModel en bonemerge)
    if IsValid(t) and not fait[t] then fait[t] = true t:DrawModel() end
    for _, c in ipairs(ply:GetChildren()) do
        if IsValid(c) and not fait[c] and not c:GetNoDraw() and c:GetModel() and c:GetModel() ~= "" then
            fait[c] = true
            c:DrawModel()
        end
    end
end

-- masque du corps dessiné dans l'image du jeu (même profondeur) : vert = corps (ambiance), rouge = facteur de face (lumière de la caméra)
local LUM = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 0, 0), dir = Vector(1, 0, 0) } }
local function Masque(ply, eye)
    local centre = ply:WorldSpaceCenter()
    local d = eye:Distance(centre)
    LUM[1].dir = (centre - eye):GetNormalized()
    render.Clear(0, 0, 0, 255, false, false)
    render.MaterialOverride(M_MASQUE)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    render.SuppressEngineLighting(true)
    for i = 0, 5 do render.SetModelLighting(i, 0, 1, 0) end
    render.SetLocalModelLights(LUM)
    render.DepthRange(0, 0.99995)        -- un rien devant la profondeur du jeu : le corps passe, ce qui est devant le cache
    A.EnMasque = true
    local ok, err = pcall(DessinerCorps, ply)
    A.EnMasque = false
    render.DepthRange(0, 1)
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
    render.MaterialOverride()
    if not ok and not A.ErrMasque then A.ErrMasque = true print("[Aura RP] masque : " .. tostring(err)) end
    if A.DEBUG and not A.DebugMasqueFait then        -- banc : contrôle unique du codage (rouge = face, vert = corps)
        A.DebugMasqueFait = true
        local s = centre:ToScreen()
        render.CapturePixels()
        local r, g, b = render.ReadPixel(math.floor(s.x), math.floor(s.y))
        local r2, g2, b2 = render.ReadPixel(4, 4)
        A.DebugMasque = string.format("masque centre (%d,%d) = %d %d %d ; coin = %d %d %d", math.floor(s.x), math.floor(s.y), r or -1, g or -1, b or -1, r2 or -1, g2 or -1, b2 or -1)
        print("[Aura RP] " .. A.DebugMasque)
    end
    return d
end

local function Passe(L, teinte)
    local mt = M_COMP
    local ply, sw, sh = L.p, ScrW(), ScrH()
    local eye, ea = EyePos(), EyeAngles()
    local fwd = ea:Forward()
    local pieds = ply:GetPos()
    local tete = pieds + Vector(0, 0, 72)
    local devant = (pieds - eye):Dot(fwd) > 8 or (tete - eye):Dot(fwd) > 8
    local premiere = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
    local corps = devant and not premiere
    local pul = A.Pulsation(L.t, ply:EntIndex() * 3.7)
    -- Éclairage client de courte durée sur le sol et les surfaces voisines.
    if devant and L.d < 920 and DynamicLight then
        local dl = DynamicLight(18700 + ply:EntIndex())
        if dl then
            dl.pos = pieds + Z * (31 + pul * 7)
            local lampe = A.Palette(ply).lampe
            dl.r, dl.g, dl.b = lampe.r, lampe.g, lampe.b
            dl.brightness = (0.61 + 1.53 * pul) * L.e
            dl.size = 138 + 44 * pul
            dl.decay = 780
            dl.dietime = CurTime() + 0.105
        end
    end
    local kB, kF, face = 0, 0, 0
    local seuilE = 0
    if corps and A.MANTEAU then
        local ok, err = pcall(A.MANTEAU.Dessiner, L, pul)                          -- v17 : l'enveloppe de chakra, avant la teinte
        if not ok and not A.ErrManteau then A.ErrManteau = true print("[Aura RP] enveloppe : " .. tostring(err)) end
        if ok and err and A.MANTEAU.RT_DOUX then                                    -- v20 : la teinte épargne l'enveloppe
            if not A.TexDouxPose then A.TexDouxPose = true mt:SetTexture("$texture3", A.MANTEAU.RT_DOUX) end
            seuilE = A.MANTEAU.Seuil or 0
        end
    end
    render.UpdateScreenEffectTexture(0)
    if corps then
        local d = Masque(ply, eye)
        render.UpdateScreenEffectTexture(1)
        local s0, s1 = pieds:ToScreen(), tete:ToScreen()
        local hpx = math.sqrt((s1.x - s0.x) ^ 2 + (s1.y - s0.y) ^ 2)
        mt:SetFloat("$c0_x", s0.x / sw) mt:SetFloat("$c0_y", s0.y / sh) mt:SetFloat("$c0_z", s1.x / sw) mt:SetFloat("$c0_w", s1.y / sh)
        kB, kF = L.e, 0                                                             -- v17 : plus de flammes dans cette passe
        face = math.Clamp(math.abs(eye.z - pieds.z) / math.max(d, 1), 0.16, 1)
        if d < 30 then kB = 0 end
    end
    mt:SetFloat("$c1_x", L.t % 1000) mt:SetFloat("$c1_y", pul) mt:SetFloat("$c1_z", teinte) mt:SetFloat("$c1_w", seuilE)
    mt:SetFloat("$c2_x", 1 / sw) mt:SetFloat("$c2_y", 1 / sh) mt:SetFloat("$c2_z", face) mt:SetFloat("$c2_w", kB)
    local sou = A.Souffle(L.t, ply:EntIndex() * 3.7)
    local c = A.Palette(ply).ton
    mt:SetFloat("$c3_x", c.r / 255) mt:SetFloat("$c3_y", c.g / 255) mt:SetFloat("$c3_z", c.b / 255) mt:SetFloat("$c3_w", sou)
    render.SetMaterial(mt)
    QuadEcran()
end

-- Aura RP v34. Effet optique local, sans changement de visée ou de champ de vision du joueur.
local dosage = CreateClientConVar("ark_aura_rp_ecran","1",true,false,
    "Effets d'écran supplémentaires de l'aura RP (0 désactive, 1 intensité normale)",0,1)
local M_IMPACT
local function MateriauImpact()
    if M_IMPACT ~= nil then return M_IMPACT end
    if not file.Exists("shaders/fxc/ark_aurarp_impact_ps30.vcs","GAME") then
        M_IMPACT=false
        print("[Aura RP] effet écran absent")
        return false
    end
    local options = {
        ["$pixshader"]="ark_aurarp_impact_ps30", ["$vertexshader"]="ark_aurarp_vs30",
        ["$basetexture"]="_rt_FullFrameFB", ["$texture1"]="ark_aura_rp/bruit_aura",
        ["$linearread_basetexture"]="1", ["$linearread_texture1"]="1", ["$linearwrite"]="1",
        ["$ignorez"]="1", ["$cull"]="0", ["$depthtest"]="0"
    }
    for i=0,3 do
        for _,id in ipairs({"x","y","z","w"}) do options["$c"..i.."_"..id]="0" end
    end
    M_IMPACT = CreateMaterial("ArkAuraRP_Impact34","screenspace_general",options)
    if not M_IMPACT or M_IMPACT:IsError() then
        M_IMPACT=false
        print("[Aura RP] effet écran en erreur")
        return false
    end
    M_IMPACT:SetTexture("$basetexture",render.GetScreenEffectTexture(0))
    print("[Aura RP] impact écran prêt (v34)")
    return M_IMPACT
end

local function Lisse(a,b,x)
    local k=math.Clamp((x-a)/(b-a),0,1)
    return k*k*(3-2*k)
end

-- Anticipation sur 175 ms, impulsion sur 85 ms et retour amorti.
-- Les petits battements modulent uniquement la lumière périphérique.
function A.ImpactOptique(t,graine)
    local k=math.floor(t/A.PERIODE)
    local tension,coup,phase,front=0,0,0,0
    for j=math.max(0,k-2),k+2 do
        local tj,fort=A.Battement(j,graine)
        local x=t-tj
        if fort and x > -0.175 and x < 0.53 then
            tension=math.max(tension,Lisse(-0.175,-0.025,x)*(1-Lisse(-0.025,0.073,x)))
            if x>0 then
                local choc=Lisse(0,0.067,x)*(1-Lisse(0.077,0.325,x))
                local onde=Lisse(0.024,0.105,x)*(1-Lisse(0.206,0.461,x))
                if onde>front then
                    phase=math.Clamp((x-0.028)/0.42,0,1)
                    front=onde
                end
                coup=math.max(coup,choc)
            end
        end
    end
    return tension,coup,phase,front
end

-- Un numéro stable et une phase de vol par impulsion, dans une seule constante.
-- Le dernier centième est réservé à la disparition, sans déborder sur le temps suivant.
function A.PhaseTraits(t,graine)
    local k=math.floor(t/A.PERIODE)
    for j=k+1,math.max(0,k-1),-1 do
        local tj=A.Battement(j,graine)
        if t>=tj then
            local prochain=A.Battement(j+1,graine)
            local duree=math.min(0.525,prochain-tj)
            local phase=math.Clamp((t-tj)/duree,0,1)
            return (j%97) + phase*0.99
        end
    end
    return 0
end


-- Position et orientation de la caméra en unités du monde et en degrés.
-- Les valeurs sont calculées à temps absolu. Aucune intégration par image.
local dosageCamera=CreateClientConVar("ark_aura_rp_camera","1",true,false,
    "Tremblement de la caméra de l'aura RP (0 désactive, 1 intensité normale)",0,1)
-- Même front que le vent et la caméra, avec la distance entre les deux
-- personnages. Le recul de la caméra ne déplace donc pas le front.
local function Arrivee(j,tj,graine,portee,distance)
    local vie=math.min(.70,A.Battement(j+1,graine)-tj)
    local pos=math.Clamp((distance-14)/(portee-14),0,1)
    return vie*(1-(1-pos)^.625)
end

local dosageEtau=CreateClientConVar("ark_aura_rp_pression","1",true,false,
    "Resserrement périphérique quand tu subis une aura (0 désactive, 1 normal)",0,1)

-- Deux enveloppes. Les bords du décor ploient brièvement au passage du vent.
-- Les petits battements font respirer le cadre sans relancer le choc entier.
local function Etau(t,graine,distance,gain)
    local force=gain*math.Clamp(dosageEtau:GetFloat(),0,1)*(1-Lisse(A.RAYON_PLEIN,380,distance))
    if force<=0 then return 0,0 end
    local k=math.floor(t/A.PERIODE)
    local maintien,impact=0,0
    for j=math.max(0,k-3),k+1 do
        local tj,fort=A.Battement(j,graine)
        local portee=A.ANNEAU_RAYON*(fort and 1.22 or 1)
        local x=t-tj-Arrivee(j,tj,graine,portee,distance)
        if x>-.14 and x<1.46 then
            local serrer=Lisse(-.14,.095,x)*(1-Lisse(.14,1.46,x))
            local onde=Lisse(0,.067,x)*(1-Lisse(.082,.44,x))
            maintien=math.max(maintien,serrer*(fort and 1 or .69))
            impact=math.max(impact,onde*(fort and 1 or .35))
        end
    end
    return force*maintien,force*impact
end

local function Recul(t,graine,distance,temoin,premiere)
    local k=math.floor(t/A.PERIODE)
    local cote,haut,arriere,tangage,lacet,roulis=0,0,0,0,0,0
    for j=math.max(0,k-2),k+1 do
        local tj,fort=A.Battement(j,graine)
        local age=t-tj
        if age>=0 and age<1.38 then
            local portee=A.ANNEAU_RAYON*(fort and 1.22 or 1)
            local x=age-(temoin and Arrivee(j,tj,graine,portee,distance) or 0)
            local duree=fort and .58 or .285
            if x>0 and x<duree then
                local poids=(fort and 1 or .315)*(premiere and .88 or 1)
                if temoin then poids=poids*(1-Lisse(portee*.76,portee*1.72,distance)) end
                local s=H(j+graine*2)<.5 and -1 or 1
                local env=poids*Lisse(0,.026,x)*(1-Lisse(.57*duree,duree,x))
                local coup=env*math.exp(-math.max(0,x-.036)*(fort and 5.85 or 9.5))
                local z=x*(1+.10*H(graine+j)+.24*x)
                local v=math.sin(43*z+.04)+.19*math.sin(94*z-.55)
                local h=math.sin(56*z-.91)+.23*math.sin(115*z+1.6)
                local sens=temoin and -1 or 1
                -- En contrechamp le choc arrive du porteur. Rebond plus court
                -- en vue subjective, pour ne pas déplacer la vue dans le modèle.
                local translation=coup*(premiere and .52 or 1)
                cote=cote+s*translation*(1.60*h+.48*math.sin(32*z))
                haut=haut+sens*translation*(2.03*v+.51*math.sin(71*z))
                arriere=arriere+translation*(3.28*math.sin(23*z+.55)+.67*math.sin(62*z))
                tangage=tangage-sens*coup*(1.64*v+.30*math.sin(67*z+.55))
                lacet=lacet-s*coup*(.93*h+.25*math.sin(37*z+.51))
                roulis=roulis+s*coup*(1.14*math.sin(34*z-.49)+.23*math.sin(77*z))
            end
        end
    end
    return cote,haut,arriere,tangage,lacet,roulis
end

local margeCamera=Vector(2,2,2)
local minCamera=Vector(-2,-2,-2)
-- À appeler à la fin d'un cadrage personnalisé. Conserve tous les autres
-- champs de la vue, notamment le FOV et les plans de coupe.
--- Supervision qualite (19/12) : un temoin en combat ne subit ni secousse, ni deformation, ni teinte : un porteur hors
--- combat ne doit pas pouvoir gener la visee d'un duel. Le porteur garde son propre rendu.
function A.TemoinEnCombat()
    local p=LocalPlayer()
    return IsValid(p) and (p:GetNWBool("Ark_InCombat",false) or p:GetNWBool("InCombatMode",false))
end
function A.SecouerVue(ply,vue)
    if not vue or not vue.origin or not vue.angles or ply~=LocalPlayer() or not IsValid(ply)
        or not ply:Alive() or ply:InVehicle() or ply:GetViewEntity()~=ply then return vue end
    if A.TemoinEnCombat() then return vue end
    -- Sans le shader (article Workshop pas encore recu), rien n'est dessine : on ne secoue pas non plus une camera
    -- pour une aura invisible (19/12, joueurs connectes avant la publication de l'article 11).
    if not Materiaux() then return vue end
    local gain=math.Clamp(dosageCamera:GetFloat(),0,1)*math.Clamp(dosage:GetFloat(),0,1)
    if gain<=0 then return vue end
    local ct=CurTime()
    local prem=not vue.drawviewer
    local score=0
    local dx,dy,dz,pitch,yaw,roll
    for _,p in ipairs(player.GetAll()) do
        if p:GetNW2Float("ArkAuraRP_T0",0)>0 and p:Alive() and not p:IsDormant() then
            local autre=p~=ply
            local distance=autre and ply:GetPos():Distance(p:GetPos()) or 0
            local env,t=Enveloppe(p,ct)
            if env>0 and distance<380 and (autre or A.TEINTE_LANCEUR) then
                local x,y,z,a,b,c=Recul(t,p:EntIndex()*3.7,distance,autre,prem)
                local intensite=gain*(t<A.FONDU_DEBUT and math.min(1,env*1.95) or env)
                local importance=intensite*(math.abs(x)+math.abs(y)+math.abs(z)+math.abs(a)+math.abs(b)+math.abs(c))
                if importance>score and (not autre or not util.TraceLine({
                    start=ply:WorldSpaceCenter(), endpos=p:WorldSpaceCenter(),
                    mask=MASK_SOLID_BRUSHONLY}).Hit) then
                    score=importance
                    dx,dy,dz=x*intensite,y*intensite,z*intensite
                    pitch,yaw,roll=a*intensite,b*intensite,c*intensite
                end
            end
        end
    end
    if score<.0001 then return vue end
    local ang=vue.angles
    local offset=ang:Right()*dx+ang:Up()*dy-ang:Forward()*dz
    local tr=util.TraceHull({start=vue.origin,endpos=vue.origin+offset,
        mins=minCamera,maxs=margeCamera,filter=ply,mask=MASK_SOLID})
    local fraction=tr.StartSolid and 0 or math.Clamp(tr.Fraction,0,1)
    vue.origin=vue.origin+offset*fraction
    vue.angles=Angle(math.Clamp(ang.p+pitch,-89.9,89.9),ang.y+yaw,ang.r+roll)
    return vue
end

-- Vue GMod classique. Laisser le gamemode et les autres hooks poursuivre
-- leur calcul. La caméra privée du dojo appelle SecouerVue sur son cadrage final.
hook.Add("CalcView","ArkAuraRP_Camera",function(ply,origine,angle)
    if A.VueComposee or not A.AuMoinsUne() then return end
    local vue=A.SecouerVue(ply,{origin=origine,angles=angle})
    if vue.origin~=origine then origine:Set(vue.origin) end
    if vue.angles~=angle then angle:Set(vue.angles) end
end)

local function ImpactEcran(L)
    if A.TemoinEnCombat() then return end
    local intensite=math.Clamp(dosage:GetFloat(),0,1)
    if intensite<=0 then return end
    local sw,sh=ScrW(),ScrH()
    local eye=EyePos()
    local camera=EyeAngles():Forward()
    -- Une seule impulsion par vue. Pas d'empilement si plusieurs auras sont proches.
    for _,x in ipairs(L) do
        if x.d>=A.RAYON_TEINTE then return end
        local p=x.p
        local premiere=p==LocalPlayer() and not p:ShouldDrawLocalPlayer()
        local visible,fx,fy=0,0.5,0.5
        if premiere and A.TEINTE_LANCEUR then
            visible=0.86
        elseif not premiere then
            local cible=p:WorldSpaceCenter()+Z*9
            if (cible-eye):Dot(camera)>12 then
                local s=cible:ToScreen()
                local sx,sy=s.x/sw,s.y/sh
                local champ=1-Lisse(0.38,0.56,math.max(math.abs(sx-0.5),math.abs(sy-0.5)))
                if champ>0 and not util.TraceLine({start=eye,endpos=cible,filter=p,mask=MASK_SOLID_BRUSHONLY}).Hit then
                    visible=champ
                    fx,fy=math.Clamp(sx,0.27,0.73),math.Clamp(sy,0.28,0.72)
                end
            end
        end
        local temoin=p~=LocalPlayer()
        -- À proximité, on ressent la poussée même en regardant ailleurs. Si le
        -- lanceur est hors champ, pas de repère qui révèle sa direction.
        if temoin and x.d<380 then
            local force=0.61*(1-Lisse(A.RAYON_PLEIN,380,x.d))
            if visible<force and not util.TraceLine({start=eye,endpos=p:WorldSpaceCenter(),mask=MASK_SOLID_BRUSHONLY}).Hit then
                local poids=visible/math.max(force,0.001)
                fx,fy=0.5+(fx-0.5)*poids,0.5+(fy-0.5)*poids
                visible=force
            end
        end
        if visible>0.001 then
            local gain=intensite*visible*(1-Lisse(A.RAYON_PLEIN,A.RAYON_TEINTE,x.d))
            gain=gain*(x.t<A.FONDU_DEBUT and math.min(1,x.e*1.95) or x.e)
            if gain<0.003 then return end
            local mt=MateriauImpact()
            if not mt then return end
            local graine=p:EntIndex()*3.7
            local tension,coup,phase,front=A.ImpactOptique(x.t,graine)
            if A.DEBUG and temoin and not A.DebugTemoin then
                A.DebugTemoin=true
                print("[Aura RP] pression ecran temoin v34, lanceur distinct "..p:EntIndex().." et joueur "..LocalPlayer():EntIndex())
            end
            local pul=math.min(1,A.Pulsation(x.t,graine))
            render.UpdateScreenEffectTexture(0)
            mt:SetFloat("$c0_x",fx) mt:SetFloat("$c0_y",fy) mt:SetFloat("$c0_z",sw/sh) mt:SetFloat("$c0_w",1/sh)
            -- Toujours remettre ces deux valeurs à zéro pour la vue du lanceur.
            local serrage,onde=0,0
            local moi=LocalPlayer()
            if temoin and IsValid(moi) and moi:Alive() and moi:GetViewEntity()==moi
                and not moi:InVehicle() and not A.Active(moi) then
                local distance=moi:GetPos():Distance(p:GetPos())
                if distance<380 and not util.TraceLine({start=moi:WorldSpaceCenter(),
                    endpos=p:WorldSpaceCenter(),mask=MASK_SOLID_BRUSHONLY}).Hit then
                    serrage,onde=Etau(x.t,graine,distance,gain)
                end
            end
            mt:SetFloat("$c1_x",serrage) mt:SetFloat("$c1_y",onde)
            mt:SetFloat("$c2_x",tension*gain) mt:SetFloat("$c2_y",coup*gain) mt:SetFloat("$c2_z",phase) mt:SetFloat("$c2_w",front*gain)
            -- Couleur RVB sur 24 bits (représentable en float), signe pour la vue subjective.
            local c=A.Palette(p).ton
            local rgb=c.r*65536+c.g*256+c.b
            mt:SetFloat("$c3_x",A.PhaseTraits(x.t,graine)) mt:SetFloat("$c3_y",pul*gain) mt:SetFloat("$c3_z",temoin and -gain or gain) mt:SetFloat("$c3_w",premiere and -rgb or rgb)
            render.SetMaterial(mt)
            QuadEcran()
            return
        end
    end
end


-- Pesanteur visuelle. Les témoins gardent leur pose et leur liberté de mouvement.
-- Les traits sont des surfaces orientées en 3D, avec le test de profondeur du jeu.
local encrePoids
local function MateriauPoids()
    if not encrePoids then
        encrePoids=CreateMaterial("ArkAuraRP_Poids29","UnlitGeneric",{
            ["$basetexture"]="vgui/white",["$vertexalpha"]="1",["$vertexcolor"]="1",
            ["$translucent"]="1",["$nocull"]="1",["$ignorez"]="0"
        })
    end
    return encrePoids
end

-- Hauteur de la tête réelle, même si les dimensions de collision du joueur
-- correspondent encore à la pose debout. On réserve un passage devant le visage.
local function HauteurPoids(p,base)
    local id=p:LookupBone("ValveBiped.Bip01_Head1")
    local m=id and p:GetBoneMatrix(id)
    local tete=m and m:GetTranslation() or p:EyePos()
    local h=tete.z-base.z
    if h<16 or h>102 then h=p:Crouching() and 34 or 63 tete=base+Z*h end
    return h,tete
end

-- Le premier choc traverse l'espace, puis comprime les traits vers le sol.
local function OndePoids(t,graine)
    local k=math.floor(t/A.PERIODE)
    local intensite,descente=0,0
    for j=math.max(0,k-2),k+1 do
        local instant,fort=A.Battement(j,graine)
        local age=t-instant
        if age>=0 and age<0.64 then
            local force=(fort and 1 or 0.69)*Lisse(0,0.078,age)*(1-Lisse(0.19,0.61,age))
            if force>intensite then
                intensite=force
                descente=Lisse(0.02,0.36,age)
            end
        end
    end
    return intensite,descente
end

-- Chaque groupe est centré sur une tête. Le plan du dessin est parallèle
-- au capteur, pour garder les traits verticaux même en contre-plongée.
local function PointeEncre(g,x,z,a)
    VQ:SetUnpacked(g.x+x*g.r.x+z*g.u.x,g.y+x*g.r.y+z*g.u.y,g.z+x*g.r.z+z*g.u.z)
    PO(VQ) TC(0,0.5,0.5) CO(2,1,6,math.floor(a+0.5)) AV()
end
local function Filet(g,x,haut,bas,w,a,biais)
    -- Densité maximale dans le tiers supérieur. En bas, une pointe à un cheveu.
    local xp,wp,hp,ap=x,0.55*w,haut,0
    for i=1,4 do
        local k=i==1 and 0.19 or i==2 and 0.45 or i==3 and 0.80 or 1
        local z=haut+(bas-haut)*k
        local xn=x+biais*k
        local wn=w*(i==1 and 1 or i==2 and 0.89 or i==3 and 0.42 or 0.015)
        local an=a*(i==1 and 0.47 or i==2 and 1 or i==3 and 0.92 or 0.41)
        PointeEncre(g,xp-wp,hp,ap) PointeEncre(g,xp+wp,hp,ap)
        PointeEncre(g,xn+wn,z,an) PointeEncre(g,xn-wn,z,an)
        xp,wp,hp,ap=xn,wn,z,an
    end
end

local function PoidsCorps(p,source,d,eye,base,gain)
    local t=source.t-math.min(0.29,d/880)
    local niveau=gain*Lisse(0.21,0.36,t)
    if niveau<0.008 then return end
    local hauteur,tete=HauteurPoids(p,base)
    local a=EyeAngles()
    local r,u,f=a:Right(),a:Up(),a:Forward()
    local prof=(tete-eye):Dot(f)
    if prof<33 then return end
    local force,chute=OndePoids(t,source.p:EntIndex()*3.7)
    local graine=p:EntIndex()*39.27
    -- Se placer derrière la silhouette, en compensant le décalage de parallaxe.
    -- Le visage et les cheveux masquent les hachures par la profondeur du jeu.
    local rayon=tete-eye
    local recul=rayon*(11/prof)
    local g={x=tete.x+recul.x,y=tete.y+recul.y,z=tete.z+recul.z,r=r,u=u}
    local poids=niveau*(0.35+0.49*force)
    local portee=math.Clamp(hauteur/52,0.80,1.10)
    -- Un léger mouvement de la pointe vers le bas sur chaque pulsation. Le
    -- tirage latéral est stable dans le temps, pour éviter l'aspect de pluie.
    local pression=force*(0.46+0.85*chute)
    local aminci=1-Lisse(360,900,prof)*0.43
    mesh.Begin(MATERIAL_QUADS,(11+4)*4)
    for i=-5,5 do
        local s=graine+i*12.61
        local v,q,b=H(s),H(s+3),H(s+11)
        local x=(i+(v-0.5)*0.60)*3.35
        local bord=math.abs(x)/20.7
        local air=math.sin(t*(3.4+3.1*v)+9*q)
        local haut=(44+15*v+6*q-14*bord*bord+air*1.4)*portee
        local bas=(9-24*q-pression*(7+5*v)+air*1.5)*portee
        local w=(0.20+0.28*b*b)*(0.93+0.13*force)
        local opacite=255*poids*aminci*(1-0.64*bord^4)*(0.72+0.28*v)
        Filet(g,x,haut,bas,w,opacite,0.24*(v-0.5))
    end
    -- Quelques traits très légers se prolongent sur les épaules, à côté du visage.
    local avant=rayon*(math.min(0.34,15/prof))
    g.x,g.y,g.z=tete.x-avant.x,tete.y-avant.y,tete.z-avant.z
    for cote=-1,1,2 do
        for i=1,2 do
            local s=graine+cote*i*12.1
            local q,b=H(s+1),H(s+4)
            local x=cote*(4.1+i*3.1+q)
            local haut=(13+17*q)*portee
            local bas=(-6-11*b-10*pression+math.sin(t*5+17*q)*1.6)*portee
            Filet(g,x,haut,bas,0.21+0.11*b,192*poids*aminci,cote*0.06)
        end
    end
    mesh.End()
end

local function PressionVoisine(L)
    local eye=EyePos()
    local dir=EyeAngles():Forward()
    local exclus={}
    for _,x in ipairs(L) do exclus[x.p]=true end
    local actifs=0
    for _,p in ipairs(player.GetAll()) do
        if not exclus[p] and p:Alive() and not p:IsDormant() and not p:GetNoDraw()
          and (p~=LocalPlayer() or p:ShouldDrawLocalPlayer()) then
            local base=p:GetPos()
            local centre=p:WorldSpaceCenter()
            local profondeur=(centre-eye):Dot(dir)
            if profondeur>20 and profondeur<1350 then
                local intensite,source,dist=0,nil,0
                for _,x in ipairs(L) do
                    local d=base:Distance(x.p:GetPos())
                    local gain=x.e*(1-Lisse(A.RAYON_PLEIN,380,d))
                    if gain>intensite and not util.TraceLine({start=x.p:WorldSpaceCenter(),endpos=centre,mask=MASK_SOLID_BRUSHONLY}).Hit then
                        intensite,source,dist=gain,x,d
                    end
                end
                if source and not util.TraceLine({start=eye,endpos=centre,mask=MASK_SOLID_BRUSHONLY}).Hit then
                    if actifs==0 then render.SetMaterial(MateriauPoids()) end
                    actifs=actifs+1
                    PoidsCorps(p,source,dist,eye,base,intensite*(1-Lisse(900,1350,profondeur)))
                end
            end
        end
    end
    if A.DEBUG and actifs>0 and not A.DebugPoids then
        A.DebugPoids=true
        print("[Aura RP] pression liee aux temoins v29, candidats visibles : "..actifs)
    end
end



local function Dessiner(bDepth, bSkybox)
    if bDepth or bSkybox or A.EnMasque or not A.AuMoinsUne() then return end
    local rt = render.GetRenderTarget()
    if rt and (rt:Width() ~= ScrW() or rt:Height() ~= ScrH()) then return end       -- miroirs, caméras, réflexions : jamais
    -- Reflets et refraction de l'eau : memes dimensions que l'ecran, le dessin y passait 3 fois par image pres de l'eau
    -- (banc du 19/12 : 1,2 a 1,5 ms par passe). L'aura ne se voit plus dans l'eau, l'image principale ne change pas.
    if rt and string.find(rt:GetName(), "water", 1, true) then return end
    local ct = CurTime()
    local L = Lanceurs(ct)
    if #L == 0 then return end
    if not Materiaux() then return end
    local t0 = A.MESURE and SysTime()
    for i, x in ipairs(L) do
        local teinte = 0
        if i == 1 and (A.TEINTE_LANCEUR or x.p ~= LocalPlayer()) and (x.p == LocalPlayer() or not A.TemoinEnCombat()) then
            local k = 1 - math.Clamp((x.d - A.RAYON_PLEIN) / math.max(A.RAYON_TEINTE - A.RAYON_PLEIN, 1), 0, 1)
            teinte = A.TEINTE_FORCE * x.e * k * k * (3 - 2 * k)
        end
        local ok, err = pcall(Passe, x, teinte)
        if not ok and not A.ErrPasse then A.ErrPasse = true print("[Aura RP] passe : " .. tostring(err)) end
    end
    -- Le vent en relief passe après la teinte, avec la profondeur du décor.
    for _, x in ipairs(L) do
        local ok, err = pcall(Anneaux, x)
        if not ok and not A.ErrAnneaux then A.ErrAnneaux = true print("[Aura RP] anneaux : " .. tostring(err)) end
    end
    if A.Ornement then
        for _, x in ipairs(L) do
            local ok,err=pcall(A.Ornement,x)
            if not ok and not A.ErrOrnement then
                A.ErrOrnement=true
                print("[Aura RP] ornement : "..tostring(err))
            end
        end
    end
    local okP, errP=pcall(PressionVoisine,L)
    if not okP and not A.ErrPoids then A.ErrPoids=true print("[Aura RP] pression : "..tostring(errP)) end
    local ok, err=pcall(ImpactEcran,L)
    if not ok and not A.ErrImpact then A.ErrImpact=true print("[Aura RP] impact écran : "..tostring(err)) end
    if t0 then A.MESURE(SysTime() - t0) end
end
hook.Add("PostDrawTranslucentRenderables", "ArkAuraRP_Dessin", Dessiner)



