-- oink.industries
-- lua source: addons/kvn_avent/lua/kvn_avent/cl_web_001.lua

KvnAvent = KvnAvent or {}
KvnAvent.Web = KvnAvent.Web or {}
KvnAvent.Web[1] = [==[<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8">
<style>

@font-face{font-family:'Fredoka';font-style:normal;font-weight:400 700;font-display:block;src:url("data:font/woff2;base64,@@KVN_POLICE_fredoka_02792492e8@@") format('woff2')}@font-face{font-family:'Titan One';font-style:normal;font-weight:400;font-display:block;src:url("data:font/woff2;base64,@@KVN_POLICE_titan_one_df14cf8959@@") format('woff2')}
html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;background:transparent;-webkit-user-select:none;user-select:none;cursor:default}
button{outline:0}
button::-moz-focus-inner{border:0}
#voile{position:fixed;left:0;top:0;width:100%;height:100%;background:radial-gradient(ellipse 66% 70% at 50% 50%,rgba(8,26,32,.20) 0%,rgba(6,18,23,.60) 100%);opacity:0;transition:opacity .3s ease-out}
body.ouvert #voile{opacity:1}
body.ferme #voile{opacity:0;transition-duration:.22s}
#cadre{position:absolute;left:0;top:0}
#scene{position:relative;width:1920px;height:1080px;font-family:'Fredoka',sans-serif;color:#F4F7F3;-webkit-font-smoothing:antialiased}


@keyframes av-entree{from{opacity:0;transform:translateY(14px)}}
@keyframes av-sortie{to{opacity:0;transform:translateY(10px)}}
body.ouvert #panneau{animation:av-entree .22s cubic-bezier(.2,.85,.25,1) backwards}
body.ferme #panneau{animation:av-sortie .22s ease-in forwards}

@keyframes av-case-in{from{opacity:0;transform:translateY(10px)}}
body.ouvert .av-in{animation:av-case-in .3s cubic-bezier(.2,.8,.3,1) backwards}

@keyframes av-allume{from{opacity:0}to{opacity:1}}
.av-amp{opacity:0}
body.ouvert .av-amp{animation:av-allume .2s ease-out both}
body.maj #panneau,body.maj .av-in{animation:none}
body.maj .av-amp,body.ferme .av-amp{animation:none;opacity:1}


#fermer:hover{background:#F2725F!important}
#fermer:active{transform:translateY(3px);box-shadow:0 1px 0 #07111B!important}
.av-btn:hover{transform:translateY(-2px)!important;box-shadow:0 8px 0 #07111B,inset 0 2px 0 rgba(255,255,255,.5)!important}
.av-btn:active{transform:translateY(4px)!important;box-shadow:0 2px 0 #07111B,inset 0 2px 0 rgba(255,255,255,.5)!important}
.av-btn,.av-case,.av-case-paquet,.av-paquet{transition:transform .18s cubic-bezier(.2,.8,.3,1)}

.av-repos .av-case:hover{transform:translateY(-7px)!important;box-shadow:0 11px 0 #07111B,inset 0 0 0 4px #FFD166!important}
.av-repos .av-case.av-noel:hover{box-shadow:0 13px 0 #07111B,inset 0 0 0 5px #FFD166!important}
.av-repos .av-case:hover .av-case-paquet{transform:translateY(-4px) rotate(-4deg) scale(1.06)}
.av-repos .av-zone:hover .av-paquet{transform:translateY(-8px) scale(1.02,1.02)!important}
.av-secoue .av-zone,.av-ouvert .av-zone,.av-secoue .av-case,.av-ouvert .av-case{cursor:default!important}


.av-secoue .av-cta{transform:translateY(4px)!important;box-shadow:0 2px 0 #07111B,inset 0 2px 0 rgba(255,255,255,.5)!important;cursor:progress!important}
@keyframes av-secoue{0%{transform:rotate(0deg) scale(1,1)}10%{transform:rotate(0deg) scale(1.04,.95)}24%{transform:rotate(-5deg) scale(1,1)}38%{transform:rotate(5deg) scale(1,1)}52%{transform:rotate(-7deg) scale(1,1)}66%{transform:rotate(7deg) scale(1,1)}80%{transform:rotate(-8deg) scale(1.01,1)}92%{transform:rotate(4deg) scale(1.02,1.02)}100%{transform:rotate(0deg) scale(1.03,1.03)}}
@keyframes av-secoueB{0%{transform:rotate(0deg) scale(1,1)}10%{transform:rotate(0deg) scale(1.04,.95)}24%{transform:rotate(-5deg) scale(1,1)}38%{transform:rotate(5deg) scale(1,1)}52%{transform:rotate(-7deg) scale(1,1)}66%{transform:rotate(7deg) scale(1,1)}80%{transform:rotate(-8deg) scale(1.01,1)}92%{transform:rotate(4deg) scale(1.02,1.02)}100%{transform:rotate(0deg) scale(1.03,1.03)}}
.av-secoue .av-paquet{animation:av-secoue .7s cubic-bezier(.36,.07,.19,.97) both}
.av-secoue.av-b .av-paquet{animation-name:av-secoueB}
@keyframes av-voir{to{opacity:1}}


@keyframes av-eclate{0%{opacity:1;transform:scale(1)}45%{opacity:1;transform:scale(1.08)}100%{opacity:0;transform:scale(1.18)}}
.av-ouvert .av-ferme{animation:av-eclate .38s cubic-bezier(.3,.6,.4,1) both}
@keyframes av-pose{from{opacity:0;transform:scale(.9)}to{opacity:1;transform:scale(1)}}
.av-ouvert .av-boite{animation:av-pose .42s .1s cubic-bezier(.2,.8,.3,1) both}
@keyframes av-flash{0%{opacity:0;transform:scale(.35)}22%{opacity:.96;transform:scale(.9)}100%{opacity:0;transform:scale(1.3)}}
.av-ouvert .av-flash{animation:av-flash .55s ease-out both}
.av-ouvert .av-lueur{animation:av-voir .4s .12s ease-out both}


@keyframes av-monte{0%{opacity:0;transform:translateY(84px) scale(.42)}18%{opacity:1}70%{opacity:1;transform:translateY(-14px) scale(1.06)}100%{opacity:1;transform:translateY(0) scale(1)}}
.av-ouvert .av-rec{animation:av-monte .64s .2s cubic-bezier(.2,.8,.3,1) both}


@keyframes av-sort{to{opacity:0;transform:translateY(8px)}}
.av-ouvert .av-avant{animation:av-sort .2s ease-in both;pointer-events:none!important}
@keyframes av-entre{from{opacity:0;transform:translateY(12px)}to{opacity:1;transform:translateY(0)}}
.av-ouvert .av-apres-1{animation:av-entre .36s .56s ease-out both}
.av-ouvert .av-apres-2{animation:av-entre .36s .65s ease-out both}
.av-ouvert .av-apres-3{animation:av-entre .36s .74s ease-out both;pointer-events:auto!important}
@keyframes av-glisse{to{transform:translateX(-51px)}}
.av-ouvert .av-date{animation:av-glisse .36s .56s ease-out both}
.av-ouvert .av-marque{animation:av-voir .36s .56s ease-out both}


.av-ouvert .av-case{transform:translateY(0)!important;box-shadow:0 4px 0 #07111B,inset 0 0 0 4px #FFD166!important;transition:transform .2s ease-out .5s,box-shadow 0s linear .6s}
.av-ouvert .av-case.av-noel{box-shadow:0 6px 0 #07111B,inset 0 0 0 5px #FFD166!important}
@keyframes av-c-part{to{opacity:0;transform:scale(.6)}}
.av-ouvert .av-c-avant{animation:av-c-part .24s .56s ease-in both}
.av-ouvert .av-c-fond{animation:av-voir .3s .6s ease-out both}
@keyframes av-c-pose{0%{opacity:0;transform:translateY(-16px) scale(.7)}60%{opacity:1;transform:translateY(3px) scale(1.04)}100%{opacity:1;transform:translateY(0) scale(1)}}
.av-ouvert .av-c-apres{animation:av-c-pose .4s .7s cubic-bezier(.2,.8,.3,1) both}


@keyframes av-conf0{0%{opacity:1;transform:translate(0,0) rotate(0deg)}82%{opacity:1}100%{opacity:0;transform:translate(46px,980px) rotate(420deg)}}
@keyframes av-conf1{0%{opacity:1;transform:translate(0,0) rotate(0deg)}82%{opacity:1}100%{opacity:0;transform:translate(-58px,1010px) rotate(-560deg)}}
@keyframes av-conf2{0%{opacity:1;transform:translate(0,0) rotate(0deg)}82%{opacity:1}100%{opacity:0;transform:translate(24px,950px) rotate(680deg)}}
@keyframes av-conf3{0%{opacity:1;transform:translate(0,0) rotate(0deg)}82%{opacity:1}100%{opacity:0;transform:translate(-30px,1040px) rotate(-360deg)}}

body.fige *,body.fige *::before,body.fige *::after{animation-duration:.001s!important;animation-delay:0s!important;transition:none!important}
</style><style id="avEclats"></style><style id="avGeo"></style></head>
<body>
<div id="voile"></div>
<div id="cadre"><div id="scene"></div></div>
<script>
window.IMG={logo:'@@KVN_IMAGE_logo@@',argent:'@@AVENT_IMG_argent@@',argent_gros:'@@AVENT_IMG_argent_gros@@',kristaux:'@@AVENT_IMG_kristaux@@',kristaux_gros:'@@AVENT_IMG_kristaux_gros@@',cle_kill_confirmed:'@@AVENT_IMG_cle_kill_confirmed@@',cle_printstream:'@@AVENT_IMG_cle_printstream@@',cle_wild_lotus:'@@AVENT_IMG_cle_wild_lotus@@',cle_neo_noir:'@@AVENT_IMG_cle_neo_noir@@',cle_bloodsport:'@@AVENT_IMG_cle_bloodsport@@',arme_deagle:'@@AVENT_IMG_arme_deagle@@',arme_mp7:'@@AVENT_IMG_arme_mp7@@',arme_ak47:'@@AVENT_IMG_arme_ak47@@',arme_m4a1:'@@AVENT_IMG_arme_m4a1@@',arme_awp:'@@AVENT_IMG_arme_awp@@',paquet_f1:'@@AVENT_IMG_paquet_f1@@',paquet_o1:'@@AVENT_IMG_paquet_o1@@',paquet_f2:'@@AVENT_IMG_paquet_f2@@',paquet_o2:'@@AVENT_IMG_paquet_o2@@',paquet_f3:'@@AVENT_IMG_paquet_f3@@',paquet_o3:'@@AVENT_IMG_paquet_o3@@',paquet_f4:'@@AVENT_IMG_paquet_f4@@',paquet_o4:'@@AVENT_IMG_paquet_o4@@',paquet_f5:'@@AVENT_IMG_paquet_f5@@',paquet_o5:'@@AVENT_IMG_paquet_o5@@',paquet_f6:'@@AVENT_IMG_paquet_f6@@',paquet_o6:'@@AVENT_IMG_paquet_o6@@',paquet_f7:'@@AVENT_IMG_paquet_f7@@',paquet_o7:'@@AVENT_IMG_paquet_o7@@',paquet_f8:'@@AVENT_IMG_paquet_f8@@',paquet_o8:'@@AVENT_IMG_paquet_o8@@',dore_f1:'@@AVENT_IMG_dore_f1@@',dore_o1:'@@AVENT_IMG_dore_o1@@',dore_f2:'@@AVENT_IMG_dore_f2@@',dore_o2:'@@AVENT_IMG_dore_o2@@',dore_f3:'@@AVENT_IMG_dore_f3@@',dore_o3:'@@AVENT_IMG_dore_o3@@',dore_f5:'@@AVENT_IMG_dore_f5@@',dore_o5:'@@AVENT_IMG_dore_o5@@',dore_f7:'@@AVENT_IMG_dore_f7@@',dore_o7:'@@AVENT_IMG_dore_o7@@',noel_f:'@@AVENT_IMG_noel_f@@',noel_o:'@@AVENT_IMG_noel_o@@'};
window.DIM={argent:[240,206],argent_gros:[240,237],kristaux:[162,240],kristaux_gros:[224,240],cle_kill_confirmed:[240,173],cle_printstream:[240,183],cle_wild_lotus:[240,174],cle_neo_noir:[240,176],cle_bloodsport:[240,238],arme_deagle:[240,156],arme_mp7:[240,161],arme_ak47:[240,111],arme_m4a1:[240,100],arme_awp:[240,82],paquet_f1:[268,301],paquet_o1:[249,280],paquet_f2:[233,315],paquet_o2:[221,300],paquet_f3:[330,231],paquet_o3:[318,250],paquet_f4:[238,260],paquet_o4:[229,281],paquet_f5:[261,285],paquet_o5:[247,275],paquet_f6:[208,216],paquet_o6:[208,215],paquet_f7:[192,323],paquet_o7:[181,318],paquet_f8:[304,211],paquet_o8:[292,223],dore_f1:[265,288],dore_o1:[248,266],dore_f2:[241,315],dore_o2:[222,278],dore_f3:[335,230],dore_o3:[318,214],dore_f5:[239,261],dore_o5:[239,232],dore_f7:[308,324],dore_o7:[283,301],noel_f:[295,320],noel_o:[281,290]};
(function(){
'use strict';
var $=function(s,r){return (r||document).querySelector(s);};
var cadre=$('#cadre'),scene=$('#scene');
var K=window.kaven||{};
function appel(nom){var f=K[nom];if(typeof f==='function'){try{f.apply(null,Array.prototype.slice.call(arguments,1));}catch(e){}}}
function son(n){appel('son',n);}

 
function redim(){
 var s=Math.min(innerWidth/1920,innerHeight/1080);
 cadre.style.left=Math.round((innerWidth-1920*s)/2)+'px';cadre.style.top=Math.round((innerHeight-1080*s)/2)+'px';
 scene.style.zoom=s;
}
addEventListener('resize',redim);redim();

 
var ENCRE='#07111B',PANNEAU_HAUT='#1A4854',PANNEAU='#143843',PANNEAU_BAS='#0F2A33',CREUX='#0B2029',CREUX2='#0E2731',FOND='#081820';
var LAGON2='#7FE8DC',ACTION='#2FD3C7',OR='#FFD166',OR2='#F4B63F',OR_PALE='#FFF1C2',OR_FONCE='#5A3A08',CRAIE='#F4F7F3';
var CRAIE2='rgba(244,247,243,.82)',CRAIE3='rgba(244,247,243,.62)',CORAIL='#E8604F',NEIGE_OMBRE='#C9DCE6';
var TITAN="font-family:'Titan One',sans-serif;font-weight:400";

var PX=120,PY=70,PW=1680,PH=940,TETE_Y=46,TETE_H=68,VX=30,VY=130,VW=452,VH=772,GX=508,GY=130,CW=152,CH=184,GAP=12;
var NW=2*CW+GAP,NH=2*CH+GAP,VC=(VW-6)/2,ARCHE=120,PETIT=19,CY=458,BOUTON_Y=636,BOUTON_OUVERT_Y=686,DECALE=51;

function r1(x){return Math.round(x*10)/10;}
function r2(x){return Math.round(x*100)/100;}
function dims(nom){return (window.DIM&&DIM[nom])||[100,100];}
function src(nom){return (window.IMG&&IMG[nom])||'';}
function img(nom,w,h,style,cl){return '<img'+(cl?' class="'+cl+'"':'')+' src="'+src(nom)+'" alt="" style="width:'+r2(w)+'px;height:'+r2(h)+'px;'+(style||'')+'">';} 
function ajuste(nom,maxw,maxh){var d=dims(nom),k=Math.min(maxw/d[0],maxh/d[1]);return [r1(d[0]*k),r1(d[1]*k)];}
function cl(c){return c?' class="'+c+'"':'';}

 
var CAISSES={kill_confirmed:'COUP D\'ESSAI',printstream:'SANG-FROID',wild_lotus:'KALASH',neo_noir:'BÊTE NOIRE',gold_arabesque:'GOLD ARABESQUE',gungnir:'GUNGNIR',bloodsport:'BLOODSPORT'};
var ARMES={deagle:'Desert Eagle',mp7:'MP7',ak47:'AK-47',m4a1:'M4A1-S',awp:'AWP'};
var SEMAINE=['dimanche','lundi','mardi','mercredi','jeudi','vendredi','samedi'];
var OR_JOURS={5:1,10:1,15:1,20:1,24:1,25:1};
function argent(n){return String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g,' ')+' $';}
function imageDe(r){
 if(r.g==='argent')return r.v>=500000?'argent_gros':'argent';
 if(r.g==='kristaux')return r.v>=300?'kristaux_gros':'kristaux';
 if(r.g==='cle')return 'cle_'+r.c;
 if(r.g==='arme')return 'arme_'+r.c;
 return '';
}
function nomDe(r){
 if(r.g==='argent')return argent(r.v);
 if(r.g==='kristaux')return r.v+' Kristaux';
 if(r.g==='cle'){var n=r.n||1;return (n>1?n+' clés ':'Clé ')+(CAISSES[r.c]||r.c);}
 if(r.g==='arme')return ARMES[r.c]||r.c;
 return '';
}
function ouDe(r){
 var a=!!r.attente;
 if(r.g==='argent')return a?'versé dans ta poche dans quelques minutes':'dans ta poche';
 if(r.g==='kristaux')return a?'en route vers ton porte-monnaie':'dans ton porte-monnaie';
 if(r.g==='cle')return a?'livrée avec tes clés dans quelques minutes':'avec tes clés de caisse (F9)';
 if(r.g==='arme')return a?'t’attend : fais de la place dans ton sac':(r.main?'dans tes mains':'dans ton sac');
 return '';
}
function couleurDe(r){return r.g==='argent'?OR:(r.g==='kristaux'?LAGON2:CRAIE);}
function dateLongue(j,annee){var d=new Date(annee,11,j);var s=SEMAINE[d.getDay()]+' '+(j===1?'1er':j)+' décembre';return s.charAt(0).toUpperCase()+s.slice(1);}

 
function rayons(n,fort,doux,demi){
 var c='255,209,102',pas=360/n,b=[];
 for(var k=0;k<n;k++){var a=k*pas,al=k%2===0?fort:doux;b.push('rgba('+c+',0) '+a+'deg, rgba('+c+','+al+') '+(a+demi)+'deg, rgba('+c+',0) '+(a+2*demi)+'deg');}
 b.push('rgba('+c+',0) 360deg');
 return 'conic-gradient(from -7deg at 50% 50%, '+b.join(', ')+')';
}
var RAYONS=rayons(12,.62,.5,8);
var ETOILE='M20 2 L23.2 16.8 L38 20 L23.2 23.2 L20 38 L16.8 23.2 L2 20 L16.8 16.8 Z';
function coche(t){
 return '<span style="width:'+t+'px;height:'+t+'px;box-sizing:border-box;border-radius:50%;background:'+ACTION+';border:2.5px solid '+ENCRE+';display:flex;align-items:center;justify-content:center;flex:none">'+
  '<svg viewBox="0 0 12 12" width="'+Math.round(t*.5)+'" height="'+Math.round(t*.5)+'" aria-hidden="true"><path d="M2.3 6.4 L4.9 8.9 L9.8 3.5" fill="none" stroke="'+ENCRE+'" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"></path></svg></span>';
}
function cleIcone(t){
 return '<svg viewBox="0 0 24 24" width="'+t+'" height="'+t+'" aria-hidden="true" style="flex:none"><circle cx="7.5" cy="12" r="4.6" fill="none" stroke="'+OR+'" stroke-width="3.2"></circle>'+
  '<path d="M12.2 12 H21.5 M17 12 V16.4 M21 12 V15.2" fill="none" stroke="'+OR+'" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"></path></svg>';
}
function kristalIcone(t){
 return '<svg viewBox="0 0 20 24" width="'+Math.round(t*20/24)+'" height="'+t+'" aria-hidden="true" style="flex:none">'+
  '<path d="M10 1.2 L18 7 V17 L10 22.8 L2 17 V7 Z" fill="#74ECE1" stroke="'+ENCRE+'" stroke-width="2" stroke-linejoin="round"></path>'+
  '<path d="M10 1.2 L2 7 L10 9.2 Z" fill="#B6F7EF"></path><path d="M10 9.2 L18 7 V17 L10 22.8 Z" fill="#22B3A8"></path>'+
  '<path d="M10 1.2 L18 7 V17 L10 22.8 L2 17 V7 Z" fill="none" stroke="'+ENCRE+'" stroke-width="2" stroke-linejoin="round"></path></svg>';
}
function etoileNoel(t){
 var p=[];for(var i=0;i<10;i++){var r=i%2===0?10.4:4.6,a=-Math.PI/2+i*Math.PI/5;p.push((12+r*Math.cos(a)).toFixed(1)+','+(12.6+r*Math.sin(a)).toFixed(1));}
 return '<svg viewBox="0 0 24 24" width="'+t+'" height="'+t+'" aria-hidden="true" style="flex:none"><polygon points="'+p.join(' ')+'" fill="'+OR+'" stroke="'+ENCRE+'" stroke-width="2.2" stroke-linejoin="round"></polygon></svg>';
}
function horloge(t){
 return '<svg viewBox="0 0 24 24" width="'+t+'" height="'+t+'" aria-hidden="true" style="flex:none"><circle cx="12" cy="12" r="8.6" fill="none" stroke="'+LAGON2+'" stroke-width="2.8"></circle>'+
  '<path d="M12 7.4 V12 L15.2 14" fill="none" stroke="'+LAGON2+'" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"></path></svg>';
}
function croix(t){return '<svg viewBox="0 0 22 22" width="'+t+'" height="'+t+'" aria-hidden="true"><path d="M4.5 4.5 L17.5 17.5 M17.5 4.5 L4.5 17.5" fill="none" stroke="'+ENCRE+'" stroke-width="3.6" stroke-linecap="round"></path></svg>';}

 
function spline(p){
 var d='';
 for(var i=0;i<p.length-1;i++){
  var p0=i>0?p[i-1]:p[i],p1=p[i],p2=p[i+1],p3=i+2<p.length?p[i+2]:p2;
  d+=' C '+(p1[0]+(p2[0]-p0[0])/6).toFixed(1)+' '+(p1[1]+(p2[1]-p0[1])/6).toFixed(1)+', '+(p2[0]-(p3[0]-p1[0])/6).toFixed(1)+' '+(p2[1]-(p3[1]-p1[1])/6).toFixed(1)+', '+p2[0].toFixed(1)+' '+p2[1].toFixed(1);
 }
 return d;
}
function M(p){return 'M '+p[0].toFixed(1)+' '+p[1].toFixed(1);}
var NUMERO=0;
 
function neigeSvg(ident,larg,haut,d,reflets,style){
 var b='';for(var i=0;i<reflets.length;i++){var r=reflets[i];b+='<ellipse cx="'+r[0].toFixed(1)+'" cy="'+r[1].toFixed(1)+'" rx="'+r[2].toFixed(1)+'" ry="'+r[3].toFixed(1)+'" fill="#FFFFFF"></ellipse>';}
 NUMERO++;ident=ident+'-'+NUMERO;
 return '<svg viewBox="0 0 '+larg+' '+haut+'" width="'+larg+'" height="'+haut+'" aria-hidden="true" style="'+style+'">'+
  '<defs><clipPath id="'+ident+'"><path d="'+d+'"></path></clipPath></defs><path d="'+d+'" fill="'+NEIGE_OMBRE+'"></path>'+
  '<g clip-path="url(#'+ident+')"><path d="'+d+'" fill="#EAF4F8" transform="translate(0 -7)"></path>'+b+'</g>'+
  '<path d="'+d+'" fill="none" stroke="'+ENCRE+'" stroke-width="3" stroke-linejoin="round"></path></svg>';
}

function neige(W){
 var y0=44,g=40,dr=W-40,dos=[[1,20],[1.5,30],[.9,16],[1.3,26],[1.1,18],[1.6,32],[1,19],[1.2,25],[.9,15],[1.5,29],[1.1,20],[1.3,27],[1,17]];
 var total=0,i;for(i=0;i<dos.length;i++)total+=dos[i][0];
 var unite=(dr-g-36)/total,dessus=[[g,y0+6],[g+5,y0-6]],reflets=[],x=g+18;
 for(i=0;i<dos.length;i++){
  var w=dos[i][0]*unite,h=dos[i][1];
  dessus.push([x+w*.16,y0-7-h*.78],[x+w*.5,y0-7-h],[x+w*.84,y0-7-h*.78]);
  reflets.push([x+w*.40,y0-7-h*.50,w*.26,Math.max(4,h*.22)]);
  if(i<dos.length-1)dessus.push([x+w,y0-7-Math.min(h,dos[i+1][1])*.40]);
  x+=w;
 }
 dessus.push([dr-5,y0-6],[dr,y0+6]);
 var d=M(dessus[0])+spline(dessus),yb=y0+9,pas=(dr-g)/22,gouttes={4:11,9:15,13:9,18:13};
 for(i=0;i<22;i++){var xa=dr-i*pas,xb=dr-(i+1)*pas,cr=gouttes[i]||4.5;d+=' C '+(xa-pas*.25).toFixed(1)+' '+(yb+cr*1.25).toFixed(1)+', '+(xb+pas*.25).toFixed(1)+' '+(yb+cr*1.25).toFixed(1)+', '+xb.toFixed(1)+' '+yb.toFixed(1);}
 d+=' Z';
 return neigeSvg('kvn-neige',W,y0+40,d,reflets,'position:absolute;left:0;top:'+(-y0-3)+'px;pointer-events:none;');
}

function neigeArche(L,R,x0,y0){
 function bord(x){if(x<R)return R-Math.sqrt(Math.max(0,R*R-(R-x)*(R-x)));if(x>L-R)return R-Math.sqrt(Math.max(0,R*R-(x-(L-R))*(x-(L-R))));return 0;}
 var Mg=16,xa=L*.075,xb=L*.925,bosses=[3,6,5,8,6,9,7,10,7,9,6,8,5,6,3],n=bosses.length,dessus=[[xa,bord(xa)+Mg+3]],reflets=[],i,x;
 for(i=0;i<n;i++){x=xa+(xb-xa)*(i+.5)/n;dessus.push([x,bord(x)+Mg-bosses[i]]);if(i>=2&&i<=n-3&&i%2===1)reflets.push([x-2,bord(x)+Mg-bosses[i]*.3,(xb-xa)/n*.30,2.6]);}
 dessus.push([xb,bord(xb)+Mg+3]);
 var d=M(dessus[0])+spline(dessus),m=13;
 for(i=0;i<m;i++){var x1=xb-(xb-xa)*(i+1)/m,xm=xb-(xb-xa)*(i+.5)/m,cr=(i===3||i===8)?9:6.5;d+=' Q '+xm.toFixed(1)+' '+(bord(xm)+Mg+cr+2).toFixed(1)+', '+x1.toFixed(1)+' '+(bord(x1)+Mg+(i===m-1?3:4.5)).toFixed(1);}
 d+=' Z';
 return neigeSvg('kvn-neige-arche',L,Mg+R,d,reflets,'position:absolute;left:'+x0+'px;top:'+(y0-Mg)+'px;z-index:3;pointer-events:none;');
}

 
function guirlande(W){
 var g=30,dr=W-30,A=(dr-g)/8,haut=5,creux=11,fil='',amp=[],a,i;
 for(a=0;a<8;a++){
  var x0=g+a*A,pts=[];
  for(i=0;i<13;i++){var t=i/12;pts.push((x0+t*A).toFixed(1)+' '+(haut+creux*(1-Math.pow(2*t-1,2))).toFixed(1));}
  fil+='M'+pts.join(' L')+' ';
  for(var b=0;b<3;b++){var tt=(b+.5)/3;amp.push([x0+tt*A,haut+creux*(1-Math.pow(2*tt-1,2))]);}
 }
 var out=['<svg viewBox="0 0 '+W+' 30" width="'+W+'" height="30" aria-hidden="true" style="position:absolute;left:0;top:0;pointer-events:none"><path d="'+fil.replace(/\s+$/,'')+'" fill="none" stroke="'+ENCRE+'" stroke-width="3" stroke-linecap="round"></path></svg>'];
 var BULBE='M8 6.2 C13.4 8.6 14.6 14.6 13.2 19 C12.1 22.4 10.3 24.6 8 24.6 C5.7 24.6 3.9 22.4 2.8 19 C1.4 14.6 2.6 8.6 8 6.2 Z';
 for(i=0;i<amp.length;i++){
  var x=amp[i][0],y=amp[i][1],o=i%2===0,coul=o?OR:'#FFF3D6',rgb=o?'255,209,102':'255,240,205',ret='animation-delay:'+(120+17*i)+'ms';
  out.push('<span class="av-amp" aria-hidden="true" style="display:block;position:absolute;left:'+r1(x-30)+'px;top:'+r1(y-12)+'px;width:60px;height:60px;border-radius:50%;pointer-events:none;background:radial-gradient(closest-side,rgba('+rgb+',.46),rgba('+rgb+',.14) 52%,rgba('+rgb+',0));'+ret+'"></span>'+
   '<svg viewBox="0 0 16 26" width="16" height="26" aria-hidden="true" style="position:absolute;left:'+r1(x-8)+'px;top:'+r1(y-2)+'px;pointer-events:none">'+
   '<rect x="4.5" y="0.5" width="7" height="6.5" rx="1.6" fill="'+ENCRE+'"></rect>'+
   '<path d="'+BULBE+'" fill="#2D5560" stroke="'+ENCRE+'" stroke-width="2.2" stroke-linejoin="round"></path>'+
   '<g class="av-amp" style="'+ret+'"><path d="'+BULBE+'" fill="'+coul+'" stroke="'+ENCRE+'" stroke-width="2.2" stroke-linejoin="round"></path>'+
   '<ellipse cx="6" cy="13.2" rx="1.7" ry="3.2" fill="#FFFFFF" opacity=".85"></ellipse></g></svg>');
 }
 return out.join('');
}

 
var PASTILLE='display:flex;align-items:center;gap:10px;height:50px;box-sizing:border-box;border:3px solid '+ENCRE+';border-radius:15px;background:'+CREUX+';box-shadow:0 4px 0 '+ENCRE+';flex:none';
function pastille(icone,quoi,quand,gauche){
 return '<div style="'+PASTILLE+';padding:0 16px 0 '+gauche+'px">'+icone+
  '<span style="font-size:'+PETIT+'px;line-height:24px;font-weight:600;color:'+CRAIE2+';white-space:nowrap">'+quoi+'</span>'+
  '<span style="'+TITAN+';font-size:21px;line-height:24px;color:'+OR+';white-space:nowrap;text-shadow:0 2px 0 '+OR_FONCE+'">'+quand+'</span></div>';
}
function petitPaquet(nom){var t=ajuste(nom,40,36);return img(nom,t[0],t[1],'flex:none');}

function pastilleOr(E){
 var a=E.aujourdhui,cible=null;
 if(a<1||a>25)return '';
 for(var i=0;i<E.jours.length;i++){var c=E.jours[i];if(c.d&&c.j>=a&&(c.e==='futur'||c.e==='dispo')){cible=c;break;}}
 if(!cible)return '';
 var n=cible.j-a,quoi=cible.j===25?'Le grand paquet de Noël':(n===0?'Paquet doré':'Prochain paquet doré');
 var quand=n===0?'aujourd’hui':(n===1?'demain':'dans '+n+' jours');
 return pastille(petitPaquet(visuel(cible,false,E)),quoi,quand,10);     
}

function joursAvantNoel(E){
 var a=E.aujourdhui;
 if(a>=1)return 25-a;
 var h=window.AVENT_AUJOURDHUI||new Date(),n=Math.round((new Date(E.annee,11,25)-new Date(h.getFullYear(),h.getMonth(),h.getDate()))/864e5);
 return (n>=1&&n<=60)?n:25;
}
function pastilleNoel(E){
 if(E.aujourdhui>24)return '';
 var n=joursAvantNoel(E);
 return pastille(etoileNoel(28),'Noël',n===1?'demain':'dans '+n+' jours',12);
}

function pastilleCompte(E){
 if(E.aujourdhui<25)return '';
 return pastille(petitPaquet('paquet_f1'),'Cadeaux ouverts',ouverts(E)+' / 25',10);
}
function ouverts(E){var n=0;for(var i=0;i<E.jours.length;i++)if(E.jours[i].e==='ouvert')n++;return n;}
function pastilles(E){return pastilleOr(E)+pastilleNoel(E)+pastilleCompte(E);}
function entete(E){
 return '<div style="position:absolute;left:30px;right:30px;top:'+TETE_Y+'px;height:'+TETE_H+'px;display:flex;align-items:center;gap:12px">'+
  img('logo',66,66,'flex:none')+
  '<div style="display:flex;flex-direction:column;flex:1;min-width:0;margin-left:2px">'+
  '<div style="'+TITAN+';font-size:42px;line-height:44px;letter-spacing:.5px;color:'+CRAIE+';text-shadow:0 4px 0 '+ENCRE+';white-space:nowrap">Calendrier de l’Avent</div>'+
  '<div style="font-size:'+PETIT+'px;line-height:24px;font-weight:600;color:'+LAGON2+';white-space:nowrap">Un cadeau par jour jusqu’à Noël.</div></div>'+
  '<div id="pastilles" style="display:flex;align-items:center;gap:12px;flex:none">'+pastilles(E)+'</div>'+
  
  '<button type="button" id="fermer" aria-label="Fermer" style="width:44px;height:44px;flex:none;box-sizing:border-box;margin:0 0 0 4px;padding:0;border:3px solid '+ENCRE+';border-radius:14px;background:'+CORAIL+';box-shadow:0 4px 0 '+ENCRE+';display:flex;align-items:center;justify-content:center;cursor:pointer">'+croix(18)+'</button>'+
  '</div>';
}

 


var ORDINAIRES=[1,5,3,8,2,6,4,7],DORES=[1,2,3,5,7];
function visuel(c,ouvert,E){
 var s=ouvert?'o':'f';
 if(c.j===25)return 'noel_'+s;
 var nOr=0,nOrd=0,js=(E&&E.jours)||[];
 for(var i=0;i<js.length&&js[i].j<c.j;i++){if(js[i].d)nOr++;else nOrd++;}
 if(!js.length)nOrd=c.j-1;
 return c.d?'dore_'+s+DORES[nOr%DORES.length]:'paquet_'+s+ORDINAIRES[nOrd%ORDINAIRES.length];
}
function placeDe(j){if(j<=14)return [(j-1)%7+1,Math.floor((j-1)/7)+1];if(j<=19)return [j-14,3];if(j<=24)return [j-19,4];return [6,3];}
function grillePos(j){var p=placeDe(j);return 'grid-column:'+p[0]+';grid-row:'+p[1];}
var BASE_CASE='position:relative;height:'+CH+'px;box-sizing:border-box;border:3px solid '+ENCRE+';border-radius:18px';
var NUM='position:absolute;left:11px;top:5px;'+TITAN+';font-size:28px;line-height:32px';

var OMBRE_NUM='text-shadow:0 3px 0 E,2px 0 0 E,-2px 0 0 E,0 -2px 0 E,1.5px 1.5px 0 E,-1.5px 1.5px 0 E,1.5px -1.5px 0 E,-1.5px -1.5px 0 E'.replace(/E/g,ENCRE);

var BOITE_CASE=[130,120];             
var MUR='#16404B',MUR_BAS='#0E2A33',FOND_OUVERT=['#215B66','#164550','rgba(127,232,220,.13)'];
function niche(haut,bas,sol,lueur,pct){
 pct=pct||72;var c=[];if(lueur)c.push(lueur);
 c.push('linear-gradient(180deg,rgba(0,0,0,0) '+pct+'%,'+sol+' '+pct+'%,rgba(0,0,0,0) 100%)');
 c.push('linear-gradient(180deg,'+haut+' 0%,'+bas+' '+pct+'%)');
 return c.join(',');
}

function lumiere(cx,cy,f){
 return 'radial-gradient(ellipse 58% 48% at '+cx+'% '+cy+'%,rgba(255,243,200,'+(.62*f).toFixed(2)+') 0%,rgba(255,226,150,'+(.26*f).toFixed(2)+') 46%,rgba(255,214,120,0) 80%),'+
  'radial-gradient(ellipse 96% 84% at '+cx+'% '+cy+'%,rgba(127,232,220,'+(.22*f).toFixed(2)+') 0%,rgba(127,232,220,0) 82%)';
}
var FOND_JOUR=lumiere(50,56,1)+',linear-gradient(180deg,#1B4A56 0%,#113039 100%)';
var PROFILS=[[[0,13],[.18,6],[.38,12],[.58,5],[.80,11],[1,7]],[[0,7],[.22,13],[.44,6],[.64,12],[.84,5],[1,11]],[[0,11],[.16,5],[.40,10],[.62,4],[.82,12],[1,8]]];

function congere(j,larg,haut){
 larg=larg||CW-6;haut=haut||27;
 var prof=PROFILS[j%3],i;
 if(j%2){var p2=[];for(i=prof.length-1;i>=0;i--)p2.push([1-prof[i][0],prof[i][1]]);prof=p2;}
 var k=haut/27,pts=[[-8,prof[0][1]*k+2]];
 for(i=0;i<prof.length;i++)pts.push([prof[i][0]*larg,prof[i][1]*k]);
 pts.push([larg+8,prof[prof.length-1][1]*k+2]);
 var crete=M(pts[0])+spline(pts),H=haut+6;
 return '<svg viewBox="0 0 '+larg+' '+H+'" width="'+larg+'" height="'+H+'" aria-hidden="true" style="position:absolute;left:0;bottom:0;pointer-events:none">'+
  '<path d="'+crete+' L '+(larg+8)+' '+(H+4)+' L -8 '+(H+4)+' Z" fill="'+NEIGE_OMBRE+'"></path>'+
  '<path d="'+crete+' L '+(larg+8)+' '+(H-6)+' L -8 '+(H-6)+' Z" fill="#E9F3F7"></path>'+
  '<path d="'+crete+'" fill="none" stroke="#FFFFFF" stroke-width="3" stroke-linecap="round" transform="translate(0 1.5)"></path></svg>';
}
function paquetCase(nom,k,bas,style,cls){
 var t=ajuste(nom,BOITE_CASE[0]*k,BOITE_CASE[1]*k);
 return '<span'+cl(cls)+' style="display:block;position:absolute;left:50%;bottom:'+bas+'px;width:'+t[0]+'px;height:'+t[1]+'px;margin-left:'+r2(-t[0]/2)+'px;transform-origin:50% 100%">'+img(nom,t[0],t[1],'display:block;'+(style||''))+'</span>';
}
function fois(n){return '<span style="position:absolute;right:-12px;bottom:-4px;height:28px;padding:0 7px;box-sizing:border-box;border-radius:10px;background:'+OR+';border:2.5px solid '+ENCRE+';'+TITAN+';font-size:'+PETIT+'px;line-height:23px;color:'+ENCRE+'">×'+n+'</span>';}



function etiquetteSimple(x){
 if(x.g==='argent')return '<span style="'+TITAN+';font-size:20px;color:'+OR+';white-space:nowrap">'+argent(x.v)+'</span>';
 if(x.g==='kristaux')return '<span style="'+TITAN+';font-size:'+PETIT+'px;color:'+LAGON2+';white-space:nowrap">'+x.v+'&nbsp;Kristaux</span>';
 if(x.g==='cle')return '<span style="display:inline-flex;align-items:center;gap:6px;font-size:20px;font-weight:600;color:'+CRAIE+';white-space:nowrap">'+cleIcone(19)+'<span>Clé</span></span>';
 return '<span style="font-size:20px;font-weight:600;color:'+CRAIE+';white-space:nowrap">'+nomDe(x)+'</span>';
}
function etiquette(r){
 if(r.length===1)return etiquetteSimple(r[0]);
 var b=r[r.length-1],plus='<span style="'+TITAN+';font-size:20px;color:'+CRAIE2+'">+</span>',bonus;
 if(b.g==='kristaux')bonus='<span style="display:inline-flex;align-items:center;gap:6px;white-space:nowrap">'+plus+'<span style="'+TITAN+';font-size:20px;color:'+LAGON2+'">'+b.v+'</span>'+kristalIcone(22)+'</span>';
 else bonus='<span style="display:inline-flex;align-items:center;gap:6px;white-space:nowrap">'+plus+etiquetteSimple(b)+'</span>';
 return '<span style="display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:24px">'+
  '<span style="display:flex;align-items:center;height:24px">'+etiquetteSimple(r[0])+'</span><span style="display:flex;align-items:center;height:24px">'+bonus+'</span></span>';
}

function contenuOuvert(r){
 var n=r.length,zone=112,images;
 if(n===1){
  var k0=imageDe(r[0]),t=ajuste(k0,r[0].g==='arme'?122:108,100);
  images='<span style="display:block;position:absolute;left:50%;bottom:4px;margin-left:'+r2(-t[0]/2+5)+'px;width:'+t[0]+'px;height:'+t[1]+'px">'+img(k0,t[0],t[1],'display:block')+(r[0].g==='cle'&&(r[0].n||1)>1?fois(r[0].n):'')+'</span>';
 }else{
  
  zone=92;
  var arme=r[0].g==='arme',a=ajuste(imageDe(r[0]),arme?112:86,74),b=ajuste(imageDe(r[1]),52,54);
  images=img(imageDe(r[0]),a[0],a[1],'position:absolute;left:'+(arme?12:24)+'px;bottom:'+(arme?24:10)+'px;display:block')+
   img(imageDe(r[1]),b[0],b[1],'position:absolute;right:2px;bottom:0;display:block');
 }
 return '<span style="display:block;position:absolute;left:10px;right:10px;top:14px;height:'+zone+'px">'+images+'</span>'+
  '<span style="position:absolute;left:2px;right:2px;bottom:'+(n===1?11:7)+'px;height:'+(n===1?26:50)+'px;display:flex;align-items:center;justify-content:center">'+etiquette(r)+'</span>';
}
function numero(j,couleur){return '<span style="'+NUM+';color:'+couleur+';'+OMBRE_NUM+'">'+j+'</span>';}
function pastilleNum(j){return '<span style="position:absolute;left:9px;top:9px;min-width:40px;height:36px;padding:0 7px;box-sizing:border-box;border-radius:12px;background:'+OR+';border:3px solid '+ENCRE+';'+TITAN+';font-size:24px;line-height:29px;color:'+ENCRE+';text-align:center">'+j+'</span>';}

function caseHtml(c,E,attr){
 var j=c.j,e=c.e;
 if(j===25)return caseNoel(c,E,attr);
 var nom=visuel(c,false,E),pos=grillePos(j);
 if(e==='futur'){
  if(c.d)return '<div '+attr+' style="'+BASE_CASE+';'+pos+';overflow:hidden;background:'+lumiere(50,56,.52)+',linear-gradient(180deg,'+MUR+' 0%,'+MUR_BAS+' 100%);box-shadow:0 4px 0 '+ENCRE+',inset 0 1px 0 rgba(255,255,255,.08)">'+
   paquetCase(nom,1,17)+congere(j)+numero(j,OR)+'</div>';
  return '<div '+attr+' style="'+BASE_CASE+';'+pos+';overflow:hidden;background:linear-gradient(180deg,'+MUR+' 0%,'+MUR_BAS+' 100%);box-shadow:0 4px 0 '+ENCRE+',inset 0 1px 0 rgba(255,255,255,.08)">'+
   paquetCase(nom,1,17,'filter:brightness(.94)')+congere(j)+numero(j,CRAIE)+'</div>';
 }
 if(e==='dispo'){
  
  
  var plein='display:block;position:absolute;left:0;top:0;right:0;bottom:0';
  return '<button type="button" '+attr.replace('class="','class="av-case ')+' aria-label="Ouvrir le cadeau du '+(j===1?'1er':j)+' décembre" style="'+BASE_CASE+';'+pos+';display:block;width:100%;margin:0;padding:0;font-family:inherit;text-align:left;overflow:hidden;background:'+FOND_JOUR+';box-shadow:0 7px 0 '+ENCRE+',inset 0 0 0 4px '+OR+';transform:translateY(-3px);cursor:pointer">'+
   '<span class="av-c-fond" style="display:block;position:absolute;left:4px;top:4px;right:4px;bottom:4px;border-radius:11px;opacity:0;background:'+niche(FOND_OUVERT[0],FOND_OUVERT[1],FOND_OUVERT[2])+'"></span>'+
   '<span class="av-c-avant" style="'+plein+'">'+
   paquetCase(nom,1.07,17,'','av-case-paquet')+
   congere(j)+pastilleNum(j)+'</span>'+
   '<span class="av-c-apres" style="'+plein+';opacity:0"></span>'+
   '</button>';
 }
 if(e==='manque'){
  
  return '<div '+attr+' style="'+BASE_CASE+';'+pos+';overflow:hidden;background:'+niche('#103039','#0D272F','rgba(127,232,220,.04)')+';box-shadow:0 2px 0 '+ENCRE+';transform:translateY(2px)">'+
   paquetCase(nom,.84,46,'filter:grayscale(1) brightness(1.5) contrast(.8);opacity:.38')+
   '<span style="'+NUM+';color:rgba(244,247,243,.50)">'+j+'</span>'+
   '<span style="position:absolute;left:0;right:0;bottom:11px;height:26px;line-height:26px;text-align:center;font-size:20px;font-weight:600;color:'+CRAIE3+'">Manqué</span></div>';
 }
 
 var r=c.r||[],anneau=j===E.aujourdhui?',inset 0 0 0 4px '+OR:',inset 0 1px 0 rgba(255,255,255,.10)';
 return '<div '+attr+' style="'+BASE_CASE+';'+pos+';overflow:hidden;background:'+niche(FOND_OUVERT[0],FOND_OUVERT[1],FOND_OUVERT[2],null,r.length<2?72:62)+';box-shadow:0 4px 0 '+ENCRE+anneau+'">'+
  (r.length?contenuOuvert(r):'')+numero(j,c.d?OR:CRAIE)+'</div>';
}

 
var BASE_NOEL='position:relative;grid-column:6 / span 2;grid-row:3 / span 2;height:'+NH+'px;box-sizing:border-box;border:3px solid '+ENCRE+';border-radius:24px;overflow:hidden';
function titreNoel(pastilleN,couleur,sansOmbre){
 couleur=couleur||OR;var om=sansOmbre?'text-shadow:none':OMBRE_NUM;
 if(pastilleN)return '<span style="position:absolute;left:14px;top:14px;display:flex;align-items:center;gap:12px">'+
  '<span style="min-width:74px;height:58px;padding:0 10px;box-sizing:border-box;border-radius:17px;background:'+OR+';border:3px solid '+ENCRE+';'+TITAN+';font-size:40px;line-height:50px;color:'+ENCRE+';text-align:center">25</span>'+
  '<span style="'+TITAN+';font-size:30px;line-height:34px;color:'+OR+';'+OMBRE_NUM+'">Noël</span></span>';
 return '<span style="position]==]

