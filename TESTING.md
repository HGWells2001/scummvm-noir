# Verifica di Noir

## Modulo Noir separato

L’installazione con `install-noir.sh` è stata provata su un checkout pulito della revisione indicata nel README. Una build Windows con `--disable-all-engines --enable-engine=noir --disable-detection-full` registra il solo motore `noir`, rileva `noir:noir` come Windows/Italian e supera i 424 test standard. Un collegamento rilocabile di entrambi gli archivi dei motori ha verificato l’assenza di simboli duplicati tra Noir e Director.

Per riprodurre gli scenari di Event Recorder con il nuovo modulo, aggiungere la relativa patch, compilare con `--enable-eventrecorder` e usare una configurazione e una baseline con `engineid=noir`. Il target di prova resta `noir-win-it`. Il replay F7 ha caricato un salvataggio dei crediti prodotto dalla versione integrata in Director. Il PNG ottenuto ha SHA-256 `2F668F8E7BD274A9A25386A72EE28556829DFCD6E3DBD1582F4F22F2F5CB0308`, identico alla cattura della versione precedente. Il replay del cassetto ha verificato frecce, lente e mano, poi ha raccolto la torcia e scritto un salvataggio a difficoltà media identico a quello della build precedente.

Il replay del finale ha caricato il salvataggio del giornale con sei esiti positivi, avviato il filmato e raggiunto i titoli di coda. La cattura conclusiva ha lo stesso SHA-256 riportato sopra.

La prova di base su ScummVM 2026.3.0 ha restituito «unknown game variant» per la cartella italiana. La build con la patch riconosce automaticamente il gioco come `director:noir` con `Windows/Italian`. Il percorso verificato usa le risorse originali.

Da MSYS2 MINGW64 nella radice del checkout:

```sh
mkdir -p noir-build
cd noir-build
../configure --disable-all-engines --enable-engine=director --disable-debug --disable-updates
make -j8
```

In PowerShell:

```powershell
& .\noir-build\scummvm.exe --detect '--path=D:\Giochi scumm\Noir'
```

Risultati della build del 6 dicembre 2026:

- `--detect` ha restituito `director:noir` con `Windows/Italian` sulla cartella unificata e sul primo CD montato come F:.
- `--add` ha creato `noir-win-it` con lingua `it`.
- Una cartella contenente soltanto NOIR.EXE ha restituito il rilevamento generico Director.
- `make test` ha completato 424 test generali. Ripetere per l'edizione già presente a monte quando sarà disponibile.

Per una prova di avvio usare un file di configurazione isolato con `--config`. Aggiungere il gioco con `--add` e la stessa directory, avviare il target restituito e annotare le transizioni osservate. Eseguire una partita completa, segnando separatamente il risultato delle prove di rendering, audio, filmati, input, puzzle, salvataggi e finali.

Il target `noir-win-it` evidenziava una finestra di errore per la chiamata `open` a SPLAY. Dopo il cambio da nome del target a ID del gioco, la finestra ha mostrato più fotogrammi della sequenza introduttiva, inclusi il titolo e Hollywoodland. Restano da verificare la sincronizzazione audio, le regole di salto dei filmati e tutti gli stati interattivi.

L'introduzione è arrivata all'ufficio. I clic nella prima scena hanno aperto la visuale della scrivania, del telefono e del giornale.

## Confronto delle risorse dei CD

Passare a `devtools/noir/Compare-DiscResources.ps1` le cartelle dei due CD montati e la cartella unificata:

```powershell
& .\devtools\noir\Compare-DiscResources.ps1 -Disc1 F:\ -Disc2 E:\ `
    -GameDirectory 'D:\Giochi scumm\Noir'
```

Il controllo è di sola lettura. Su questa edizione ha trovato 121 percorsi, zero risorse mancanti e sei conflitti tra i due CD. In ogni conflitto, la copia locale coincide con quella del CD 2.

## Avvio in background su Windows

Usare una cartella temporanea esistente per il parametro `ScratchDirectory` e includere nel PATH le DLL della build. `ExtraPath` può indicare l'installazione di ScummVM che contiene i dati comuni.

```powershell
& .\devtools\noir\Test-HeadlessStartup.ps1 -ScummVM .\noir-build\scummvm.exe `
    -GameDirectory 'D:\Giochi scumm\Noir' -ScratchDirectory 'D:\scummvm-noir\noir-build' `
    -ExtraPath 'D:\ScummVM'
