'use strict';
function cityArt(name){
 if(!Object.hasOwn(cityImages,name))throw Error('Unknown city artwork '+name);
 return cityImages[name];
}
Object.assign(appArt,{stats:cityArt('Phone/stats'),craft:cityArt('Craft/BonkBay'),radio:cityArt('Stats/Honor'),bank:cityArt('Bank/Icon'),news:cityArt('News/Icon')});
function symbol(name,size=24){
 if(Object.hasOwn(appArt,name))return '<img width="'+size+'" height="'+size+'" alt="" src="'+appArt[name]+'">';
 const icons={
  wartalk:'<path fill="currentColor" stroke="none" d="M5 3h5v7l6-7h6l-8 9 8 9h-7l-5-7v7H5Z"/>',
  call:'<path d="M6 3c-2-1-4 1-4 4 1 7 9 15 16 15 3 0 5-3 3-5l-4-3q-1-1-2 0l-2 2q-4-2-6-6l2-2q1-1 0-2Z" fill="currentColor" stroke="none"/>',
  messages:'<path d="M21 11c0 4.6-4 8.4-9.1 8.4q-1.5 0-3-.4L4 21l1-4.1C.8 13 2 4 11.8 3 17 3 21 6.3 21 11Z" fill="currentColor" stroke="none"/>',
  map:'<path d="M0 0h24v24H0Z" fill="#6dd481" stroke="none"/><path d="M0 8 24 23V24H0Z" fill="#67bafa" stroke="none"/><path d="M-2 6 26 22M2 23 24 3" stroke="white" stroke-width="3.6"/><path d="M6 -1 14 24" stroke="#ffc641" stroke-width="2.6"/><path d="M14 17q-8-8-4-12a5.6 5.6 0 0 1 8 8Z" fill="#fc4160" stroke-width=".8" stroke="white"/><circle cx="14" cy="8.8" r="1.4" fill="white" stroke="white"/>',
  camera:'<path fill="currentColor" d="M2 8q0-2 2-2h3l2-2h6l2 2h3q2 0 2 2v10q0 2-2 2H4q-2 0-2-2Z" stroke="none"/><circle cx="12" cy="13" r="4.4" stroke="#e3e5eb"/><circle cx="19" cy="8.5" r="1" stroke="none" fill="#ffcb41"/>',
  contacts:'<path stroke-width="3" stroke="#ffd472" d="M21 4v4"/><path stroke-width="3" stroke="#72ddb6" d="M21 10v4"/><path stroke-width="3" stroke="#61acff" d="M21 16v4"/><circle cx="10" cy="8" r="4" fill="currentColor" stroke="none"/><path d="M2 20q0-6 8-6t8 6Z" fill="currentColor" stroke="none"/>',
  match:'<path fill="white" stroke="none" d="M12 21C9.4 18.7 2 14.1 2 8.3 2 2.8 8 1.2 12 6 16 1.2 22 2.8 22 8.3 22 14.1 14.7 18.7 12 21Z"/><path d="M1 21 19.5 4" stroke="#e31476" stroke-width="2.8"/><path d="M.6 21.5 21 2.7M16 3.1 22 1.8 20.7 7.8M3.4 19.1 3 16M4 19.2 7.3 19.5" stroke="#ffe278" stroke-width="1.7" fill="none"/>',
  clock:'<circle r="11.2" cx="12" cy="12" fill="#fff" stroke="none"/>'+
   Array.from({length:12},(_,i)=>'<path d="M12 2.4v1.45" transform="rotate('+i*30+' 12 12)" stroke="#252b39" stroke-width=".72"/>').join('')+
   '<path data-clock-hour d="M12 12V6.3" stroke="#121a29" stroke-width="1.42"/><path data-clock-minute d="M12 12V4.6" stroke="#121a29" stroke-width=".95"/><path data-clock-second d="M12 14.6V3.7" stroke="#ff6632" stroke-width=".5"/><circle cx="12" cy="12" r=".8" fill="#ff6632" stroke="none"/>',
  music:'<image width="24" height="24" href="'+musicIcon+'"/>',
  sounds:'<path d="M9 17V6l11-2v11M9 9l11-2"/><ellipse cx="6" cy="18" rx="3" ry="2.3" fill="currentColor"/><ellipse cx="17" cy="16" rx="3" ry="2.3" fill="currentColor"/>',
  settings:'<path fill="currentColor" fill-rule="evenodd" stroke="none" d="M10 1h4l.6 2.8 1.7.7 2.4-1.6 2.8 2.8-1.6 2.4.7 1.7 2.4.5v3.5l-2.4.6-.7 1.7 1.6 2.4-2.8 2.8-2.4-1.6-1.7.7L14 23h-4l-.6-2.6-1.7-.7-2.4 1.6-2.8-2.8 1.6-2.4-.7-1.7-2.4-.6v-3.5l2.4-.5.7-1.7-1.6-2.4 2.8-2.8 2.4 1.6 1.7-.7ZM12 7.2a4.8 4.8 0 1 0 .001 9.6A4.8 4.8 0 0 0 12 7.2Z"/>',
  photos:Array.from({length:8},(_,i)=>'<rect x="9.45" y="1.3" width="5.1" height="10" rx="2.5" fill="hsl('+i*45+' 90% 57%)" opacity=".86" stroke="none" transform="rotate('+i*45+' 12 12)"/>').join(''),
  back:'<path d="m15 5-7 7 7 7"/>',next:'<path d="m9 5 7 7-7 7"/>',
  bolt:'<path fill="currentColor" d="m14 2-10 12h7l-1 8 10-13h-7Z"/>',
  heal:'<path d="M12 4v16M4 12h16" stroke-width="3.5"/>',
  dispel:'<path d="M10 3Q9 12 2 13q7 1 8 9 1-8 8-9-7-1-8-10Zm8-1v6m-3-3h6"/>',
  power:'<path d="M12 2v9M6 5a9 9 0 1 0 12 0"/>',
  restart:'<path d="M4 4v6h6M4 10a8.5 8.5 0 1 1 1 7"/>',
  cross:'<path d="m6 6 12 12M6 18 18 6"/>',
  done:'<path d="m4 12 5 5 11-11"/>',moon:'<path d="M19 15A9 9 0 0 1 9 4a9 9 0 1 0 10 11Z"/>',
  regen:'<path d="M12 2Q2 15 6 19q6 6 12 0 4-4-6-17ZM9 16l2 2"/>',
  flag:'<path d="M5 21V4q3-2 7 0t7 0v10q-4 2-7 0t-7 0"/>',
  signal:'<path d="m3 18 4-5 4 3 5-11 5 7"/>',
  dial:'<path d="M4 17A9.4 9.4 0 0 1 19 6M5 19a9.4 9.4 0 0 0 15-12M7 12a5 5 0 0 1 5-5m0 10a5 5 0 0 0 5-5M9 15l11-11"/>',
  regalia:'<path d="m4 5 4 7 4-9 4 9 4-7-2 13H6ZM7 21h10"/>',
  wire:'<path d="M3 6q4-6 7 1l4 10q3 7 7 1M3 18q4 6 7-1l4-10q3-7 7-1"/>',
  tone:'<path d="M3 10v4m4-8v12m5-16v20M17 6v12m4-8v4"/>',
  lock:'<rect x="5" y="10" width="14" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/>'
 };
 return '<svg width="'+size+'" height="'+size+'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+icons[name]+'</svg>';
}
const appLabels={contacts:'Contacts',match:'Match',stats:'PvP Stats',reputation:'EQuestFax',photos:'Photos',settings:'Settings',media:'Apps',wartalk:'KekTok',music:'SpotiFight',taxi:'Taxi',doughdash:'DoughDash',craft:'BonkBay',bank:'ClamCents',news:'Daily Crit',radio:'Guard Radio',clock:'Clock',map:'Map',call:'Call',camera:'Camera',messages:'Messages'};
function tile(key){
 return '<button type="button" class="application" data-app="'+key+'"><i class="icon icon-'+key+'">'+symbol(key,key==='map'?59:key==='clock'?54:42)+'</i><span>'+appLabels[key]+'</span></button>';
}
