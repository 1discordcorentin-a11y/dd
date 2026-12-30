-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_bourgeon/shared.lua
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

-- Bourgeon de renaissance du clan Suiko (rang B). L'entite est posee au sol sous l'allie : le bourgeon y pousse, s'y
-- referme et y plonge ; la vague court de la jusqu'a l'arrivee, a cote de la lanceuse, ou le lotus s'ouvre. Le serveur
-- decide (ark_suiko/sv_bourgeon.lua), le client dessine tout a partir des heures ci-dessous (ark_suiko/cl_bourgeon.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bourgeon Suiko"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- temps (s) : fissures et pointes des petales, fermeture sur l'allie, plongee ; eclosion du lotus, l'allie se releve
-- (apres le debut de l'eclosion), le lotus tient puis fane ; le bourgeon qui fane sans l'emporter
ENT.ANNONCE, ENT.FERME, ENT.PLONGE = 0.4, 0.5, 0.5
ENT.ECLOT, ENT.SORTIE, ENT.TIENT, ENT.FANE, ENT.FANE_BOURGEON = 0.6, 0.3, 2.5, 1.2, 0.8
-- la vague : vitesse (u/s), duree bornee de sa course, hauteur de la crete
ENT.VITESSE, ENT.COURSE_MIN, ENT.COURSE_MAX, ENT.VAGUE_HAUT = 1200, 0.35, 1.0, 120
-- l'allie qui s'ecarte de plus de ECART (a plat) du coeur avant la fermeture refuse ; le lotus s'ouvre a PRES_LANCEUSE
-- de la lanceuse, du cote d'ou vient la vague
ENT.ECART, ENT.PRES_LANCEUSE = 100, 140

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Entity", 1, "Allie")
    self:NetworkVar("Vector", 0, "Arrivee")   -- ou le lotus s'ouvre (connu a la fermeture)
    self:NetworkVar("Float", 0, "Debut")      -- les fissures partent
    self:NetworkVar("Float", 1, "Arrive")     -- la vague atteint l'arrivee, le lotus eclot (0 : pas encore ferme)
    self:NetworkVar("Float", 2, "Coupe")      -- le bourgeon fane sans l'emporter (0 : jamais)
    self:NetworkVar("Int", 0, "Etat")         -- ARK_SUIKO.BOURGEON
end

--- les petales sont fermes sur l'allie : il est intouchable
function ENT:Fermeture() return self:GetDebut() + self.ANNONCE + self.FERME end
--- le bourgeon a fini de plonger : la vague part
function ENT:Depart() return self:Fermeture() + self.PLONGE end
--- duree de la course pour une distance a plat (u)
function ENT:Course(d) return math.Clamp(d / self.VITESSE, self.COURSE_MIN, self.COURSE_MAX) end
--- l'allie se releve dans le lotus (0,3 s apres le debut de l'eclosion)
function ENT:Sortie() return self:GetArrive() + self.SORTIE end

--- tout est fini : le lotus a fane, ou le bourgeon coupe a fane ; math.huge tant que rien n'est decide
function ENT:FinVie()
    local c = self:GetCoupe()
    if c > 0 then return c + self.FANE_BOURGEON end
    local a = self:GetArrive()
    if a > 0 then return a + self.ECLOT + self.TIENT + self.FANE end
    return math.huge
end

--- avancement de la vague a l'heure t : 0 au depart, 1 a l'arrivee (borne)
function ENT:AvanceVague(t)
    local a, d = self:GetArrive(), self:Depart()
    if a <= d then return 0 end
    return math.Clamp((t - d) / (a - d), 0, 1)
end

--- la crete a l'heure t, a hauteur d'yeux (ligne droite du coeur a l'arrivee : la vague passe sous tout)
function ENT:PointVague(t)
    local o, b = self:GetPos(), self:GetArrivee()
    local u = self:AvanceVague(t)
    return Vector(o.x + (b.x - o.x) * u, o.y + (b.y - o.y) * u, o.z + (b.z - o.z) * u + 64)
end

