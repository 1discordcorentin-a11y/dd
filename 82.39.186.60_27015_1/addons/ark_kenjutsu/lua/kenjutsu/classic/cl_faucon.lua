-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_faucon.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.FauconVisual then P.FauconVisual.Clear() end
local F={Active={},Impacts={},Launches={},DiveSounds={}};P.FauconVisual=F
local confirmButton=CreateClientConVar("arkaia_ken_classic_faucon_confirm","1",true,false,"Bouton souris validation : 1 gauche, 2 droit, 3 milieu",1,3)
local cancelButton=CreateClientConVar("arkaia_ken_classic_faucon_cancel","2",true,false,"Bouton souris annulation : 1 gauche, 2 droit, 3 milieu",1,3)
local beam=Material("sprites/physbeam")
local sounds={"slayn/arkaia/arkaia_ken_classic/zone_blink.wav","slayn/arkaia/arkaia_ken_classic/zone_slash.wav","slayn/arkaia/arkaia_ken_classic/zone_final.wav"}
local birds="slayn/arkaia/arkaia_ken_classic/faucon_birds.wav"
local boom="slayn/arkaia/arkaia_ken_classic/faucon_boom.wav";local riseSound="slayn/arkaia/arkaia_ken_classic/faucon_rise.wav"
util.PrecacheSound(birds)
util.PrecacheSound(boom);util.PrecacheSound(riseSound)
for _,name in ipairs(sounds) do if file.Exists("sound/"..name,"GAME") then util.PrecacheSound(name) end end
local function audible(kind,pos)
    local cv=nil;if cv and not cv:GetBool() then return end
    local p=LocalPlayer();if IsValid(p) and p:EyePos():DistToSqr(pos)<1200^2 then
        sound.Play(sounds[kind+1],pos,kind==2 and 78 or (kind==1 and 80 or 68),kind==2 and 90 or 110,kind==2 and .75 or (kind==1 and 1 or .45))
        if kind==2 then sound.Play(boom,pos,80,90,.55)
        elseif kind==0 then sound.Play(riseSound,pos,72,100,.40) end
    end
end
local function stopBird(p)
    local r=F.DiveSounds[p];if r then r.patch:Stop();F.DiveSounds[p]=nil end
end
function F.Clear()
    if P.FauconSelected then P.FauconSelected.Clear() end
    for p in pairs(F.DiveSounds) do stopBird(p) end
    for _,r in pairs(F.Active) do if r.emitter then r.emitter:Finish() end end
    for _,r in ipairs(F.Impacts) do
        if IsValid(r.fx) then r.fx:StopEmission(false,true) end
        if IsValid(r.rocks) then r.rocks:StopEmission(false,true) end
        if r.emitter then r.emitter:Finish() end
    end
    F.Active={};F.Impacts={};F.Launches={};F.Aim=nil
end
local function basis(normal)
    local side=normal:Cross(Vector(1,0,0))
    if side:LengthSqr()<.01 then side=normal:Cross(Vector(0,1,0)) end
    side=side:GetNormalized();return side,normal:Cross(side):GetNormalized()
end
local function mouseCode(cv)return ({MOUSE_LEFT,MOUSE_RIGHT,MOUSE_MIDDLE})[math.Clamp(cv:GetInt(),1,3)] end
net.Receive("arkaia_ken_classic_faucon_aim",function()
    local anchor,origin=net.ReadVector(),net.ReadVector()
    local c={range=net.ReadFloat(),maxDrop=net.ReadFloat(),radius=net.ReadFloat()};local duration=net.ReadFloat()
    F.Aim={anchor=anchor,origin=origin,config=c,born=CurTime(),expires=CurTime()+duration,
        confirmHeld=input.IsMouseDown(mouseCode(confirmButton)),cancelHeld=input.IsMouseDown(mouseCode(cancelButton))}
end)
function F.EvaluateTarget(wish,normal)
    local a=F.Aim;if not a then return end
    local p=LocalPlayer();a.wish=wish
    a.valid=false;a.reason="Vise un point au sol";a.pos=a.wish;a.normal=normal
    if a.wish then
        local dest,normal=P.FauconDestination(p,p:GetPos(),a.origin,a.config,a.wish)
        a.valid=dest~=nil;a.pos=dest or a.wish;a.normal=dest and normal or a.normal
        a.reason=dest and "Cible atteignable" or normal
    end
end
function F.UpdateTarget()
    local p=LocalPlayer();local view=render.GetViewSetup()
    if not F.Aim or not IsValid(p) or not view or not view.origin or not view.angles then return end
    local tr=util.TraceLine({start=view.origin,endpos=view.origin+view.angles:Forward()*65536,filter=p,mask=MASK_PLAYERSOLID})
    F.EvaluateTarget(P.FauconPointVise(p,tr,p:GetPos()),tr.HitNormal)
end
function F.SendSelection(mode,wish)
    net.Start("arkaia_ken_classic_faucon_select");net.WriteUInt(mode,2)
    if mode==1 or mode==3 then net.WriteVector(wish) end
    net.SendToServer()
