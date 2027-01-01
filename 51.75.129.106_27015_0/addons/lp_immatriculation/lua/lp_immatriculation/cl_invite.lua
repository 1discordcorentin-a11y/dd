-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_invite.lua
-- Aides contextuelles de bas d’écran. Les mesures suivent les polices et l’échelle du HUD.
local H,S=LPHud,LPHud.S
local titre=H.Police("ImmatInviteTitre",700,18)
local action=H.Police("ImmatInviteAction",600,16)
local touche=H.Police("ImmatInviteTouche",800,15)
local nuit,trait,ombre={8,17,36},{52,69,99},{2,6,16}
local orLP,ivoire,gris={230,191,116},{247,245,237},{213,222,239}
local pave,contour,alerte={27,42,69},{64,84,119},{255,156,132}
local dernier,debut,instant
local function milieu(s,police,x,y,c,a,align)
    H.Texte(s,police,x,y-H.Hauteur(police)/2,c,a,align)
end

-- Une commande unique tient à côté du titre. Les groupes plus longs passent
-- sous le titre et sont coupés uniquement entre deux raccourcis.
return function(id,icone,nom,commandes,badge,progression,erreur)
    local t=RealTime()
    if dernier~=id or t-instant>0.25 then debut=t dernier=id end
    instant=t
    local animation=1-(1-math.Clamp((t-debut)/0.16,0,1))^3
    local alpha=math.floor(255*animation)
    local marge,ecart=S(15),S(20)
    local max=math.min(S(640),ScrW()-S(36))-2*marge
    local lignes,ligne={},nil
    for _,cmd in ipairs(commandes or {}) do
        local k=math.max(S(28),H.Largeur(cmd[1],touche)+S(16))
        local l=k+S(8)+H.Largeur(cmd[2],action)
        if not ligne or cmd[3] or ligne.w+ecart+l>max then
            ligne={w=0}
            lignes[#lignes+1]=ligne
        end
        ligne[#ligne+1]={cle=cmd[1],texte=cmd[2],k=k,l=l}
        ligne.w=ligne.w+(#ligne>1 and ecart or 0)+l
    end
    local reserve=badge and H.Largeur(badge,touche)+S(28) or 0
    local entete=S(46)+H.Largeur(nom,titre)+reserve
    local simple=#lignes==1 and #lignes[1]==1 and entete+S(32)+lignes[1].w<=max
    local w=entete
    if simple then w=w+S(32)+lignes[1].w end
    if progression then w=math.max(w,S(332)) end
    for _,l in ipairs(lignes) do w=math.max(w,l.w) end
    w=math.min(max,w)
    local h=S(60)+(simple and 0 or #lignes*S(38))+(progression and S(10) or 0)
    local x=math.floor((ScrW()-w)/2)
    local y=ScrH()-S(40)-h+math.floor(S(8)*(1-animation))
    local cy=y+S(30)
    local accent=erreur and alerte or orLP
    H.Boite(x-marge-S(2),y+S(3),w+2*marge+S(4),h+S(3),S(18),ombre,alpha*0.32)
    H.BoiteBord(x-marge,y,w+2*marge,h,S(16),nuit,trait,alpha*0.96)
    H.Boite(x,cy-S(17),S(34),S(34),S(10),accent,alpha*0.13)
    H.Icone(icone,x+S(17),cy,S(20),accent,alpha)
    local fin=x+w
    if simple then
        fin=fin-lignes[1].w-S(32)
        H.Rect(fin+S(16),cy-S(11),1,S(22),trait,alpha)
    end
    milieu(H.Couper(nom,titre,fin-x-S(46)-reserve),titre,x+S(46),cy,erreur and alerte or ivoire,alpha)
    if badge then
        local b=reserve-S(12)
        H.Boite(fin-b,cy-S(13),b,S(26),S(6),pave,alpha)
        milieu(badge,touche,fin-b/2,cy,orLP,alpha,1)
    end
    if progression then
        local barre=y+h-S(14)
        H.Boite(x,barre,w,S(4),S(2),trait,alpha)
        H.Boite(x,barre,math.floor(w*progression),S(4),S(2),orLP,alpha)
    end
    if #lignes>0 and not simple then H.Rect(x,y+S(56),w,1,trait,alpha) end
    for i,l in ipairs(lignes) do
        local px=simple and x+w-l.w or x+(w-l.w)/2
        local py=simple and cy or y+S(78)+(i-1)*S(38)
        for _,cmd in ipairs(l) do
            H.BoiteBord(px,py-S(13),cmd.k,S(26),S(7),simple and orLP or pave,simple and orLP or contour,alpha)
            milieu(cmd.cle,touche,px+cmd.k/2,py,simple and nuit or ivoire,alpha,1)
            milieu(cmd.texte,action,px+cmd.k+S(8),py,gris,alpha)
            px=px+cmd.l+ecart
        end
    end
end

