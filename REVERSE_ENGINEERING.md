# Formati e runtime di Noir

L'installazione locale contiene 59 file DIR nella radice, un CST e 61 filmati SMK in MOVIES. README.TXT e i file di configurazione dell'installer sono in italiano. È presente un solo CD.TXT, con valore 2. Le immagini originali sono `D:\Noir_cd 1.iso` e `D:\Noir_cd 2.iso`. L'inventario per percorso e dimensione delle risorse è coperto dalla cartella unificata. Il confronto SHA-256 ha rilevato sei DIR che differiscono dal CD 1 pur avendo lo stesso nome e la stessa dimensione.

| File | Dimensione | Evidenza |
|---|---:|---|
| NOIR.EXE | 933871 | MZ al byte 0. Il detector ScummVM riconosce un proiettore Director v5.0.0r134. MD5 dei 5000 byte finali `67b701f6f646483bb2a024ac1044c2a4`. |
| NOIR.DIR | 65446 | `XFIR` all'offset 0, lunghezza little-endian a 4, `39VM` a 8 e `pami` a 12. |
| CS630.DIR | 10458892 | Stessi tag del DIR di avvio. MD5 dei primi 5000 byte `3238aafd1ce2329340170bbbab2e074c`. |
| SHARED.CST | 91790 | `XFIR` all'offset 0, `59CM` a 8, `pami` a 12. |
| MOVIES/001-03S.SMK | 22346908 | `SMK2` all'offset 0, larghezza 320 e altezza 240 come interi little-endian agli offset 4 e 8. |

Il motore Director a monte contiene il lettore di archivi, la VM Lingo e adattamenti specifici per Noir. `game-quirks.cpp` fornisce un file di configurazione virtuale, attiva FileIO e indirizza le chiamate a SPLAY verso il decoder Smacker. `lingo-patcher.cpp` contiene una patch relativa al controllo CD di SHARED.CST. Queste sono osservazioni sul sorgente. Il comportamento di ogni adattamento sulla variante italiana richiede prove in esecuzione.

La patch corrente del controllo CD presume una cartella unificata. Il confronto SHA-256 dei 121 percorsi unici conferma che ogni risorsa locale corrisponde a una delle due immagini. Per i sei conflitti (`JO001.DIR`, `JO001003.DIR`, `JO005006.DIR`, `JO007.DIR`, `JO010.DIR`, `JOURNAL.DIR`) la cartella unificata contiene la copia del CD 2.

Negli `Lscr` modificati, l'unica differenza è il byte a offset 21 del payload. ScummVM legge l'intero campo a quell'offset come valore ignoto e lo scarta. Cambiano anche campi di altre risorse, fra cui `Lctx`, `CASt` e `VWCF`. Serve verificare se influenzano la progressione prima di trattare le due versioni come intercambiabili.

SPLAY.EXE è un eseguibile NE a 16 bit. La firma NE è all'offset `0x80`. Il programma importa le funzioni di riproduzione da SMACKW16. Il significato dei suoi argomenti rimane da confermare.

## Salvataggi dell’edizione italiana

Lo script di salvataggio in `SHARED.CST` scrive parole delimitate da spazi. L'intestazione contiene `NOIRSAVED`, il frame, l'identificatore del filmato e il numero di voci del diario. Seguono 155 campi fissi di stato e una parola per voce del diario. Il writer termina ogni parola con uno spazio. Il writer italiano aggiunge le voci del diario dopo i campi fissi. Il controllo usa il numero complessivo di parole. Il percorso FileIO `?read` con filtro `TXT` controlla la struttura prima di consegnare il file allo script, che aggiorna lo stato di gioco durante la lettura.

Al caricamento in un altro filmato, `hLoad` passa a Director un numero di frame assoluto. `CS630.DIR` avanza di quattro fotogrammi in `startMovie` durante l'entrata ordinaria. Il replay salvato al frame 5 riprendeva al frame 9. Applicando il frame assoluto dopo `startMovie` per il caricamento nativo, il replay ripristina la stessa immagine salvata.

## Cursori dell’edizione italiana

`hMCursor` chiede coppie di bitmap immagine e maschera con i numeri del vecchio cast. Le bitmap sono nella libreria esterna `Shared`, in triplette che contengono sprite da tastiera, immagine del mouse e maschera. La lente richiesta come 317/318 corrisponde a 20/21, la mano da 320/321 a 23/24 e la freccia di avanzamento da 323/324 a 26/27. Gli originali `SHARED.CST` dei due CD hanno lo stesso hash. Director applica la traduzione solo alle coppie dei cursori dell’edizione Windows italiana di Noir e usa la decodifica ordinaria delle bitmap e il punto di registrazione del cast. Lo script originale continua a decidere quale cursore usare su ciascuna area.

## Frame e script dello score

`devtools/noir/inspect-director-score.py` elenca le etichette e l'identificatore dello script principale dei filmati Director 5 non compressi di Noir. L'`imap` punta a `mmap` (offset assoluto a 24 nel file). Le risorse `VWLB` e `VWSC` si trovano tramite la tabella `mmap`. Le strutture interne dello score usano l'ordine big-endian anche quando l'archivio `XFIR` usa little-endian. `VWLB` associa un numero di frame all'offset di un'etichetta. `VWSC` contiene aggiornamenti parziali. I byte 0–3 del canale principale conservano gli identificatori di cast e script. Lo strumento legge il file in sola lettura e produce etichette e numeri. Il risultato va verificato durante il replay nei frame che condividono uno script di transizione.
