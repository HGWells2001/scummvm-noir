# Noir in ScummVM

Stato **INCOMPLETO**. La variante Windows italiana è stata aggiunta alla tabella del motore Director 5. La voce Windows già presente a monte è conservata. Il livello di supporto rimane sperimentale.

Su ScummVM 2026.3.0 la scansione dei dati italiani segnala una variante sconosciuta. Il detector generico legge la versione del proiettore come v5.0.0r134. La tabella usa le due firme a 5000 byte confermate sui dati locali.

La build Windows riconosce e aggiunge l'edizione italiana. Sono passati 424 test generali di ScummVM. L'avvio ha caricato lo stage e gli archivi iniziali. Con la correzione di `open` per SPLAY, la sequenza introduttiva è visibile in ScummVM. Enigmi e finali restano da verificare.

Il primo checkpoint è `27992dc9`. Il commit `834f1582c8` corregge la risoluzione di SPLAY per i target generati dal launcher. La prima scena risponde ai clic sulla scrivania, sul telefono e sul giornale.

Il confronto dei dischi ha individuato sei archivi in cui la copia locale coincide con quella del CD 2 e differisce da quella del CD 1. Le differenze negli `Lscr` sono in un campo ignorato dall'interprete. Le altre differenze vanno ancora verificate.

Il 7 dicembre la prova senza finestra ha riconosciuto l'edizione italiana e generato 18 fotogrammi iniziali. Il gestore finestre esclude le finestre nascoste dalla consegna dei tasti. Una registrazione in background di 200 secondi è arrivata all'ufficio. In riproduzione, F8 e la conferma del nome standard hanno creato un salvataggio originale di 329 byte. In una seconda riproduzione F7 ha ricaricato il file passando dalla scrivania alla scena salvata, verificata anche tramite SHA-256 del fotogramma.

L'ultima compilazione Windows riuscita del 7 dicembre include la validazione dei salvataggi italiani. Il replay ha rifiutato un salvataggio troncato e ha ripristinato la scena con il file completo. Il diario si apre dal cassetto e risponde al cambio pagina. Il replay attraversa la porta dell'ufficio dopo la sequenza dell'interfono e raggiunge l'ingresso della Tucker Detective Agency (`JO005006.DIR`). SDL fittizio permette di riprodurre le prove senza controllare il desktop.

La prova `devtools/noir/agency-stairwell.scenario` attraversa la reception e raggiunge la scala del Bradbury (`JO007.DIR`). Event Recorder elenca i salvataggi incorporati anche con la cartella di prova vuota. SDL ha catturato un segnale stereo nella prima parte dell'introduzione. Il salvataggio del vano scala si ricarica e `devtools/noir/bradbury-street.scenario` consente di scendere e passare alla strada (`JO010.DIR`). `devtools/noir/bookstore-door.scenario` raggiunge e ricarica la porta chiusa della libreria di Mannie (`MB201202.DIR`, CD 2) usando la cartella unificata. Il frame viene ripristinato. La cattura presenta una differenza di una colonna rispetto al fotogramma salvato. Riprendere dall'ufficio dopo l'interfono per verificare la mappa e il primo luogo d'indagine. Estendere poi le prove a stato degli enigmi, ripresa dei filmati e passaggio tra i due CD. Il controllo CD a monte presume una cartella unificata e le differenze fuori da `Lscr` nei sei archivi restano da qualificare. F8 ha prodotto un secondo salvataggio all'ingresso dell'agenzia e F7 ha ripristinato lo stesso fotogramma partendo dalla scrivania. La revisione locale di sviluppo da cui provengono le patch è `f0a08a47513f7438b0145e9cb2a921c95a5cf286`.

Il primo commit del repository con le sole patch di Noir è `f81395f7d661e53af13a5e3a4759be744f94d519`.