```

Il test usa SDL Surface e i driver fittizi di SDL. Crea una configurazione isolata, aggiunge il gioco, esegue i primi fotogrammi e lascia log e PNG nella cartella della prova. Il 7 dicembre 2026 ha generato 18 fotogrammi. La prova copre il rilevamento e l'inizio del proiettore. I replay delle sezioni successive verificano le interazioni. Il driver SDL `disk` consente di acquisire l’uscita audio in background.

Prima della correzione di instradamento, il tracciamento di Director ha consegnato F8 (codice 100) a `DIALOG.DIR` mentre era visibile l'ufficio. Una seconda esecuzione ha registrato chiamate FileIO ma la directory di salvataggio di prova non conteneva un file. Le prove F8/F7 riuscite sono riportate qui sotto.

La build con `--enable-eventrecorder` ha registrato e riprodotto il breve avvio senza finestra. Per riprodurre la prova usare `--debugflags=fewframesonly,eventrec,events` insieme a `--record-mode=record` o `--record-mode=fast_playback`. Passare il nome della registrazione con `--record-file-name` e la cartella di prova con `--savepath`. Il comando `splice` di `devtools/event_recorder_tool.py` accetta azioni a tempi di gioco in millisecondi. Scegliere F8 dopo l'inizio del primo fotogramma e prima della fine della registrazione.

Esito verificato sulla registrazione locale: entrambe le firme sono accettate, F8 raggiunge `NOIR.EXE` con codice 100 e la cattura PNG viene scritta. La prova copre l'invio dei tasti in background, prima dell'arrivo nell'ufficio.

La registrazione estesa con `--record-duration=200000` ha raggiunto l'ufficio e prodotto 200013 ms di eventi. Il file è riproducibile anche se il gioco attende una conferma all'uscita. Il recorder finalizza il file e lascia mixer e timer attivi fino allo smontaggio normale.

Nel playback da avvio normale, F8 raggiunge `JO001.DIR` e apre il dialogo di salvataggio. Confermando il nome suggerito da Noir, la build ha scritto `noir-win-it-SAVED001.TXT` (329 byte, intestazione `NOIRSAVED`). Le registrazioni, i log, le immagini e i salvataggi di prova sono rimasti fuori dal repository.

Il caricamento è stato provato in una seconda sessione con lo stesso salvataggio inserito nell'intestazione di Event Recorder. Dopo un clic sulla scrivania, F7 ha aperto il dialogo da `JO001002.DIR`. Selezionando il file, FileIO ha letto tutti i 329 byte e lo stage è tornato a `JO001.DIR`. Il PNG a 640×480 dopo il caricamento ha lo stesso SHA-256 del fotogramma della scena salvata (`17f294d5ac79ccf4837088aa22c821a858f6d2b37400cd0d0973f5e0120f9482`). Il PNG della scrivania aveva un digest diverso. Le sezioni successive coprono il ripristino di altri stati, inclusi gli indizi e gli esiti delle indagini.

Per ripetere la prova registrare almeno 200 secondi con SDL Surface, Event Recorder e i driver SDL fittizi. Usare `devtools/noir/office-save.scenario` con `splice` e riprodurre il risultato. Preparare poi `office-load.scenario` con `splice --embed-save PATH`, passando il salvataggio effettivo prodotto nella prima riproduzione. Verificare sempre i tempi sulla propria baseline e usare una cartella di salvataggio isolata. I due scenari documentano i tempi e le coordinate usati nella prova a 640×480. La riproduzione di caricamento ha scritto le catture attese prima di essere terminata dal timeout mentre il gioco attendeva l'uscita.

### Salvataggio incompleto

Lo stesso scenario F7 è stato riprodotto con un file `NOIRSAVED` troncato a 20 byte. FileIO ha restituito `kErrorIO` (−36) e lo stage è rimasto su `JO001002.DIR`. I PNG della scrivania prima e dopo il tentativo hanno lo stesso SHA-256 (`a4aca1ad442c4be9f18da516c730e3c3c929aae116c885ba1cec4595985421f1`). La stessa build ha caricato il file completo da 329 byte e ripristinato il fotogramma verificato sopra.

Con `noir-save-header.scenario`, caricare una copia locale di un salvataggio valido con il secondo campo, il frame, sostituito da `invalid`. Il resto del file resta identico. FileIO respinge la copia con `kErrorIO` e la scrivania prima e dopo il tentativo ha lo stesso SHA-256 già documentato per il file troncato. Sullo stesso binario il salvataggio legittimo del sesto caso carica e raggiunge di nuovo i crediti.

### Diario e ripostiglio

Con una baseline di 240 secondi, `devtools/noir/office-diary.scenario` entra nella vista della scrivania, raggiunge il cassetto a sinistra e seleziona il diario. Director passa da `JO001002.DIR` a `JOURNAL.DIR` e i PNG a 640×480 mostrano la copertina, il frontespizio italiano e la pagina successiva dopo il clic sul margine destro. In una prova separata, la porta del ripostiglio ha aperto `JO001003.DIR` e il clic successivo ha mostrato le mensole e il cappotto.

### Interfono e uscita dall'ufficio

Sulla stessa baseline, `devtools/noir/office-hallway.scenario` raggiunge l'interfono dalla scrivania e preme la leva. Le immagini mostrano il primo piano, lo spostamento della leva e la spia accesa. Il log registra lo script 111 di `JO001002.DIR`, che imposta la condizione per l'uscita e avvia il messaggio della segretaria. La prova con SDL fittizio verifica il comando di riproduzione e lo stato visivo.

Usare `splice --tail 6000 --extend-idle` per questo scenario. L'opzione ripete i record di timer, aggiornamento dello schermo e polling degli ultimi dieci secondi della baseline dopo la fine della registrazione. A 245 secondi il replay mostra la porta d'uscita. I clic successivi la aprono e il passaggio carica `JO005006.DIR`. La cattura finale mostra l'ingresso della Tucker Detective Agency. Il tempo sintetico permette di verificare la transizione. Per misurare la durata audio occorre una registrazione con tempo originale e audio in uscita.

### Ripristino della scena dopo l'uscita

Per salvare all'ingresso della Tucker Detective Agency, aggiungere a `office-hallway.scenario` `271000 key f8` e `272500 click 218 403` e ripetere `splice --tail 6000 --extend-idle`. Il replay ha scritto un `noir-win-it-SAVED001.TXT` da 327 byte in una directory di prova separata. Il recorder cerca anche il file della riproduzione nella directory `--savepath`. Per la prova di caricamento, usare `office-load.scenario` sulla baseline da 200 secondi con `--embed-save` e questo salvataggio. F7 ha caricato `JO005006.DIR` dalla scrivania. Il PNG ripristinato coincide con quello della scena raggiunta a piedi (`068066ead058a3c68c8dc87a03c3f1069c4ea69776caa1b475c8e195fcd251fe`).

### Reception e vano scala

Dopo il ripristino all'ingresso dell'agenzia, `devtools/noir/agency-stairwell.scenario` apre la porta della reception e attraversa i corridoi. Usare la baseline da 200 secondi con `splice --tail 6000 --extend-idle --embed-save PATH`, passando il salvataggio effettivo dell'agenzia. L'ultimo clic passa da `JO005006.DIR` a `JO007.DIR`. La cattura mostra la scala del Bradbury. Con la correzione di `listSavefiles`, F7 ha elencato e letto i 327 byte del salvataggio incorporato in una cartella di prova inizialmente priva di salvataggi. Prima della correzione la stessa prova si fermava nella finestra di caricamento senza poter selezionare il file.

### Dal Bradbury alla strada

Aggiungere `240000 key f8` e `242000 click 218 403` allo scenario `agency-stairwell.scenario` per creare il salvataggio del vano scala. La prova ha scritto un salvataggio di 328 byte. Usare quel file con `--embed-save`, `--tail 6000` e `--extend-idle` per `devtools/noir/bradbury-street.scenario`. F7 ha ripristinato `JO007.DIR` partendo da una directory di prova senza salvataggi su disco. La sequenza scende la scala, apre la porta a vetri e carica `JO010.DIR`. La cattura finale mostra la strada, con SHA-256 `987f7ac22a2caa8b4413773f17072fe284e8f8fd662b892f99b74cacfb03c140`.

### Porta della libreria di Mannie

Con il salvataggio del vano scala e la baseline da 200 secondi, `devtools/noir/bookstore-door.scenario` attraversa il Bradbury e la strada, poi carica `MB201202.DIR`. Usare `splice --tail 6000 --extend-idle --embed-save PATH`. In questo stato la libreria è chiusa. Il clic sulla porta esegue il gestore 41 e lascia identica la cattura. L'archivio della libreria compare solo sul CD 2 e la copia della cartella unificata ha lo stesso SHA-256 (`2e747cffd71cec03a1d10af7ac8fc887fd05068cf9e02ac9fe7095fc69506356`). Questo percorso verifica l'accesso a una risorsa del secondo disco nella cartella unificata.

Aggiungere `265000 key f8` e `267000 click 218 403` per salvare davanti alla porta. Usare il file da 329 byte nel replay `office-load.scenario` con `--embed-save`, da una nuova cartella di prova. F7 ha caricato `MB201202.DIR` al frame 79 con l'insegna di chiusura. I PNG del salvataggio e del caricamento coincidono su 639 colonne su 640. Nella colonna sinistra differiscono 363 pixel.

### Dalla mappa a Chinatown

Con la baseline da 200 secondi e il salvataggio all'ingresso della Tucker Detective Agency, `devtools/noir/office-map-chinatown.scenario` ripercorre la porta di Slayton fino alla mappa a parete. Usare `splice --tail 6000 --extend-idle --embed-save PATH`. La scelta di Chinatown apre `MOVIES.DIR` per il viaggio, quindi `CT601.DIR`. La cattura a 268 secondi mostra la scena d'arrivo. Aggiungere `272000 key f8` e `274000 click 218 403` per riprodurre il salvataggio di 328 byte in quella scena. F7, provato con quel file su un replay separato, ha ripristinato il fotogramma salvato. Entrambe le catture a 640×480 hanno SHA-256 `9e530f3a7064640bae57538b42fa3e71c9046faae41853ffe61f5b9de99771dc`.

### Passaggio sotterraneo a Chinatown

Con la stessa baseline e il salvataggio d'arrivo a Chinatown, `devtools/noir/chinatown-passage.scenario` attraversa i vicoli, apre la botola e scende nel passaggio. Usare `splice --tail 6000 --extend-idle --embed-save PATH`. Director passa da `CT601.DIR` a `CT605.DIR`. La cattura `chinatown-below` mostra il passaggio sotterraneo a 254 secondi di gioco.

### Laboratorio e filmato di Charlie

Usare `devtools/noir/chinatown-den.scenario` con il salvataggio d'arrivo a Chinatown. Il replay attraversa il passaggio sotterraneo e apre la porta che porta a `CT604606.DIR`. Aggiungere `313000 key f8` e `315000 click 218 403` per salvare nell'area appena raggiunta. Usare quel salvataggio con `devtools/noir/charlie-lab.scenario`. Entrambi gli scenari usano la baseline da 200 secondi con `splice --tail 6000 --extend-idle --embed-save PATH`. Il secondo replay raggiunge il laboratorio, apre `MOVIES.DIR` e cattura il filmato di Charlie prima di tornare a `CT604606.DIR`.

Per verificare lo script di un fotogramma, usare `python devtools/noir/inspect-director-score.py MOVIE --frame N`. Le prove hanno confrontato `JO001.DIR` al frame 148, `MB201202.DIR` al frame 79 e `CT604606.DIR` al frame 188 con i rispettivi log di Director. Gli script riportati sono 96, 41 e 96, tutti nel cast 1. L'eseguibile `NOIR.EXE` viene rifiutato come archivio non supportato.

### Indizio del magazzino nel caso di Charlie

Usare `devtools/noir/charlie-calendar.scenario` con il salvataggio ottenuto all'ingresso di `CT604606.DIR`. Lo scenario interagisce con il laboratorio dopo il filmato di Charlie, esamina il calendario e registra l'indirizzo del magazzino. La cattura `lab-calendar-clue` mostra l'indizio. Aggiungere `294000 key f8` e `296000 click 218 403` per scrivere il salvataggio. Il file prodotto misura 333 byte e riporta due voci del diario. Il salvataggio all'ingresso del laboratorio ne riporta zero. In una directory di prova nuova, F7 con `office-load.scenario` e il file incorporato ha ripristinato il fotogramma del calendario. Aggiungendo `201000 key f8` e `203000 click 218 403`, il secondo replay ha riscritto un file identico byte per byte (`0fe8c36238ea2c84d8acd61ae75683aca0c131da539592c7740202da4e42ff78`).

### Arrivo all'Eastern Pacific Warehouse

Usare `devtools/noir/charlie-warehouse.scenario` con il salvataggio del calendario, la baseline da 200 secondi e `splice --tail 6000 --extend-idle --embed-save PATH`. Il replay passa alla difficoltà facile con il comando nativo del gioco e conferma i messaggi nella finestra di dialogo. Il calendario in questa modalità permette di selezionare la destinazione. ScummVM riproduce il viaggio e carica `WH620.DIR` (CD 1). La cattura `warehouse-arrival` mostra il camion davanti al magazzino. In difficoltà media, `charlie-medium-map.scenario` parte dalla mappa in ufficio con l’indirizzo del calendario già registrato. Apre il settore del magazzino, riproduce il viaggio 350 e salva al frame 26 di `WH620.DIR` (ID 150) con `gGamePlay=2` e `gCalendarAddress=1`.

### Freno del camion e accesso alla finestra

Usare `devtools/noir/warehouse-brake.scenario` con il salvataggio del calendario di Charlie. Lo scenario ripete il viaggio a difficoltà facile, apre la portiera e aziona il freno. In `WH620.DIR` il clic esegue lo script 82 e l'animazione sposta il camion. Il salvataggio scritto dopo lo spostamento misura 335 byte e registra il frame 222.

Con il salvataggio del camion già spostato, `devtools/noir/warehouse-window.scenario` ripristina lo stesso fotogramma, sale sul camion e carica `WH620625.DIR` in corrispondenza della finestra. SHA-256 dei PNG dopo il salvataggio e dopo il ripristino `96cf72336447ad91f3733c62d4a4de7a811cca168df4a4732ac5a21b44825bd7`.

Il runner `devtools/noir/Run-HeadlessReplay.ps1` prepara una directory isolata, esegue il replay e verifica la sequenza dei filmati attesi e la presenza delle catture. Dal checkout di ScummVM con la patch del recorder applicata, configurazione e baseline da 200 secondi già disponibili, la prova si avvia con questi parametri.

```powershell
& ./devtools/noir/Run-HeadlessReplay.ps1 -ScummVM ./noir-build/recorder/scummvm.exe `
    -Configuration $config -Baseline $baseline -ScratchDirectory $scratch `
    -Scenario ./devtools/noir/warehouse-window.scenario -EmbedSave $truckSave `
    -ExtendIdle -ExpectedMovie 'WH620.DIR','WH620625.DIR' `
    -ExpectedScreenshot 'truck-window-after-load.png','warehouse-window-entry.png'
