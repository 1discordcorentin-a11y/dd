-- oink.industries
-- lua source: addons/ark_maladie/lua/ark_maladie/cl_maladie.lua
-- ───────────────────────────────────────────────────────────────
-- Ce que le malade ressent, chez lui seul. Chaque effet porte sa fin : aucun
-- message d'arret n'existe, un paquet perdu ne laisse rien de colle a l'ecran.
-- ───────────────────────────────────────────────────────────────

ARK_MALADIE = ARK_MALADIE or {}
local T = ARK_MALADIE
local Cfg = T.Config

-- Le son local passe par CreateSound : on l'arrete nous-memes a l'echeance, meme
-- si le fichier du jeu de base boucle.
local sonEnCours

local function SonLocal(lp, chemin, force, duree)
    if sonEnCours then sonEnCours:Stop() end
    sonEnCours = CreateSound(lp, chemin)
    if not sonEnCours then return end
    sonEnCours:PlayEx(math.Clamp(force, 0.1, 0.7), 100)
    timer.Create("ArkMaladie_Son", duree, 1, function()
        if sonEnCours then sonEnCours:FadeOut(0.4) end
    end)
end

-- Audition attenuee, breve, sans aucune cvar. Le retour a la normale est garanti
-- par le timer, quelle que soit la suite.
local function AuditionAttenuee(lp, preset, duree)
    lp:SetDSP(preset, false)
    timer.Create("ArkMaladie_DSP", duree, 1, function()
        if IsValid(lp) then lp:SetDSP(0, false) end
    end)
end

-- Visee qui tremble : le hook n'existe que pendant l'effet, et la somme des
-- decalages revient a zero en sortant. La visee du joueur reste la sienne.
local trFin, trAmp, trP, trY = 0, 0, 0, 0
local DEUX_PI = math.pi * 2

local function FiltrerVisee(cmd)
    local t = CurTime()
    local a = cmd:GetViewAngles()
    if t >= trFin then
        a.p, a.y = a.p - trP, a.y - trY
        cmd:SetViewAngles(a)
        trP, trY = 0, 0
        hook.Remove("CreateMove", "ArkMaladie_Tremble")
        return
    end
    local f = Cfg.symptomes.tremble_frequence * DEUX_PI
    local p, y = math.sin(t * f) * trAmp, math.cos(t * f * 0.7) * trAmp * 0.6
    a.p, a.y = a.p + p - trP, a.y + y - trY
    trP, trY = p, y
    cmd:SetViewAngles(a)
end

local function Trembler(force, duree)
    trFin = CurTime() + duree
    trAmp = Cfg.symptomes.tremble_amplitude * math.Clamp(force, 0, 1)
    hook.Add("CreateMove", "ArkMaladie_Tremble", FiltrerVisee)
end

function T.JouerSymptome(nom, force, duree)
    local def = Cfg.catalogue[nom]
    local lp = LocalPlayer()
    if not def or not IsValid(lp) or not lp:Alive() then return end

    if def.fx and ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal(def.fx, force, duree) end
    if def.son_local then SonLocal(lp, def.son_local, force, duree) end
    if def.dsp then AuditionAttenuee(lp, def.dsp, duree) end
    if def.sprint then T.LimiterSprint(lp, CurTime() + duree) end
    if def.tremble then Trembler(force, duree) end
end

net.Receive("ArkMaladie_Symptome", function()
    local numero = net.ReadUInt(T.BITS_SYMPTOME)
    local force = net.ReadUInt(8) / 255
    local duree = net.ReadUInt(10) / 10
    T.JouerSymptome(T.SymptomeNoms[numero], force, duree)
end)

