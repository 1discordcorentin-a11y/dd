-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/sh_jit_large.lua
-- Cache du JIT LuaJIT (client) : limites relevees (OPTIMISATION.md §8 quater).
-- Limites par defaut de LuaJIT : 1000 traces et 512 Ko de code machine. Le Lua du client (HUD, gamemode, rendu des techniques)
-- les depasse : LuaJIT vide alors TOUT son cache et recompile tout, en boucle. Banc vraie map 05/12/2026, Point de rupture en
-- phase lourde : image 79-103 ms -> 38-44 ms, dessin du sort 41-49 ms -> 14-16 ms, memes triangles ; sans technique 15-19 -> 14-16 ms.
-- Meme code, memes resultats (le JIT calcule exactement comme l'interpreteur) : seul le temps change.
-- Coupe-circuit de SESSION : ark_jit_large 0 (console serveur, repliquee, jamais archivee) remet les limites par defaut chez tous
-- les clients en 2 s au plus ; le redemarrage suivant le releve.
CreateConVar("ark_jit_large", "1", FCVAR_REPLICATED, "Cache du JIT LuaJIT client : 1 = limites relevees, 0 = defauts (secours de session)", 0, 1)
if SERVER then return end
if not (jit and jit.opt and jit.opt.start) then return end

local cv = GetConVar("ark_jit_large")
local applique

-- 08/12 soir (FPS en guerre) : 4000 traces -> 16000, 8 Mo -> 32 Mo. Harnais hors jeu (LuaJIT 2.1, comme GMod x64), sort
-- Futon « Point de rupture » vu de pres : quand le cache deborde, LuaJIT le vide et recompile tout en boucle (21 vidages en 515 dessins, 40 000
-- traces), le dessin coute 6,6 ms en moyenne et 24 ms au pire, et le JIT alloue 47 Ko par dessin ; sans vidage : 4,7 ms, 17 ms,
-- 8 Ko. Le releve a chaud du 08/12 au soir (Point de rupture : 32 a 49 Ko par dessin, pointes de 36 a 89 ms sans ramasse-miettes)
-- a le profil du cache qui se vide : le Lua client en foule depasse 4000 traces. Meme code, memes resultats : seul le temps change.
local function Appliquer(large)
    if large then
        jit.opt.start("maxtrace=16000", "maxmcode=32768")
    else
        jit.opt.start("maxtrace=1000", "maxmcode=512")
    end
    jit.flush()
    applique = large
    MsgN("[ark_jit_large] cache du JIT : " .. (large and "limites relevees (16000 traces, 32 Mo)" or "ANORMAL : limites par defaut (coupe-circuit)"))
end

local function Large()
    return not cv or cv:GetBool()
end

Appliquer(Large())
-- cvars.AddChangeCallback ne se declenche pas cote client quand le serveur change une convar repliquee (banc 05/12/2026) :
-- on relit la convar toutes les 2 s (rattrape aussi la valeur du serveur recue apres l'autorun).
timer.Create("ArkJitLarge", 2, 0, function()
    local large = Large()
    if large ~= applique then Appliquer(large) end
end)

