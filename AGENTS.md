# Manutenzione del supporto Noir

Il checkout di sviluppo con ScummVM è in `D:/scummvm-noir`. Il checkout di pubblicazione è in `D:/scummvm-noir-package`. La revisione ScummVM di base è indicata nel README. Applicare le patch nell’ordine numerico e verificare il gioco sui dati originali in `D:/Giochi scumm/Noir` in sola lettura.

Dopo un cambiamento verificato aggiornare il diff del runtime in `patches/01-noir-director.patch` oppure quello del recorder in `patches/02-headless-playback.patch`, copiando qui gli scenari e la documentazione di Noir aggiornati. Controllare che le patch si applichino alla revisione di base prima del push. Pubblicare solo le modifiche, gli strumenti diagnostici e la documentazione di Noir. Conservare il checkout completo, i dati di gioco, le build, le registrazioni e i salvataggi in locale.

## Compilazione e verifiche locali

Per Noir usare il runtime Director 5 sotto `engines/director`. Il checkout locale contiene due build Windows MinGW. Eseguire `make -j6 scummvm.exe test` nella build standard, oppure `make -j6 scummvm.exe` in `D:/scummvm-noir/noir-build/recorder` per Event Recorder. La build con il recorder viene verificata con replay sul binario, perché il runner CxxTest separato non collega il recorder. Le procedure di configurazione sono in [TESTING.md](TESTING.md).

Per i replay usare `devtools/noir/Run-HeadlessReplay.ps1` con i driver SDL fittizi, la baseline di avvio di 200 secondi e un salvataggio originale quando lo scenario ne richiede uno. Verificare l’ordine dei filmati e, per inventario e indizi, anche i campi del salvataggio. Conservare file di gioco, salvataggi, registrazioni, immagini e dump degli script nella cartella di prova locale.
