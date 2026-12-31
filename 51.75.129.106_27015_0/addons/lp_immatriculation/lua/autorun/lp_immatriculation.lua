-- oink.industries
-- lua source: addons/lp_immatriculation/lua/autorun/lp_immatriculation.lua
LPImmat = {}
local I = LPImmat
-- Durées réelles en minutes, communes au sélecteur et à la validation serveur.
I.DureesPret = {15, 30, 60, 120, 240, 1440}
I.PretParDefaut = 60
function I.LibellePret(minutes)
    if minutes%60==0 then return (minutes/60).." h" end
    return minutes.." min"
end
I.Modele = "models/blackterios_glide_vehicles/licenseplates/europeplate.mdl"
I.Distance = 2500
I.DureeRecherche = 300
I.Cle = "ll_plate" -- clé réseau conservée pour l’outil de modération

-- Hall derrière les portes porte_accueil_mairie de rp_pinescity_parislibertyrp.
I.Mairie = Vector(-8600, 8570, 128)
function I.ALaMairie(p)
    local d = p:GetPos() - I.Mairie
    return math.abs(d.x) <= 300 and math.abs(d.y) <= 122 and math.abs(d.z) <= 60
end

function I.Staff(p)
    return LPMod and LPMod.EstStaff(p) and LPMod.EnService(p)
end

function I.Acces(p)
    return I.Staff(p) or (LPPolice and LPPolice.EstAgent(p))
end

function I.Normaliser(s)
    local brut = string.upper(s):gsub("[%s%-]", "")
    local a, n, b = brut:match("^([A-Z][A-Z])(%d%d%d)([A-Z][A-Z])$")
    if a then return a .. "-" .. n .. "-" .. b end
    local id = brut:match("^SV(%d+)$")
    if id and #id <= 10 and tonumber(id) > 0 and tonumber(id) <= 4294967295 then
        return string.format("SV-%06d", tonumber(id))
    end
end

function I.VerifierChangement(s)
    local p = I.Normaliser(s)
    if not p or not LPGarage.PlaqueValide(p) then return "Utilise le format AB-123-CD." end
    if p:find("[IOU]") then return "Les lettres I, O et U sont interdites." end
    if p:sub(4, 6) == "000" then return "Choisis un nombre de 001 à 999." end
    if p:match("^WW") or p:match("^SS") then return "Les préfixes WW et SS sont réservés." end
end

-- Tarifs en espèces et délais en secondes. Les positions F6 priment sur les valeurs par défaut.
I.Guichet = {
    delaiDemande = 120, -- secondes après un dépôt ou un refus pour le même véhicule
    intervalleDemandes = 15, -- secondes entre deux dépôts, tous véhicules confondus
    position = I.Mairie, angle = 90, delai = 180, distance = 155, rayonVehicule = 440,
    premier = 900, intervalle = 3600, duree = 1200, inspection = 6,
    tarifs = { original = 0, duplicata = 75, aleatoire = 750, personnalisee = 1500,
        enlever = 250, faux = 1250 },
    modeles = { mairie = "models/mossman.mdl", faussaire = "models/Humans/Group03/male_07.mdl" }
}

-- Identifiant RP stable, dérivé de la clé primaire du garage (anciens véhicules inclus).
function I.VIN(id) return string.format("VFLPR75%010d", id) end

function I.ModeleAgent(role)
    return GetGlobalString("LPImmat.Modele."..role,I.Guichet.modeles[role])
end

function I.CheminModeleValide(m)
    return #m<=150 and m:lower():match("^models/[%w_ ./()%-]+%.mdl$")
        and not m:find("..",1,true) and m:lower()~="models/error.mdl"
end

