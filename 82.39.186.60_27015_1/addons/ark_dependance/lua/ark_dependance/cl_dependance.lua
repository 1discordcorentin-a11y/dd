-- oink.industries
-- lua source: addons/ark_dependance/lua/ark_dependance/cl_dependance.lua
local untilTime=0
local function active()
    local p=LocalPlayer()
    return IsValid(p) and p:GetNWBool("ArkMedical_Active",false)
        and p:GetNWInt("CharacterId",0)>0
        and p:GetNWInt("ArkMedical_Character",0)==p:GetNWInt("CharacterId",0)
end
function Ark_MedicalDependent() return active() end
function Ark_MedicalReserve()
    if active() then return LocalPlayer():GetNWInt("ArkMedical_Reserve",100) end
end
net.Receive("ArkMedical_DoseFX",function() untilTime=RealTime()+3 end)
hook.Add("HUDPaint","ArkMedical_Prise",function()
    local left=untilTime-RealTime()
    if left<=0 then return end
    local a=math.sin(math.Clamp(left/3,0,1)*math.pi)*32
    surface.SetDrawColor(110,190,220,a)
    surface.DrawRect(0,0,ScrW(),ScrH())
end)

-- Mort de manque : ecran plein « VOUS ETES MORT », puis le tirage et son verdict.
-- Dessine en DrawOverlay pour passer au-dessus du menu de personnage qui s'ouvre
-- lorsque le tirage donne un RPK.
local MORT_DUREE=11
local mort=nil
local function police(nom,taille,graisse)
    surface.CreateFont(nom,{font="League Spartan",size=math.floor(taille*ScrH()/1080),weight=graisse,antialias=true})
