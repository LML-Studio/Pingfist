-- ClamCents has its own vocabulary. Never register keys in the shared phone dictionary.
local _,P=...
local B=P.Bank
local column={frFR=1,esES=2,esMX=2,ruRU=3,deDE=4,zhCN=5,koKR=6,itIT=7,ptBR=8,zhTW=9}
local coins={
    [0]={"g","s","c"},{"o","a","c"},{"o","p","c"},{"з","с","м"},{"G","S","K"},
    {"金","银","铜"},{"골","실","코"},{"o","a","r"},{"o","p","c"},{"金","銀","銅"},
}
-- English keys, then frFR, esES, ruRU, deDE, zhCN, koKR, itIT, ptBR and zhTW.
local rows={
    ["Partial total"]={"Total partiel","Total parcial","Частичный итог","Teilsumme","部分合计","부분 합계","Totale parziale","Total parcial","部分合計"},
    ["Log in to confirm"]={"Connecte-toi avec le personnage à vérifier.","Entra con el personaje para confirmar.","Войди за персонажа для проверки.","Zum Prüfen mit der Figur einloggen.","登录该角色以确认余额。","해당 캐릭터로 접속해 확인하세요.","Accedi con il personaggio per confermare.","Entre com o personagem para confirmar.","登入該角色以確認餘額。"},
    ["My offshore office is a rock."]={"Mon siège social ? En pleine mer.","Mi sede es una roca.","Мой офис на море. На камне.","Mein Firmensitz ist ein Fels.","我的离岸总部是块礁石。","해외 지점은 바위 위에 있어요.","La mia sede è uno scoglio.","Minha sede é um rochedo.","我的離岸總部是塊礁石。"},
    ["I charge one grain of sand per joke."]={"Une blague, un grain de sable.","Cobro un grano de arena por chiste.","За шутку беру песчинку.","Pro Witz ein Sandkorn, bitte.","讲个笑话，收一粒沙。","농담 한 번에 모래 한 알!","Una battuta, un granello di sabbia.","Uma piada por um grão de areia.","講個笑話，收一粒沙。"},
    ["Fine. That one was free."]={"Bon. Celle-là, je te l’offre.","Vale. Ese iba de regalo.","Ладно. Эта за мой счёт.","Na gut. Der ging aufs Haus.","好吧，刚才那条免费。","좋아요. 방금 건 공짜예요.","Va bene. Questa la offro io.","Tá bom. Essa foi de graça.","好吧，剛才那則免費。"},
    ["My vault shuts when I sneeze."]={"J’éternue, le coffre se ferme.","Si estornudo, se cierra la caja.","Чихну, и сейф на замке.","Ich niese. Der Tresor ist zu.","我一打喷嚏，金库就关了。","재채기하면 금고가 닫혀요.","Starnutisco e si chiude la cassa.","Se eu espirrar, o cofre fecha.","我一打噴嚏，金庫就關了。"},
    ["90 days"]={"90 jours","90 días","90 дней","90 Tage","90 天","90일","90 giorni","90 dias","90 天"},
    ["Wallet"]={"Bourse","Monedero","Кошелёк","Geldbeutel","钱包","지갑","Borsa","Carteira","錢包"},
    ["Activity"]={"Activité","Actividad","Операции","Umsätze","明细","거래 내역","Movimenti","Atividade","明細"},
    ["Crew"]={"Équipage","Tripulación","Команда","Crew","全员","선원단","Ciurma","Tripulação","全員"},
    ["Session"]={"Session","Sesión","Сеанс","Sitzung","本次登录","이번 접속","Sessione","Sessão","本次登入"},
    ["7 days"]={"7 jours","7 días","7 дней","7 Tage","7 天","7일","7 giorni","7 dias","7 天"},
    ["30 days"]={"30 jours","30 días","30 дней","30 Tage","30 天","30일","30 giorni","30 dias","30 天"},
    ["Money in"]={"Entrées","Entradas","Приход","Zuflüsse","流入","입금","Entrate","Entradas","流入"},
    ["Money out"]={"Sorties","Salidas","Расход","Abflüsse","流出","출금","Uscite","Saídas","流出"},
    ["Net"]={"Net","Neto","Итог","Netto","净额","순변동","Netto","Líquido","淨額"},
    ["Balance"]={"Solde","Saldo","Баланс","Stand","余额","잔액","Saldo","Saldo","餘額"},
    ["Last 12 changes"]={"12 derniers mouvements","12 últimos cambios","12 последних операций","Letzte 12 Änderungen","最近 12 笔变动","최근 변동 12건","Ultimi 12 movimenti","Últimas 12 mudanças","最近 12 筆變動"},
    ["Daily balance"]={"Solde par jour","Saldo diario","Баланс по дням","Tagesstand","每日余额","일별 잔액","Saldo giornaliero","Saldo diário","每日餘額"},
    ["Recent"]={"Récents","Recientes","Недавние","Zuletzt","最近","최근","Recenti","Recentes","最近"},
    ["All"]={"Tout","Todo","Все","Alle","全部","전체","Tutto","Tudo","全部"},
    ["Sources"]={"Sources","Orígenes","Источники","Quellen","来源","출처","Fonti","Origens","來源"},
    ["Last seen"]={"Dernier relevé","Último registro","Посл. запись","Zuletzt erfasst","上次记录","마지막 기록","Ultimo dato","Último registro","上次記錄"},
    ["Observed wallets"]={"Bourses suivies","Monederos vistos","Учтённые кошельки","Erfasste Geldbeutel","已记录的钱包","기록된 지갑","Borse rilevate","Carteiras registradas","已記錄的錢包"},
    ["First seen"]={"Premier relevé","Primer registro","Первая запись","Erstmals erfasst","首次记录","첫 기록","Primo dato","Primeiro registro","首次記錄"},
    ["Waiting for your balance"]={"En attente du solde","Esperando el saldo","Ожидание баланса","Warte auf den Kontostand","正在等待余额数据","잔액 확인 중","In attesa del saldo","Aguardando saldo","正在等候餘額資料"},
    ["No activity yet"]={"Aucun mouvement pour le moment","Aún no hay actividad","Операций пока нет","Noch keine Umsätze","暂无明细","아직 거래 내역이 없어요","Nessun movimento finora","Ainda sem atividade","尚無明細"},
    ["No changes here"]={"Aucun mouvement ici","Sin cambios aquí","Здесь без изменений","Hier keine Änderungen","这里没有变动","변동 없음","Nessuna variazione qui","Sem mudanças aqui","這裡沒有變動"},
    ["Latest 160 changes"]={"160 derniers mouvements","160 últimos cambios","Последние 160 операций","Letzte 160 Änderungen","最近 160 笔变动","최근 변동 160건","Ultimi 160 movimenti","Últimas 160 mudanças","最近 160 筆變動"},
    ["Previous"]={"Précédent","Anterior","Назад","Zurück","上一页","이전","Precedente","Anterior","上一頁"},
    ["Next"]={"Suivant","Siguiente","Далее","Weiter","下一页","다음","Successivo","Próximo","下一頁"},
    ["Today"]={"Aujourd’hui","Hoy","Сегодня","Heute","今天","오늘","Oggi","Hoje","今天"},
    ["Changes"]={"Mouvements","Cambios","Операции","Änderungen","变动","변동","Movimenti","Mudanças","變動"},
    ["Help"]={"Aide","Ayuda","Справка","Hilfe","帮助","도움말","Aiuto","Ajuda","說明"},
    ["Back"]={"Retour","Volver","Назад","Zurück","返回","뒤로","Indietro","Voltar","返回"},
    ["Auction mail"]={"Vente à l’HV","Venta en subasta","Почта аукциона","Auktionspost","拍卖行邮件","경매장 우편","Posta d’asta","Venda no leilão","拍賣場郵件"},
    ["Mail in"]={"Courrier reçu","Correo recibido","Получено почтой","Posteingang","邮件收款","받은 우편","Posta ricevuta","Correio recebido","郵件收款"},
    ["Mail sent"]={"Courrier envoyé","Correo enviado","Отправка почты","Postversand","寄件","보낸 우편","Posta inviata","Correio enviado","寄件"},
    ["Trade"]={"Échange","Intercambio","Обмен","Handel","交易","거래","Scambio","Troca","交易"},
    ["Mob loot"]={"Butin de monstre","Botín de enemigo","Добыча с врагов","Gegnerbeute","怪物掉落","몬스터 전리품","Bottino nemico","Saque de inimigo","怪物掉落"},
    ["Loot"]={"Butin","Botín","Добыча","Beute","拾取","전리품","Bottino","Saque","拾取"},
    ["Quest"]={"Quête","Misión","Задание","Quest","任务","퀘스트","Missione","Missão","任務"},
    ["At vendor"]={"Chez le marchand","En el vendedor","У торговца","Beim Händler","商人处","상인 거래 중","Dal mercante","No vendedor","商人處"},
    ["Other"]={"Autre","Otros","Прочее","Sonstiges","其他","기타","Altro","Outros","其他"},
    ["Local only"]={"En local","Solo local","Только локально","Nur lokal","仅保存在本地","로컬 저장만","Solo in locale","Só neste PC","僅儲存於本機"},
    ["How it works"]={"Mode d’emploi","Cómo funciona","Как это работает","So geht’s","使用说明","이용 안내","Come funziona","Como funciona","使用說明"},
    ["No pearls before login. Tracking starts with your first balance."]={"Pas de perles avant la connexion. Le suivi commence au premier solde relevé.","Sin entrar no hay perlas. El registro empieza con el primer saldo.","До входа жемчужин нет. Учёт начинается с первой записи баланса.","Keine Perlen vor dem Login. Wir zählen ab dem ersten erfassten Stand.","登录前没有珍珠可数。从首次读到余额时开始记录。","접속 전에는 진주도 없죠. 잔액을 처음 확인한 시점부터 기록해요.","Niente perle prima dell’accesso. Si parte dal primo saldo registrato.","Sem login, sem pérolas. O registro começa no primeiro saldo lido.","登入前沒有珍珠可數。從首次讀取餘額時開始記錄。"},
    ["Session restarts on login or reload. Gaps mean no reading. Dates use UTC."]={"La session repart à chaque connexion ou rechargement. Un blanc indique un relevé manquant. Dates en UTC.","La sesión se reinicia al entrar o recargar la interfaz. Los huecos indican que faltan datos. Fechas en UTC.","Вход или перезагрузка интерфейса начинают новый сеанс. Пробелы означают, что данных нет. Даты по UTC.","Login oder Neuladen der UI startet eine neue Sitzung. Lücken zeigen fehlende Werte. Daten in UTC.","登录或重载界面会重启本次统计。空白表示没有记录。日期按 UTC 计算。","접속하거나 UI를 새로 불러오면 세션이 다시 시작돼요. 빈칸은 기록이 없다는 뜻이에요. 날짜는 UTC 기준이에요.","La sessione riparte all’accesso o alla ricarica dell’interfaccia. Gli spazi vuoti indicano dati mancanti. Date in UTC.","A sessão reinicia ao entrar ou recarregar a interface. Lacunas indicam falta de dados. Datas em UTC.","登入或重新載入介面會重新統計本次資料。空白表示沒有記錄。日期以 UTC 為準。"},
    ["Flows include transfers. Auction mail needs collected proceeds. Unclear changes stay under Other."]={"Les flux incluent les transferts. Seules les ventes encaissées comptent à l’HV. En cas de doute, voir Autre.","Se incluyen las transferencias. Solo cuentan las subastas cobradas. Los cambios dudosos van a Otros.","Переводы учтены. Продажи с аукциона попадают в учёт при получении денег. Неясные операции ищи в разделе «Прочее».","Überträge zählen mit. Auktionspost zählt erst bei Abholung des Geldes. Unklares steht unter Sonstiges.","收支包含转账。拍卖行款项从邮件领取后才计入。来源不明的变动归入“其他”。","입출금에 송금도 포함돼요. 경매 대금은 우편에서 받아야 기록돼요. 출처가 불분명하면 기타로 분류해요.","I flussi includono i trasferimenti. Contano solo le aste incassate. I movimenti dubbi finiscono in Altro.","O fluxo inclui transferências. Só contam as vendas de leilão já recebidas. Mudanças incertas ficam em Outros.","收支包括轉帳。拍賣場款項從郵件領取後才會計入。來源不明的變動歸入「其他」。"},
    ["Crew adds last-seen wallets. No mail, bank storage or unseen characters. Nothing is shared."]={"L’équipage cumule les derniers soldes connus. Courrier, banque et personnages non suivis exclus. Aucun partage.","La tripulación suma los últimos saldos conocidos. Excluye correo, banco y personajes sin registrar. No se comparte nada.","Команда суммирует последние балансы без почты, банка и неучтённых героев. Данные никому не передаются.","Die Crew summiert die letzten Stände ohne Post, Bank oder unbekannte Charaktere. Es wird nichts geteilt.","全员合计各钱包上次记录的余额。不含邮件、银行存款和未记录的角色。数据不会共享。","선원단은 마지막 지갑 잔액을 합산해요. 우편, 은행 보관금, 기록이 없는 캐릭터는 제외해요. 공유하는 정보는 없어요.","La ciurma somma gli ultimi saldi noti. Esclude posta, banca e personaggi mai visti. Nessun dato condiviso.","A tripulação soma os últimos saldos registrados. Exclui correio, banco e personagens sem registro. Nada é compartilhado.","全員合計各錢包上次記錄的餘額。不含郵件、銀行存款和未記錄的角色。資料不會分享。"},
    ["The clam is sworn to secrecy."]={"La palourde a juré de rester muette.","La almeja ha jurado no abrir la boca.","Моллюск поклялся не раскрывать створок.","Die Muschel hält die Klappe.","蛤蜊发誓守口如瓶。","조개는 입을 꾹 다물겠다고 맹세했죠.","La vongola ha giurato il silenzio.","O marisco jurou ficar de bico fechado.","蛤蜊發誓守口如瓶。"},
    ["Positive tide. Try not to shell it all out."]={"Marée haute. Garde quelques perles.","Sube la marea. ¡Guárdate unas perlas!","Прилив! Не спусти все жемчужины.","Flut! Verprass nicht alle Perlen.","涨潮啦！别把珍珠都花光。","밀물이에요. 진주까지 다 쓰진 마세요!","Alta marea. Tieni da parte due perle.","Maré alta. Guarde umas pérolas!","漲潮啦！別把珍珠都花光。"},
    ["Low tide. The clam has cancelled lunch."]={"Marée basse. La palourde saute le repas.","Marea baja. La almeja se salta la cena.","Отлив. Моллюск отменил обед.","Ebbe. Die Muschel streicht das Essen.","退潮了。蛤蜊取消了午餐。","썰물이라 조개가 점심을 굶겠대요.","Bassa marea. La vongola salta il pranzo.","Maré baixa. O marisco pulou o almoço.","退潮了。蛤蜊取消了午餐。"},
    ["Breaking even. Very shell-disciplined."]={"À l’équilibre. Pas une perle de travers.","Empate. Ni una perla de más.","Вышли в ноль. Ни жемчужиной больше.","Kasse stimmt. Keine Perle fehlt.","收支相抵，连颗珍珠都不差。","딱 맞아요. 진주 한 알 안 흘렸네요.","In pari. Non manca una perla.","Empate. Nem uma pérola a mais.","收支相抵，連顆珍珠都不差。"},
    ["New shell. Who dis?"]={"Coquille neuve. Qui est à l’appareil ?","Concha nueva. ¿Quién llama?","Новая ракушка. А вы кто?","Neue Muschel. Wer ist dran?","刚换了壳。你哪位？","새 조개껍데기예요. 누구시죠?","Guscio nuovo. Chi parla?","Concha nova. Quem fala?","剛換了殼。你哪位？"},
    ["Shell yeah. Auction cleared."]={"Vente encaissée. Ça baigne !","¡Qué perla! Subasta cobrada.","Вот это улов! Деньги с аукциона тут.","Muschelglück! Erlös abgeholt!","拍卖款到账，开壳庆祝！","경매 대금 도착! 조개도 활짝!","Che perla! Asta incassata.","Que pérola! Venda recebida.","拍賣款入袋，開殼慶祝！"},
    ["The vendor sends their thanks."]={"Le marchand te remercie.","El vendedor te da las gracias.","Торговец передаёт спасибо.","Der Händler lässt danken.","商人托我谢谢你。","상인이 고맙다고 전해 달래요.","Il mercante ti ringrazia.","O vendedor agradece.","商人託我謝謝你。"},
    ["That mob had pockets."]={"Ce monstre avait des poches.","Ese bicho tenía bolsillos.","А у монстра были карманы.","Der Gegner hatte ja Taschen.","这怪居然有口袋。","저 녀석도 주머니가 있었네요.","Quel mostro aveva le tasche.","Esse bicho tinha bolsos.","這隻怪居然有口袋。"},
    ["No fees. Just a little sand."]={"Zéro frais. Juste un peu de sable.","Sin comisiones. Solo un poco de arena.","Без комиссий. Только щепотка песка.","Keine Gebühren. Nur etwas Sand.","不收手续费，只沾了点沙子。","수수료는 없고 모래만 조금 묻었어요.","Zero spese. Solo un po’ di sabbia.","Sem taxas. Só um pouco de areia.","不收手續費，只沾了點沙子。"},
    ["Balances"]={"Soldes","Saldos","Балансы","Kontostände","余额","잔액","Saldi","Saldos","餘額"},
    ["Pick a day"]={"Choisir un jour","Elige un día","Выбери день","Tag wählen","选择日期","날짜 선택","Scegli un giorno","Escolha um dia","選擇日期"},
    ["From"]={"Du","Desde","С","Von","从","시작","Dal","De","從"},
    ["To"]={"Au","Hasta","По","Bis","至","종료","Al","Até","至"},
    ["Latest"]={"Dernier","Último","Последнее","Aktuell","最新","최신","Ultimo","Último","最新"},
    ["Older"]={"Plus anciens","Anteriores","Старые","Älter","更早","이전 기록","Meno recenti","Anteriores","更早"},
    ["Newer"]={"Plus récents","Más recientes","Новые","Neuer","更新","이후 기록","Più recenti","Mais novos","較新"},
    ["Days"]={"Jours","Días","Дни","Tage","天数","일수","Giorni","Dias","天數"},
    ["Last 12 readings"]={"12 derniers relevés","12 últimos registros","12 последних записей","Letzte 12 Werte","最近 12 次记录","최근 기록 12건","Ultimi 12 dati","Últimos 12 registros","最近 12 次記錄"},
    ["Seen on"]={"Relevé du","Registro del","Дата записи","Erfasst am","记录日期","기록일","Rilevato il","Registro de","記錄日期"},
    ["Read-only"]={"Lecture seule","Solo lectura","Только чтение","Nur lesen","只读","읽기 전용","Sola lettura","Só leitura","唯讀"},
    ["No data"]={"Aucune donnée","Sin datos","Нет данных","Keine Daten","暂无数据","데이터 없음","Nessun dato","Sem dados","無資料"},
    ["Unknown"]={"Inconnu","Desconocido","Неизвестно","Unbekannt","未知","알 수 없음","Ignoto","Desconhecido","未知"},
    ["Transfer"]={"Transfert","Transferencia","Перевод","Übertragung","转账","송금","Trasferimento","Transferência","轉帳"},
    ["No reading"]={"Aucun relevé","Sin registro","Нет записи","Kein Wert","无记录","기록 없음","Nessun dato","Sem registro","無記錄"},
    ["Cash flow"]={"Flux de pièces","Flujo de dinero","Движение денег","Geldfluss","收支","입출금","Flusso di cassa","Fluxo de caixa","收支"},
    ["Since"]={"Depuis","Desde","С","Seit","起始时间","시작일","Dal","Desde","起始時間"},
    ["Frozen last balance"]={"Dernier solde figé","Último saldo fijo","Последний снимок баланса","Letzter Stand fixiert","余额停留在上次记录","마지막 잔액으로 고정","Ultimo saldo fermo","Último saldo fixo","餘額停留在上次記錄"},
    ["This character"]={"Ce personnage","Este personaje","Этот персонаж","Dieser Charakter","当前角色","현재 캐릭터","Questo personaggio","Este personagem","目前角色"},
}

function B.L(key)
    local row=rows[key]
    return row and row[column[P.uiLocale]] or key
end

function B.units()
    local marks=coins[column[P.uiLocale] or 0]
    return marks[1],marks[2],marks[3]
end
