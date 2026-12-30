-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_modeles_lies.lua
-- Modeles locaux lies a l'entite de technique qui les a crees (22/12/2026, Correctifs serveur).
--
-- Slayn, 22/12 ~19:00 : « il y a un caillou de Doton qui est resté dans la map comme ça et qui ne disparaît jamais. Fais
-- attention parce que ce genre de problème, ça peut clairement être le début de certaines entités qui restent ».
--
-- Cause mesuree en jeu le 22/12 (sondes hk_rocher) : le rocher etait le modele local (ClientsideModel) d'un rocher de Garde de
-- pierre (ark_doton_roche #4884). Le serveur avait retire l'entite et redonne aussitot son index a un prop_dynamic de permaprop.
-- Ce prop n'etait pas envoye au joueur : le client a recu « sorti de vue » au lieu de « supprime ». L'ancienne entite est donc
-- restee chez lui, DORMANTE pour toujours, sans ENT:OnRemove ; son modele est reste fige en plein vol. 13 joueurs sur 91 en
-- avaient un. Toutes les techniques qui posent un modele local et ne le retirent que dans ENT:OnRemove ont le meme defaut
-- (et le meme modele fige quand leur entite sort simplement de vue).
--
-- Ce fichier, sans toucher aux techniques :
--   * ClientsideModel est enveloppe : un modele cree DIRECTEMENT par une methode d'entite scriptee (SENT ou SWEP, 1er
--     parametre de la fonction appelante = l'entite) est lie a cette entite. Sauf depuis ENT:OnRemove (effets faits pour lui
--     survivre) ;
--   * toutes les 0,5 s : entite DORMANTE -> modele cache (NoDraw + RenderOverride vide, reimposes a chaque passe ; les
--     leurs sont remis au reveil). Le Think d'un fantome tourne encore et recreerait un modele retire : on cache. Entite disparue
--     depuis GRACE s -> modele retire (les effets qui survivent volontairement a leur entite durent bien moins).
--   Une entite recreee par une mise a jour complete (meme index, meme classe) est reprise, pas comptee comme disparue.
-- Interrupteur client : ark_modeles_lies 0 (ce qui etait cache est rendu, plus rien n'est cache ni retire ; les liens
-- continuent d'etre notes).
-- Etat : lua_run_cl PrintTable(ARK_MODELES_LIES.Etat()).

if SERVER then return end

ARK_MODELES_LIES = ARK_MODELES_LIES or {}
local L = ARK_MODELES_LIES
L.GRACE = L.GRACE or 30
L.PERIODE = L.PERIODE or 0.5
L.liens = L.liens or setmetatable({}, { __mode = "k" })     -- [modele] = { o = entite, idx, cls, mort, cache, nd, ro }
L.retires = L.retires or 0
L.caches = L.caches or 0

local getlocal = debug and debug.getlocal
local getinfo = debug and debug.getinfo
local liens = L.liens

-- garde la VRAIE fonction une seule fois (rechargement du fichier : pas d'enveloppe sur l'enveloppe)
if not L.VRAI and isfunction(ClientsideModel) then L.VRAI = ClientsideModel end
local VRAI = L.VRAI

local cv = CreateClientConVar("ark_modeles_lies", "1", true, false, "Modeles locaux des techniques : caches quand leur entite dort, retires quand elle a disparu", 0, 1)

function L.Lier(c, o)
    if not (IsValid(c) and IsValid(o)) or c == o then return end
    liens[c] = { o = o, idx = o:EntIndex(), cls = o:GetClass() }
end

if VRAI and getlocal and getinfo then
    L.ENVELOPPE = L.ENVELOPPE or function(...)
        local c = VRAI(...)
        if c ~= nil then
            -- niveau 2 = la fonction qui a appele ClientsideModel ; son 1er parametre = self pour une methode d'entite.
            -- Appels directs (pas de pcall : il ajouterait un niveau) ; le niveau 2 existe toujours ici.
            local _, o = getlocal(2, 1)
            if isentity(o) and o ~= c and IsValid(o) and o.IsScripted and o:IsScripted() then
                -- pas depuis ENT:OnRemove (appele par le moteur : pas de nom, on compare la fonction)
                local inf = getinfo(2, "f")
                if not (inf and inf.func and inf.func == o.OnRemove) then L.Lier(c, o) end
            end
        end
        return c
    end
    ClientsideModel = L.ENVELOPPE
end

local function VIDE() end

-- entite du lien encore la ? (reprise apres une mise a jour complete : meme index, meme classe)
local function Proprio(l)
    local o = l.o
    if IsValid(o) then return o end
    if l.idx and l.idx > 0 then
        local n = Entity(l.idx)
        if IsValid(n) and n:GetClass() == l.cls then l.o = n return n end
    end
end

local function Rendre(c, l)
    c:SetNoDraw(l.nd)
    if c.RenderOverride == VIDE then c.RenderOverride = l.ro end
    l.cache, l.nd, l.ro = nil, nil, nil
end

function L.Passe(maintenant)
    if not cv:GetBool() then
        -- interrupteur coupe : rendre ce qui etait cache, ne plus rien toucher
        for c, l in pairs(liens) do if l.cache and IsValid(c) then Rendre(c, l) end end
        return
    end
    for c, l in pairs(liens) do
        if not IsValid(c) then
            liens[c] = nil
        else
            local o = Proprio(l)
            if not o then
                l.mort = l.mort or maintenant
                if maintenant - l.mort >= L.GRACE then
                    liens[c] = nil
                    c:Remove()
                    L.retires = L.retires + 1
                end
            else
                l.mort = nil
                if o:IsDormant() then
                    -- le Think d'une entite dormante tourne encore chez le client (mesure 22/12 : le fantome recreait son rocher
                    -- retire) et certains remettent NoDraw a chaque image (Pilon) : on reimpose a chaque passe, et le dessin est
                    -- coupe aussi par un RenderOverride vide (le leur est garde, puis rendu au reveil)
                    if not l.cache then
                        l.cache, l.nd, l.ro = true, c:GetNoDraw(), c.RenderOverride
                        L.caches = L.caches + 1
                    elseif c.RenderOverride ~= VIDE then
                        l.ro = c.RenderOverride
                    end
                    c:SetNoDraw(true)
                    c.RenderOverride = VIDE
                elseif l.cache then
                    Rendre(c, l)
                end
            end
        end
    end
end

function L.Etat()
    local n, dort, morts = 0, 0, 0
    for c, l in pairs(liens) do
        n = n + 1
        if l.cache then dort = dort + 1 end
        if l.mort then morts = morts + 1 end
    end
    return { lies = n, caches_maintenant = dort, en_attente_de_retrait = morts, retires = L.retires, caches_total = L.caches,
             actif = cv:GetBool(), enveloppe = ClientsideModel == L.ENVELOPPE }
end

timer.Create("ARK_ModelesLies", L.PERIODE, 0, function()
    local ok, err = pcall(L.Passe, CurTime())
    if not ok then ErrorNoHalt("[ark_modeles_lies] " .. tostring(err) .. "\n") end
end)

