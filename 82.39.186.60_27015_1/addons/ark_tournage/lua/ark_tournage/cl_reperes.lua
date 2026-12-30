-- oink.industries
-- lua source: addons/ark_tournage/lua/ark_tournage/cl_reperes.lua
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

-- ArkCam : les REPERES. Une ligne par technique lancee par un joueur visible, dans
-- data/arkaia_camera/reperes_AAAA-MM-JJ.txt, a l'heure du PC QUI FILME (celle des rushs OBS).
--
-- L'HEURE A LA MILLISECONDE. os.date ne donne que la seconde. On note l'instant ou la seconde
-- de os.time() change (a SysTime() pres), puis heure = base + SysTime(). L'ecart est recale
-- tout seul des qu'il depasse une seconde (veille du PC, horloge reglee) : pas de derive.
--
-- Ce qui ne passe pas par ARK_JutsuUsed (capacites d'arme de kenjutsu, M1, M3, techniques a
-- commandes relancees sans repasser par le menu de combat) n'a pas de repere automatique :
-- arkcam_marque [texte] en pose un a la main.

if SERVER then return end

local NOM = "ArkTournage_Reperes"

-- ── l'horloge ──────────────────────────────────────────────────────────────────────────
local base           -- os.time() - SysTime() a l'instant d'un changement de seconde
local secPrec, calage

local function Caler()
    local s = os.time()
    if not secPrec then secPrec = s return end
    if s ~= secPrec then
        base = s - SysTime()
        hook.Remove("Think", NOM .. "_Horloge")
        calage = nil
    end
end
local function LancerCalage()
    if calage then return end
    calage, secPrec = true, nil
    hook.Add("Think", NOM .. "_Horloge", Caler)   -- une seconde au plus, puis retire
end

--- Heure du PC a la milliseconde (secondes epoch, fraction comprise).
function ArkCam.Maintenant()
    local s = os.time()
    if not base then LancerCalage() return s end
    local t = base + SysTime()
    if math.abs(t - s) >= 1.5 then LancerCalage() return s end   -- recale, la seconde reste juste
    return t
end

function ArkCam.FormatHeure(t)
    -- arrondi au plus proche (un floor sur un flottant rendait .381 pour .382), avec report
    local s = math.floor(t)
    local ms = math.floor((t - s) * 1000 + 0.5)
    if ms >= 1000 then s, ms = s + 1, ms - 1000 end
    return os.date("%H:%M:%S", s) .. "." .. string.format("%03d", ms), os.date("%Y-%m-%d", s)
end

-- ── l'ecriture ─────────────────────────────────────────────────────────────────────────
function ArkCam.EcrireRepere(texte)
    local heure, jour = ArkCam.FormatHeure(ArkCam.Maintenant())
    local chemin = ArkCam.Dossier() .. "/reperes_" .. jour .. ".txt"
    local ligne = heure .. "  " .. texte .. "\n"
    file.Append(chemin, ligne)
    ArkCam.DernierRepere = ligne
    hook.Run("ArkTournage_Change")
    return ligne, chemin
end

local function NomLanceur(ply)
    if not IsValid(ply) then return "?" end
    local rp = ARK_GetDisplayedRPName and ARK_GetDisplayedRPName(LocalPlayer(), ply)
    if isstring(rp) and rp ~= "" and rp ~= ply:Nick() then return rp .. " (" .. ply:Nick() .. ")" end
    return ply:Nick()
end

net.Receive(ArkCam.NET_REPERE, function()
    local lanceur, cle = net.ReadEntity(), net.ReadString()
    if not ArkCam.Reperes or not ArkCam.Permis() then return end
    local nom, rang = ArkCam.NomTechnique(cle)
    ArkCam.EcrireRepere(NomLanceur(lanceur) .. "  " .. nom .. (rang and (" [rang " .. rang .. "]") or ""))
end)

function ArkCam.ActiverReperes(oui)
    if oui and not ArkCam.Permis() then return end
    ArkCam.Reperes = oui and true or false
    if ArkCam.Reperes then ArkCam.Maintenant() end   -- calage des maintenant, pas au premier repere
    ArkCam.EnvoyerEtat()
    hook.Run("ArkTournage_Change")
end

concommand.Add("arkcam_reperes", function()
    if not ArkCam.Permis() then return end
    ArkCam.ActiverReperes(not ArkCam.Reperes)
    ArkCam.Dire(ArkCam.Reperes and "Reperes automatiques actifs." or "Reperes automatiques coupes.")
end)

concommand.Add("arkcam_marque", function(_, _, args)
    if not ArkCam.Permis() then return end
    local txt = table.concat(args or {}, " ")
    local ligne = ArkCam.EcrireRepere("[MANUEL]" .. (txt ~= "" and ("  " .. txt) or ""))
    if not ArkCam.Propre then print("[ArkCam] " .. ligne) end
end)

