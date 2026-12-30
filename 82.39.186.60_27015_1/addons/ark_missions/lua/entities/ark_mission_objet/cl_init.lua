-- oink.industries
-- lua source: addons/ark_missions/lua/entities/ark_mission_objet/cl_init.lua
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

include("shared.lua")

-- ============================================================================
--  POSE, l'objet se dessine la ou il est. PORTE, c'est le PostPlayerDraw de
--  son PORTEUR qui le dessine, juste apres lui :
--    * les os du joueur y sont ceux de l'image en cours (il vient d'etre
--      dessine) : l'objet suit l'accroupi, la course, le saut sans retard ;
--    * tout ce qui cache le joueur le cache sans rien tester : invisibilite,
--      mode staff, portage, forme, premiere personne. Pas de joueur dessine,
--      pas d'objet.
--  Meme recette que les sacs a dos (ark_items, cl_hats_system.lua) et que le
--  portage (ark_core, cl_carry.lua) : position de l'os du haut du dos, cap du
--  corps. Le serveur ne fait qu'attacher l'entite au joueur : SetupBones
--  n'existe pas de son cote (premier essai : la prise plantait).
--
--  Le hook n'existe que tant qu'un objet porte est connu de ce client.
-- ============================================================================

local IsValid = IsValid
local RealTime = RealTime
local rad, cos, sin, max = math.rad, math.cos, math.sin, math.max

ARK_MISSIONS = ARK_MISSIONS or {}
-- Garde ses porteurs au rechargement du fichier : le hook est repris plus bas.
local D = ARK_MISSIONS._dos or { portes = {}, nb = 0 }
ARK_MISSIONS._dos = D
local portes = D.portes

local NOM_HOOK = "ArkMission_ObjetSurLeDos"
local OS_DEFAUT = "ValveBiped.Bip01_Spine2"
local POS, ANG = Vector(), Angle()
local vus = setmetatable({}, {__mode = "k"})
local Dessiner

local function Inscrire(porteur, e)
    if portes[porteur] == nil then D.nb = D.nb + 1 end
    portes[porteur] = e
    hook.Add("PostPlayerDraw", NOM_HOOK, Dessiner)
end

local function Retirer(porteur, e)
    if portes[porteur] ~= e then return end
    portes[porteur] = nil
    D.nb = max(0, D.nb - 1)
    if D.nb == 0 then hook.Remove("PostPlayerDraw", NOM_HOOK) end
end

Dessiner = function(ply, flags)
    local e = portes[ply]
    if e == nil or ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(vus, ply, flags) then return end
    -- Objet retire (fin de mission) ou endormi (lache loin de ce client) :
    -- son Think ne tourne plus pour le dire. Il oublie son porteur, pour que
    -- son Think le reinscrive s'il se reveille toujours porte.
    if not IsValid(e) or e:IsDormant() or not e:GetPorte() then
        Retirer(ply, e)
        if IsValid(e) then e._porteur = nil end
        return
    end
    e:DessinerSurLeDos(ply)
end

function ENT:DessinerSurLeDos(porteur)
    local now = RealTime()
    -- Un porteur presque transparent (fondu d'une technique) cache l'objet.
    -- GetColor rend une Color neuve : lue 5 fois par seconde, pas par image.
    if now >= (self._verifie or 0) then
        self._verifie = now + 0.2
        local c = porteur:GetColor()
        self._transparent = c ~= nil and c.a < 20
    end
    if self._transparent then return end

    local cs = self._cs
    if not IsValid(cs) then
        local modele = self:GetModel()
        if not modele or modele == "" then return end
        cs = ClientsideModel(modele, RENDERGROUP_OPAQUE)
        if not IsValid(cs) then return end
        cs:SetNoDraw(true)
        cs:SetModelScale(self:GetModelScale(), 0)
        self._cs = cs
        self._seqOk, self._peau = nil, nil
    end

    -- Index de l'os par modele du porteur. Un os introuvable se retente : le
    -- modele n'est pas toujours charge chez ce client au premier essai.
    local mdl = porteur:GetModel()
    if self._osModele ~= mdl or (self._os == false and now >= (self._osRetente or 0)) then
        self._osModele = mdl
        self._os = porteur:LookupBone(ARK_MISSIONS.OS_DOS or OS_DEFAUT) or false
        self._osRetente = now + 1
    end

    local def = self._def or {}
    -- Un objet vivant (le chat) : sa pose et son pelage. La sequence ne se
    -- fixe qu'une fois son nom verifie (pendant le chargement du modele,
    -- LookupSequence peut rendre un numero faux) ; sinon on retente plus tard.
    if def.sequence and not self._seqOk and now >= (self._seqRetente or 0) then
        self._seqRetente = now + 0.5
        local id = cs:LookupSequence(def.sequence)
        if id and id >= 0 and string.lower(cs:GetSequenceName(id) or "") == string.lower(def.sequence) then
            cs:ResetSequence(id)
            cs:SetCycle(def.cycle or 0)
            self._seqOk = true
        end
    end
    local peau = self:GetSkin()
    if self._peau ~= peau then
        self._peau = peau
        cs:SetSkin(peau)
    end
    local x, y, z
    local m = self._os and porteur:GetBoneMatrix(self._os)
    if m then
        x, y, z = m:GetField(1, 4), m:GetField(2, 4), m:GetField(3, 4) + (def.dos_z or 0)
    else
        -- Modele sans cet os (forme, modele maison) : a hauteur du dos
        local p = porteur:GetPos()
        x, y, z = p.x, p.y, p.z + (def.dos_hauteur or 48)
    end

    -- Cap du CORPS, pas du regard : le haut du corps ne suit la tete qu'au-dela
    -- d'un certain angle.
    local cap = porteur:GetRenderAngles().y
    local r, recul = rad(cap), def.dos_recul or -12
    POS:SetUnpacked(x + cos(r) * recul, y + sin(r) * recul, z)
    local da = def.dos_angle
    if da then ANG:SetUnpacked(da.p, cap + da.y, da.r) else ANG:SetUnpacked(0, cap, 0) end

    cs:SetPos(POS)
    cs:SetAngles(ANG)
    cs:SetupBones()
    cs:DrawModel()
end

function ENT:Think()
    local porteur = self:GetPorte() and self:GetParent() or nil
    if porteur ~= nil and not (IsValid(porteur) and porteur:IsPlayer()) then porteur = nil end
    if porteur ~= self._porteur then
        if self._porteur ~= nil then Retirer(self._porteur, self) end
        if porteur ~= nil then Inscrire(porteur, self) end
        self._porteur = porteur
    end
    local genre = self:GetGenre()
    if genre ~= self._genre then
        self._genre = genre
        self._def = (ARK_MISSIONS.OBJETS or {})[genre]
    end
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

function ENT:Draw()
    -- Porte : c'est le dessin du porteur qui le pose sur son dos (plus haut)
    if self:GetPorte() then return end
    self:DrawModel()
end

function ENT:OnRemove()
    if self._porteur ~= nil then
        Retirer(self._porteur, self)
        self._porteur = nil
    end
    if IsValid(self._cs) then self._cs:Remove() end
    self._cs = nil
end

-- Rechargement a chaud avec des objets deja portes : le hook pointe sur la
-- nouvelle fonction.
if D.nb > 0 then hook.Add("PostPlayerDraw", NOM_HOOK, Dessiner) end