```

Il runner usa Python e un binario con Event Recorder. Se lo si avvia dal repository delle patch, passare a `-RecorderTool` il percorso del `devtools/event_recorder_tool.py` aggiornato nel checkout di ScummVM. `-ExtraPath` indica, se necessario, la cartella dei temi. `-DumpScripts` salva gli script originali soltanto nella directory di prova. Il runner ha superato la prova con un salvataggio incorporato e ha segnalato una cattura attesa mancante in una prova negativa.

### Contatore Geiger, polizza di carico e porto

Aggiungere `225000 key f8` e `227000 click 218 403` a `warehouse-window.scenario` per salvare prima di salire attraverso la finestra. Con questo salvataggio, `devtools/noir/warehouse-geiger.scenario` entra nel magazzino, apre la cassetta degli attrezzi, accende il contatore Geiger e lo raccoglie. Lo script 66 gestisce l'accensione e lo script 68 il ritiro. F8 scrive un salvataggio al frame 95 di `WH620625.DIR` con Geiger acceso e raccolto e con lo stato del camion conservato.

Usare quel salvataggio con `devtools/noir/warehouse-to-harbor.scenario`. Il replay legge la polizza di carico, esegue lo script 42, seleziona il viaggio previsto a difficoltà facile, riproduce il filmato e carica `CS630.DIR`. F8 ha prodotto un salvataggio da 335 byte al frame 5, con tre voci del diario. Nel file risultano registrati l'indizio della polizza, il camion spostato e il Geiger acceso e raccolto. SHA-256 della cattura `harbor-saved` `9c9344f01e6ea665a93563c4a23240c0b28834c3e7d2d40e9473f53752cb96fb`.

### Ripristino al porto e accesso alla zona di carico

Incorporare il salvataggio del porto in `devtools/noir/harbor-to-cargo.scenario`. Attendere, nell'ordine, `CS630.DIR` e `CS631.DIR`, e le catture `cargo-after-load.png` e `cargo-entry.png`. La cattura `cargo-after-load.png` coincide byte per byte con `harbor-saved.png`. Il percorso prosegue sulla nave e F8 salva al frame 4 del filmato `CS631.DIR` (ID 51), con le tre voci del diario e gli oggetti precedenti. È stato ripetuto anche il ripristino del camion prima dell'accesso alla finestra.

### Puntatore nell’ufficio

Con la baseline di 200 secondi, `noir-cursor-office.scenario` passa dal puntatore normale alla freccia di avanzamento, alla lente sull’interfono, alla freccia di ritorno e alla mano sopra la torcia. Passare a `Run-HeadlessReplay.ps1` il parametro `-ExpectedCursor '2/26:2/27','2/20:2/21','2/29:2/30','2/23:2/24'`. Ogni valore indica `libreria/membro:libreria/maschera`. Il runner verifica l’ordine dei cursori e l’assenza di errori per le loro bitmap. Il replay raccoglie la torcia con lo script originale e salva al frame 313 di `JO001002.DIR` con `gGamePlay=2`, `gGotFlash=1` e la voce 72 del diario.

A parità di replay, la build precedente ha segnalato 1.170 richieste di bitmap irrisolte. La build corretta ha risolto tutte le richieste. Una build diagnostica ha rilevato l’invio al backend di quattro cursori visibili e distinti da 16 × 16, ciascuno con il proprio punto attivo e pixel trasparenti. Le normali catture del recorder mostrano la scena. I cursor bitmap e i salvataggi della prova restano locali. Il salvataggio della torcia è identico prima e dopo la correzione.

`noir-cursor-difficulty.scenario` verifica la lente sull’interfono in modalità media, seleziona la modalità difficile con il comando nativo e ripete il passaggio sullo stesso punto. Dopo il cambio, il log mostra le frecce di navigazione e la lente scompare secondo lo script originale. F8 registra `gGamePlay=3`.

### Torcia nell’ufficio

Con la baseline da 200 secondi, `devtools/noir/office-flashlight-drawer.scenario` apre il cassetto e salva al frame 309 di `JO001002.DIR`. Incorporare quel file in `devtools/noir/office-flashlight-pickup.scenario`. Dopo F7 il clic sulla torcia attiva lo script 187. Il salvataggio successivo è al frame 301, con `gGotFlash=1` e la voce 72 nel diario. Il tentativo di ritiro durante la prima visita al cassetto non ha eseguito lo script 187. Il replay verificato lo esegue dopo il caricamento.

Per verificare il ritiro della torcia alla prima visita, usare `office-flashlight-protected-input.scenario` direttamente dalla baseline. Il comando `modal on` del replay conserva il clic quando il gioco ridisegna prima del prossimo polling. Lo script originale 187 raccoglie la torcia e F8 salva al frame 313 di `JO001002.DIR` con `gGotFlash=1` e la voce 72 del diario. In una prova con la stessa attesa e senza protezione, il replay aveva saltato il clic e conservato il frame 309 a cassetto aperto.

Con il salvataggio della torcia al frame 301, `devtools/noir/flashlight-to-intercom.scenario` torna all’interfono e riceve il messaggio. F8 salva al frame 103 di `JO001002.DIR`, con la torcia e la voce del diario ancora presenti.

Usare il salvataggio dopo l’interfono in `devtools/noir/flashlight-to-chinatown.scenario`. Il percorso esce dalla scrivania, raggiunge la mappa attraverso `JO001003.DIR` e passa da `MOVIES.DIR` a `CT601.DIR`. F8 salva al frame 10 di `CT601.DIR` (ID 60) con la torcia e la voce 72 del diario.

### Accesso alla stiva

Incorporare il salvataggio di `harbor-to-cargo.scenario` in `devtools/noir/cargo-to-hold.scenario`. Attendere `CS631.DIR` e `CS634.DIR` e le catture `hold-after-load.png`, `hold-entry.png` e `hold-saved.png`. La scena ripristinata coincide con `cargo-saved.png`. F8 salva al frame 9 di `CS634.DIR` (ID 53).

Incorporare questo salvataggio in `devtools/noir/hold-to-interior.scenario`. Attendere `CS634.DIR` e `CS633.DIR` e la cattura `cargo-interior-entry.png`. Il percorso attraversa la nave ed entra nella stiva con lo script 82. `cargo-interior-after-load.png` coincide con `hold-saved.png`. F8 salva nella stiva al frame 24 di `CS633.DIR` (ID 52), con tre voci del diario. Questo percorso ha raggiunto la stiva buia con il Geiger raccolto.

### Conclusione del caso di Charlie

Per raggiungere la stiva illuminata, usare il salvataggio di `flashlight-to-chinatown.scenario` come ingresso di `chinatown-den.scenario`. Proseguire con `charlie-calendar.scenario`, `warehouse-brake.scenario`, `warehouse-window.scenario`, `warehouse-geiger.scenario`, `warehouse-to-harbor.scenario`, `harbor-to-cargo.scenario`, `cargo-to-hold.scenario` e `hold-to-interior.scenario`. Usare i comandi F8 indicati sopra negli scenari privi di salvataggio automatico e incorporare in ogni replay il salvataggio del precedente. Tutti i salvataggi del percorso conservano `gGotFlash=1` e la voce 72 del diario. L’arrivo nella stiva con la torcia salva al frame 19 di `CS633.DIR`.

- `cargo-clue.scenario` usa il Geiger ed esamina il carico. Gli script 82 e 89 registrano l’indizio e la voce 21 del diario. F8 salva al frame 136 di `CS633.DIR`.
- `cargo-lower-hold.scenario` sfrutta l’indizio per aprire il passaggio. Attendere `CS633.DIR` e `CS635.DIR`. F8 salva al frame 9 di `CS635.DIR` (ID 54).
- `charlie-outcome.scenario` aziona il comando della scena. Lo script 60 avvia il filmato di conclusione. La sequenza passa da `CS635.DIR` a `MOVIES.DIR` e quindi torna in `JO001002.DIR`. La cattura `charlie-outcome-return.png` mostra il giornale con il titolo e il sottotitolo in italiano. F8 salva al frame 47, con `gChineseWin=1`, cinque indizi precedenti e la voce 10 del diario. Il replay usa salvataggi prodotti dal gioco lungo l’intero percorso.

### Caso Charlie a difficoltà media

Partire dal salvataggio di `charlie-medium-map.scenario`, prodotto senza cambiare la difficoltà iniziale. Eseguire `warehouse-medium-brake.scenario`, `warehouse-medium-window.scenario`, `warehouse-geiger.scenario` e `warehouse-medium-slip.scenario` concatenando i salvataggi nativi. La polizza viene esaminata e richiusa. Il salvataggio registra il Geiger acceso, la torcia e l’indizio della polizza.

Il collegamento diretto dalla polizza al porto è disponibile a difficoltà facile. In media, `warehouse-medium-taxi.scenario` esce dalla finestra, chiama il taxi dalla cabina e salva davanti all’auto. `warehouse-medium-cab.scenario` torna all’ufficio. `warehouse-medium-map-harbor.scenario` apre la cartella di Charlie e seleziona i cantieri navali sulla mappa. Il salvataggio all’arrivo è `NOIRSAVED 5 50 4`.

Proseguire con `harbor-to-cargo`, `cargo-to-hold`, `hold-to-interior`, `cargo-clue`, `cargo-lower-hold` e `charlie-outcome`. Il salvataggio di conclusione è `NOIRSAVED 47 21 6`. Registra `gChineseWin=1` e `gGamePlay=2`. Tutti i salvataggi intermedi sono stati prodotti da F8 e conservano la difficoltà media.

### Radio e viaggio alle scuderie di Santa Anita

Incorporare il salvataggio di `charlie-outcome.scenario` in `charlie-to-office-radio.scenario`. Il percorso chiude il giornale, raggiunge la radio e fa partire il bollettino su Agnes con lo script 91. F8 salva al frame 164 di `JO001002.DIR` con `gHeardRadio=1` e `gChineseWin=1`.

Usare questo salvataggio con `office-map-racetrack.scenario`. Attendere `JO001003.DIR`, `MOVIES.DIR` e `ST101102.DIR`. Il replay seleziona Santa Anita dalla mappa e salva all’arrivo al frame 20 (ID 130). Incorporare il file in `racetrack-stables.scenario` per aprire il portone e raggiungere `ST102103.DIR`. F8 salva l’ingresso al frame 14 (ID 131) con i sei indizi precedenti.

### Indizi di Pegasus e viaggio alla villa Winthrop

Incorporare il salvataggio di `racetrack-stables.scenario` in `stables-to-eddie.scenario`. Il percorso visita il box di Pegasus e avvia il filmato di Eddie. Attendere `ST102103.DIR`, `MOVIES.DIR` e di nuovo `ST102103.DIR`. Il replay lascia terminare il filmato. F8 salva al frame 52 con la voce 15 del diario. Le tre catture durante il filmato mostrano fotogrammi diversi.

Con quel salvataggio, `pegasus-syringe.scenario` apre il lucchetto e la porta del box, accende la luce e trova la siringa. Lo script 112 registra l’indizio. F8 salva al frame 171 con la voce 47 del diario.

Incorporare il salvataggio della siringa in `pegasus-to-winthrop.scenario`. Il percorso esamina i documenti del box e, in modalità facile, sceglie la villa dalla schermata dell’indizio. Attendere `ST102103.DIR`, `MOVIES.DIR` e `WM110.DIR`. F8 salva al frame 5 della villa (ID 160) con dieci voci del diario.

### Ingresso nella villa Winthrop e contratto

Usare il salvataggio ottenuto con `pegasus-to-winthrop.scenario` in `winthrop-enter-window.scenario`. Il percorso apre il cancello, attende che la torre si spenga e apre la finestra. Attendere `WM110.DIR` e `WM113.DIR`. F8 salva nel salotto al frame 12 di `WM113.DIR` (ID 161).

Incorporare questo salvataggio in `winthrop-to-hall.scenario` per raggiungere il corridoio. F8 salva al frame 29 di `WM116117.DIR` (ID 162). Usare il file con `winthrop-contract.scenario`. Il replay accende la luce dello studio, apre il cassetto e raggiunge il contratto. Lo script 130 imposta `gGotContract=1`. F8 salva al frame 223 di `WM116117.DIR` con i dieci indizi precedenti.

Incorporare il salvataggio del contratto in `winthrop-contract-to-maid.scenario`. Il percorso registra la voce 37 del diario, raggiunge la porta di servizio e riproduce il colloquio del personale. Attendere `WM116117.DIR`, `MOVIES.DIR` e di nuovo `WM116117.DIR`. F8 salva al frame 48, con `gGotContract=1`, `gSawMaid=1` e la voce 67 del diario.

### Dalla villa a Manorwood

Usare `winthrop-taxi.scenario` con il salvataggio ottenuto dopo il colloquio alla villa. Attendere `WM116117.DIR`, `WM113.DIR`, `WM110.DIR` e `JO001.DIR`. Il percorso esce dalla finestra e torna in taxi. F8 salva al frame 148 in `JO001.DIR` con dodici voci del diario.

Incorporare questo salvataggio in `office-map-manorwood.scenario`. Attendere `JO001.DIR`, `JO001003.DIR`, `MOVIES.DIR` e `SH120.DIR`. F8 salva all’arrivo a Manorwood, al frame 5 (ID 120). Il contratto e il colloquio del personale restano registrati.

### Guardiano di Manorwood e bottiglia

Incorporare il salvataggio ottenuto con `office-map-manorwood.scenario` in `manorwood-watchman.scenario`. Il percorso raggiunge la porta e riproduce il filmato del guardiano. F8 salva al frame 137 di `SH120.DIR` con `gInfoSurlyGuard=1` e `gVisitManorWood=1`.

Usare il file con `manorwood-bus.scenario`. Il replay sale sul bus e torna in `JO001.DIR`. F8 salva al frame 148 con `gPhoneRinging=1`. Lo scenario `office-bottle.scenario` apre e illumina il ripostiglio usando quel salvataggio. Lo script 18 registra il ritiro della bottiglia e F8 salva al frame 30 di `JO001003.DIR` (ID 22), con `gGotBottle=1` e la voce 71 del diario.

Incorporare questo salvataggio in `bottle-to-manorwood.scenario`. Il percorso torna alla mappa, riproduce il viaggio, apre l’ingresso e passa da `SH120.DIR` a `SH121122.DIR`. F8 salva al frame 207 di `SH121122.DIR` (ID 121) con la bottiglia e le tredici voci del diario.

### Conclusione del caso Pegasus

Incorporare il salvataggio di `bottle-to-manorwood.scenario` in `pollock-vial-and-call.scenario`. Il percorso apre il cassetto, raccoglie la fiala e risponde al telefono. F8 salva al frame 127 di `SH121122.DIR` con `gGotVial=1`, `gPollockWarning=1` e la voce 51 del diario.

Con quel salvataggio, `pegasus-outcome.scenario` entra nel ripostiglio e attiva lo script 119. Il replay passa da `SH121122.DIR` a `MOVIES.DIR`, lascia terminare il filmato e torna nell’ufficio in `JO001002.DIR`. F8 salva al frame 77 con `gWinthropWin=1`, `gChineseWin=1` e quindici voci del diario, inclusa la 58. Tutti i salvataggi del percorso sono prodotti dal gioco.

### Casa di Max

Dal salvataggio dopo il taxi, `office-map-max.scenario` usa il riquadro di Max e raggiunge `MA221.DIR` (ID 90). F8 salva al frame 116. Lo scenario `max-apartment.scenario` attraversa le scale di servizio e passa a `MA226228.DIR`. F8 salva al frame 24 (ID 91) con `gVisitMax=1`. I nomi delle destinazioni seguono lo stato di gioco osservato nei filmati originali.

Incorporare il salvataggio di `pegasus-outcome.scenario` in `office-desk-keys.scenario`. Il replay apre il cassetto e raccoglie le due chiavi. F8 salva al frame 287 di `JO001002.DIR` con `gGotAptKey=1`, `gGotBaggageKey=1` e le voci 76 e 75 del diario.

Usare questo salvataggio con `office-keys-to-max.scenario`. Il replay sale alla mappa e salva al frame 116 di `MA221.DIR`. Il replay successivo con `max-apartment.scenario` salva al frame 24 di `MA226228.DIR` e conserva le chiavi, i due esiti e le diciassette voci del diario.

Usare il salvataggio dell’appartamento con max-first-clues.scenario. Il replay legge il biglietto di Watkins ed esamina il portafoglio. F8 salva al frame 156 di MA226228.DIR con diciannove voci del diario, incluse la 54 e la 29.

Incorporare questo salvataggio in `max-call.scenario`. Il replay riaggancia la cornetta e attende la telefonata. F8 salva al frame 106 di `MA226228.DIR` con `gMaxPhoneReady=1`, `gMaxIncomingCall=1` e `gSawWatkinsNote=1`. Con quel salvataggio, `max-adjoining-room.scenario` attraversa la porta e salva nel corridoio al frame 36 di `MA227228.DIR` (ID 92).

### Union Station

Dopo la telefonata, usare il salvataggio del corridoio con `max-ticket-to-station.scenario`. Il percorso esamina il cestino e, a difficoltà facile, riproduce il viaggio verso `US230232.DIR`. F8 salva al frame 78 (ID 140) con `gBasketSearch=1` e la chiave del deposito.

Lo scenario `station-to-locker-hall.scenario` attraversa il primo atrio e salva al frame 19 di `US235237.DIR` (ID 141). Usare il file con `station-locker.scenario` per aprire con la chiave l’armadietto 135 e leggere il foglio. F8 salva al frame 25 di `US235237.DIR`, con `gBaggageLockerView=1` e la voce 24 del diario.

Usare il salvataggio dell’armadietto con `station-to-platform.scenario`. F8 salva al frame 19 di `US235238.DIR` (ID 142). Lo scenario `station-conductor.scenario` usa il file del binario, avvia il filmato 340 con lo script 41, lascia terminare il filmato e salva al frame 41 di `JO001002.DIR`, con la voce 49 del diario.

`max-outcome.scenario` carica il salvataggio dopo il filmato e attiva lo script 26 in ufficio. F8 salva al frame 11 con `gMaxWin=1`, `gChineseWin=1`, `gWinthropWin=1` e ventuno voci del diario.

### Appartamento di Joan

Usare il salvataggio di `max-outcome.scenario` con `office-map-joan.scenario`. Il percorso usa la mappa, riproduce il viaggio e salva al frame 5 di `JA520.DIR` (ID 80). La chiave resta registrata con `gGotAptKey=1`.

Con quel salvataggio, `joan-elevator.scenario` raggiunge e usa la serratura. F8 salva al frame 56 di `JA523.DIR` (ID 82) con `gJoanElevatorLobby=0`. Usare lo scenario `joan-apartment.scenario` per aprire le porte, entrare nell’appartamento e salvare al frame 29 di `JA525.DIR` (ID 83).

Incorporare questo salvataggio in `joan-diary.scenario`. Il replay apre il cassetto accanto al telefono e legge il diario. F8 salva al frame 147 di `JA525.DIR` con `gViewedDiary=1` e la voce 23 del diario.

Incorporare il salvataggio del diario in `joan-to-bath.scenario`. Il replay attraversa le stanze e salva al frame 29 di `JA522527.DIR` (ID 81). Usare il file con `joan-letters-to-watkins.scenario` per leggere le lettere. A difficoltà facile, le lettere permettono di viaggiare alla casa di Watkins. F8 salva al frame 10 di `WR530.DIR` (ID 170) con `gViewedLoveLetters=1` e la voce 53 del diario.

### Colloquio con Watkins e Bradbury

`watkins-confession.scenario` usa il salvataggio di `WR530.DIR` con `gViewedLoveLetters=1` e `gMaxWin=1`. Il replay raggiunge la porta di Watkins, avvia il filmato 370 e lo lascia terminare. F8 salva al frame 148 di `JO001.DIR` (ID 20) con `gVisitWatkinsRes=1` e la voce 52 del diario.

Con quel salvataggio, `office-map-bradbury.scenario` usa la mappa e salva al frame 27 di `BB501502.DIR` (ID 40). `bradbury-entrance.scenario` entra nel palazzo e salva alla base delle scale, al frame 19 di `BB502B.DIR` (ID 41).

Usare il salvataggio alla base delle scale con `bradbury-fifth-floor.scenario`. F8 salva al frame 9 di `BB505A.DIR` (ID 43). Con quel file, `bradbury-west-hall.scenario` salva al frame 181 di `BB504505.DIR` (ID 42).

`bradbury-lock-monday.scenario` usa il salvataggio del corridoio e una registrazione di base con data di lunedì. Il gioco legge il giorno della settimana dalla data registrata. Il replay attiva la combinazione del lunedì, apre lo studio e salva al frame 5 di `WO510A.DIR` (ID 45) con la voce 30 del diario.

Usare il salvataggio all’ingresso dello studio con `bradbury-office-light.scenario`. F8 salva al frame 35 di `WO510B.DIR` (ID 46) con `gWatkinsLightsOn=1`. Il replay `bradbury-vault-without-codes.scenario` apre lo sportello, aziona le tre manopole e prova la ruota. La cassaforte resta chiusa con `gGotBookCodes=0`. F8 salva nel corridoio al frame 9 di `BB504505.DIR`.

Usare il salvataggio del corridoio con `bradbury-to-roof.scenario`. Il percorso apre le scale superiori e F8 salva al frame 4 di `BB506507.DIR` (ID 44). `bradbury-skylight.scenario` esamina il lucernario e salva al frame 119 con `gRoofReturn=1` e la voce 43 del diario.

Incorporare il salvataggio del tetto in `bradbury-roof-to-office.scenario`. Il replay scende, attraversa i piani e torna in taxi. F8 salva al frame 148 di `JO001.DIR` con `gRoofReturn=1` e ventisei voci del diario.

### Prima visita ad Agnes

Usare il salvataggio di `bradbury-roof-to-office.scenario` con `office-map-agnes.scenario`. F8 salva al frame 26 di `AS301.DIR` (ID 30) con `gRoofReturn=1`. Lo scenario `agnes-first-entry.scenario` apre il cancello, raggiunge la porta e lascia terminare il filmato di accoglienza. F8 salva al frame 31 di `AS302304.DIR` (ID 31).

Incorporare questo salvataggio in `agnes-niles-photo.scenario`. Il replay lascia terminare i due filmati della visita e prende il ritratto di Niles tra i due filmati. F8 salva al frame 147 di `AS301.DIR` con `gGotNilesPhoto=1`, `gRoofReturn=1` e la voce 77 del diario.

Usare il salvataggio del ritratto con `agnes-first-taxi.scenario`. Il replay attraversa il giardino e torna in taxi. F8 salva al frame 148 di `JO001.DIR` con `gPhoneRinging=1`. Con quel salvataggio, `agnes-office-call.scenario` raggiunge il telefono in `JOPHONE.DIR` e risponde. F8 salva al frame 93 di `JO001002.DIR` con `gPhoneRinging=0` e conserva il ritratto e il lucernario.

### Seconda visita al Bradbury

Usare il salvataggio di `agnes-office-call.scenario` con `bradbury-second-visit.scenario` e la data di lunedì. Il replay torna allo studio e attende il telefono. F8 salva al frame 63 di `WO510B.DIR` con `gIncomingCall=1`.

Incorporare questo salvataggio in `bradbury-book-cutscene.scenario`. Il replay risponde, spegne la luce e raggiunge il ripostiglio. Riproduce il filmato 240 fino al ritorno al frame 60 di `WO510A.DIR`, con `gHereComesWoTan=1`, `gNaziGotBook=1` e la voce 63 del diario.

Usare quel salvataggio con `bradbury-after-book-call.scenario`. Il replay riaccende la luce e risponde alla seconda telefonata. F8 salva al frame 63 di `WO510B.DIR` con `gIncomingCall=0` e conserva il furto del libro.

Usare il salvataggio dopo la seconda telefonata con `bradbury-after-book-return.scenario`. Il replay spegne la luce e torna in taxi. F8 salva al frame 148 di `JO001.DIR` con `gWatkinsLightsOn=0` e `gNaziGotBook=1`.

### Cassaforte di Slayton

Usare questo salvataggio con `office-safe-combo.scenario`. La combinazione è in un foglio nel cassetto della scrivania. F8 salva al frame 329 di `JO001002.DIR` con `gSafeCombo=1` e la voce 39 del diario.

Incorporare questo salvataggio in `office-safe-book.scenario`. Il replay apre la cassaforte e legge il libro di Max. F8 salva al frame 45 di `JO001.DIR` con `gGotBook=1`, `gBookStoreClosed=0` e la voce 3 del diario. Usare il salvataggio con `office-safe-reel.scenario` per raccogliere la bobina e il contante. F8 salva allo stesso frame con `gFilmReel=1`, `gGotCash=1` e la voce 78 del diario.

### Libreria di Mannie aperta

Usare il salvataggio di `office-safe-reel.scenario` con `office-to-mannie.scenario`. Il replay attraversa agenzia, scale e strada con `gBookStoreClosed=0` e salva al frame 26 di `MB201202.DIR` (ID 100).

Incorporare questo salvataggio in `mannie-book-codes.scenario`. Il replay entra nella libreria, lascia terminare il colloquio, esamina entrambi i libri e riproduce il filmato 304. F8 salva al frame 156 di `MB201202.DIR` con `gGotBookCodes=1` e le voci 4 e 5 del diario.

Usare il salvataggio di `mannie-book-codes.scenario` con `mannie-rear-entry.scenario`. Il replay attraversa il retro e salva al frame 9 di `MB202206.DIR` (ID 101) con `gExploreBookStore=1` e la voce 44 del diario.

Con quel salvataggio, `mannie-secret-room.scenario` aziona la leva, sposta lo scaffale e salva al frame 43 di `MB207.DIR` (ID 102) con la voce 27. `mannie-map-room-clues.scenario` esamina tre indizi nella stanza e salva al frame 182 con le voci 34, 32 e 33 del diario.

Incorporare il salvataggio della stanza segreta in `mannie-return.scenario`. Il replay attraversa il retro, torna in strada e raggiunge la porta di Slayton passando per le scale. F8 salva al frame 148 di `JO001.DIR` con `gGotBookCodes=1`, `gPhoneRinging=1` e trentotto voci del diario.

### Cassaforte del Bradbury

Usare il rientro di `mannie-return.scenario` con `watkins-with-codes.scenario` e la data di lunedì. Il percorso risponde al telefono, torna al Bradbury, apre lo studio e riaccende la luce. F8 salva al frame 35 di `WO510B.DIR` con `gGotBookCodes=1`.

Con quel salvataggio, `watkins-vault-open.scenario` ruota le tre manopole e apre la cassaforte. F8 salva al frame 163 di `WO511.DIR` (ID 47). Con `watkins-vault-clues.scenario`, F8 salva al frame 124 con `gGotPaperClip=1`, `gSawJoanPic=1`, `gVisitVault=1` e `gIncomingCall=1`.

### Esiti del caso Watkins

Usare il salvataggio del telefono con `watkins-outcome.scenario`. Il replay risponde al telefono, raggiunge gli ingranaggi, usa la graffetta e attende la conclusione originale. F8 salva al frame 11 di `JO001002.DIR` con `gWatkinsWin=1`, `gLatestHeadline=2`, `gMayorCall=1` e la voce 14 del diario.

Con il medesimo salvataggio del telefono, `watkins-vault-timeout.scenario` attende davanti alla porta senza usare la graffetta. Il replay raggiunge la schermata `GameLoose` e salva al frame 446 di `JO001002.DIR` con `gNaziVictory=1`, `gWatkinsWin=0` e la voce 55 del diario.

Con lo stesso salvataggio del telefono, `watkins-medium-outcome.scenario` e `watkins-hard-outcome.scenario` selezionano la difficoltà tramite il comando del gioco prima di rispondere. Entrambi completano la sequenza della cassaforte. F8 salva al frame 11 di `JO001002.DIR` con `gWatkinsWin=1`, `gNaziVictory=0` e rispettivamente `gGamePlay=2` e `gGamePlay=3`.

### Fotografia di Alicia e proiettore

Usare il salvataggio di `watkins-outcome.scenario` con `alicia-photo.scenario`. Il replay apre il fascicolo nella scrivania e raccoglie la fotografia. F8 salva al frame 421 di `JO001002.DIR` con `gGotAliciaPhoto=1` e la voce 81 del diario.

Per preparare anche l’accesso laterale allo Scheherazade, usare `alicia-photo-and-matchbook.scenario` a partire da `watkins-outcome.scenario`. Il percorso esamina la scatola di fiammiferi nel cassetto centrale e raccoglie la fotografia. F8 salva al frame 421 di `JO001002.DIR` con `gSawMatchBook=1`, `gGotAliciaPhoto=1` e le voci 28 e 81 del diario. Lo scenario del filmato domestico funziona anche con questo salvataggio.

Con il salvataggio della fotografia, `alicia-home-movie.scenario` installa la bobina, accende il proiettore e scopre lo schermo. Il replay attende il filmato 220 e salva al frame 102 di `JO001003.DIR` (ID 22) con `gHomeMovie=1`, `gFilmReel=0` e la voce 64 del diario.

Con il salvataggio del filmato domestico, `alicia-to-scheherazade.scenario` apre la valigetta, registra l’IOU, apre la mappa e riproduce il viaggio. F8 salva al frame 11 di `SC401.DIR` (ID 110) con `gGotIOU=1` e la voce 74 del diario.

Usare il salvataggio del filmato domestico ottenuto dopo aver esaminato la scatola di fiammiferi con `alicia-bartender.scenario`. Il replay prende l’IOU, raggiunge lo Scheherazade, bussa con il codice e mostra la fotografia al barista. Attende la fine del filmato 311 e salva al frame 75 di `SC402.DIR` (ID 111) con `gBartenderSawAlicia=1`, `gGotIOU=1` e la voce 1 del diario.

Usare il salvataggio del barista con `alicia-club-main.scenario`. Il replay legge la locandina, esce dalla porta laterale e raggiunge l’ingresso principale. Con l’IOU, i contanti e il diario già letto, riproduce il filmato 314. F8 salva al frame 62 di `SC404405.DIR` (ID 112) con `gVillaExplore=1` e la voce 25 del diario.

Usare il salvataggio del portiere con `alicia-mirror-film.scenario`. Il replay visita la suite, sposta il drappo, passa nella stanza degli specchi e usa i comandi. Attende la fine della sequenza sonora prima di uscire e riproduce il filmato 318. F8 salva al frame 164 di `JO001002.DIR` con `gVisitSuite=1`, `gSawMirrorRoom=1` e le voci 42 e 31 del diario.

### Esito del caso Alicia

Usare il salvataggio della radio con `alicia-map-joan.scenario`. Il percorso raggiunge la mappa e salva al frame 5 di `JA520.DIR` (ID 80), con la chiave e gli indizi della stanza degli specchi.

Con il salvataggio all’arrivo, `alicia-outcome.scenario` usa l’ascensore e apre l’appartamento di Joan. Il replay trova la spilla nell’armadio, riproduce il filmato 281 e legge il giornale in ufficio. F8 salva al frame 11 di `JO001002.DIR` con `gAliciaWin=1`, `gLatestHeadline=3`, la voce 22 del diario e i quattro esiti precedenti.

### Telefonate del sindaco e di Agnes

Usare il salvataggio al giornale di Alicia con `agnes-second-call.scenario`. Il replay esce dalla porta dell’ufficio e rientra dal pianerottolo per attivare la telefonata del sindaco. Ripete il percorso per ricevere la chiamata di Agnes. F8 salva al frame 93 di `JO001002.DIR` con `gMayorCall=0`, `gAgnesCall=1`, il ritratto di Niles e cinque esiti.

### Ritorno alla villa di Agnes

Usare il salvataggio della telefonata con `agnes-bedroom-return.scenario`. Il replay usa la mappa, torna al portone della villa e riproduce il filmato 231. F8 salva nella camera al frame 79 di `AS302304.DIR` (ID 31).

Usare quel salvataggio con `agnes-ransom-note.scenario`. Il replay esamina la scena della camera e attende il filmato 234. Apre il foglio e lascia terminare il filmato 235. F8 salva all’esterno al frame 147 di `AS301.DIR` (ID 30) con `gGotRansomNote=1` e la voce 79 del diario.

### Registratore e osservatorio

Usare il salvataggio del riscatto con `agnes-recorder.scenario`. Il replay prende il taxi, risponde al telefono, apre la cassaforte e recupera il filo di Agnes. Usa il registratore e lascia terminare il viaggio 273. F8 salva al frame 53 di `GO310.DIR` (ID 70) con `gGotWireRecorder=1` e la voce 80 del diario.

Usare il salvataggio all’arrivo con `agnes-observatory-box.scenario`. Il replay entra nell’osservatorio, raggiunge gli ambienti inferiori e osserva la scatola di Wo-Tan. F8 salva al frame 151 di `GO311.DIR` (ID 71) con `gSawWoTanBox=1` e il registratore.

### Esiti del caso Agnes e finale

Usare il salvataggio della scatola con `agnes-outcome.scenario`. Il replay apre il registratore, riproduce il colloquio 270, aziona la riproduzione e attende il filmato 272. F8 salva al frame 23 di `JO001002.DIR` con `gAgnesWin=1`, `gGotThugHelp=1`, `gLatestHeadline=1`, `gNaziVictory=0`, 51 voci del diario e tutte e sei le indagini concluse.

Lo stesso salvataggio della scatola alimenta `agnes-observatory-ambush.scenario`. Il replay imbocca la diramazione dell’agguato e riproduce il filmato 271. F8 salva al frame 71 di `JO001002.DIR` con `gAgnesWin=0`, `gLatestHeadline=8`, `gGotWireRecorder=0`, `gSawWoTanBox=0` e `gGotRansomNote=1` nella modalità facile.

Usare il giornale del percorso positivo con `noir-finale.scenario`. Il replay chiude il giornale e accende la radio. Riproduce il filmato 221 (`001-99S.SMK`) e raggiunge la schermata italiana con i crediti e il pulsante per giocare ancora. F8 salva al frame 446 di `JO001002.DIR` con i sei esiti positivi e `gNaziVictory=0`. La diramazione negativa originale di Watkins raggiunge lo stesso frame con `gNaziVictory=1`.

### Diramazioni con rientro al giornale

- `charlie-tong.scenario` usa il salvataggio di `chinatown-den.scenario`. Il percorso bussa alla porta senza avere preso l’arma e riproduce il filmato 261. F8 salva al frame 57 di `JO001002.DIR` con `gChineseShootOut=1`, `gChineseWin=0` e `gLatestHeadline=7`.
- `charlie-gutter.scenario` usa il salvataggio di `harbor-to-cargo.scenario`. Il percorso segue il ponte superiore e apre la porta che attiva il filmato 250. F8 salva al frame 71 di `JO001002.DIR` con `gChineseWin=0` e `gLatestHeadline=8`.
- `pegasus-guard-outcome.scenario` usa il salvataggio di `pollock-vial-and-call-wait.scenario`. Dopo la chiamata il percorso va verso la porta secondaria senza l’arma e riproduce il filmato 321. F8 salva al frame 71 di `JO001002.DIR` con `gWinthropWin=0`, `gChineseWin=1` e `gLatestHeadline=8`. Gli indizi del percorso andato a vuoto sono rimossi secondo le regole originali.
- `mannie-gutter.scenario` parte dal salvataggio di `mannie-map-room-clues.scenario`. Il replay usa il comando della stanza segreta, riproduce il filmato 306 e salva al frame 71 di `JO001002.DIR` con trenta voci del diario.

### Riavvio e due slot

Con il salvataggio dei crediti, `noir-restart.scenario` seleziona «Sì». Il gioco ritorna al frame 148 di `JO001.DIR` e avvia una nuova partita.

Due prove separate hanno scritto da F8 il salvataggio finale come `casea.txt` e quello della nuova partita come `caseb.txt`. Il replay `noir-load-two-slots.scenario` usa entrambi con `-EmbedSave PATH_A,PATH_B`. F7 mostra i due slot, carica prima il finale e poi l’ufficio. I due PNG coincidono con le immagini di riferimento. Le intestazioni dei due file sono rispettivamente `NOIRSAVED 446 21 51` e `NOIRSAVED 148 20 0`.

### Dati dei CD in cartelle separate

Per il replay su due cartelle, impostare `path` alla cartella di dati del CD 1 con l’eseguibile italiano installato `NOIR.EXE`. Assegnare la cartella di dati del CD 2 a `-ExtraPath` dello script di replay. Conservare la sottocartella `MOVIES` in entrambe.

Con il salvataggio del filmato domestico e `alicia-to-scheherazade.scenario`, la build ha riconosciuto l’edizione italiana, caricato l’ufficio dal CD 1, riprodotto il viaggio e aperto `SC401.DIR` dal CD 2. Con entrambe le configurazioni, il filmato di viaggio comincia a 245000 ms e l’arrivo è a 259788 ms. L’immagine all’arrivo ha SHA-256 `b101c6a0c6fbcd06d471b20d636ed68ff81592ee1d50d63d5dad264e05766e23` in entrambi i replay. Il salvataggio è al frame 11 del filmato 110 con 43 voci del diario. I due percorsi erano accessibili contemporaneamente.

### Confronto con il proiettore originale e salvataggi incrociati

Il proiettore italiano è stato eseguito in una copia isolata di Windows XP a 640 × 480 e 256 colori, avviata senza finestra. Su XP il modulo Smacker a 16 bit richiede il corrispondente modulo a 32 bit. Per la sola prova nella VM è stata usata una DLL RAD compatibile già presente in un’altra installazione locale. Il comportamento di riferimento proviene dall’eseguibile e dai CD italiani. Il salvataggio, le schermate e la DLL restano locali.

- Il proiettore ha scritto un salvataggio nativo di 329 byte dall’ufficio iniziale con F8. ScummVM lo ha caricato con F7, usando il proprio prefisso nel nome del file, e ha ripristinato il frame 148 di JO001.DIR. La schermata ottenuta coincide con l’ufficio di ScummVM. Rispetto alla VM, tutti i 307.200 pixel dell’ufficio corrispondono dopo la rimappatura dei livelli di grigio misurata sulle due catture.
- Il proiettore ha accettato il salvataggio della porta della libreria scritto da ScummVM. Con i due CD inseriti in due unità, il proiettore ha comunque chiesto il CD 2 nella prima unità. Sostituendo l’immagine del CD 1 con l’immagine del CD 2 in quella stessa unità, il caricamento è proseguito fino alla porta. Dopo la rimappatura misurata nell’ufficio, la colonna sinistra della cattura di ScummVM dopo il caricamento ha uno scarto medio di 0,075 su 255 dalla cattura originale. La cattura di ScummVM al primo ingresso ha uno scarto medio di 15,158 sulla stessa colonna. Il riferimento del primo ingresso nel proiettore e le differenze di intensità nel resto della scena restano da verificare.
- Il proiettore ha caricato il salvataggio dei crediti scritto da ScummVM e ha mostrato «Vuoi giocare ancora?». Il confronto RGB diretto dei crediti ha uno scarto assoluto medio di 0,223 su 255 per canale. Il pulsante «Sì» è tornato all’ufficio iniziale anche nel proiettore.

### Decodifica e audio del finale

Una build diagnostica locale ha contato i fotogrammi della riproduzione Smacker e acquisito i campioni prima che il mixer fittizio di Event Recorder li scartasse. Il filmato finale `001-99S.SMK` raggiunge il frame 1532 su 1533, con indice da zero e senza interruzione. FFmpeg conta gli stessi 1533 fotogrammi nel file originale.

Il mixer del recorder ha prodotto PCM stereo a 22050 Hz. Cinque finestre da un secondo della traccia originale, ai secondi 5, 25, 45, 70 e 90, sono state ritrovate nel mixer allo stesso scarto temporale di circa 216,224 secondi dall’inizio del replay. La correlazione normalizzata dopo riduzione a mono e sottocampionamento è 1,0000 a quattro decimali per tutte e cinque le finestre. L’acquisizione copre l’audio del filmato finale. Il confronto con il proiettore originale resta aperto. L’eseguibile diagnostico e il PCM sono rimasti locali.

### Decodifica dei filmati dell’edizione italiana

La build diagnostica ha aperto i 61 file Smacker originali dell’installazione italiana e ha decodificato 35.072 fotogrammi. Il conteggio coincide con quello dichiarato dall’intestazione di ogni file. La prova verifica il decoder sull’intero insieme dei filmati installati. La riproduzione nel contesto delle sequenze di gioco è verificata dai replay descritti sopra.

### Uscita audio dell'introduzione

Un avvio Windows senza Event Recorder ha usato `SDL_VIDEODRIVER=dummy`, `SDL_AUDIODRIVER=disk` e `SDL_DISKAUDIOFILE` impostato a un file PCM nella cartella di prova. Il mixer ha dichiarato 44100 Hz stereo con campioni a 16 bit. La prova ha catturato 34,273 secondi, con campioni diversi da zero dal blocco del quinto secondo. Durante la cattura Director ha aperto `MOVIES.DIR`. Il risultato conferma l'uscita del mixer nella prima parte dell'introduzione. La sincronizzazione e il confronto con l'audio originale restano da verificare. Il PCM resta locale.

La suite standard passa con 424 test. Il runner CxxTest nella build separata con Event Recorder non si collega perché non include le implementazioni del recorder richieste dal backend. La verifica del recorder usa il binario di ScummVM e il playback reale.