-- Même pose sur le serveur et sur la prévisualisation locale.
local repos = {"idle_subtle", "LineIdle01", "LineIdle02", "idle_all_01", "idle_passive", "idle"}
function I.ReposAgent(e)
    local seq
    for _, nom in ipairs(repos) do
        seq=e:LookupSequence(nom)
        if seq and seq>=0 then break end
    end
    if not seq or seq<0 then seq=e:SelectWeightedSequence(ACT_IDLE) end
    if not seq or seq<0 then return end
    e:ResetSequence(seq)
    e:SetCycle(0)
    e:SetPlaybackRate(1)
    return seq
end

-- Le serveur refait les deux tracés. Ignorer uniquement le guichet qu'on déplace.
local bas,haut=Vector(-15,-15,0),Vector(15,15,73)
function I.EmplacementAgent(p,role)
    local function obstacle(e)
        return e~=p and not (e:GetClass()=="lp_immat_agent" and e:GetNWString("LPGuichet")==role)
    end
    local yeux=p:EyePos()
    local tr=util.TraceLine({start=yeux,endpos=yeux+p:GetAimVector()*650,filter=obstacle})
    if not tr.Hit or tr.HitSky or tr.StartSolid or tr.HitNormal.z<0.92 then
        return nil,"Vise un sol plat à proximité."
    end
    if not tr.HitWorld and (not IsValid(tr.Entity) or tr.Entity:GetMoveType()~=MOVETYPE_NONE or tr.Entity:IsPlayer()) then
        return nil,"Choisis une surface fixe."
    end
    local pos=tr.HitPos+Vector(0,0,1)
    local volume=util.TraceHull({start=pos,endpos=pos+Vector(0,0,0.1),mins=bas,maxs=haut,filter=obstacle})
    if volume.Hit or volume.StartSolid or pos:DistToSqr(p:GetPos())<36^2 then
        return pos,"Emplacement occupé. Laisse de la place autour de l’agent."
    end
    return pos
end

local agent = { Type = "anim", Base = "base_anim", PrintName = "Guichet automobile",
    Spawnable = false, AdminOnly = true, AutomaticFrameAdvance = true }
-- Même cible et même portée pour l'indication à l'écran et la touche Utiliser.
function I.GuichetVise(p)
    if not p:Alive() or p:InVehicle() then return end
    local e=p:GetEyeTrace().Entity
    if IsValid(e) and e:GetClass()=="lp_immat_agent"
        and p:GetPos():DistToSqr(e:GetPos())<=I.Guichet.distance^2 then
        return e
    end
end

if SERVER then
    -- Laisser le moteur appliquer PlayerUse et SIMPLE_USE, y compris au comptoir.
    hook.Add("FindUseEntity","LPImmat.GuichetVise",I.GuichetVise)
    function agent:Initialize()
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-15,-15,0), Vector(15,15,73))
        self:SetUseType(SIMPLE_USE)
    end
    function agent:Think()
        if not self.sequenceRepos or self:GetSequence()~=self.sequenceRepos then
            self.sequenceRepos=I.ReposAgent(self)
        elseif self:GetCycle()>=0.999 then
            self:SetCycle(0)
        end
        self:NextThink(CurTime()+0.1)
        return true
    end
    function agent:Use(p)
        if IsValid(p) and p:IsPlayer() and I.OuvrirGuichet then I.OuvrirGuichet(p, self) end
    end
    function agent:PhysgunPickup() return false end
    function agent:CanTool() return false end
    function agent:CanProperty() return false end
