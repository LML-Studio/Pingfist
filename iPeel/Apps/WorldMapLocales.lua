-- These tables are private to the street atlas and Taxi discovery strip.
-- Sender names, quoted places, keys, fares and message bodies stay untouched.
local _,P=...
local S=P.Mobility
local col={frFR=1,esES=2,esMX=2,ruRU=3,deDE=4,zhCN=5,koKR=6,itIT=7,ptBR=8,zhTW=9}
local labels={
    ["%d waiting"]={"%d en attente","%d en espera","В очереди %d","%d warten","%d 人排队","대기 %d명","%d in attesa","%d na fila","%d 人排隊"},
    ["And %d more"]={"Et %d de plus","Y %d más","И ещё %d","Und %d weitere","另有 %d 人","외 %d명","E altri %d","E mais %d","另有 %d 人"},
    ["Right-click for routes"]={"Clic droit pour les trajets","Clic derecho para ver rutas","ПКМ для просмотра маршрутов","Rechtsklick für Routen","右键查看路线","우클릭으로 경로 확인","Clic destro per i percorsi","Clique direito para ver rotas","右鍵查看路線"},
    ["Limited search"]={"Recherche partielle","Búsqueda parcial","Частичный поиск","Eingeschränkte Suche","部分搜索","제한된 검색","Ricerca parziale","Busca parcial","部分搜尋"},
    ["Search off"]={"Recherche inactive","Búsqueda inactiva","Поиск выключен","Suche aus","未搜索","검색 꺼짐","Ricerca disattivata","Busca inativa","未搜尋"},
    ["Search stopped"]={"Recherche arrêtée","Búsqueda detenida","Поиск остановлен","Suche gestoppt","搜索已停止","검색 중단","Ricerca interrotta","Busca interrompida","搜尋已停止"},
    ["Search unavailable"]={"Recherche indisponible","Búsqueda no disponible","Поиск недоступен","Suche nicht verfügbar","无法搜索","검색 불가","Ricerca non disponibile","Busca indisponível","無法搜尋"},
    ["Retry in %ds"]={"Réessai dans %d s","Reintenta en %d s","Повтор через %d с","Erneut in %d s","%d秒后可重试","%d초 후 재시도","Riprova tra %d s","Tente em %d s","%d秒後可重試"},
    ["Searching %ds"]={"Recherche · %d s","Buscando · %d s","Поиск · %d с","Suche · %d s","搜索中 · %d秒","검색 중 · %d초","Ricerca · %d s","Buscando · %d s","搜尋中 · %d秒"},
    ["Search complete"]={"Recherche terminée","Búsqueda finalizada","Поиск завершён","Suche beendet","搜索完成","검색 완료","Ricerca terminata","Busca concluída","搜尋完成"},
    ["Offers %d"]={"Offres %d","Ofertas %d","Предложений %d","Angebote %d","报价 %d","제안 %d","Offerte %d","Ofertas %d","報價 %d"},
    ["Mapped %d/%d"]={"Sur la carte %d/%d","En mapa %d/%d","На карте %d/%d","Auf Karte %d/%d","已定位 %d/%d","지도 표시 %d/%d","Su mappa %d/%d","No mapa %d/%d","已定位 %d/%d"},
    ["At this pin %d/%d"]={"À ce repère %d/%d","Aquí %d/%d","В точке %d/%d","Hier %d/%d","此标记 %d/%d","이 지점 %d/%d","Qui %d/%d","Aqui %d/%d","此標記 %d/%d"},
    ["All offers"]={"Toutes les offres","Ver ofertas","Все предложения","Alle Angebote","全部报价","모든 제안","Tutte le offerte","Ver ofertas","所有報價"},
    ["My location"]={"Ma position","Mi ubicación","Где я","Mein Standort","我的位置","내 위치","Dove sono","Meu local","我的位置"},
    ["Location unavailable"]={"Position indisponible","Ubicación no disponible","Координаты недоступны","Standort nicht verfügbar","无法获取位置","위치 확인 불가","Posizione non disponibile","Local indisponível","無法取得位置"},
    ["No active offers"]={"Aucune offre active","No hay ofertas activas","Активных предложений нет","Keine aktiven Angebote","暂无有效报价","현재 제안 없음","Nessuna offerta attiva","Nenhuma oferta ativa","尚無有效報價"},
    ["No offers left at this pin"]={"Plus aucune offre à ce repère","Ya no hay ofertas en este punto","У этой метки больше нет предложений","Keine Angebote mehr an dieser Stelle","此标记已无报价","이 지점의 제안이 만료되었습니다","Nessuna offerta qui","Não há mais ofertas neste ponto","此標記已無報價"},
    ["Offer changed. Check again."]={"Offre modifiée. Vérifie à nouveau.","Oferta modificada. Vuelve a comprobarla.","Предложение изменилось. Проверьте его.","Angebot geändert. Bitte erneut prüfen.","报价已更改，请重新查看。","제안이 변경되었습니다. 다시 확인하세요.","Offerta cambiata. Controlla di nuovo.","Oferta alterada. Confira de novo.","報價已變更，請重新查看。"},
    ["After combat"]={"Après le combat","Tras el combate","После боя","Nach dem Kampf","战斗后可用","전투 종료 후","Dopo il combattimento","Após o combate","戰鬥後可用"},
    ["Approximate area"]={"Zone approximative","Zona aproximada","Примерный район","Ungefähre Lage","大致区域","대략적인 위치","Zona indicativa","Área aproximada","概略區域"},
    ["No map point"]={"Sans repère","Sin marcador","Нет отметки","Ohne Kartenpunkt","未标定位","지도 위치 없음","Senza indicatore","Sem marcador","沒有標記"},
    ["Reported spot"]={"Position indiquée","Posición indicada","Указанная точка","Gemeldeter Ort","报告位置","제보 위치","Posizione indicata","Ponto informado","回報位置"},
    ["Drag to pan. Scroll to zoom."]={"Glisse pour déplacer. Molette pour zoomer.","Arrastra para mover. Rueda para acercar.","Двигайте мышью. Масштаб меняется колесом.","Ziehen zum Bewegen, Mausrad zum Zoomen.","拖动平移，滚轮缩放。","드래그로 이동하고 휠로 확대하세요.","Trascina la mappa. Usa la rotella per lo zoom.","Arraste para mover. Role para ampliar.","拖曳平移，滾輪縮放。"},
    ["Choose an offer"]={"Choisir une offre","Elige una oferta","Выбор предложения","Angebot wählen","选择报价","제안 선택","Scegli un’offerta","Escolha uma oferta","選擇報價"},
    ["Available"]={"Disponible","Disponible","Свободен","Verfügbar","空闲","가능","Disponibile","Disponível","可用"},
    ["Busy"]={"Occupé","Ocupado","Занят","Belegt","忙碌","사용 중","Occupato","Ocupado","忙碌"},
    ["Review quote"]={"Voir le tarif","Revisar tarifa","Проверить цену","Preis prüfen","查看报价","요금 확인","Verifica prezzo","Ver preço","查看報價"},
    ["Taxi unavailable"]={"Taxi indisponible","Taxi no disponible","Такси недоступно","Taxi nicht verfügbar","出租车不可用","택시 이용 불가","Taxi non disponibile","Táxi indisponível","計程車無法使用"},
}
local places={
    ["Azeroth"]={"Azeroth","Azeroth","Азерот","Azeroth","艾泽拉斯","아제로스","Azeroth","Azeroth","艾澤拉斯"},
    ["Kalimdor"]={"Kalimdor","Kalimdor","Калимдор","Kalimdor","卡利姆多","칼림도어","Kalimdor","Kalimdor","卡林多"},
    ["Eastern Kingdoms"]={"Royaumes de l’Est","Reinos del Este","Восточные королевства","Östliche Königreiche","东部王国","동부 왕국","Regni Orientali","Reinos do Leste","東部王國"},
    ["Darnassus"]={"Darnassus","Darnassus","Дарнас","Darnassus","达纳苏斯","다르나서스","Darnassus","Darnassus","達納蘇斯"},
    ["Teldrassil"]={"Teldrassil","Teldrassil","Тельдрассил","Teldrassil","泰达希尔","텔드랏실","Teldrassil","Teldrassil","泰達希爾"},
    ["Stormwind"]={"Hurlevent","Ventormenta","Штормград","Sturmwind","暴风城","스톰윈드","Roccavento","Ventobravo","暴風城"},
    ["Ironforge"]={"Forgefer","Forjaz","Стальгорн","Eisenschmiede","铁炉堡","아이언포지","Forgiardente","Altaforja","鐵爐堡"},
    ["Orgrimmar"]={"Orgrimmar","Orgrimmar","Оргриммар","Orgrimmar","奥格瑞玛","오그리마","Orgrimmar","Orgrimmar","奧格瑪"},
    ["Thunder Bluff"]={"Les Pitons-du-Tonnerre","Cima del Trueno","Громовой Утёс","Donnerfels","雷霆崖","썬더 블러프","Picco del Tuono","Penhasco do Trovão","雷霆崖"},
    ["Undercity"]={"Fossoyeuse","Entrañas","Подгород","Unterstadt","幽暗城","언더시티","Sepulcra","Cidade Baixa","幽暗城"},
    ["Ratchet"]={"Cabestan","Trinquete","Кабестан","Ratschet","棘齿城","톱니항","Porto Paranco","Vila Catraca","棘齒城"},
    ["Booty Bay"]={"Baie-du-Butin","Bahía del Botín","Пиратская Бухта","Beutebucht","藏宝海湾","무법항","Baia del Bottino","Angra do Butim","藏寶海灣"},
    ["Auberdine"]={"Auberdine","Auberdine","Аубердин","Auberdine","奥伯丁","아우버다인","Auberdine","Auberdine","奧伯丁"},
    ["Rut'theran Village"]={"Village de Rut'theran","Aldea Rut'theran","Деревня Рут'теран","Rut'theran","鲁瑟兰村","루테란 마을","Villaggio di Rut'theran","Vila de Rut'theran","魯瑟蘭村"},
}
local aliases={}
local function aliasKey(name)
    return (strlower or string.lower)((name:gsub("’","'")))
end
for name,row in pairs(places) do
    for _,value in ipairs(row) do
        local key=aliasKey(value)
        if aliases[key]==nil then aliases[key]=name
        elseif aliases[key]~=name then aliases[key]=false end
    end
end
function S.WorldAlias(name)
    return aliases[aliasKey(S.Clean(name,90))] or nil
end
function S.WorldL(key)
    local row=labels[key] or places[key]
    return row and row[col[P.uiLocale]] or key
end
