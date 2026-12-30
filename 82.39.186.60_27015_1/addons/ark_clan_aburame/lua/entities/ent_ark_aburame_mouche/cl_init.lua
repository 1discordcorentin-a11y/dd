-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/entities/ent_ark_aburame_mouche/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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

-- Une vraie mouche : le kikaichu en 3D, ailes battantes (sequence idle en boucle), a la taille d'un gros insecte.
-- Tout le monde la voit voler et l'entend bourdonner (on peut la reperer). Sa position est lissee (le serveur la
-- deplace par tics) et elle tremble un peu en vol stationnaire, comme un insecte ; son pilote la voit tournee vers
-- ou il regarde. Sans le modele (contenu absent), repli sur une mini-grappe de l'essaim du clan.
local MDL = "models/slayn/arkaia/arkaia_kikaichu_mouche/arkaia_kikaichu_mouche.mdl"
local ECHELLE = 0.05
local SON = "slayn/arkaia/arkaia_ermite_01/aburame_commun/boucle_mouche.wav"

function ENT:Initialize()
    self:SetRenderBounds(Vector(-16, -16, -16), Vector(16, 16, 16))
end

local function Preparer(self)
    self.ArkPret = true
    if file.Exists(MDL, "GAME") then
        local m = ClientsideModel(MDL, RENDERGROUP_OPAQUE)
        if IsValid(m) then
            m:SetNoDraw(true)
            m:SetModelScale(ECHELLE, 0)
            m:ResetSequence(m:LookupSequence("idle"))
            m:SetPlaybackRate(1)
            self.insecte = m
        end
    end
    if not IsValid(self.insecte) and ARK_ESSAIM then
        self.es = ARK_ESSAIM.Creer({ pos = self:GetPos(), ancre = self, depart = self:GetPos(), grappes = 3, forme = "nuage",
            params = { rayon = 5, haut = 0, aplati = 1, echelle = 0.06 }, voile = 0, naissance = 0.3, eclats = 1 })
    end
    self.son = CreateSound(self, SON)
    if self.son then
        -- une boucle (points de boucle dans le WAV), en 3D sur la mouche. DISCRETE : c'est un espion, et elle vole
        -- des minutes (report du 07/11 : elle couvrait les voix). Entendue de pres seulement, a peine chez son
        -- pilote (sa camera la colle) ; plus basse encore quand elle fait du surplace (Think).
        self.volBase = self:GetOwner() == LocalPlayer() and 0.1 or 0.25
        self.son:SetSoundLevel(55)
        self.son:PlayEx(self.volBase * 0.5, 104)
    end
    self.posSon, self.tSon = self:GetPos(), CurTime()
    self.ang = self:GetAngles()
    self.ArkVue = self:GetPos()
end

function ENT:Think()
    if not self.ArkPret and IsValid(self:GetOwner()) then Preparer(self) end
    -- position lissee (la mouche file devant, la camera du pilote la rattrape)
    if self.ArkVue then self.ArkVue = LerpVector(math.min(1, FrameTime() * 20), self.ArkVue, self:GetPos()) end
    -- bourdonnement : moitie du volume en surplace, plein volume (deja bas) en vol vif ; 4 fois par seconde
    local t = CurTime()
    if self.son and self.tSon and t >= self.tSon + 0.25 then
        local p = self:GetPos()
        local v = p:Distance(self.posSon) / (t - self.tSon)
        self.posSon, self.tSon = p, t
        self.son:ChangeVolume(self.volBase * (0.5 + 0.5 * math.min(1, v / 400)), 0.25)
    end
end

local pos, angV = Vector(), Angle()
function ENT:Draw()
    local m = self.insecte
    if not IsValid(m) or not self.ArkVue then return end
    local proprio = self:GetOwner()
    local voulu = (proprio == LocalPlayer() and IsValid(proprio)) and proprio:EyeAngles() or self:GetAngles()
    self.ang = LerpAngle(math.min(1, FrameTime() * 12), self.ang, voulu)
    -- tremblement de vol : petites oscillations rapides et un roulis qui hesite
    local t = CurTime()
    -- son pilote la voit ou elle vole chez lui (predite, cl_mouchard.lua) ; les autres, ou le serveur la place
    pos:Set(ARK_ABURAME_MOUCHE_PREDITE and ARK_ABURAME_MOUCHE_PREDITE(self) or self.ArkVue)
    pos.z = pos.z + math.sin(t * 9.3) * 0.45 + math.sin(t * 23.7) * 0.15
    pos.x = pos.x + math.sin(t * 7.1 + 1.3) * 0.3
    pos.y = pos.y + math.sin(t * 8.3 + 2.1) * 0.3
    angV:Set(self.ang)
    angV.r = angV.r + math.sin(t * 5.3) * 6
    angV.p = angV.p + math.sin(t * 4.1 + 0.7) * 4
    m:SetPos(pos)
    m:SetAngles(angV)
    m:FrameAdvance()
    if m:GetCycle() > 0.98 then m:SetCycle(0) end
    m:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.insecte) then self.insecte:Remove() end
    if self.es then self.es:Dissiper(0.5) end
    if self.son then self.son:Stop() end
end

