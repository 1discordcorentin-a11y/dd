-- oink.industries
-- lua source: addons/lp_sonorisation/lua/weapons/weapon_lpsono_vox.lua
if SERVER then AddCSLuaFile() end
SWEP.Base="weapon_base"
SWEP.PrintName="Noxelle Vox HF"
SWEP.Spawnable=false
SWEP.AdminOnly=true
SWEP.Slot=5
SWEP.SlotPos=2
SWEP.DrawAmmo=false
SWEP.DrawCrosshair=true
SWEP.ViewModel="models/lp_sonorisation/club/voxhand.mdl"
SWEP.WorldModel=SWEP.ViewModel
SWEP.ViewModelFOV=60
SWEP.Primary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}
SWEP.Secondary=SWEP.Primary
SWEP.ShouldDropOnDie=function() return false end

function SWEP:SetupDataTables()
    self:NetworkVar("Entity",0,"Receiver")
end
function SWEP:Initialize() self:SetHoldType("duel") end
function SWEP:Deploy() self:SetHoldType("duel") return true end
function SWEP:Think()
    local m=self:GetReceiver()
    local pose=IsValid(m) and m:GetAnnouncer()==self:GetOwner() and "camera" or "duel"
    if self:GetHoldType()~=pose then self:SetHoldType(pose) end
end
function SWEP:Holster()
    if SERVER then LP_Sono.HFClose(self) end
    return true
end
local function control(self,action)
    self:SetNextPrimaryFire(CurTime()+.4)
    self:SetNextSecondaryFire(CurTime()+.4)
    if SERVER then LP_Sono.HFControl(self,action) end
end
function SWEP:PrimaryAttack() control(self,"toggle") end
function SWEP:SecondaryAttack() control(self,"pass") end
function SWEP:Reload() if SERVER then LP_Sono.HFControl(self,"return") end end
if SERVER then return end

function SWEP:GetViewModelPosition(pos,ang)
    local a=Angle(ang.p,ang.y,ang.r)
    local origin=pos+a:Forward()*17+a:Right()*6-a:Up()*6
    a:RotateAroundAxis(a:Forward(),-22)
    a:RotateAroundAxis(a:Right(),-14)
    return origin,a
end
local offset,rotation=Vector(3.3,-1.5,-1),Angle(0,0,180)
function SWEP:DrawWorldModel() end
local model
hook.Add("PostPlayerDraw","LPSono.VoxHand",function(p)
    local w=p:GetActiveWeapon()
    if not IsValid(w) or w:GetClass()~="weapon_lpsono_vox" then return end
    local bone=p:LookupBone("ValveBiped.Bip01_R_Hand")
    local mat=bone and p:GetBoneMatrix(bone)
    if not mat then return end
    if not IsValid(model) then
        model=ClientsideModel(w.WorldModel,RENDERGROUP_OPAQUE)
        if not IsValid(model) then return end
        model:SetNoDraw(true)
    end
    local pos,ang=LocalToWorld(offset,rotation,mat:GetTranslation(),mat:GetAngles())
    if w:GetHoldType()=="camera" then
        local head=p:LookupBone("ValveBiped.Bip01_Head1")
        local hm=head and p:GetBoneMatrix(head)
        if hm then
            pos=pos-Vector(0,0,2.7)+(pos-hm:GetTranslation()):GetNormalized()*1.25
            ang=(hm:GetTranslation()-pos):Angle()
            ang:RotateAroundAxis(ang:Right(),-90)
        end
    end
    model:SetPos(pos)
    model:SetAngles(ang)
    model:SetupBones()
    model:DrawModel()
end)
hook.Add("ShutDown","LPSono.VoxHand",function() if IsValid(model) then model:Remove() end end)
local ok,warn=Color(75,255,200),Color(255,154,100)
local background=Color(10,14,26,230)
function SWEP:DrawHUD()
    local m=self:GetReceiver()
    if not IsValid(m) then return end
    local x,y=ScrW()/2,ScrH()*.78
    local d=m:GetDesk()
    local dist=EyePos():Distance(m:WorldSpaceCenter())
    local state="FERMÉ"
    if not IsValid(d) or not LP_Sono.On(m) or not LP_Sono.On(d) then state="HORS SERVICE"
    elseif m:GetReserve()==0 then state="PILE VIDE"
    elseif dist>LP_Sono.Stage.hfRange then state="HORS PORTÉE"
    elseif m:GetMuted() or m:GetTrim()==0 or d:GetMaster()==0 or LP_Sono.MicGain(d,m)==0 then state="COUPÉ EN RÉGIE"
    elseif m:GetAnnouncer()==LocalPlayer() then state=m:GetVoiceLive() and "LIVE" or "OUVERT" end
    draw.RoundedBox(6,x-200,y,400,62,background)
    draw.SimpleText("VOX HF  #"..m:EntIndex().."   /   "..state.."   /   ".."HF "..math.Round(LP_Sono.HFSignal(m,LocalPlayer())*100).."%   /   Pile "..m:GetReserve().."%","DermaDefaultBold",x,y+9,(state=="OUVERT" or state=="LIVE") and ok or warn,1)
    draw.SimpleText("Clic gauche • Marche / arrêt      Clic droit • Passer      R • Rendre","DermaDefault",x,y+25,color_white,1)
    local tip="Pour parler, utilisez votre touche vocale habituelle."
    if state=="LIVE" then
        tip=m:GetVoiceReceived() and "Voix reçue par un autre joueur • aucun retour automatique" or m:GetVoiceRouted() and "Relais autorisé • réception non confirmée" or "Aucun relais • vérifiez la portée et les zones"
    elseif state=="OUVERT" and LocalPlayer():IsSpeaking() then
        tip="Voix locale détectée • en attente du relais serveur…"
    end
    draw.SimpleText(tip,"DermaDefault",x,y+41,ok,1)
end

