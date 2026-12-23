-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99j-manga-web-2.lua

KAVEN.MangaWeb = KAVEN.MangaWeb or {}
KAVEN.MangaWeb[2] = [==[
roke-width="1.2"/>
      <ellipse cx="-50" cy="-47" rx="24" ry="7.5" transform="rotate(-38 -50 -47)" fill="#fff" opacity="0.62"/>
      <ellipse cx="-71" cy="-19" rx="7" ry="3.6" transform="rotate(-58 -71 -19)" fill="#fff" opacity="0.5"/>
      <g font-family="'Titan One',sans-serif" font-size="104" text-anchor="middle">
        <text x="2" y="43" fill="#3A1052" stroke="#3A1052" stroke-width="13" stroke-linejoin="round">K</text>
        <text x="0" y="36" fill="#F8F4FA" stroke="#2A0A3D" stroke-width="9" stroke-linejoin="round" paint-order="stroke">K</text>
        <text x="0" y="36" fill="#F8F4FA">K</text>
      </g>
    </svg>
  </div>
  <div id="texte">
    <div id="kicker"></div>
    <div id="titreBloc"><div id="trait"></div><div id="titre"></div></div>
    <div id="l3"></div>
    <div id="sous"></div>
  </div>
  <div id="pastille">
    <div id="carte"></div>
    <div id="onglet">1 H DE JEU LÀ-BAS =</div>
    <div id="cristal">
      
      <svg viewBox="0 0 200 240" width="77" height="92">
        <defs>
          <linearGradient id="kpo" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFF3C4"/><stop offset=".35" stop-color="#FFD166"/><stop offset="1" stop-color="#B57A14"/></linearGradient>
          <linearGradient id="kpt" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4FE3D3"/><stop offset="1" stop-color="#16A99F"/></linearGradient>
        </defs>
        <g transform="rotate(9 100 120)">
          <polygon points="100,8 160,62 160,178 100,232 40,178 40,62" fill="#0F2A33" stroke="#0F2A33" stroke-width="14" stroke-linejoin="round"/>
          <polygon points="100,8 40,62 78,74" fill="#B6F7EF" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="100,8 78,74 122,74" fill="#74ECE1" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="100,8 122,74 160,62" fill="#33BFB4" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="40,62 78,74 78,166 40,178" fill="#5FE6D9" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="78,74 122,74 122,166 78,166" fill="#2ED0C3" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="122,74 160,62 160,178 122,166" fill="#159C93" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="100,232 40,178 78,166" fill="#34CDC1" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="100,232 78,166 122,166" fill="#1AA89E" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/><polygon points="100,232 122,166 160,178" fill="#0E7F78" stroke="#0F2A33" stroke-opacity=".28" stroke-width="2" stroke-linejoin="round"/>
          <polygon points="52,80 64,76 64,150 52,158" fill="#fff" opacity=".5"/>
          <circle cx="100" cy="120" r="40" fill="url(#kpo)" stroke="#0F2A33" stroke-width="7"/>
          <g transform="translate(100 120) rotate(9) translate(-31 -31) scale(.31)">
            <polygon points="100,0 120.2,24.7 150,13.4 155.2,44.8 186.6,50 175.3,79.8 200,100 175.3,120.2 186.6,150 155.2,155.2 150,186.6 120.2,175.3 100,200 79.8,175.3 50,186.6 44.8,155.2 13.4,150 24.7,120.2 0,100 24.7,79.8 13.4,50 44.8,44.8 50,13.4 79.8,24.7" fill="url(#kpt)" stroke="#0F2A33" stroke-width="16" stroke-linejoin="round"/>
          </g>
          <text x="100" y="122" text-anchor="middle" dominant-baseline="central" transform="rotate(-9 100 120)" style="font-family:'Titan One',sans-serif;font-size:42px;fill:#F4F7F3;stroke:#0F2A33;stroke-width:8px;paint-order:stroke fill;stroke-linejoin:round">K</text>
        </g>
        <path d="M168 26 L172 40 L186 44 L172 48 L168 62 L164 48 L150 44 L164 40 Z" fill="#fff" opacity=".9"/>
      </svg>
    </div>
    <div id="nb"></div>
    <div id="kr"></div>
    <div id="bas">valables sur les 2 serveurs</div>
  </div>
  <svg id="lame" width="1200" height="300" viewBox="0 0 1200 300"><polygon fill="#C94BE6"/><polygon fill="#F7B0F7"/><polygon fill="#FFFFFF"/></svg>
</div>
<script>
(function(){
  "use strict";
  var NS="http://www.w3.org/2000/svg";
  var $=function(id){return document.getElementById(id);};
  var racine=$("kvn");

   
  function alea(s){var h=2166136261,i;for(i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,16777619);}h^=h>>>13;h=Math.imul(h,0x5bd1e995);h^=h>>>15;h=Math.imul(h,0x2c1b3c6d);h^=h>>>12;return (h>>>0)/4294967296;}
  function lisse(a,b,x){var u=Math.min(1,Math.max(0,(x-a)/(b-a)));return u*u*(3-2*u);}

   
  var VIOLET=["#4A1A8C","#7E2FB4","#CC54E8","#EBA6F8","#FFF2FF"];
  function profil(u,pied){var c=Math.pow(1-u,1.15)*(0.8+0.55*Math.sin(Math.PI*Math.min(1,u*1.25)));return c*(1-pied+pied*Math.pow(lisse(0,0.3,u),0.7));}
  function chemin(p){var n=p.length,d="M"+p[0][0].toFixed(1)+" "+p[0][1].toFixed(1),i,a,b,c,e;
    for(i=0;i<n;i++){a=p[(i-1+n)%n];b=p[i];c=p[(i+1)%n];e=p[(i+2)%n];
      d+="C"+(b[0]+(c[0]-a[0])/6).toFixed(1)+" "+(b[1]+(c[1]-a[1])/6).toFixed(1)+" "+(c[0]-(e[0]-b[0])/6).toFixed(1)+" "+(c[1]-(e[1]-b[1])/6).toFixed(1)+" "+c[0].toFixed(1)+" "+c[1].toFixed(1);}
    return d+"Z";}
  function tracer(l,t,kh,kw,o){
    var pied=o.pied||0,dphase=o.dphase||0,dx=o.dx||0,n=o.n||14;
    var cycle=(((t*l.vit*2+l.phase/6.28)%1)+1)%1;
    var etire=cycle<0.78?lisse(0,0.78,cycle):1-lisse(0.78,1,cycle);
    var souffle=0.8+0.2*etire+0.05*Math.sin(2*Math.PI*5*t*l.vit+l.phase*1.7);
    var H=l.h*kh*souffle,ds=H/n;
    var fouet=l.fixe?(l.croc<0?-1:1):Math.sin(2*Math.PI*(l.freq-t*l.vit)+l.phase+dphase+0.9);
    var x=l.x+dx,y=l.y||0,g=[],d=[],i,u,onde,ang,larg,nx,ny;
    for(i=0;i<=n;i++){u=i/n;
      onde=Math.sin(2*Math.PI*(l.freq*u-t*l.vit)+l.phase+dphase);
      ang=(l.depart||0)*(1-0.62*u)+l.penche*Math.pow(u,0.8)+l.s*onde*Math.pow(u,0.6)+Math.abs(l.croc)*fouet*Math.pow(lisse(0.62,1,u),1.4);
      larg=l.w*kw*profil(u,pied);nx=Math.cos(ang);ny=Math.sin(ang);
      g.push([x-nx*larg,y-ny*larg]);d.push([x+nx*larg,y+ny*larg]);
      x+=Math.sin(ang)*ds;y-=Math.cos(ang)*ds;}
    return chemin(g.concat(d.reverse()));}

   
  function semerFoyer(gr,n,rayon,haut){var out=[],i,a,th,c,petite,h;var r=function(k){return alea(gr+"-"+k);};
    for(i=0;i<n;i++){a=((i+(r("j"+i)-0.5)*0.6)/(n-1))*2-1;th=a*1.95;c=1-Math.min(1,Math.abs(a));petite=i%3===1;
      h=haut*(0.45+0.45*Math.pow(c,0.9))*(petite?0.55+0.2*r("h"+i):0.8+0.2*r("h"+i));
      out.push({x:Math.sin(th)*rayon,y:-Math.cos(th)*rayon*0.9+rayon*0.35,h:h,w:h*(0.2+0.05*r("w"+i)),depart:th*0.72,penche:(r("p"+i)-0.5)*0.16,
        s:0.4+0.28*r("s"+i),freq:1.0+0.4*r("f"+i),croc:(Math.abs(a)>0.15?(a<0?-1:1):1)*(0.6+0.5*r("c"+i)),fixe:Math.abs(a)>0.15,
        phase:r("ph"+i)*Math.PI*2,vit:0.5+0.35*r("v"+i),centre:Math.pow(c,0.7)});}
    out.push({x:rayon*0.05,y:-rayon*0.5,h:haut*0.98,w:haut*0.2,penche:0.04,s:0.5,freq:1.15,croc:0.95,phase:1.3,vit:0.55,centre:1});
    return out;}
   
  function Feu(g,L,trait,kf){var self=this,passes=[[],[],[],[],[],[]],i,l;
    function p(fill,stroke){var e=document.createElementNS(NS,"path");if(fill){e.setAttribute("fill",fill);}else{e.setAttribute("fill","none");}
      if(stroke){e.setAttribute("stroke",stroke);e.setAttribute("stroke-width",trait*2);e.setAttribute("stroke-linejoin","round");}return e;}
    this.g=g;this.L=L;this.kf=kf;this.el=[];
    for(i=0;i<L.length;i++){l=L[i];var o={b:p(null,VIOLET[0]),c:p(VIOLET[1])};
      passes[0].push(o.b);passes[1].push(o.c);
      if(l.centre>0.06){o.v1=p(VIOLET[2]);passes[2].push(o.v1);}
      if(l.centre>0.36){o.v2=p(VIOLET[3]);o.v2b=p(VIOLET[3]);passes[3].push(o.v2);passes[3].push(o.v2b);}
      if(l.centre>0.6){o.v3=p(VIOLET[4]);passes[4].push(o.v3);}
      this.el.push(o);}
    for(i=0;i<passes.length;i++){passes[i].forEach(function(e){g.appendChild(e);});}
    void self;}
  Feu.prototype.dessiner=function(t,force){var i,l,o,k,d;
    if(force<=0.02){this.g.style.display="none";return;}
    this.g.style.display="";
    for(i=0;i<this.L.length;i++){l=this.L[i];o=this.el[i];k=this.kf(l,force);
      d=tracer(l,t,k,1,{});o.b.setAttribute("d",d);o.c.setAttribute("d",d);
      if(o.v1){o.v1.setAttribute("d",tracer(l,t,k*0.86,0.66,{dphase:-0.3,dx:l.w*0.06}));}
      if(o.v2){o.v2.setAttribute("d",tracer(l,t,k*0.68,0.3,{dphase:-0.65,dx:-l.w*0.1}));o.v2b.setAttribute("d",tracer(l,t,k*0.5,0.13,{dphase:-0.2,dx:l.w*0.36}));}
      if(o.v3){o.v3.setAttribute("d",tracer(l,t,k*0.46,0.16,{dphase:-1.0,dx:-l.w*0.06}));}}};

  var TAILLE=130;
  var foyer=new Feu($("gFoyer"),semerFoyer("kvn-bandeau",13,TAILLE*0.36,TAILLE*0.95),2,
    function(l,f){return Math.max(0.02,f*(0.7+0.3*l.centre)+(f-1)*(1-l.centre)*0.6);});

   
  var gM=$("gMeches"),meches=[];
  (function(){var i;for(i=0;i<7;i++){var r=(function(i){return function(q){return alea("kvn-meche-"+q+i);};})(i);
      var g=document.createElementNS(NS,"g"),a=document.createElementNS(NS,"path"),b=null;
      a.setAttribute("fill",VIOLET[2]);a.setAttribute("stroke",VIOLET[1]);a.setAttribute("stroke-width","2");a.setAttribute("stroke-linejoin","round");g.appendChild(a);
      var cl=r("cl")>0.45;if(cl){b=document.createElementNS(NS,"path");b.setAttribute("fill",VIOLET[3]);g.appendChild(b);}
      g.style.display="none";gM.appendChild(g);
      meches.push({g:g,a:a,b:b,nait:0.35+r("n")*2.6,vie:1.2+r("v")*0.9,x0:52+r("x")*190,y0:118-r("y")*40,mont:60+r("m")*46,o:r("o")*6,d:(r("d")-0.5),k:0.5+0.9*r("t"),
        rot:(r("rot")-0.5)*70,sr:(r("sr")-0.5),
        l:{x:0,h:15*2.3,w:15*0.34,penche:(r("p")-0.5)*0.5,s:0.9+0.5*r("s"),freq:1.15,croc:(r("c")>0.5?1:-1)*(0.7+0.6*r("cc")),fixe:true,phase:r("ph")*6.28,vit:0.9,centre:0}});}})();
  function dessinerMeches(e){var i,m,age,k,x,y,vivant=false;
    for(i=0;i<meches.length;i++){m=meches[i];age=(e-m.nait)/m.vie;
      if(age<=0||age>=1){m.g.style.display="none";if(age<=0){vivant=true;}continue;}
      vivant=true;k=m.k*Math.sin(Math.PI*Math.pow(age,0.55))*(1-age*0.35);
      if(k<0.06){m.g.style.display="none";continue;}
      y=m.y0-age*m.mont;x=m.x0+Math.sin(age*5+m.o)*13+m.d*45*age;
      m.g.style.display="";m.g.setAttribute("transform","translate("+x.toFixed(1)+" "+y.toFixed(1)+") rotate("+(m.rot+age*40*m.sr).toFixed(1)+") scale("+k.toFixed(3)+")");
      m.a.setAttribute("d",tracer(m.l,age*m.vie,1,1,{pied:1,n:10}));
      if(m.b){m.b.setAttribute("d",tracer(m.l,age*m.vie,0.62,0.42,{pied:1,n:10,dphase:-0.4}));}}
    return vivant;}

   
  var lamePoly=$("lame").getElementsByTagName("polygon");
  function dessinerLame(g){var i,ep=[13,7,3];
    if(g<0||g>0.56){for(i=0;i<3;i++){lamePoly[i].setAttribute("points","");}return false;}
    var av=Math.min(1,g/0.15),av2=1-Math.pow(1-av,2),fin=g<0.24?1:Math.max(0,1-(g-0.24)/0.32);
    var x0=28,y0=226,x1=x0+(1176-x0)*av2,y1=y0+(84-y0)*av2,an=Math.atan2(y1-y0,x1-x0),nx=-Math.sin(an),ny=Math.cos(an),mx=x0+(x1-x0)*0.62,my=y0+(y1-y0)*0.62;
    for(i=0;i<3;i++){var e=ep[i]*fin;
      lamePoly[i].setAttribute("points",x0+","+y0+" "+(mx+nx*e).toFixed(1)+","+(my+ny*e).toFixed(1)+" "+x1.toFixed(1)+","+y1.toFixed(1)+" "+(mx-nx*e).toFixed(1)+","+(my-ny*e).toFixed(1));}
    return true;}

   
  function etoilePts(n,rExt,rInt,rot){var p=[],i,a,r;for(i=0;i<n*2;i++){a=(Math.PI*i)/n+(rot||0)-Math.PI/2;r=i%2===0?rExt:rInt;p.push((Math.cos(a)*r).toFixed(2)+","+(Math.sin(a)*r).toFixed(2));}return p.join(" ");}
  (function(){var a=etoilePts(12,100,81),b=etoilePts(12,73,60,Math.PI/12),l,i;
    l=racine.querySelectorAll(".pts");for(i=0;i<l.length;i++){l[i].setAttribute("points",a);}
    l=racine.querySelectorAll(".pti");for(i=0;i<l.length;i++){l[i].setAttribute("points",b);}})();

   
  function el(tag,cls,txt){var e=document.createElement(tag);if(cls){e.className=cls;}if(txt!==undefined&&txt!==null){e.textContent=txt;}return e;}
  function mot(txt,reflet){var s=el("span","ct");s.appendChild(el("span","c0",txt));s.appendChild(el("span","c1",txt));if(reflet){s.appendChild(el("span","c2",txt));}return s;}
  function vider(e){while(e.firstChild){e.removeChild(e.firstChild);}}

   
  var etat={visible:false,variante:"veille",echeance:0,kristaux:300,commande:"!manga",touche:"F3"};
  var tDebut=0,tLame=-9,tEclat=-9,tSortie=-1,minuteur=null,horloge=null,finSortie=null,finBascule=null,dernierTexte="",dernierPas=-1;
  function maintenant(){return (window.performance&&performance.now)?performance.now()/1000:Date.now()/1000;}

  function texteRebours(s){s=Math.max(0,Math.ceil(s));var h=Math.floor(s/3600),m=Math.floor((s%3600)/60),r=s%60;
    if(s<=0){return "MAINTENANT";}
    if(s<=600){return "DANS "+(m>0?m+" MIN ":"")+r+" S";}
    if(h>0){return "DANS "+h+" H "+(m<10?"0":"")+m+" MIN";}
    return "DANS "+m+" MIN";}
  function majRebours(){var p=$("rebours");if(!p){return;}var reste=etat.echeance-maintenant(),t=texteRebours(reste);
    if(t!==dernierTexte){dernierTexte=t;p.textContent=t;p.className="pilule temps"+(reste<=0?" fin":"");}
    if(reste<=0&&minuteur){clearInterval(minuteur);minuteur=null;}}

  function rejoindre(){if(window.kaven&&window.kaven.rejoindre){window.kaven.rejoindre();}}

   
  function composer(){var v=etat.variante,k=$("kicker"),t=$("titre"),l=$("l3"),s=$("sous"),b;
    vider(k);vider(t);vider(l);vider(s);dernierTexte="";
    racine.className=racine.className.replace(/\bv-\w+/g,"").replace(/\s+/g," ")+" v-"+v;
    if(v==="ouvert"){
      k.appendChild(mot("DEMON SLAYER RP"));
      t.appendChild(mot("C'EST OUVERT !",true));
      b=el("div");b.id="bouton";b.appendChild(mot("REJOINDRE"));b.appendChild(el("span","touche",etat.touche));b.onclick=rejoindre;l.appendChild(b);
      s.appendChild(document.createTextNode("ou tape "));s.appendChild(el("span","cmd",etat.commande));s.appendChild(document.createTextNode(" dans le chat"));
    }else if(v==="jour"){
      k.appendChild(mot("KAVEN · DEMON SLAYER RP"));
      t.appendChild(mot("OUVERTURE AUJOURD'HUI 17H",true));
      b=el("span","pilule temps","");b.id="rebours";l.appendChild(b);
      b=el("span");b.appendChild(document.createTextNode("À 17h, tape "));b.appendChild(el("span","cmd",etat.commande));b.appendChild(document.createTextNode(" pour y aller"));l.appendChild(b);
      majRebours();
    }else{
      k.appendChild(mot("DEMON SLAYER RP"));
      t.appendChild(mot("OUVERTURE DEMAIN 17H",true));
      l.appendChild(el("span","rose","Discord :"));l.appendChild(el("span","pilule creme",".gg/kavends"));
    }
    vider($("nb"));$("nb").appendChild(mot(String(etat.kristaux)));
    vider($("kr"));$("kr").appendChild(mot("KRISTAUX"));
    ajuster();}

   
  function ajuster(){var t=$("titre"),max=etat.variante==="ouvert"?50:52,large=604,w;
    t.style.fontSize=max+"px";w=t.firstChild?t.firstChild.offsetWidth:0;
    if(w>large){max=Math.floor(max*large/w);t.style.fontSize=max+"px";w=t.firstChild.offsetWidth;}
    t.style.paddingTop=Math.round(((etat.variante==="ouvert"?58:64)-max)/2)+"px";
    $("trait").style.width=Math.round(w*1.2+50)+"px";
    var n=$("nb").firstChild;if(n){n.style.fontSize="";if(n.offsetWidth>132){n.style.fontSize=Math.floor(60*132/n.offsetWidth)+"px";}}}
  if(document.fonts&&document.fonts.ready&&document.fonts.ready.then){document.fonts.ready.then(function(){if(etat.visible){ajuster();}});}

   
  var VIE=5.2,POSE=2.0;
  function tempsFeu(e){if(e<VIE){return e;}var x=Math.min(1,(e-VIE)/POSE);return VIE+(x-x*x/2)*POSE;}
  function battre(){var n=maintenant(),e=n-tDebut,f,actif=false,pas;
     
    f=e<0.18?0:e<0.5?1.13*lisse(0.18,0.5,e):1.13-0.13*lisse(0.5,1.0,e);
    f+=0.13*Math.exp(-Math.max(0,n-tEclat)/0.22)*(n>=tEclat?1:0);
    if(tSortie>=0){f*=1-lisse(0.08,0.5,n-tSortie);actif=true;}
    if(e<1.1||n-tEclat<0.9){actif=true;}
    if(e<VIE+POSE){actif=true;}
    pas=actif&&(e<1.1||tSortie>=0||n-tEclat<0.9)?-1:Math.floor(tempsFeu(e)*12);
    if(pas===-1||pas!==dernierPas){dernierPas=pas;
      var tf=pas===-1?tempsFeu(e):pas/12;
      foyer.dessiner(tf,f);
      if(dessinerMeches(tSortie>=0?99:e)){actif=true;}}
    if(dessinerLame(n-tLame)){actif=true;}
    if(!actif&&horloge){clearInterval(horloge);horloge=null;}}
  function lancerHorloge(){if(!horloge){horloge=setInterval(battre,33);}battre();}

  function relancer(cls){racine.classList.remove("entre","sort","bascule","arrive");void racine.offsetWidth;if(cls){racine.classList.add(cls);}}
  function annuler(){if(finSortie){clearTimeout(finSortie);finSortie=null;}if(finBascule){clearTimeout(finBascule);finBascule=null;}}

  function montrer(o){o=o||{};annuler();
    etat.variante=(o.variante==="jour"||o.variante==="ouvert")?o.variante:"veille";
    etat.kristaux=(typeof o.kristaux==="number"&&isFinite(o.kristaux))?Math.round(o.kristaux):300;
    etat.commande=o.commande?String(o.commande):"!manga";
    etat.touche=o.touche?String(o.touche).toUpperCase():"F3";
    var n=maintenant();etat.echeance=n+Math.max(0,Number(o.secondes)||0);
    etat.visible=true;racine.classList.add("vu");
    composer();relancer("entre");
    tDebut=n;tLame=n;tEclat=-9;tSortie=-1;dernierPas=-2;lancerHorloge();
    if(minuteur){clearInterval(minuteur);minuteur=null;}
    if(etat.variante==="jour"){minuteur=setInterval(majRebours,250);}}

   
  function ouvrir(){
    if(!etat.visible||tSortie>=0){montrer({variante:"ouvert",secondes:0,kristaux:etat.kristaux,commande:etat.commande,touche:etat.touche});return;}
    if(etat.variante==="ouvert"){return;}
    annuler();if(minuteur){clearInterval(minuteur);minuteur=null;}
    etat.echeance=maintenant();dernierTexte="";majRebours();
    finBascule=setTimeout(function(){
      relancer("bascule");
      finBascule=setTimeout(function(){finBascule=null;
        etat.variante="ouvert";composer();relancer("arrive");
        var n=maintenant();tLame=n;tEclat=n;
         
        if(n-tDebut>1.2){tDebut=n-1.2;}dernierPas=-2;lancerHorloge();
      },210);
    },420);}

  function fermer(){if(!etat.visible||tSortie>=0){return;}annuler();
    if(minuteur){clearInterval(minuteur);minuteur=null;}
    tSortie=maintenant();relancer("sort");lancerHorloge();
    finSortie=setTimeout(function(){finSortie=null;etat.visible=false;tSortie=-1;
      racine.classList.remove("vu","sort");if(horloge){clearInterval(horloge);horloge=null;}},620);}

  window.kavenManga={montrer:montrer,ouvrir:ouvrir,fermer:fermer};
})();
</script>
</body>
</html>
]==]

