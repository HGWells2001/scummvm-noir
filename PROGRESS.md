# Noir in ScummVM

Stato **INCOMPLETO**. Il supporto sperimentale dell’edizione Windows italiana usa il runtime Director 5. La build riconosce i dati originali e riproduce l’introduzione, l’ufficio e parte del caso di Charlie.

## Build e verifiche

Il 7 dicembre 2026 sono riuscite entrambe le build Windows, standard e con Event Recorder, alla revisione di sviluppo `00789f6adc1`. La suite standard passa con 424 test. Il recorder usa SDL con driver fittizi per riprodurre le sequenze in background. La prima parte dell’introduzione ha prodotto audio stereo a 44,1 kHz nel mixer.

## Giocabilità verificata

- Dall’ufficio si accede al diario, all’interfono, all’agenzia, alle scale del Bradbury e alla strada. Il replay raggiunge la porta chiusa della libreria di Mannie sulla cartella unificata con i dati del CD 2.
- La mappa porta a Chinatown. Il replay attraversa i vicoli e la botola, raggiunge il laboratorio, riproduce il filmato di Charlie e registra l’indirizzo del magazzino dal calendario. La modalità facile permette di viaggiare dal calendario.
- Al magazzino sono verificati il freno del camion, l’ingresso dalla finestra, il ritiro del Geiger e la lettura della polizza di carico. Il gioco riproduce il viaggio al porto e apre `CS630.DIR`.
- Il replay attraversa la nave e raggiunge la stiva buia in `CS633.DIR`. Riaccedendo al cassetto tramite F7 alla scrivania, si raccoglie la torcia e si registra la voce 72 nel diario. Il salvataggio dopo l’interfono e quello all’arrivo a Chinatown conservano la torcia.
- Il caricamento respinge un salvataggio troncato. L’ufficio, la scala, l’indizio del calendario, lo spostamento del camion e gli accessi alla nave sono verificati con salvataggi originali. Nel caso del porto il ripristino applica il frame assoluto dopo lo script di avvio. Il PNG ripristinato coincide con quello della scena salvata.

## Bug e punto di ripresa

La prima visita al cassetto apre correttamente il cassetto ma, nel replay provato, il clic sulla torcia non raggiunge lo script di ritiro. Il clic riesce dopo aver caricato il salvataggio del cassetto aperto. Il ripristino della porta della libreria presenta una differenza grafica di una colonna. Il motore cerca le risorse in una cartella unificata. Dei sei archivi in conflitto tra i dischi, la cartella locale usa le varianti del CD 2. Le differenze fuori da `Lscr` e la gestione dei dischi separati richiedono altre prove.

Riprendere dal salvataggio al frame 10 di `CT601.DIR` con la torcia, ottenuto con `devtools/noir/flashlight-to-chinatown.scenario`. Il replay con la torcia è già arrivato al calendario del laboratorio (`CT604606.DIR`, frame 25). Da quel salvataggio, riprendere con `warehouse-brake.scenario` e continuare fino alla stiva illuminata. La procedura e le verifiche di ogni scenario sono in [TESTING.md](TESTING.md). Il seguito del caso, la partita completa, i finali e il confronto con il proiettore originale sono ancora aperti.

## Pubblicazione

L’ultima patch del runtime verificata su GitHub è la revisione `a2ac56524d212f4ea6c0c576f8326a61bec8a99b`. Il percorso con la torcia fino a Chinatown è nella revisione `0046f953f920ed96bdd4b42fa51e43450425ca7a`. Gli aggiornamenti si pubblicano dal checkout `D:/scummvm-noir-package` e si verificano sul ramo [main](https://github.com/HGWells2001/scummvm-noir/tree/main).
