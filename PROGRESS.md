# Noir in ScummVM

Stato **INCOMPLETO**. Il supporto sperimentale dell’edizione Windows italiana usa il runtime Director 5. La build riconosce i dati originali e riproduce l’introduzione, l’ufficio e la conclusione dei casi Charlie, Pegasus, Max e Watkins.

## Build e verifiche

Il 7 dicembre 2026 sono riuscite entrambe le build Windows, standard e con Event Recorder, alla revisione di sviluppo `00789f6adc1`. La suite standard passa con 424 test. Il recorder usa SDL con driver fittizi per riprodurre le sequenze in background. La prima parte dell’introduzione ha prodotto audio stereo a 44,1 kHz nel mixer.

## Giocabilità verificata

- Dall’ufficio si accede al diario, all’interfono, all’agenzia, alle scale del Bradbury e alla strada. Il replay raggiunge la porta chiusa della libreria di Mannie sulla cartella unificata con i dati del CD 2.
- La mappa porta a Chinatown. Il replay attraversa i vicoli e la botola, raggiunge il laboratorio, riproduce il filmato di Charlie e registra l’indirizzo del magazzino dal calendario. La modalità facile permette di viaggiare dal calendario.
- Al magazzino sono verificati il freno del camion, l’ingresso dalla finestra, il ritiro del Geiger e la lettura della polizza di carico. Il gioco riproduce il viaggio al porto e apre `CS630.DIR`.
- Il replay attraversa la nave e raggiunge la stiva. Dopo avere raccolto la torcia, si conserva la voce 72 del diario fino alla stiva illuminata in `CS633.DIR`. Il percorso esamina il carico con il Geiger, apre il passaggio verso `CS635.DIR`, riproduce il filmato di conclusione e mostra il giornale nell’ufficio. Il salvataggio registra `gChineseWin=1` e la voce 10 del diario.
- Il caricamento respinge un salvataggio troncato. L’ufficio, la scala, l’indizio del calendario, lo spostamento del camion e gli accessi alla nave sono verificati con salvataggi originali. Nel caso del porto il ripristino applica il frame assoluto dopo lo script di avvio. Il PNG ripristinato coincide con quello della scena salvata.

- Dall’ufficio dopo il caso di Charlie si accende la radio e si registra il bollettino su Agnes. La mappa consente di raggiungere Santa Anita. Il percorso apre il portone, riproduce il filmato di Eddie fino al ritorno alle scuderie, apre il box e registra l’indizio della siringa. Il replay esamina altri due documenti nel box, riproduce il viaggio e raggiunge la villa Winthrop. Passa dal cancello alla finestra, raggiunge lo studio e registra il contratto. Il filmato del personale della villa torna al corridoio e il salvataggio conserva entrambe le voci del diario. Il replay esce dalla finestra, torna in taxi e usa la mappa per viaggiare a Manorwood. Riproduce il filmato del guardiano, torna in bus e raccoglie la bottiglia dal ripostiglio. Il secondo viaggio a Manorwood permette di entrare nell’ufficio di Pollock, raccogliere la fiala e rispondere al telefono. Il replay raggiunge il ripostiglio, riproduce il filmato finale del caso Pegasus e torna all’ufficio con i due esiti registrati.

- Dopo Pegasus il replay apre il cassetto della scrivania e raccoglie le chiavi del deposito bagagli e dell’appartamento di Joan. Il tragitto dalla mappa conserva entrambe le chiavi fino all’appartamento di Max.

## Bug e punto di ripresa

Il primo tentativo del replay scartava il clic sulla torcia durante un aggiornamento dello schermo. Con la protezione del clic nel registratore, lo script originale raccoglie la torcia alla prima visita. Il salvataggio contiene la torcia e la voce 72 del diario. Il ripristino della porta della libreria presenta una differenza grafica di una colonna. La cartella unificata locale usa le varianti del CD 2 per i sei archivi in conflitto. Con due cartelle accessibili contemporaneamente, il replay verifica il filmato di viaggio e il passaggio dall’ufficio sul CD 1 allo Scheherazade sul CD 2. Restano da verificare altri percorsi con cartelle separate e il cambio fisico del disco.

Il replay ha raccolto la fotografia di Alicia, riprodotto il filmato domestico, esaminato l’IOU nella valigetta e raggiunto lo Scheherazade. `devtools/noir/alicia-to-scheherazade.scenario` salva al frame 11 di `SC401.DIR` con quattro esiti e quarantatré voci del diario. Il replay `alicia-photo-and-matchbook.scenario` registra insieme fotografia e scatola di fiammiferi, necessaria per l’ingresso laterale. Il replay `alicia-bartender.scenario` apre la porta laterale e mostra la fotografia al barista. F8 salva al frame 75 di `SC402.DIR` dopo la fine del filmato. Il replay `alicia-club-main.scenario` esamina la locandina, usa l’ingresso principale e salva al frame 62 di `SC404405.DIR` dopo il filmato del portiere. Il replay `alicia-mirror-film.scenario` visita la suite, attraversa il passaggio nascosto e usa i comandi della stanza degli specchi. Il filmato termina alla radio in ufficio, dove il salvataggio registra i due indizi. Proseguire con la spilla di Joan per Alicia e con il caso Agnes. Le verifiche di ogni scenario sono in [TESTING.md](TESTING.md). La partita completa, gli altri finali complessivi e il confronto con il proiettore originale sono ancora aperti.

## Pubblicazione

L’ultima patch del runtime verificata su GitHub è la revisione `a2ac56524d212f4ea6c0c576f8326a61bec8a99b`. Il percorso con la torcia fino a Chinatown è nella revisione `0046f953f920ed96bdd4b42fa51e43450425ca7a`. La conclusione del caso di Charlie è nella revisione `7c61b6de99906555782f2a5693ac9c02a8a2d466`. Il percorso da Santa Anita alla villa è nella revisione `3f429356844c96c30b860bc925adbe093f6e4f39`. Gli aggiornamenti si pubblicano dal checkout `D:/scummvm-noir-package` e si verificano sul ramo [main](https://github.com/HGWells2001/scummvm-noir/tree/main).
