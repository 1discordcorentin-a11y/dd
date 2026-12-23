-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99m-maj-web-1.lua

KAVEN.MajWeb = KAVEN.MajWeb or {}
KAVEN.MajWeb[1] = [==[
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>KAVEN · la grosse MAJ de Noël · bandeau d'annonce</title>

<style>
@font-face{font-family:'Titan One';font-weight:400;src:url("data:font/woff2;base64,@@KVN_POLICE_titan_one_df14cf8959@@") format('woff2');}
@font-face{font-family:'Fredoka';font-weight:300 700;src:url("data:font/woff2;base64,@@KVN_POLICE_fredoka_02792492e8@@") format('woff2');}

html,body{margin:0;padding:0;background:transparent;overflow:hidden;}
body{width:1200px;height:300px;-webkit-user-select:none;user-select:none;cursor:default;pointer-events:none;}
#kvn{position:absolute;left:0;top:0;width:1200px;height:300px;overflow:hidden;display:none;font-family:'Fredoka',sans-serif;color:#F2FBFA;}
#kvn.vu{display:block;}
#kvn svg{display:block;}


#fond{position:absolute;left:0;top:0;width:1200px;height:300px;z-index:1;}
#panneau{position:absolute;left:70px;top:56px;width:1100px;height:196px;border-radius:26px;border:3px solid #071318;
  box-shadow:0 7px 0 #071318, inset 0 0 0 2px rgba(120,235,222,.2);
  background-image:
    radial-gradient(ellipse 300px 170px at 30px 100px, rgba(63,224,208,.30), rgba(63,224,208,0) 100%),
    radial-gradient(ellipse 520px 150px at 520px 60px, rgba(143,92,242,.26), rgba(143,92,242,0) 100%),
    linear-gradient(180deg,#16363F 0%,#0F262E 50%,#0A1B21 100%);}
#neige{position:absolute;left:0;top:0;width:1200px;height:300px;z-index:2;}


#logo{position:absolute;left:18px;top:86px;width:140px;height:140px;z-index:5;
  background:url("data:image/webp;base64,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") no-repeat center / 100% 100%;}


.ct{position:relative;display:inline-block;white-space:nowrap;line-height:1;}
.ct .c0{position:absolute;left:0;top:0;color:#071318;-webkit-text-stroke:var(--e,8px) #071318;text-shadow:0 var(--d,4px) 0 #071318;}
.ct .c1{position:relative;}
.ct .c2{position:absolute;left:0;top:0;color:#FFFFFF;opacity:0;
  -webkit-mask-image:linear-gradient(105deg,rgba(0,0,0,0) 40%,#000 46%,#000 54%,rgba(0,0,0,0) 60%);-webkit-mask-size:320% 100%;-webkit-mask-repeat:no-repeat;-webkit-mask-position:100% 0;}

#texte{position:absolute;left:178px;top:0;width:990px;height:300px;z-index:6;}
#kicker{position:absolute;left:4px;top:76px;font-family:'Titan One',sans-serif;font-size:20px;letter-spacing:1.6px;color:#5FE3D3;--e:5px;--d:2px;}
#ruban{position:absolute;left:0;top:102px;height:52px;padding:0 22px 0 20px;border-radius:14px;border:3px solid #071318;
  background:linear-gradient(180deg,#B892FB 0%,#9363F3 52%,#7541DE 100%);box-shadow:0 5px 0 #071318, inset 0 2px 0 rgba(255,255,255,.4), inset 0 -3px 0 rgba(60,24,140,.45);
  transform:rotate(-1.2deg);transform-origin:0 50%;white-space:nowrap;}
#titre{position:relative;display:block;font-family:'Titan One',sans-serif;font-size:42px;letter-spacing:1px;--e:8px;--d:4px;color:#FFFFFF;}


#rang{position:absolute;left:0;top:171px;height:36px;display:flex;align-items:center;white-space:nowrap;font-weight:600;font-size:17px;}
.puce{display:inline-flex;align-items:center;height:32px;margin-right:9px;padding:0 13px 0 9px;border-radius:12px;background:#081A20;border:2px solid #24616B;color:#F2FBFA;letter-spacing:.1px;}
.puce svg{width:22px;height:22px;margin-right:7px;color:#5FE3D3;flex:none;}
.puce.or{background:#2A1F08;border-color:#E8B23A;color:#FFE7A6;}
.puce.or svg{color:#FFD166;}
.puce.or b{font-family:'Titan One',sans-serif;font-weight:400;letter-spacing:.8px;color:#FFD166;margin-left:5px;font-size:.94em;}


#bas{position:absolute;left:2px;top:211px;height:34px;display:flex;align-items:center;white-space:nowrap;font-weight:600;font-size:18px;letter-spacing:.1px;color:#BFE0DE;}
#bas b{font-weight:600;color:#FFFFFF;}
.pilule{display:inline-flex;align-items:center;margin-right:13px;border-radius:40px;line-height:1;white-space:nowrap;background:#071318;border:2px solid #5FE3D3;
  font-family:'Titan One',sans-serif;font-size:19px;color:#F2FBFA;padding:6px 15px 6px;letter-spacing:1px;}
.pilule.fin{background:#3FD9C9;border-color:#C9FFF8;color:#062A2B;}
.touche{display:inline-block;margin:0 1px 0 8px;min-width:24px;text-align:center;padding:3px 8px 4px;border-radius:8px;background:linear-gradient(180deg,#FFFFFF 0%,#E9F6F5 100%);
  border:2px solid #071318;box-shadow:0 3px 0 #071318;font-family:'Titan One',sans-serif;font-size:17px;letter-spacing:.5px;color:#0B2228;line-height:1;transform:translateY(-1px);}


#promo{position:absolute;left:940px;top:71px;width:206px;height:84px;z-index:7;transform:rotate(3deg);border-radius:16px;border:3px solid #071318;
  background:linear-gradient(180deg,#FFE79A 0%,#FFD166 48%,#F0A92C 100%);box-shadow:0 5px 0 #071318, inset 0 2px 0 rgba(255,255,255,.6), inset 0 -3px 0 rgba(170,100,10,.4);text-align:center;}
#pc{display:block;margin-top:5px;font-family:'Titan One',sans-serif;font-size:45px;line-height:1;letter-spacing:.5px;color:#2B1A02;}
#ps{display:block;margin-top:1px;font-weight:700;font-size:15.5px;line-height:1;letter-spacing:.2px;color:#4A2E05;white-space:nowrap;}


#horloge{position:absolute;left:1010px;top:92px;width:124px;height:124px;z-index:7;transform:rotate(3deg);display:none;}
#horloge svg{width:124px;height:124px;}
#kvn.v-bientot #horloge{display:block;}


#kvn.v-bientot #promo,#kvn.v-bientot #rang{display:none;}
#kvn.v-bientot #kicker{top:74px;font-size:21px;}
#kvn.v-bientot #ruban{top:101px;height:92px;padding:0 30px 0 26px;border-radius:18px;transform:rotate(-1deg);}
#kvn.v-bientot #titre{font-size:80px;letter-spacing:2px;--e:11px;--d:6px;}
#kvn.v-bientot #bas{top:210px;font-size:19px;}
#kvn.v-la #kicker{color:#5FE3D3;}


#flocons{position:absolute;left:70px;top:40px;width:1100px;height:215px;z-index:8;overflow:hidden;}
#flocons i{position:absolute;top:0;display:block;border-radius:50%;background:#FFFFFF;opacity:0;}
@keyframes kNeige{0%{opacity:0;transform:translate(0,-10px);}12%{opacity:.85;}75%{opacity:.7;}100%{opacity:0;transform:translate(var(--x,14px),190px);}}
#kvn.entre #flocons i{animation:kNeige var(--t,2.4s) linear var(--r,.4s) 1 both;}
#kvn.sort #flocons{display:none;}


@keyframes kOuvre{from{-webkit-clip-path:inset(-20px 100% -20px -20px);clip-path:inset(-20px 100% -20px -20px);}to{-webkit-clip-path:inset(-20px -20px -20px -20px);clip-path:inset(-20px -20px -20px -20px);}}
@keyframes kLogo{0%{transform:scale(0) rotate(-150deg);}62%{transform:scale(1.18) rotate(8deg);}82%{transform:scale(.96) rotate(-3deg);}100%{transform:scale(1) rotate(0);}}
@keyframes kGlisse{from{opacity:0;transform:translateX(-24px);}to{opacity:1;transform:translateX(0);}}
@keyframes kRuban{0%{opacity:0;transform:rotate(-1.2deg) scale(1.3);}55%{opacity:1;transform:rotate(-1.2deg) scale(.96);}78%{transform:rotate(-1.2deg) scale(1.02);}100%{opacity:1;transform:rotate(-1.2deg) scale(1);}}
@keyframes kPuce{0%{opacity:0;transform:translateY(10px) scale(.8);}65%{opacity:1;transform:translateY(-2px) scale(1.04);}100%{opacity:1;transform:translateY(0) scale(1);}}
@keyframes kMonte{from{opacity:0;transform:translateY(10px);}to{opacity:1;transform:translateY(0);}}
@keyframes kTampon{0%{opacity:0;transform:rotate(16deg) scale(.2);}60%{opacity:1;transform:rotate(1deg) scale(1.13);}82%{transform:rotate(4deg) scale(.97);}100%{opacity:1;transform:rotate(3deg) scale(1);}}
@keyframes kReflet{0%{opacity:.9;-webkit-mask-position:100% 0;}99%{opacity:.9;-webkit-mask-position:0% 0;}100%{opacity:0;-webkit-mask-position:0% 0;}}

#kvn.entre #fond{animation:kOuvre .46s cubic-bezier(.16,1,.3,1) .04s both;}
#kvn.entre #logo{animation:kLogo .58s cubic-bezier(.2,.8,.3,1) .12s both;}
#kvn.entre #kicker{animation:kGlisse .3s cubic-bezier(.16,1,.3,1) .36s both;}
#kvn.entre #ruban{animation:kRuban .4s cubic-bezier(.3,.9,.3,1) .44s both;transform-origin:30% 50%;}
#kvn.entre .puce{animation:kPuce .3s cubic-bezier(.2,.8,.3,1) both;}
#kvn.entre .puce:nth-child(1){animation-delay:.62s;}
#kvn.entre .puce:nth-child(2){animation-delay:.68s;}
#kvn.entre .puce:nth-child(3){animation-delay:.74s;}
#kvn.entre .puce:nth-child(4){animation-delay:.80s;}
#kvn.entre .puce:nth-child(5){animation-delay:.86s;}
#kvn.entre #bas{animation:kMonte .3s cubic-bezier(.16,1,.3,1) .78s both;}
#kvn.entre #promo,#kvn.entre #horloge{animation:kTampon .46s cubic-bezier(.3,.9,.3,1) .6s both;}
#kvn.entre #titre .c2{animation:kReflet .65s cubic-bezier(.4,0,.2,1) 1.15s 1 both;}


@keyframes kSortTexte{from{opacity:1;transform:translateY(0);}to{opacity:0;transform:translateY(-10px);}}
@keyframes kSortRuban{from{opacity:1;transform:rotate(-1.2deg) scale(1);}to{opacity:0;transform:rotate(-1.2deg) scale(.9);}}
@keyframes kSortPromo{from{opacity:1;transform:rotate(3deg) scale(1);}to{opacity:0;transform:rotate(-8deg) scale(.4);}}
@keyframes kSortLogo{0%{transform:scale(1) rotate(0);}25%{transform:scale(1.1) rotate(-10deg);}100%{transform:scale(0) rotate(150deg);}}
@keyframes kFerme{from{-webkit-clip-path:inset(-20px -20px -20px -20px);clip-path:inset(-20px -20px -20px -20px);}to{-webkit-clip-path:inset(-20px -20px -20px 100%);clip-path:inset(-20px -20px -20px 100%);}}
#kvn.sort #kicker,#kvn.sort #rang,#kvn.sort #bas{animation:kSortTexte .22s ease-in both;}
#kvn.sort #ruban{animation:kSortRuban .22s ease-in both;}
#kvn.sort #promo,#kvn.sort #horloge{animation:kSortPromo .26s ease-in .03s both;}
#kvn.sort #fond{animation:kFerme .4s cubic-bezier(.7,0,.84,0) .14s both;}
#kvn.sort #logo{animation:kSortLogo .42s cubic-bezier(.5,0,.8,.4) .16s both;}
</style>
</head>
<body>
<div id="kvn">
  <div id="fond">
    <div id="panneau"></div>
    <svg id="neige" width="1200" height="300" viewBox="0 0 1200 300"><path id="neigeB" fill="#BFDDEA"/><path id="neigeA" fill="#F6FCFF"/></svg>
  </div>
  <div id="flocons"></div>
  <div id="logo"></div>
  <div id="texte">
    <div id="kicker"></div>
    <div id="ruban"><div id="titre"></div></div>
    <div id="rang"></div>
    <div id="bas"></div>
  </div>
  <div id="horloge">
    <svg viewBox="0 0 124 124">
      <circle cx="62" cy="66" r="55" fill="#071318"/>
      <circle cx="62" cy="60" r="55" fill="#071318"/>
      <circle cx="62" cy="60" r="50" fill="#5FE3D3"/>
      <circle cx="62" cy="60" r="41" fill="#0C2229" stroke="#071318" stroke-width="3"/>
      <g id="hTraits" stroke="#5FE3D3" stroke-linecap="round"></g>
      <g stroke-linecap="round">
        <path d="M62 60L74.5 81.6" stroke="#071318" stroke-width="12"/><path d="M62 60V27" stroke="#071318" stroke-width="11"/>
        <path d="M62 60L74.5 81.6" stroke="#FFFFFF" stroke-width="6.5"/><path d="M62 60V27" stroke="#FFFFFF" stroke-width="5.5"/>
      </g>
      <circle cx="62" cy="60" r="6" fill="#FFD166" stroke="#071318" stroke-width="3"/>
    </svg>
  </div>
  <div id="promo"><span id="pc"></span><span id="ps"></span></div>
</div>
<script>
(function(){
  "use strict";
  var $=function(id){return document.getElementById(id);};
  var racine=$("kvn");

   
  function alea(s){var h=2166136261,i;for(i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,16777619);}h^=h>>>13;h=Math.imul(h,0x5bd1e995);h^=h>>>15;return (h>>>0)/4294967296;}

   
  (function(){
    var x0=92,x1=1150,haut=51,bas=62,x=x0,i=0,d="M"+x0+" "+bas+"Q"+(x0-6)+" "+(haut+2)+" "+(x0+10)+" "+haut+"L"+(x1-10)+" "+haut+"Q"+(x1+6)+" "+(haut+2)+" "+x1+" "+bas,l,p;
     
    x=x1;
    while(x>x0+20){l=34+alea("nl"+i)*58;if(x-l<x0+20){l=x-x0;}p=3+alea("np"+i)*(i%3===0?13:7);
      d+="Q"+(x-l/2).toFixed(1)+" "+(bas+p*2).toFixed(1)+" "+(x-l).toFixed(1)+" "+bas;x-=l;i++;}
    d+="Z";
    $("neigeA").setAttribute("d",d);$("neigeB").setAttribute("d",d);$("neigeB").setAttribute("transform","translate(0 3)");
  })();

   
  (function(){var g=$("hTraits"),i,a,l,r0,d="";
    for(i=0;i<12;i++){a=i*Math.PI/6;r0=i%3===0?29:33;l=document.createElementNS("http://www.w3.org/2000/svg","path");
      l.setAttribute("d","M"+(62+Math.sin(a)*r0).toFixed(1)+" "+(60-Math.cos(a)*r0).toFixed(1)+"L"+(62+Math.sin(a)*36).toFixed(1)+" "+(60-Math.cos(a)*36).toFixed(1));
      l.setAttribute("stroke-width",i%3===0?"3.5":"2");g.appendChild(l);}void d;})();

   
  (function(){var f=$("flocons"),i,e,t;
    for(i=0;i<11;i++){e=document.createElement("i");t=3+Math.round(alea("ft"+i)*4);
      e.style.left=Math.round(120+alea("fx"+i)*940)+"px";e.style.width=t+"px";e.style.height=t+"px";
      e.style.setProperty("--x",Math.round((alea("fd"+i)-0.5)*60)+"px");
      e.style.setProperty("--t",(1.9+alea("fv"+i)*1.1).toFixed(2)+"s");
      e.style.setProperty("--r",(0.3+alea("fr"+i)*0.7).toFixed(2)+"s");
      f.appendChild(e);}})();

   
  var T='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">';
  var PICTO={
    cible:T+'<circle cx="12" cy="12" r="7.2"/><path d="M12 1.8v5M12 17.2v5M1.8 12h5M17.2 12h5"/><circle cx="12" cy="12" r="1.5" fill="currentColor" stroke="none"/></svg>',
    bus:T+'<rect x="4" y="3" width="16" height="15.5" rx="3"/><path d="M4 11.5h16M1.6 7.5v3M22.4 7.5v3"/><path d="M7.5 18.5v2.6M16.5 18.5v2.6" stroke-width="3"/><circle cx="7.8" cy="15" r="1.2" fill="currentColor" stroke="none"/><circle cx="16.2" cy="15" r="1.2" fill="currentColor" stroke="none"/></svg>',
    menottes:T+'<circle cx="6.6" cy="15.6" r="4.8"/><circle cx="17.4" cy="15.6" r="4.8"/><path d="M8.6 11.2Q12 2.6 15.4 11.2"/></svg>',
    arme:'<svg viewBox="0 0 24 24" fill="currentColor"><path d="M1.5 5.6c0-.6.4-1 1-1h17.2l.9 1.4h1.2c.4 0 .7.3.7.7v3.6c0 .4-.3.7-.7.7h-8.9c-.4 2-1.7 3-3.6 3.1l1.5 5.2c.2.6-.2 1.1-.8 1.1H5.7c-.5 0-.9-.3-1-.8L3.2 11.2l-1.2-.6c-.3-.2-.5-.5-.5-.9zM9.3 11c0 .9.7 1.2 1.4 1.1.7-.1 1.3-.5 1.5-1.1z" fill-rule="evenodd"/></svg>',
    caisse:T+'<rect x="3.5" y="10.5" width="17" height="10.5" rx="2"/><rect x="2" y="6.5" width="20" height="4" rx="1.2"/><path d="M12 6.5V21M12 6.5C9.5 1.5 4.5 3.2 7.2 6.5M12 6.5c2.5-5 7.5-3.3 4.8 0"/></svg>'
  };
  var NOUVEAUTES=[["cible","Tueur à gages"],["bus","Chauffeur de bus"],["menottes","Menottes illégales"],["arme","Nouveau menu des armes"]];

   
  function el(tag,cls,txt){var e=document.createElement(tag);if(cls){e.className=cls;}if(txt!==undefined&&txt!==null){e.textContent=txt;}return e;}
  function mot(txt,reflet){var s=el("span","ct");s.appendChild(el("span","c0",txt));s.appendChild(el("span","c1",txt));if(reflet){s.appendChild(el("span","c2",txt));}return s;}
  function vider(e){while(e.firstChild){e.removeChild(e.firstChild);}}
  function puce(picto,txt,cls){var p=el("span","puce"+(cls?" "+cls:""));p.innerHTML=PICTO[picto];p.appendChild(document.createTextNode(txt));return p;}

   
  var etat={visible:false,sortie:false,variante:"annonce",echeance:0};
  var minuteur=null,finSortie=null,dernierTexte="",tailleTitre=0;
  function maintenant(){return Date.now()/1000;}
  function arreterMinuteur(){if(minuteur){clearTimeout(minuteur);minuteur=null;}}

  function texteRebours(s){var h=Math.floor(s/3600),m=Math.floor((s%3600)/60),r=s%60;
    if(s<=0){return "MAINTENANT";}
    if(s<60){return "DANS "+r+" S";}
    if(s<600){return "DANS "+m+" MIN "+r+" S";}
     
    var M=Math.ceil(s/60);h=Math.floor(M/60);m=M%60;
    if(h>0){return m>0?"DANS "+h+" H "+m+" MIN":"DANS "+h+" H";}
    return "DANS "+m+" MIN";}

   
  function ecrireRebours(t,fin){var p;
    if(t===dernierTexte){return;}dernierTexte=t;
    if(etat.variante==="bientot"){p=$("titre");vider(p);p.appendChild(mot(t,true));ajusterTitre(true);}
    else{p=$("rebours");if(p){p.textContent=t;p.className="pilule"+(fin?" fin":"");}}}
  function battre(){minuteur=null;
    if(!etat.visible||etat.variante==="la"){return;}
    var reste=etat.echeance-maintenant(),s=Math.max(0,Math.ceil(reste-0.001)),cible;
    ecrireRebours(texteRebours(s),s<=0);
    if(s<=0){return;}                                    
    cible=s>600?Math.max(600,Math.floor((s-1)/60)*60):s-1;  
    minuteur=setTimeout(battre,Math.max(30,(reste-cible)*1000+20));}

   
  function ajusterTitre(garder){var t=$("titre"),v=etat.variante,max=v==="bientot"?80:42,large=v==="bientot"?740:700,haut=v==="bientot"?92:52,w;
    if(garder&&tailleTitre){max=tailleTitre;}
    t.style.fontSize=max+"px";w=t.firstChild?t.firstChild.offsetWidth:0;
    if(w>large){max=Math.floor(max*large/w);t.style.fontSize=max+"px";}
    tailleTitre=max;
    t.style.paddingTop=Math.round((haut-max)/2-(v==="bientot"?3:1))+"px";}
  function ajusterRang(){var r=$("rang"),f=17;r.style.fontSize="";
    while(r.scrollWidth>976&&f>13){f-=0.5;r.style.fontSize=f+"px";}}
  function ajuster(){tailleTitre=0;ajusterTitre(false);ajusterRang();}
  if(document.fonts&&document.fonts.ready&&document.fonts.ready.then){document.fonts.ready.then(function(){if(etat.visible){ajuster();}});}

   
  function composer(){var v=etat.variante,k=$("kicker"),t=$("titre"),r=$("rang"),b=$("bas"),i,p;
    vider(k);vider(t);vider(r);vider(b);dernierTexte="";
    racine.className=racine.className.replace(/\bv-\w+/g,"").replace(/\s+/g," ")+" v-"+v;
    if(v==="bientot"){
      k.appendChild(mot("MISE À JOUR"));
      b.appendChild(document.createTextNode("Redémarrage à 17 h. "));p=el("b",null,"Reste en jeu : tu seras reconnecté tout seul.");p.style.marginLeft="6px";b.appendChild(p);
    }else{
      for(i=0;i<NOUVEAUTES.length;i++){r.appendChild(puce(NOUVEAUTES[i][0],NOUVEAUTES[i][1]));}
      if(v==="la"){
        k.appendChild(mot("C'EST EN LIGNE"));
        t.appendChild(mot("LA MAJ DE NOËL EST LÀ",true));
        p=puce("caisse","Caisse","or");p.appendChild(el("b",null,"RÉVEILLON"));r.appendChild(p);
        $("pc").textContent="−30 %";$("ps").textContent="jusqu'au 1er janvier";
        b.appendChild(el("b",null,"Les métiers :"));b.appendChild(el("span","touche","F4"));p=el("b",null,"La boutique :");p.style.marginLeft="22px";b.appendChild(p);b.appendChild(el("span","touche","F7"));
      }else{
        k.appendChild(mot("AUJOURD'HUI À 17 H"));
        t.appendChild(mot("LA GROSSE MAJ DE NOËL",true));
        $("pc").textContent="−30 %";$("ps").textContent="sur la boutique";
        p=el("span","pilule","");p.id="rebours";b.appendChild(p);
        b.appendChild(document.createTextNode("Le serveur redémarre à 17 h : "));p=el("b",null,"ton jeu te reconnecte tout seul.");p.style.marginLeft="5px";b.appendChild(p);
      }
    }
    arreterMinuteur();battre();ajuster();}

  function relancer(cls){racine.classList.remove("entre","sort");void racine.offsetWidth;if(cls){racine.classList.add(cls);}}

  function montrer(o){o=o||{};
    if(finSortie){clearTimeout(finSortie);finSortie=null;}
    etat.variante=(o.variante==="bientot"||o.variante==="la")?o.variante:"annonce";
    etat.echeance=maintenant()+Math.max(0,Number(o.secondes)||0);
    etat.visible=true;etat.sortie=false;racine.classList.add("vu");
    composer();relancer("entre");}

  function fermer(){if(!etat.visible||etat.sortie){return;}
    etat.sortie=true;arreterMinuteur();relancer("sort");
    finSortie=setTimeout(function(){finSortie=null;etat.visible=false;etat.sortie=false;racine.classList.remove("vu","sort","entre");},620);}

  window.kavenMaj={montrer:montrer,fermer:fermer};
})();
</script>
</body>
</html>
]==]