end
police("ArkMedical.MortTitre",84,900)
police("ArkMedical.MortTexte",30,500)
police("ArkMedical.MortPetit",22,500)
net.Receive("ArkMedical_Mort",function()
    local roll=net.ReadUInt(7)
    local rpk=net.ReadBool()
    mort={debut=RealTime(),roll=roll,rpk=rpk}
end)
hook.Add("DrawOverlay","ArkMedical_Mort",function()
    if not mort then return end
    local t=RealTime()-mort.debut
    if t>MORT_DUREE then mort=nil return end
    local a=math.Clamp(t<1 and t or (t>MORT_DUREE-2 and (MORT_DUREE-t)/2 or 1),0,1)
    local w,h=ScrW(),ScrH()
    surface.SetDrawColor(0,0,0,235*a); surface.DrawRect(0,0,w,h)
    surface.SetDrawColor(120,0,0,60*a); surface.DrawRect(0,h*0.36,w,h*0.02)
    draw.SimpleText("VOUS ÊTES MORT","ArkMedical.MortTitre",w/2,h*0.42,Color(205,25,25,255*a),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    draw.SimpleText("Votre corps n'a pas supporté le manque.","ArkMedical.MortTexte",w/2,h*0.50,Color(230,230,230,255*a),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    if t>3 then
        local b=math.Clamp(t-3,0,1)*a
        draw.SimpleText("Lancer du destin : "..mort.roll.." / 100","ArkMedical.MortTexte",w/2,h*0.60,Color(255,220,120,255*b),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    if t>4.5 then
        local c=math.Clamp(t-4.5,0,1)*a
        local verdict=mort.rpk and "Le destin tranche : mort définitive de votre personnage." or "Le destin vous épargne : vous perdez connaissance."
        draw.SimpleText(verdict,"ArkMedical.MortTexte",w/2,h*0.66,mort.rpk and Color(255,90,90,255*c) or Color(140,230,150,255*c),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        local suite=mort.rpk and "Vous allez choisir un nouveau personnage." or "Un médecin peut encore vous relever."
        draw.SimpleText(suite,"ArkMedical.MortPetit",w/2,h*0.71,Color(180,180,180,255*c),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
end)

-- Pendant les 5 minutes a 0 % : flou d'ecran qui s'epaissit, voile rouge qui bat,
-- avertissement et compte a rebours. Le serveur pousse ArkMedical_Restant (secondes)
-- chaque seconde ; rien n'est affiche si le joueur est deja evanoui (vignette KO)
-- ou pendant l'ecran de mort.
local MORT_DELAI=300
local blur=Material("pp/blurscreen")
police("ArkMedical.AvertTitre",44,900)
police("ArkMedical.AvertTexte",26,500)
local function restant()
    local p=LocalPlayer()
    if not active() or not IsValid(p) or not p:Alive() or p:GetNWBool("Ark_KO",false) then return end
    local r=p:GetNWInt("ArkMedical_Restant",0)
    if r<=0 then return end
    return r
end
hook.Add("HUDPaint","ArkMedical_Avertissement",function()
    if mort then return end
    local r=restant()
    if not r then return end
    local w,h=ScrW(),ScrH()
    local urgence=1-math.Clamp(r/MORT_DELAI,0,1)
    local puls=0.5+0.5*math.sin(RealTime()*(3+urgence*5))
    surface.SetDrawColor(255,255,255)
    surface.SetMaterial(blur)
    local force=1.5+urgence*5
    for i=1,3 do
        blur:SetFloat("$blur",(i/3)*force)
        blur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0,0,w,h)
    end
    surface.SetDrawColor(120,0,0,(25+70*urgence)*puls)
    surface.DrawRect(0,0,w,h)
    local m,s=math.floor(r/60),r%60
    draw.SimpleText("MANQUE CRITIQUE","ArkMedical.AvertTitre",w/2,h*0.11,Color(230,40,40,200+55*puls),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    draw.SimpleText("Ton ninja va mourir s'il ne prend pas son traitement.","ArkMedical.AvertTexte",w/2,h*0.165,Color(240,240,240),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    draw.SimpleText(string.format("Mort dans %d:%02d",m,s),"ArkMedical.AvertTitre",w/2,h*0.225,Color(255,200,120),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    draw.SimpleText("Consulte d'urgence un médecin ou prends une dose.","ArkMedical.AvertTexte",w/2,h*0.28,Color(200,200,200),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end)
-- Le coeur : la derniere minute du manque, et l'ecran de mort jusqu'au verdict.
-- `player/heartbeat1.wav` BOUCLE TOUT SEUL : chaque surface.PlaySound lancait
-- une boucle que rien n'arretait (report du 11 octobre 2026). Lance une fois
-- par EmitSound, coupe par StopSound, decide dans Think (4 fois par seconde).
local SON_COEUR="player/heartbeat1.wav"
local coeurJoue,prochainCoeur=false,0
hook.Add("Think","ArkMedical_Coeur",function()
    local now=RealTime()
    if now<prochainCoeur then return end
    prochainCoeur=now+0.25
    local veut
    if mort then
        veut=now-mort.debut<4.5
    else
        local r=restant()
        veut=r~=nil and r<=60
    end
    if veut==coeurJoue then return end
    local lp=LocalPlayer()
    if not IsValid(lp) then return end
    coeurJoue=veut
    if veut then lp:EmitSound(SON_COEUR,60,100,0.6) else lp:StopSound(SON_COEUR) end
end)
-- Antidote : voile vert de 3 s, le pendant du flash bleu de la prise.
local antidoteUntil=0
net.Receive("ArkMedical_AntidoteFX",function() antidoteUntil=RealTime()+3 end)
hook.Add("HUDPaint","ArkMedical_Antidote",function()
    local left=antidoteUntil-RealTime()
    if left<=0 then return end
    local a=math.sin(math.Clamp(left/3,0,1)*math.pi)*40
    surface.SetDrawColor(120,220,140,a)
    surface.DrawRect(0,0,ScrW(),ScrH())
end)
ArkMedical_MortPret=3