else
    -- Suivre du regard le visiteur le plus proche, sans pivoter le corps.
    function agent:Think()
        if self:GetNWString("LPGuichet")~="mairie" then return end
        local yeux=self:GetPos()+Vector(0,0,64)
        if EyePos():DistToSqr(yeux)>700^2 then return end
        local maintenant=CurTime()
        if (self.prochainRegard or 0)<=maintenant then
            self.prochainRegard=maintenant+0.3
            self.visiteur=nil
            local minimum=I.Guichet.distance^2
            for _,p in ipairs(player.GetHumans()) do
                local delta=p:EyePos()-yeux
                local distance=delta:LengthSqr()
                if p:Alive() and not p:IsDormant() and not p:GetNoDraw() and distance<minimum
                    and self:GetForward():Dot(delta:GetNormalized())>0.5
                    and not util.TraceLine({start=yeux,endpos=p:EyePos(),filter={self,p},mask=MASK_VISIBLE}).Hit then
                    minimum,self.visiteur=distance,p
                end
            end
        end
        local cible=IsValid(self.visiteur) and self.visiteur:EyePos() or yeux+self:GetForward()*120
        local direction=(cible-yeux):Angle()
        local lacet=math.Clamp(math.AngleDifference(direction.y,self:GetAngles().y),-32,32)
        local pente=math.Clamp(math.NormalizeAngle(direction.p),-14,14)
        local pas=FrameTime()*75
        self.lacet=math.Approach(self.lacet or 0,lacet,pas)
        self.pente=math.Approach(self.pente or 0,pente,pas)
        self:SetPoseParameter("head_yaw",self.lacet)
        self:SetPoseParameter("head_pitch",self.pente)
        self:SetEyeTarget(cible)
    end
    function agent:Draw() self:DrawModel() end
end
scripted_ents.Register(agent, "lp_immat_agent")

-- Un portefeuille par joueur dans la colonne des documents.
I.Objet = "lp_cartes_grises"
local objet = {
    Base = "weapon_base", PrintName = "Mes cartes grises", Category = "Liberty Paris",
    Author = "Liberty Paris", Spawnable = false, AdminOnly = true,
    Slot = 1, SlotPos = 4, DrawAmmo = false, DrawCrosshair = true,
    ViewModel = "", WorldModel = "", UseHands = false,
    Instructions = "Clic gauche pour présenter, clic droit pour consulter, R pour choisir.",
    Primary = { ClipSize = -1, DefaultClip = 0, Automatic = false, Ammo = "" },
    Secondary = { ClipSize = -1, DefaultClip = 0, Automatic = false, Ammo = "" }
}

function objet:Initialize() self:SetHoldType("normal") end
function objet:ShouldDrawViewModel() return false end

function objet:Deploy()
    if SERVER then self.prochaineMaj = 0 end
    return true
end

function objet:Think()
    if CLIENT then return end
    local p = self:GetOwner()
    if not IsValid(p) then return end
    if not p:KeyDown(IN_RELOAD) then self.recharge = false end
    if (self.prochaineMaj or 0) > CurTime() then return end
    self.prochaineMaj = CurTime() + 0.5
    if I.ActualiserCarte then I.ActualiserCarte(p, self) end
end

local function utiliser(arme, action)
    arme:SetNextPrimaryFire(CurTime() + 0.5)
    arme:SetNextSecondaryFire(CurTime() + 0.5)
    if SERVER and I.UtiliserCarte then I.UtiliserCarte(arme:GetOwner(), arme, action) end
end

function objet:PrimaryAttack() utiliser(self, "montrer") end
function objet:SecondaryAttack() utiliser(self, "voir") end
function objet:Reload()
    if CLIENT or self.recharge then return end
    self.recharge = true
    utiliser(self, "choix")
end
function objet:DrawHUD()
    if I.AideCarte then I.AideCarte() end
end

weapons.Register(objet, I.Objet)

-- Menu G : une roue ou un siège peut être touché avant la carrosserie.
local function voitureVisee(ent)
    for _=1,4 do
        if not IsValid(ent) then return end
        if ent.IsGlideVehicle then return ent end
        ent=ent:GetParent()
    end
end

function I.PeutRestaurerPlaque(p)
    if not IsValid(p) or not p:Alive() or p:InVehicle() then return false end
    if LPPolice and LPPolice.EstMenotte and LPPolice.EstMenotte(p) then return false end
    if p.isArrested and p:isArrested() then return false end
    if LPDep and LPDep.EstDepanneur then return LPDep.EstDepanneur(p) end
    return LPDepanneur and LPDepanneur.EstDepanneur and LPDepanneur.EstDepanneur(p) or false
