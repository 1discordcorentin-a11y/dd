-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_diag_anim.lua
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

-- ENREGISTREUR DU T-POSE (29/10/2026). Eteint par defaut, rien ne tourne.
--   ark_minato_diag 1      : note chaque changement d'etat d'animation des
--                            joueurs Minato visibles (un corps de remplacement
--                            ARK_AA ou proxy, la posture, le joueur cache...)
--   ark_minato_diag_dump   : affiche les dernieres lignes et les ecrit dans
--                            data/ark_minato_diag.txt
-- « !!REF » = un corps de remplacement est dessine alors que son modele
-- d'animation est sur la sequence 0 (« reference », la T-pose).

local E = ARK_MINATO
if SERVER or not E then return end

local actif = CreateClientConVar("ark_minato_diag", "0", false, false)
local lignes, MAX = {}, 2000
local dernier = {}

-- Sans le cycle : il avance a chaque image et noyait le journal (une ligne
-- par image). On ne note que les changements de sequence ou d'etat.
local function NomSeq(anim)
    if not IsValid(anim) then return "-" end
    local s = anim:GetSequence() or -1
    return s == 0 and "!!REF" or (anim:GetSequenceName(s) or tostring(s))
end

-- T-pose mesuree sur le corps dessine : les deux mains ecartees de plus de
-- 58 unites et a la meme hauteur (bras a l'horizontale).
local function TPose(e)
    if not IsValid(e) then return "" end
    local g, d = e:LookupBone("ValveBiped.Bip01_L_Hand"), e:LookupBone("ValveBiped.Bip01_R_Hand")
    local mg, md = g and e:GetBoneMatrix(g), d and e:GetBoneMatrix(d)
    if not (mg and md) then return " mains=?" end
    local pg, pd = mg:GetTranslation(), md:GetTranslation()
    if pg:Distance(pd) > 58 and math.abs(pg.z - pd.z) < 8 then return " !!TPOSE" end
    return ""
end

local function Court(s)
    s = tostring(s or "-")
    return (string.gsub(string.gsub(s, "arkaia_hirai_minato_", "h_"), "arkaia_minato_", "m_"))
end

local function Signature(ply)
    local t = {}
    local st = ply.ArkAA_Anim
    t[#t + 1] = "aa=" .. (st and (Court(st.seq) .. (st.posture and ("/pos:" .. st.posture) or "") .. (st.reseau and "/net" or "")) or "-")
    local p = ply.ArkAA_Proxy
    if p then
        local vis = IsValid(p.corps) and not p.corps:GetNoDraw()
        t[#t + 1] = "aaP[map=" .. tostring(p.map ~= nil) .. " vis=" .. tostring(vis) .. " anim=" .. Court(NomSeq(p.anim))
            .. " rendu=" .. tostring(p.imageRendu and (FrameNumber() - p.imageRendu) or "-")
            .. " os=" .. tostring(p.imgConstruit and (FrameNumber() - p.imgConstruit) or "-") .. "/rates" .. tostring(p.diagRates or "-")
            .. (p.sortie and " sortie" or "") .. (vis and TPose(p.corps) or "") .. "]"
    end
    local et = E.ProxyEtat and E.ProxyEtat(ply)
    t[#t + 1] = "px=" .. (et and Court(et.seq) or "-")
    local q = E._ProxyActifs and E._ProxyActifs[ply]
    if q then
        local vis = IsValid(q.corps) and not q.corps:GetNoDraw()
        t[#t + 1] = "pxP[map=" .. tostring(q.map ~= nil) .. " aff=" .. tostring(q.affiche) .. " vis=" .. tostring(vis)
            .. " anim=" .. Court(NomSeq(q.anim)) .. (q.sortie and " sortie" or "") .. (vis and TPose(q.corps) or "") .. "]"
    end
    local c = E._Postures and E._Postures[ply]
    t[#t + 1] = "post=" .. (c and tostring(c.etat) or "-")
    t[#t + 1] = "nodraw=" .. tostring(ply:GetNoDraw())
    -- ce que joue le VRAI joueur (dessine quand aucun corps de remplacement ne l'est)
    t[#t + 1] = "joueur=" .. Court(NomSeq(ply)) .. (ply:GetNoDraw() and "" or TPose(ply))
    local g = ARK_ANIM and ARK_ANIM.GesteEnCours and ARK_ANIM.GesteEnCours(ply)
    if g then t[#t + 1] = "geste=" .. Court(g) end
    local w = ply:GetActiveWeapon()
    t[#t + 1] = "arme=" .. (IsValid(w) and w:GetClass() or "-")
    return table.concat(t, " ")
end

hook.Add("Think", "ArkMin_DiagAnim", function()
    if not actif:GetBool() then return end
    local t = CurTime()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and not ply:IsDormant() and (ply.ArkAA_Anim or ply.ArkAA_Proxy or (E.ProxyEtat and E.ProxyEtat(ply))
            or (E._ProxyActifs and E._ProxyActifs[ply]) or (E._Postures and E._Postures[ply]) or dernier[ply]) then
            local s = Signature(ply)
            if dernier[ply] ~= s then
                dernier[ply] = s
                lignes[#lignes + 1] = string.format("%.3f %s | %s", t, ply:Nick(), s)
                if #lignes > MAX then table.remove(lignes, 1) end
            end
        end
    end
end)

concommand.Add("ark_minato_diag_dump", function(_, _, args)
    local n = tonumber(args[1]) or 80
    local debut = math.max(1, #lignes - n + 1)
    for i = debut, #lignes do print(lignes[i]) end
    file.Write("ark_minato_diag.txt", table.concat(lignes, "\n"))
    print(string.format("[ark_minato] %d lignes, tout est dans garrysmod/data/ark_minato_diag.txt", #lignes))
end)

