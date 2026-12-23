-- oink.industries
-- lua source: addons/kvn_avent/lua/kvn_avent/cl_web_002.lua

KvnAvent = KvnAvent or {}
KvnAvent.Web = KvnAvent.Web or {}
KvnAvent.Web[2] = [==[:absolute;left:18px;top:8px;display:flex;align-items:baseline;gap:11px">'+
  '<span style="'+TITAN+';font-size:60px;line-height:66px;color:'+couleur+';'+om+'">25</span>'+
  '<span style="'+TITAN+';font-size:30px;line-height:34px;color:'+couleur+';'+om+'">Noël</span></span>';
}
function rayonsNoel(op){var cx=(NW-6)/2,cy=226;return '<span style="display:block;position:absolute;left:'+(cx-280)+'px;top:'+(cy-280)+'px;width:560px;height:560px;opacity:'+op+';background:'+RAYONS+';-webkit-mask-image:radial-gradient(circle at 50% 50%,#000 16%,rgba(0,0,0,0) 62%);mask-image:radial-gradient(circle at 50% 50%,#000 16%,rgba(0,0,0,0) 62%)"></span>';}

function paquetNoel(k,cls){var t=ajuste('noel_f',214*k,232*k);return '<span'+cl(cls)+' style="display:block;position:absolute;left:50%;bottom:30px;width:'+t[0]+'px;height:'+t[1]+'px;margin-left:'+r2(-t[0]/2)+'px;transform-origin:50% 100%">'+img('noel_f',t[0],t[1],'display:block')+'</span>'+congere(25,NW-6,46);}
var LUEUR_NOEL_OUVERT='radial-gradient(ellipse 70% 40% at 50% 34%,rgba(255,214,120,.34) 0%,rgba(255,209,102,.10) 54%,rgba(255,209,102,0) 80%)';

function contenuNoelOuvert(r){
 var imgs='',lignes='',i;
 for(i=0;i<r.length&&i<3;i++){var t=ajuste(imageDe(r[i]),98,100);imgs+=img(imageDe(r[i]),t[0],t[1],'display:block;flex:none;margin-left:'+(i===0?0:-8)+'px');}
 for(i=0;i<r.length&&i<3;i++)lignes+='<span style="display:flex;align-items:center;justify-content:center;height:34px;'+TITAN+';font-size:26px;color:'+couleurDe(r[i])+';text-shadow:0 3px 0 '+(r[i].g==='argent'?OR_FONCE:ENCRE)+';white-space:nowrap">'+nomDe(r[i])+'</span>';
 return '<span style="position:absolute;left:14px;right:14px;top:94px;height:112px;display:flex;align-items:flex-end;justify-content:center">'+imgs+'</span>'+titreNoel()+
  '<span style="position:absolute;left:8px;right:8px;bottom:24px;display:flex;flex-direction:column;align-items:center;gap:4px">'+lignes+'</span>';
}
function caseNoel(c,E,attr){
 var e=c.e;
 if(e==='futur')return '<div '+attr+' style="'+BASE_NOEL+';background:'+lumiere(50,60,.80)+',linear-gradient(180deg,#1E4A52 0%,#0F2C35 100%);box-shadow:0 6px 0 '+ENCRE+',inset 0 0 0 4px rgba(255,209,102,.82)">'+
  rayonsNoel(.52)+paquetNoel(1)+titreNoel()+'</div>';
 if(e==='dispo'){
  var lueur='radial-gradient(ellipse 76% 56% at 50% 60%,rgba(255,220,130,.70) 0%,rgba(255,209,102,.24) 54%,rgba(255,209,102,0) 82%)',plein='display:block;position:absolute;left:0;top:0;right:0;bottom:0';
  return '<button type="button" '+attr.replace('class="','class="av-case av-noel ')+' aria-label="Ouvrir le grand cadeau de Noël" style="'+BASE_NOEL+';display:block;width:100%;margin:0;padding:0;font-family:inherit;text-align:left;background:'+niche('#245258','#12333B','rgba(255,209,102,.20)',lueur,77)+';box-shadow:0 9px 0 '+ENCRE+',inset 0 0 0 5px '+OR+';transform:translateY(-3px);cursor:pointer">'+
   '<span class="av-c-fond" style="display:block;position:absolute;left:5px;top:5px;right:5px;bottom:5px;border-radius:16px;opacity:0;background:'+niche(FOND_OUVERT[0],FOND_OUVERT[1],FOND_OUVERT[2],LUEUR_NOEL_OUVERT,56)+'"></span>'+
   '<span class="av-c-avant" style="'+plein+'">'+rayonsNoel(.56)+paquetNoel(1.05,'av-case-paquet')+titreNoel(true)+'</span>'+
   '<span class="av-c-apres" style="'+plein+';opacity:0"></span></button>';
 }
 if(e==='manque'){
  var t=ajuste('noel_f',176,190);
  return '<div '+attr+' style="'+BASE_NOEL+';background:'+niche('#103039','#0D272F','rgba(127,232,220,.04)',null,77)+';box-shadow:0 3px 0 '+ENCRE+';transform:translateY(3px)">'+
   img('noel_f',t[0],t[1],'position:absolute;left:50%;bottom:74px;margin-left:'+r2(-t[0]/2)+'px;filter:grayscale(1) brightness(1.5) contrast(.8);opacity:.38')+
   titreNoel(false,'rgba(244,247,243,.50)',true)+
   '<span style="position:absolute;left:0;right:0;bottom:24px;text-align:center;font-size:24px;line-height:30px;font-weight:600;color:'+CRAIE3+'">Manqué</span></div>';
 }
 var r=c.r||[],duJour=c.j===E.aujourdhui;
 return '<div '+attr+' style="'+BASE_NOEL+';background:'+niche(FOND_OUVERT[0],FOND_OUVERT[1],FOND_OUVERT[2],LUEUR_NOEL_OUVERT,56)+';box-shadow:0 6px 0 '+ENCRE+',inset 0 0 0 '+(duJour?5:4)+'px '+(duJour?OR:'rgba(255,209,102,.82)')+'">'+
  contenuNoelOuvert(r)+'</div>';
}
function grille(E){
 var h='';
 for(var i=0;i<E.jours.length;i++){
  
  var c=E.jours[i],p=placeDe(c.j),ret=(0.06+(p[1]-1)*0.05+(p[0]-1)*0.018).toFixed(3);
  h+=caseHtml(c,E,'class="av-in" data-j="'+c.j+'"').replace(' style="',' style="animation-delay:'+ret+'s;');
 }
 return '<div id="grille" style="position:absolute;left:'+GX+'px;top:'+GY+'px;width:'+(7*CW+6*GAP)+'px;display:grid;grid-template-columns:repeat(7,minmax(0,1fr));grid-auto-rows:'+CH+'px;gap:'+GAP+'px">'+h+'</div>';
}

 


var R_OUVERTE=.82;
function echelleVitrine(nom){var d=dims(nom),b=nom.indexOf('noel')===0?320:300;return Math.min(b/d[0],b/d[1],1.2);}

var BORDS={paquet_o1:[.05,.27],paquet_o2:[.08,.33],paquet_o3:[.08,.50],paquet_o4:[.08,.46],paquet_o5:[.05,.30],paquet_o6:[.10,.45],paquet_o7:[.06,.22],paquet_o8:[.08,.45],
 dore_o1:[.05,.27],dore_o2:[.05,.25],dore_o3:[.07,.50],dore_o5:[.05,.40],dore_o7:[.05,.28],noel_o:[.05,.30]};
function geoPaquet(c,E,cy,kk){
 var nf=visuel(c,false,E),no=visuel(c,true,E),df=dims(nf),d0=dims(no),s=echelleVitrine(nf)*kk,b=BORDS[no]||[.06,.3];
 var bas=cy+.1*df[0]*s,g={nf:nf,no:no,wf:df[0],hf:df[1],wo:d0[0],ho:d0[1],s:s,gauche:VC-df[0]*s/2,haut:bas-df[1]*s,ox:(df[0]-d0[0])/2,oy:df[1]-d0[1]};
 g.arriere=b[0]*d0[1];g.avant=b[1]*d0[1];
 
 g.base=g.arriere+.3*(g.avant-g.arriere);
 g.larg=d0[0]*(b[1]>=.45?.85:.8);
 
 g.maxh1=Math.min(170,(bas-112)/(s*R_OUVERTE)-g.ho+g.base+10);
 return g;
}


var OUVERT={1:[CY,1,1,590],2:[424,.86,.84,538],3:[386,.78,.76,488]};

function socle(cy,k){
 var rx=198*k,ry=83*k,cote=26*k,pc=r2(100*ry/(ry+cote));
 return '<div style="position:absolute;left:'+r2(VC-rx+4)+'px;top:'+r2(cy-ry+cote+12)+'px;width:'+r2(2*rx-8)+'px;height:'+r2(2*ry)+'px;border-radius:50%;background:rgba(3,9,13,.62)"></div>'+
  '<div style="position:absolute;left:'+r2(VC-rx)+'px;top:'+cy+'px;width:'+r2(2*rx)+'px;height:'+r2(ry+cote)+'px;box-sizing:border-box;border:3px solid '+ENCRE+';border-top:0;border-radius:0 0 50% 50% / 0 0 '+pc+'% '+pc+'%;background:linear-gradient(90deg,#0B2932 0%,#1F5B67 28%,#17454F 60%,#082028 100%)"></div>'+
  '<div style="position:absolute;left:'+r2(VC-rx)+'px;top:'+r2(cy-ry)+'px;width:'+r2(2*rx)+'px;height:'+r2(2*ry)+'px;box-sizing:border-box;border:3px solid '+ENCRE+';border-radius:50%;background:radial-gradient(ellipse 62% 62% at 50% 44%,#4A8D98 0%,#225763 58%,#163F4A 100%);box-shadow:inset 0 0 0 3px rgba(255,209,102,.92),inset 0 6px 0 3px rgba(255,255,255,.10)"></div>';
}
var LONGUES={ak47:1,m4a1:1,awp:1};


function recPos(n,i,g,r){
 var ox=g.wo/2,bord=g.base,L=g.larg,arme=r&&r.g==='arme',e;
 if(n===1){
  if(arme){var lg=!!LONGUES[r.c];return {cx:ox-4,bas:bord+(lg?6:12),maxw:Math.min(240,L+8),maxh:g.maxh1,rot:lg?15:9,z:2};}
  return {cx:ox,bas:bord+10,maxw:Math.min(236,L+6),maxh:g.maxh1,rot:0,z:2};
 }
 if(n===2){
  e=Math.min(62,L*.27);
  if(i===0&&arme)return {cx:ox-e+2,bas:bord+6,maxw:190,maxh:120,rot:22,z:2};
  return [{cx:ox-e,bas:bord+2,maxw:142,maxh:150,rot:-8,z:2},{cx:ox+e,bas:bord+6,maxw:128,maxh:150,rot:8,z:3}][i];
 }
 e=Math.min(86,L*.34);
 return [{cx:ox-e,bas:bord-6,maxw:124,maxh:124,rot:-12,z:2},{cx:ox+e,bas:bord-6,maxw:124,maxh:124,rot:12,z:2},{cx:ox,bas:bord+14,maxw:134,maxh:134,rot:0,z:3}][i];
}

function recompensesBoite(recs,g,cache){
 var n=Math.min(recs.length,3),h='';
 for(var i=0;i<n;i++){
  var r=recs[i],p=recPos(n,i,g,r),t=ajuste(imageDe(r),p.maxw,p.maxh),f='';
  if(r.g==='cle'&&(r.n||1)>1)f='<span style="position:absolute;right:-22px;top:4px;height:40px;padding:0 10px;box-sizing:border-box;border-radius:14px;background:'+OR+';border:3px solid '+ENCRE+';box-shadow:0 3px 0 '+ENCRE+';'+TITAN+';font-size:25px;line-height:33px;color:'+ENCRE+'">×'+r.n+'</span>';
  h+='<span style="display:block;position:absolute;left:'+r2(p.cx-t[0]/2)+'px;top:'+r2(p.bas-t[1])+'px;width:'+t[0]+'px;height:'+t[1]+'px;z-index:'+p.z+';transform-origin:50% 100%;transform:rotate('+p.rot+'deg)">'+
   '<span class="av-rec" style="display:block;position:relative;width:'+t[0]+'px;height:'+t[1]+'px;transform-origin:50% 100%'+(cache?';opacity:0':'')+'">'+img(imageDe(r),t[0],t[1],'display:block')+f+'</span></span>';
 }
 return h;
}


function scenePaquet(c,E,cy,kk,ks,o){
 var g=geoPaquet(c,E,cy,kk),jeu=!!o.jeu,ouvert=!!o.ouvert,B=jeu?'span':'div',bloc=jeu?'display:block;':'',kh=1.2*kk,centre=cy-96*kh;
 var mask='-webkit-mask-image:radial-gradient(circle at 50% 50%,#000 14%,rgba(0,0,0,0) 58%);mask-image:radial-gradient(circle at 50% 50%,#000 14%,rgba(0,0,0,0) 58%)';
 var out='<div class="av-geo-r" style="position:absolute;left:0;top:0;width:0;height:0"><div class="av-rayons" style="position:absolute;left:'+(VC-450)+'px;top:'+r2(centre-450)+'px;width:900px;height:900px;opacity:'+o.force+';background:'+RAYONS+';'+mask+'"></div></div>'+
  '<div class="av-geo-p" style="position:absolute;left:0;top:0;width:0;height:0;transform-origin:'+VC+'px '+cy+'px">'+
  '<div style="position:absolute;left:'+r2(VC-215*kh)+'px;top:'+r2(centre-190*kh)+'px;width:'+r2(430*kh)+'px;height:'+r2(380*kh)+'px;border-radius:50%;background:radial-gradient(closest-side,rgba(255,236,176,.52),rgba(255,214,120,.22) 46%,rgba(255,209,102,0))"></div></div>'+
  '<div class="av-geo-s" style="position:absolute;left:0;top:0;width:0;height:0;transform-origin:'+VC+'px '+cy+'px">'+socle(cy,ks)+
  '<div style="position:absolute;left:'+r2(VC-150*ks)+'px;top:'+r2(cy-50*ks)+'px;width:'+r2(300*ks)+'px;height:'+r2(116*ks)+'px;border-radius:50%;background:radial-gradient(closest-side,rgba(2,8,11,.80),rgba(2,8,11,.32) 62%,rgba(2,8,11,0))"></div></div>';
 var place='position:absolute;left:'+r2(g.gauche)+'px;top:'+r2(g.haut)+'px;width:'+g.wf+'px;height:'+g.hf+'px;transform-origin:0 0;transform:scale('+(Math.round(g.s*10000)/10000)+')';
 var h='<div class="av-geo-p" style="position:absolute;left:0;top:0;width:0;height:0;transform-origin:'+VC+'px '+cy+'px">';
 h+=jeu?'<button type="button" class="av-zone" aria-label="Ouvrir le cadeau" style="'+place+';display:block;margin:0;padding:0;border:0;background:none;font-family:inherit;cursor:pointer">':'<div style="'+place+'">';
 h+='<'+B+' class="av-paquet" style="'+bloc+'position:absolute;left:0;top:0;width:'+g.wf+'px;height:'+g.hf+'px;transform-origin:'+r2(g.wf/2)+'px '+g.hf+'px">';
 if(jeu||ouvert){
  var cx=g.wo/2,oy=(g.arriere+g.avant)/2,L=g.larg;
  h+='<'+B+' class="av-ouv" style="'+bloc+'position:absolute;left:'+r2(g.ox)+'px;top:'+r2(g.oy)+'px;width:'+g.wo+'px;height:'+g.ho+'px;transform-origin:'+r2(g.wo/2)+'px '+g.ho+'px;transform:scale('+R_OUVERTE+')">'+
   
   '<'+B+' class="av-faisceau" style="'+bloc+'position:absolute;left:'+r2(cx-L*.7)+'px;top:'+r2(oy-200)+'px;width:'+r2(L*1.4)+'px;height:210px;opacity:'+(jeu?0:.9)+';'+
   'background:linear-gradient(0deg,rgba(255,236,170,.66) 0%,rgba(255,226,150,.22) 55%,rgba(255,226,150,0) 100%);-webkit-clip-path:polygon(24% 100%,76% 100%,100% 0,0 0);clip-path:polygon(24% 100%,76% 100%,100% 0,0 0);'+
   '-webkit-mask-image:linear-gradient(90deg,rgba(0,0,0,0) 0%,#000 34%,#000 66%,rgba(0,0,0,0) 100%);mask-image:linear-gradient(90deg,rgba(0,0,0,0) 0%,#000 34%,#000 66%,rgba(0,0,0,0) 100%)"></'+B+'>'+
   '<'+B+' class="av-recs" style="'+bloc+'position:absolute;left:0;top:0;width:0;height:0">'+(ouvert?recompensesBoite(o.recs||[],g,false):'')+'</'+B+'>'+
   img(g.no,g.wo,g.ho,'position:absolute;left:0;top:0;z-index:4;transform-origin:50% 100%;opacity:'+(jeu?0:1),'av-boite')+
   '<'+B+' class="av-lueur" style="'+bloc+'position:absolute;left:'+r2(cx-L*.5)+'px;top:'+r2(oy-(g.avant-g.arriere)/2-22)+'px;width:'+r2(L)+'px;height:'+r2(g.avant-g.arriere+44)+'px;border-radius:50%;z-index:5;pointer-events:none;opacity:'+(jeu?0:1)+';background:radial-gradient(closest-side,rgba(255,246,214,.70),rgba(255,214,120,.26) 58%,rgba(255,214,120,0))"></'+B+'>'+
   '</'+B+'>';
  if(jeu)h+=img(g.nf,g.wf,g.hf,'position:absolute;left:0;top:0;z-index:6;transform-origin:50% 60%','av-ferme');
 }else h+=img(g.nf,g.wf,g.hf,'position:absolute;left:0;top:0');
 h+='</'+B+'>'+(jeu?'</button>':'</div>');
 if(jeu)h+='<div class="av-flash" style="position:absolute;left:'+(VC-280)+'px;top:'+r2(cy-180-280)+'px;width:560px;height:560px;border-radius:50%;opacity:0;pointer-events:none;background:radial-gradient(closest-side,rgba(255,252,238,.98),rgba(255,226,154,.55) 42%,rgba(255,226,154,0))"></div>';
 h+='</div>';
 return out+h;
}

var TRAJ=[[-170,-150,34,1,OR_PALE],[176,-168,28,1.1,OR],[-216,-30,22,.9,OR],[212,-44,24,1,OR_PALE],[-110,-214,20,.9,OR],[96,-228,24,1.1,OR_PALE],
 [-196,96,16,.8,OR_PALE],[200,104,18,.9,OR],[-24,-252,14,.8,OR_PALE],[214,-120,14,.8,OR],[-214,-116,16,.9,OR_PALE],[30,-190,18,1,OR]];
(function(){
 var css='';
 for(var i=0;i<TRAJ.length;i++){var t=TRAJ[i];css+='@keyframes av-e'+i+'{0%{opacity:0;transform:translate(0,0) scale(.2) rotate(0deg)}22%{opacity:1}100%{opacity:0;transform:translate('+t[0]+'px,'+t[1]+'px) scale('+t[3]+') rotate(90deg)}}.av-ouvert .av-e'+i+'{animation:av-e'+i+' .84s .26s cubic-bezier(.2,.7,.3,1) both}';}
 $('#avEclats').textContent=css;
})();
function eclatsDepart(cx,cy){
 var h='';
 for(var i=0;i<TRAJ.length;i++){var t=TRAJ[i];h+='<svg class="av-e'+i+'" viewBox="0 0 40 40" width="'+t[2]+'" height="'+t[2]+'" aria-hidden="true" style="position:absolute;left:'+(cx-t[2]/2)+'px;top:'+(cy-t[2]/2)+'px;opacity:0;pointer-events:none"><path d="'+ETOILE+'" fill="'+t[4]+'"></path></svg>';}
 return h;
}
function bouton(texte,haut,or,attr,extra){
 var fond=or?'linear-gradient(180deg,#FFE08A 0%,'+OR+' 52%,'+OR2+' 100%)':'linear-gradient(180deg,#6CEADF 0%,'+ACTION+' 52%,#22BDB2 100%)';
 return '<button type="button" '+(attr||'')+' style="position:absolute;left:'+(VC-178)+'px;top:'+haut+'px;width:356px;height:68px;box-sizing:border-box;margin:0;padding:0 0 3px 0;border:3px solid '+ENCRE+';border-radius:20px;background:'+fond+';box-shadow:0 6px 0 '+ENCRE+',inset 0 2px 0 rgba(255,255,255,.5);transform:translateY(0);'+TITAN+';font-size:28px;line-height:1;color:'+ENCRE+';cursor:pointer;white-space:nowrap'+(extra||'')+'">'+texte+'</button>';
}
function aide(haut,cls){
 return '<div'+cl(cls)+' style="position:absolute;left:0;right:0;top:'+haut+'px;display:flex;align-items:center;justify-content:center;gap:8px;font-size:'+PETIT+'px;line-height:28px;font-weight:500;color:'+CRAIE2+'">'+
  '<span>Pour rouvrir le calendrier, tape</span><span style="padding:0 9px;border-radius:8px;background:'+CREUX2+';border:2px solid rgba(127,232,220,.26);font-weight:600;color:'+LAGON2+'">!avent</span></div>';
}


function titres(date,titre,ouvert,jeu){
 var taille=titre.length<=20?38:32;
 var marque=(ouvert||jeu)?'<span'+cl(jeu?'av-marque':'')+' style="position:absolute;left:100%;top:2px;margin-left:12px;display:flex;align-items:center;gap:6px;color:'+LAGON2+';white-space:nowrap'+(ouvert?'':';opacity:0')+'">'+coche(22)+'<span>ouvert</span></span>':'';
 return '<div style="position:absolute;left:0;right:0;top:28px;display:flex;justify-content:center;font-size:20px;line-height:26px;font-weight:600;color:'+OR+'">'+
  '<span'+cl(jeu?'av-date':'')+' style="position:relative;display:block;transform:translateX('+(ouvert?-DECALE:0)+'px)"><span>'+date+'</span>'+marque+'</span></div>'+
  '<div style="position:absolute;left:8px;right:8px;top:56px;height:46px;display:flex;align-items:center;justify-content:center;'+TITAN+';font-size:'+taille+'px;line-height:46px;color:'+CRAIE+';text-shadow:0 4px 0 '+ENCRE+';white-space:nowrap">'+titre+'</div>';
}
function titreDuJour(c){return c.j===25?'Le grand cadeau de Noël':(c.d?'Un paquet doré pour toi':'Ton cadeau du jour');}


function lignesRecompenses(recs,haut,jeu){
 var n=Math.min(recs.length,3),tn={1:[44,0],2:[30,64],3:[26,60]}[n]||[44,0],out='';
 for(var i=0;i<n;i++){
  var r=recs[i],ou=ouDe(r);
  if(n===1)ou=ou.charAt(0).toUpperCase()+ou.slice(1)+'.';
  var ouH=r.attente?'<span style="display:inline-flex;align-items:center;gap:6px;color:'+LAGON2+'">'+horloge(19)+'<span>'+ou+'</span></span>':ou;
  out+='<div style="position:absolute;left:6px;right:6px;top:'+(haut+i*tn[1])+'px;display:flex;flex-direction:column;align-items:center;pointer-events:none">'+
   '<div'+cl(jeu?'av-apres-1':'')+' data-fit="'+tn[0]+','+(n===1?404:420)+'" style="'+TITAN+';font-size:'+tn[0]+'px;line-height:'+Math.round(tn[0]*1.16)+'px;color:'+couleurDe(r)+';text-shadow:0 '+(n===1?4:3)+'px 0 '+(r.g==='argent'?OR_FONCE:ENCRE)+';white-space:nowrap'+(jeu?';opacity:0':'')+'">'+nomDe(r)+'</div>'+
   '<div'+cl(jeu?'av-apres-2':'')+' style="font-size:'+PETIT+'px;line-height:26px;font-weight:500;color:'+CRAIE2+';white-space:nowrap'+(jeu?';opacity:0':'')+'">'+ouH+'</div></div>';
 }
 return out;
}


function cadreVitrine(contenu,or,cy,noel){
 var l=or?.58:.46,filet=noel?'inset 0 0 0 4px rgba(255,209,102,.88)':'inset 0 0 0 1.5px rgba(127,232,220,.10)';
 return '<div id="vitrine" style="position:absolute;left:'+VX+'px;top:'+VY+'px;width:'+VW+'px;height:'+VH+'px;box-sizing:border-box;border:3px solid '+ENCRE+';border-radius:'+ARCHE+'px '+ARCHE+'px 26px 26px;box-shadow:0 6px 0 '+ENCRE+';overflow:hidden;background:linear-gradient(180deg,#123540 0%,'+CREUX+' 56%,'+FOND+' 100%)">'+
  '<div style="position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(180deg,rgba(13,40,49,.92) 0%,rgba(13,40,49,.55) 13%,rgba(11,32,41,0) 27%,rgba(11,32,41,0) 60%,rgba(8,24,32,.80) 74%,'+FOND+' 86%)"></div>'+
  '<div style="position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse 76% 38% at 50% '+Math.round(100*(cy-96)/(VH-6))+'%,rgba(255,209,102,'+l+') 0%,rgba(255,209,102,'+r2(l*.34)+') 44%,rgba(255,209,102,0) 76%)"></div>'+
  contenu+
  '<div style="position:absolute;left:0;top:0;right:0;bottom:0;border-radius:'+(ARCHE-3)+'px '+(ARCHE-3)+'px 23px 23px;box-shadow:inset 0 2px 0 rgba(255,255,255,.08),'+filet+';pointer-events:none"></div>'+
  '</div>'+neigeArche(VW,ARCHE,VX,VY);
}

function vitrineDispo(E,c,erreur){
 var a=c.j,or=c.d,force=a===25?.64:(or?.56:.46);
 var sous=a===25?'Le plus gros paquet du mois t’attend.':(or?'Jour d’or : ce paquet est plus généreux.':'À ouvrir avant minuit, sinon il est perdu.');
 var phrase=erreur?
  
  '<div class="av-avant" style="position:absolute;left:16px;right:16px;top:'+(BOUTON_Y-62)+'px;height:54px;display:flex;align-items:center;justify-content:center;text-align:center;font-size:'+PETIT+'px;line-height:25px;font-weight:500;color:#FF9A8C">'+erreur+'</div>':
  '<div class="av-avant" style="position:absolute;left:8px;right:8px;top:'+(BOUTON_Y-40)+'px;text-align:center;font-size:20px;line-height:28px;font-weight:500;color:'+CRAIE2+';white-space:nowrap">'+sous+'</div>';
 var contenu=scenePaquet(c,E,CY,1,1,{jeu:true,force:force})+
  eclatsDepart(VC,CY-170)+
  titres(dateLongue(a,E.annee),titreDuJour(c),false,true)+
  phrase+
  bouton(erreur?'Réessayer':'Ouvrir le cadeau',BOUTON_Y,or,'class="av-avant av-cta av-btn"')+
  aide(726,'av-avant')+
  '<div class="av-lignes"></div>'+
  bouton(a===25?'Joyeux Noël !':'Super !',BOUTON_OUVERT_Y,false,'class="av-apres-3 av-btn av-fin"',';opacity:0;pointer-events:none');
 return cadreVitrine(contenu,or,CY,a===25);
}
function vitrine(E,erreur){
 var a=E.aujourdhui,c=(a>=1&&a<=25)?E.jours[a-1]:null,contenu;
 if(c&&c.e==='ouvert'){
  var or=c.d,recs=c.r||[],o=OUVERT[Math.max(1,Math.min(recs.length,3))];
  contenu=scenePaquet(c,E,o[0],o[1],o[2],{ouvert:true,recs:recs,force:or?.58:.48})+
   titres(dateLongue(a,E.annee),titreDuJour(c),true,false)+
   lignesRecompenses(recs,o[3],false)+
   bouton(a===25?'Joyeux Noël !':'Super !',BOUTON_OUVERT_Y,false,'class="av-btn av-fin"');
  return cadreVitrine(contenu,or,o[0],a===25);
 }
 if(c)return vitrineDispo(E,c,erreur);
 if(a<1){
  contenu=scenePaquet({j:1,e:'futur',d:false},E,CY+6,1,1,{force:.24})+
   '<div style="position:absolute;left:0;right:0;top:28px;text-align:center;font-size:20px;line-height:26px;font-weight:600;color:'+OR+'">Bientôt</div>'+
   '<div style="position:absolute;left:8px;right:8px;top:56px;height:46px;display:flex;align-items:center;justify-content:center;'+TITAN+';font-size:32px;line-height:46px;color:'+CRAIE+';text-shadow:0 4px 0 '+ENCRE+';white-space:nowrap">Début le 1er décembre</div>'+
   '<div style="position:absolute;left:8px;right:8px;top:616px;text-align:center;font-size:20px;line-height:30px;font-weight:500;color:'+CRAIE2+'">Un cadeau t’attend chaque jour,<br>du 1er au 25 décembre.</div>'+
   aide(706);
  return cadreVitrine(contenu,false,CY+6,false);
 }
 
 var n=ouverts(E),c25=E.jours[24],o25=c25.e==='ouvert';
 contenu=scenePaquet(c25,E,420,.86,.84,{ouvert:o25,recs:o25?(c25.r||[]):[],force:.44})+
  '<div style="position:absolute;left:0;right:0;top:28px;text-align:center;font-size:20px;line-height:26px;font-weight:600;color:'+OR+'">25 décembre</div>'+
  '<div style="position:absolute;left:8px;right:8px;top:56px;height:46px;display:flex;align-items:center;justify-content:center;'+TITAN+';font-size:38px;line-height:46px;color:'+CRAIE+';text-shadow:0 4px 0 '+ENCRE+';white-space:nowrap">Joyeux Noël !</div>'+
  '<div style="position:absolute;left:8px;right:8px;top:548px;text-align:center;font-size:21px;line-height:32px;font-weight:500;color:'+CRAIE2+'">Tu as ouvert <span style="'+TITAN+';font-size:25px;color:'+OR+';text-shadow:0 2px 0 '+OR_FONCE+'">'+n+' cadeau'+(n>1?'x':'')+'</span> sur 25.<br>Rendez-vous l’an prochain.</div>'+
  bouton('Fermer',644,false,'class="av-btn av-fin"');
 return cadreVitrine(contenu,false,420,false);
}

 
var guirlandeHtml=null,neigeHtml=null;
function panneau(E,erreur){
 
 var lueurs=['radial-gradient(ellipse 60% 13% at 50% 0%,rgba(255,214,130,.20) 0%,rgba(255,209,102,0) 100%)','radial-gradient(ellipse 28% 60% at 16% 56%,rgba(255,209,102,.11) 0%,rgba(255,209,102,0) 72%)'];
 if(E.jours[24]&&E.jours[24].e!=='manque')lueurs.push('radial-gradient(ellipse 24% 40% at 90% 80%,rgba(255,209,102,.15) 0%,rgba(255,209,102,0) 74%)');
 if(!guirlandeHtml){guirlandeHtml=guirlande(PW-6);neigeHtml=neige(PW-6);}
 return '<div id="panneau" class="av av-repos" style="position:absolute;left:'+PX+'px;top:'+PY+'px;width:'+PW+'px;height:'+PH+'px;box-sizing:border-box;border:3px solid '+ENCRE+';border-radius:32px;background:'+lueurs.join(',')+',linear-gradient(180deg,'+PANNEAU_HAUT+' 0%,'+PANNEAU+' 30%,'+PANNEAU_BAS+' 100%);box-shadow:0 9px 0 '+ENCRE+',0 34px 60px rgba(0,0,0,.5)">'+
  '<div style="position:absolute;left:0;top:0;right:0;bottom:0;border-radius:29px;box-shadow:inset 0 2px 0 rgba(255,255,255,.09),inset 0 0 0 1.5px rgba(127,232,220,.13);pointer-events:none"></div>'+
  guirlandeHtml+neigeHtml+
  '<div id="tete">'+entete(E)+'</div>'+
  '<div id="vitrineZone">'+vitrine(E,erreur)+'</div>'+
  grille(E)+
  '</div>';
}

 
var mesure=null;
function largeurTexte(t,taille){
 if(!mesure)mesure=document.createElement('canvas').getContext('2d');
 mesure.font=taille+"px 'Titan One'";return mesure.measureText(t).width;
}
function ajusterTextes(racine){
 var l=(racine||scene).querySelectorAll('[data-fit]');
 
 if(l.length&&document.fonts&&document.fonts.check&&!document.fonts.check("44px 'Titan One'"))document.fonts.load("44px 'Titan One'").then(function(){ajusterTextes();},function(){});
 for(var i=0;i<l.length;i++){
  var el=l[i],p=el.getAttribute('data-fit').split(','),t=+p[0],maxw=+p[1],txt=el.textContent;
  while(t>24&&largeurTexte(txt,t)>maxw)t--;
  el.style.fontSize=t+'px';
 }
}
if(document.fonts&&document.fonts.ready)document.fonts.ready.then(function(){ajusterTextes();});

 
var etat=null,phase='repos',attente=0,pret=null,enCours=false,differe=null,tourSecousse=0,filet=0;
function racine(){return $('#panneau');}
function changerPhase(p){phase=p;var r=racine();if(r){r.classList.remove('av-repos','av-secoue','av-ouvert');r.classList.add('av-'+p);}}
window.Avent={};
Avent.etat=function(e,maj){
 
 if(enCours){differe=e;return;}
 var premier=!etat;
 etat=e;
 document.body.classList.toggle('maj',!!maj&&!premier);
 scene.innerHTML=panneau(etat);
 phase='repos';attente=0;
 $('#avGeo').textContent='';
 ajusterTextes();
 
 decoder(scene.querySelectorAll('#vitrine img'));
 if(!document.body.classList.contains('ouvert')){
  document.body.classList.add('ouvert');
  setTimeout(function(){son('guirlande');},120);
 }
};
function caseEl(j){return scene.querySelector('#grille [data-j="'+j+'"]');}
function jourCourant(){var a=etat&&etat.aujourdhui;return (a>=1&&a<=25)?etat.jours[a-1]:null;}

 
function demander(){
 var c=jourCourant();
 if(!c||c.e!=='dispo'||attente||phase!=='repos')return;
 attente=c.j;pret=null;tourSecousse=0;
 son('clic');
 var cta=scene.querySelector('.av-cta');if(cta)cta.textContent='Ouverture…';
 changerPhase('secoue');son('secousse');
 appel('ouvrir',c.j);
 setTimeout(tour,700);
 
 clearTimeout(filet);
 filet=setTimeout(function(){if(attente===c.j&&!pret){attente=0;montrerErreur('Le serveur n’a pas répondu. Réessaie dans un instant.');}},10000);
}
function tour(){
 if(phase!=='secoue')return;
 if(pret){var p=pret;pret=null;eclater(p);return;}
 if(!attente)return;
 tourSecousse++;
 var r=racine();if(r)r.classList.toggle('av-b');
 son('secousse');
 setTimeout(tour,700);
}
function montrerErreur(t){
 if(enCours)return;
 attente=0;
 $('#vitrineZone').innerHTML=vitrine(etat,t);
 var c=jourCourant();
 if(c){var el=caseEl(c.j);if(el)el.outerHTML=caseHtml(c,etat,'class="" data-j="'+c.j+'"');}
 changerPhase('repos');
}

 
Avent.resultat=function(x){
 var c=jourCourant();
 if(!x||!c||x.j!==c.j||enCours)return;
 clearTimeout(filet);
 if(!x.ok){
  attente=0;
  if(x.etat)Avent.etat(x.etat,true);
  montrerErreur(x.texte||'Ce cadeau ne peut pas être ouvert.');
  return;
 }
 c.e='ouvert';c.r=x.r||[];
 var p=preparer(c);
 if(phase==='secoue'){pret=p;}       
 else{changerPhase('secoue');pret=null;setTimeout(function(){eclater(p);},30);}
};


function preparer(c){
 var r=c.r,n=Math.max(1,Math.min(r.length,3)),o=OUVERT[n];
 var recs=scene.querySelector('#vitrine .av-recs');
 if(recs)recs.innerHTML=recompensesBoite(r,geoPaquet(c,etat,CY,1),true);
 var lg=scene.querySelector('#vitrine .av-lignes');
 if(lg)lg.outerHTML=lignesRecompenses(r,o[3],true);
 var el=caseEl(c.j);
 if(el){
  var ap=el.querySelector('.av-c-apres'),fond=el.querySelector('.av-c-fond');
  if(c.j===25){if(ap)ap.innerHTML=contenuNoelOuvert(r);}
  else{
   if(ap)ap.innerHTML=contenuOuvert(r)+numero(c.j,c.d?OR:CRAIE);
   if(fond&&r.length>1)fond.style.background=niche(FOND_OUVERT[0],FOND_OUVERT[1],FOND_OUVERT[2],null,62);
  }
 }
 ajusterTextes();
 
 var dy=o[0]-CY,css='',forceO=c.d?.58:.48;
 if(n>1){
  var dyR=(o[0]-96*1.2*o[1])-(CY-96*1.2);
  css+='@keyframes av-geo-p{to{transform:translateY('+dy+'px) scale('+o[1]+')}}@keyframes av-geo-s{to{transform:translateY('+dy+'px) scale('+o[2]+')}}@keyframes av-geo-r{to{transform:translateY('+r2(dyR)+'px)}}'+
   '.av-ouvert .av-geo-p{animation:av-geo-p .55s .05s cubic-bezier(.2,.8,.3,1) both}.av-ouvert .av-geo-s{animation:av-geo-s .55s .05s cubic-bezier(.2,.8,.3,1) both}.av-ouvert .av-geo-r{animation:av-geo-r .55s .05s cubic-bezier(.2,.8,.3,1) both}';
 }
 css+='@keyframes av-rayons{0%{opacity:.15}40%{opacity:.9}100%{opacity:'+forceO+'}}.av-ouvert .av-rayons{animation:av-rayons .85s ease-out both}'+
  '@keyframes av-faisceau{to{opacity:.9}}.av-ouvert .av-faisceau{animation:av-faisceau .4s ease-out both}';
 $('#avGeo').textContent=css;
 return {c:c,decode:decoder(scene.querySelectorAll('#vitrine img,.av-c-apres img'))};
}
function decoder(imgs){
 var att=[];
 for(var i=0;i<imgs.length;i++)if(imgs[i].decode)att.push(imgs[i].decode().catch(function(){}));
 return Promise.all(att);
}
function eclater(p){
 if(enCours)return;
 enCours=true;
 var c=p.c,fige=document.body.classList.contains('fige');
 var fin=function(){
  
  enCours=false;attente=0;
  if(differe){var d=differe;differe=null;Avent.etat(d,true);}
 };
 
 var parti=false,go=function(){
  if(parti)return;parti=true;
  if(c.d&&!fige)confettis(c.j===25?90:36);
  changerPhase('ouvert');
  son('porte');
  setTimeout(function(){son(c.j===25?'noel':(c.d?'or':'cadeau'));},200);
  setTimeout(function(){son('pose');var t=$('#pastilles');if(t)t.innerHTML=pastilles(etat);},700);
  setTimeout(fin,fige?50:2600);
 };
 p.decode.then(go,go);setTimeout(go,500);
}

function confettis(n){
 var C=[OR,'#FFE29A',CRAIE,OR,'#FFF1C2'],T=[[9,15],[12,19],[14,22]],h='';
 for(var i=0;i<n;i++){
  var x=12+Math.random()*(PW-30),y=-40-Math.random()*160,dur=(1.35+Math.random()*.5).toFixed(2),ret=(Math.random()*.35).toFixed(2),st;
  if(i%4===0){var d=9+(i%3)*2;st='width:'+d+'px;height:'+d+'px;border-radius:50%';}
  else{var t=T[i%3];st='width:'+t[0]+'px;height:'+t[1]+'px;border-radius:3px';}
  h+='<span style="display:block;position:absolute;left:'+x.toFixed(0)+'px;top:'+y.toFixed(0)+'px;'+st+';background:'+C[i%5]+';border:1.5px solid '+ENCRE+';box-sizing:border-box;opacity:0;animation:av-conf'+(i%4)+' '+dur+'s '+ret+'s cubic-bezier(.25,.4,.5,1) both"></span>';
 }
 var z=document.createElement('div');
 z.setAttribute('style','position:absolute;left:0;top:0;width:'+(PW-6)+'px;height:'+(PH-6)+'px;border-radius:29px;overflow:hidden;pointer-events:none;z-index:20');
 z.innerHTML=h;
 var r=racine();if(r)r.appendChild(z);
 setTimeout(function(){if(z.parentNode)z.parentNode.removeChild(z);},2800);
}

 
scene.addEventListener('click',function(e){
 var t=e.target;if(!t.closest)return;
 if(t.closest('#fermer')){son('clic');fermer();return;}
 if(t.closest('.av-cta')||t.closest('.av-zone')||t.closest('.av-case')){demander();return;}
 if(t.closest('.av-fin')){if(phase==='secoue')return;son('clic');fermer();}
});
scene.addEventListener('mouseover',function(e){
 var t=e.target;if(!t.closest||phase!=='repos')return;
 var b=t.closest('.av-cta,.av-zone,.av-case,.av-fin,#fermer');
 if(b&&!b.contains(e.relatedTarget))son('survol');
});

function fermer(){
 if(document.body.classList.contains('ferme'))return;
 document.body.classList.remove('ouvert');document.body.classList.add('ferme');appel('debutFermeture');
 setTimeout(function(){appel('fermer');},230);
}
Avent.echap=fermer;
Avent.fermerTout=fermer;
addEventListener('keydown',function(e){if(e.key==='Escape'){e.preventDefault();fermer();}});

})();
</script>
</body></html>
]==]

