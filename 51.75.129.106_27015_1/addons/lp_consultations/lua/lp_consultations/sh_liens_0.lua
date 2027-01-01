-- oink.industries
-- lua source: addons/lp_consultations/lua/lp_consultations/sh_liens.lua
-- Même validation en prévisualisation et à la création côté serveur.
-- Les URL sont ouvertes uniquement à la demande du joueur.
-- La taille totale du contenu est contrôlée à la création, sans quota par type.
local liens={max=1024}

function liens.description(texte)
    if type(texte)~="string" or #texte>4800 or texte:find("%z") then return end
    local paragraphes={}
    for ligne in texte:gmatch("[^\r\n]+") do
        ligne=ligne:gsub("[\1-\32\127]+"," "):gsub("^ ",""):gsub(" $","")
        if ligne~="" then paragraphes[#paragraphes+1]=ligne end
    end
    local valeur=table.concat(paragraphes,"\n")
    if (utf8.len(valeur) or 1201)<=1200 then return valeur end
end

function liens.domaine(url)
    if type(url)~="string" or #url>liens.max or url:find("[%s%c<>\"'\\]") then return end
    local h=url:match("^https://([^/?#]+)")
    if not h or #h>253 or not h:match("^[%w.-]+%.[a-zA-Z]+$") or h:find("%.%.") or h:sub(1,1)=="." then return end
    for label in h:gmatch("[^.]+") do
        if #label>63 or label:find("^%-") or label:find("%-$") then return end
    end
    return h:lower()
end

function liens.verifier(valeurs)
    if valeurs==nil then return {} end
    if type(valeurs)~="table" then return end
    local vus,resultat={},{}
    for k,url in pairs(valeurs) do
        if type(k)~="number" or k%1~=0 or k<1 or k>#valeurs then return end
        if not liens.domaine(url) or vus[url] then return end
        vus[url]=true
        resultat[k]=url
    end
    for i=1,#valeurs do if not resultat[i] then return end end
    return resultat
end

return liens

