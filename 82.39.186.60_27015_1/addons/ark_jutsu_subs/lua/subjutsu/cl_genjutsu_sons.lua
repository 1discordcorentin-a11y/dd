-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_genjutsu_sons.lua
-- GENJUTSU (sub_genjutsu), SONS DE LA VISION. Trois prises par vision : entree (4,5 s), boucle (16 s), sortie (3,7 s).
-- Entendues par la cible et le lanceur seuls : rien n'est joue dans la map. Rien n'est charge tant qu'aucune illusion n'est ouverte.
-- Pas de crochet ici : la vie de l'illusion (cl_sub_genjutsu.lua) appelle Sons.Mixer a chaque image.

if not CLIENT then return end

local G = ARK_GENJUTSU
if G.Sons and G.Sons.Fermer then G.Sons.Fermer() end
G.Sons = {}
local S = G.Sons

local IsValid, CurTime, RealTime = IsValid, CurTime, RealTime
local VOLUME = 0.85
local SOUS_LA_VOIX = 0.5    -- quelqu'un parle : la vision passe dessous
local ENTREE, COUPE_ENTREE, COUPE_BOUCLE = 4.5, 0.16, 1.72

local enCours
local niveau, derniere = 1, 0
local voix, prochaineVoix = false, 0

local function Doux(q)
    q = math.Clamp(q, 0, 1)
    return q * q * (3 - 2 * q)
end

local function Couper(c)
    if IsValid(c) then c:Stop() end
end

function S.Fermer()
    local s = enCours
    enCours = nil
    if not s then return end
    for _, c in pairs(s.canaux) do Couper(c) end
end

local function Enveloppe(s, phase, t)
    if phase == "entree" then
        return s.fin and 1 - Doux((t - s.fin) / COUPE_ENTREE) or 1
    elseif phase == "boucle" then
        return Doux((t - s.debut - 1.6) / 1.9) * (s.fin and 1 - Doux((t - s.fin) / COUPE_BOUCLE) or 1)
    end
    return 1
end

local function Charger(s, phase)
    local chemin = "sound/slayn/arkaia/arkaia_genjutsu/" .. s.nom .. "/" .. phase .. ".ogg"
    local debut = phase == "sortie" and s.fin or s.debut
    sound.PlayFile(chemin, "noplay noblock", function(c)
        if not IsValid(c) then return end
        -- Le fichier arrive quand il arrive : l'illusion a pu finir, ou changer, entre-temps.
        local t = CurTime()
        local retard, duree = math.max(0, t - debut), c:GetLength()
        local boucle = phase == "boucle"
        if enCours ~= s or duree <= 0 or (not boucle and retard >= duree) or (phase ~= "sortie" and s.fin) then
            Couper(c)
            return
        end
        s.canaux[phase] = c
        if boucle then c:EnableLooping(true) end
        if retard > 0.025 then c:SetTime(retard % duree) end
        c:SetVolume(Enveloppe(s, phase, t) * niveau * VOLUME)
        c:Play()
    end)
end

function S.Ouvrir(nom)
    S.Fermer()
    local s = {nom = nom, debut = CurTime(), canaux = {}}
    enCours = s
    derniere, niveau, prochaineVoix = RealTime(), 1, 0
    Charger(s, "entree")
    Charger(s, "boucle")
end

function S.Lever()
    local s = enCours
    if not s or s.fin then return end
    s.fin = CurTime()
    Charger(s, "sortie")
end

local function QuelquUnParle(rt)
    if rt >= prochaineVoix then
        prochaineVoix = rt + 0.1
        voix = false
        for _, p in player.Iterator() do
            if p:IsSpeaking() then voix = true break end
        end
    end
    return voix
end

function S.Mixer()
    local s = enCours
    if not s then return end
    local t, rt = CurTime(), RealTime()
    local vise = QuelquUnParle(rt) and SOUS_LA_VOIX or 1
    niveau = vise + (niveau - vise) * math.exp(-math.max(0, rt - derniere) / (vise < niveau and 0.036 or 0.24))
    derniere = rt
    for phase, c in pairs(s.canaux) do
        if not IsValid(c) then
            s.canaux[phase] = nil
        elseif (phase == "entree" and (t - s.debut >= ENTREE or (s.fin and t - s.fin >= COUPE_ENTREE)))
            or (phase == "boucle" and s.fin and t - s.fin >= COUPE_BOUCLE) then
            Couper(c)
            s.canaux[phase] = nil
        else
            c:SetVolume(Enveloppe(s, phase, t) * niveau * VOLUME)
        end
    end
end