end

local function enregistrerGestion()
    if not (LPHud and LPHud.Actions) then return end
    LPHud.Actions.Ajouter("immat_double",{
        nom="Reprendre un double",icone="unlock",ordre=15,cible="joueur",
        disponible=function(p,q)
            if p:InVehicle() or q:InVehicle() or not q:Alive() then return false end
            if CLIENT then return I.Detenteurs and I.Detenteurs[q:GetNW2Int("LP_PersoID",0)]==true end
            return I.PeutReprendre and I.PeutReprendre(p,q)
        end,
        executer=function(p,q) I.OuvrirReprise(p,q) end
    })
    LPHud.Actions.Ajouter("immat_depannage",{
        nom="Restaurer la plaque officielle",icone="card",ordre=16,
        cible=function(ent) return voitureVisee(ent)~=nil end,
        disponible=function(p,ent)
            if not I.PeutRestaurerPlaque(p) then return false end
            local e=voitureVisee(ent)
            local numero=IsValid(e) and e:GetNWString(I.Cle,"") or ""
            return numero~="" and not numero:match("^SV%-%d+$")
        end,
        client=function(ent) I.ConfirmerRestauration(voitureVisee(ent)) end
    })
    LPHud.Actions.Ajouter("immat_gerer",{
        nom="Gérer le véhicule",icone="card",ordre=15,
        cible=function(ent) return voitureVisee(ent)~=nil end,
        disponible=function(p,ent)
            local e=voitureVisee(ent)
            if not IsValid(e) or p:InVehicle() then return false end
            if CLIENT then return e:GetNWEntity("LPImmat.Gestion")==p end
            local g=LPGarage
            return g and g.Charge(p) and g.EstProprio(p,e) and g.Sortis[e.LPGarage.id]==e
        end,
        executer=function(p,ent)
            if I.GererVehicule then I.GererVehicule(p,voitureVisee(ent)) end
        end
    })
end
hook.Add("Initialize","LPImmat.ActionGestion",enregistrerGestion)
enregistrerGestion()

local client = { "cl_invite.lua", "cl_registre_staff.lua", "cl_positions.lua", "cl_glide.lua", "cl_certificat.lua", "cl_gestion.lua", "cl_interface.lua" }
if SERVER then
    AddCSLuaFile()
    for _, fichier in ipairs(client) do AddCSLuaFile("lp_immatriculation/" .. fichier) end
    resource.AddFile(I.Modele)
    -- Le MDL déclare 24 matériaux, y compris ceux des skins non sélectionnés.
    local dossier = "materials/blackterios_glide_vehicles/licenseplates/"
    local skins = {
        "albania", "austria", "belgium", "bulgaria", "croatia", "czech",
        "denmark", "finland", "france", "germany", "greatbritain", "greatbritain2",
        "greece", "hungary", "ireland", "italy", "netherlands", "norway",
        "poland", "portugal", "romania", "russia", "spain", "sweden",
    }
    for _, nom in ipairs(skins) do resource.AddFile(dossier .. nom .. ".vmt") end
    resource.AddFile(dossier .. "plate_normal.vtf")
    resource.AddFile("resource/fonts/gl-nummernschild-mtl.ttf")
    include("lp_immatriculation/sv_registre.lua")
else
    include("lp_immatriculation/cl_positions.lua")
    include("lp_immatriculation/cl_glide.lua")
    include("lp_immatriculation/cl_certificat.lua")
    if LPGarage then
        include("lp_immatriculation/cl_interface.lua")
    else
        hook.Add("Initialize", "LPImmat.Interface", function()
            include("lp_immatriculation/cl_interface.lua")
        end)
    end
end

