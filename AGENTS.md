# Manutenzione del supporto Noir

Il checkout di sviluppo con ScummVM è in `D:/scummvm-noir`. Il checkout di pubblicazione è in `D:/scummvm-noir-package`. La revisione ScummVM di base è indicata nel README. Installare il modulo con `install-noir.sh` e verificare il gioco sui dati originali in `D:/Giochi scumm/Noir` in sola lettura.

## Compilazione e verifiche locali

Il motore separato vive in `engines/noir`. Il codice Director incorporato usa un proprio namespace e simboli del parser distinti. Il rilevamento del modulo usa l’identificatore `noir:noir`. Verificare la build Windows su un checkout pulito con `--enable-engine=noir --disable-detection-full` e aggiungere `--disable-all-engines` per provare il modulo da solo. Compilare con `make scummvm.exe test`.

Le patch numerate documentano il percorso precedente basato sul motore Director generico e l’estensione opzionale di Event Recorder. Le modifiche condivise utilizzate da `install-noir.sh` vengono da `integration/scummvm-common.patch`. Pubblicare il modulo, la documentazione e gli strumenti di verifica. Conservare il checkout completo, i dati di gioco, le build, le registrazioni e i salvataggi in locale.

Per i replay usare `devtools/noir/Run-HeadlessReplay.ps1` con i driver SDL fittizi, la baseline di avvio di 200 secondi e un salvataggio originale quando lo scenario ne richiede uno. Verificare l’ordine dei filmati e, per inventario e indizi, anche i campi del salvataggio. Conservare file di gioco, salvataggi, registrazioni, immagini e dump degli script nella cartella di prova locale.