end
-- LE SERVEUR VISE AVEC LA CAMERA DU JOUEUR, PLUS AVEC SES YEUX. Le clic lu
-- dans la commande visait depuis la tete du personnage ; l'anneau, lui, se
-- calcule depuis la camera a la troisieme personne, derriere lui. A 480
-- unites de haut, les deux rayons ne tombent pas au meme endroit : l'anneau
-- etait vert et le serveur refusait. On lui envoie donc le point vise, dix
-- fois par seconde, le temps de la visee seulement ; il le revalide.
local prochainVise=0
function F.EnvoyerVise()
    local a=F.Aim
    if not a or not a.valid or not a.wish or CurTime()<prochainVise then return end
    prochainVise=CurTime()+.1
    F.SendSelection(3,a.wish)
end
function F.PollAim()
    local a=F.Aim;if not a then return end
    if CurTime()>=a.expires then F.Aim=nil;return end
    local down=input.IsMouseDown(mouseCode(confirmButton));local cancel=input.IsMouseDown(mouseCode(cancelButton))
    local pressed=down and not a.confirmHeld;local canceled=cancel and not a.cancelHeld
    a.confirmHeld=down;a.cancelHeld=cancel
    local p=LocalPlayer()
    if not IsValid(p) or not p:Alive() then F.Aim=nil;return end
    if not system.HasFocus() or gui.IsGameUIVisible() or vgui.CursorVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
    if canceled then F.SendSelection(2);F.Aim=nil;return end
    F.UpdateTarget()
    F.EnvoyerVise()
    if pressed and a.valid and CurTime()-a.born>=.15 then
        F.SendSelection(1,a.wish)
    end
end
hook.Add("Think","ArkaiaKenClassic_FauconAim",F.PollAim)
hook.Add("HUDPaint","ArkaiaKenClassic_FauconAim",function()
    local a=F.Aim;if not a then return end
    local labels={"clic gauche","clic droit","clic milieu"}
    local txt=string.format("FAUCON  %.1f s | %s : plonger | %s : annuler",math.max(0,a.expires-CurTime()),labels[confirmButton:GetInt()] or "souris",labels[cancelButton:GetInt()] or "souris")
    draw.SimpleTextOutlined(txt,"Trebuchet24",ScrW()/2,ScrH()*.72,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,color_black)
    draw.SimpleTextOutlined(a.reason or "Vise un point au sol","Trebuchet24",ScrW()/2,ScrH()*.76,a.valid and Color(80,255,170) or Color(255,100,80),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,color_black)
end)
hook.Add("PostDrawTranslucentRenderables","ArkaiaKenClassic_FauconTarget",function(depth,sky)
    if depth or sky then return end
    local a=F.Aim;if not a then return end
    F.UpdateTarget();if not a.pos or not a.normal then return end
    local side,front=basis(a.normal);local pos=a.pos+a.normal*3
    local color=a.valid and Color(80,255,170,240) or Color(255,70,55,240)
    render.SetMaterial(beam);render.StartBeam(49)
    for i=0,48 do local angle=i/48*math.pi*2;render.AddBeam(pos+(side*math.cos(angle)+front*math.sin(angle))*a.config.radius,5,i/6,color) end
    render.EndBeam()
    render.StartBeam(2);render.AddBeam(pos-side*12,4,0,color);render.AddBeam(pos+side*12,4,1,color);render.EndBeam()
    render.StartBeam(2);render.AddBeam(pos-front*12,4,0,color);render.AddBeam(pos+front*12,4,1,color);render.EndBeam()
end)
net.Receive("arkaia_ken_classic_faucon_v1",function()
    local kind,p=net.ReadUInt(3),net.ReadEntity()
    local pos,normal=net.ReadVector(),net.ReadVector();local radius=net.ReadFloat()
    local selected=P.FauconSelected
    if kind==6 then if selected and selected.VictimLanding then selected.VictimLanding(p,pos,normal) end;return end
    if kind==5 then if selected then selected.Hit(p,pos) end;return end
    if kind~=0 then stopBird(p);if p==LocalPlayer() then F.Aim=nil end end
    if kind==3 then if selected then selected.StopSword(p) end;return end
    if kind==1 and IsValid(p) then
        local cv=nil;local viewer=LocalPlayer()
        if (not cv or cv:GetBool()) and IsValid(viewer) and viewer:EyePos():DistToSqr(pos)<1200^2 then
            local patch=CreateSound(p,birds)
            if patch then patch:SetSoundLevel(70);patch:PlayEx(.40,105);F.DiveSounds[p]={patch=patch,expires=CurTime()+1.1} end
        end
    end
    audible(kind,pos)
    if not selected then return end
    if kind==0 then selected.Start(p,pos)
    elseif kind==2 then selected.Impact(p,pos,normal) end
end)
hook.Add("Think","ArkaiaKenClassic_FauconVisual",function()
    if P.VFX and not P.VFX:GetBool() then local aim=F.Aim;F.Clear();F.Aim=aim;return end
    local now=CurTime()
    for p,r in pairs(F.DiveSounds) do
        local cv=nil
        if not IsValid(p) or now>=r.expires or (cv and not cv:GetBool()) then stopBird(p) end
    end
end)
hook.Remove("PostDrawTranslucentRenderables","ArkaiaKenClassic_Faucon")
hook.Add("PostCleanupMap","ArkaiaKenClassic_FauconVisual",F.Clear)
hook.Add("ShutDown","ArkaiaKenClassic_FauconVisual",F.Clear)

