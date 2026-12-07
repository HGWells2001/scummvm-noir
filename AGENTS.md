# Manutenzione del supporto Noir

Il checkout di sviluppo con ScummVM è in `D:/scummvm-noir`. Il checkout di pubblicazione è in `D:/scummvm-noir-package`. La revisione ScummVM di base è indicata nel README. Applicare le patch nell’ordine numerico e verificare il gioco sui dati originali in `D:/Giochi scumm/Noir` in sola lettura.

Dopo un cambiamento verificato aggiornare il diff del runtime in `patches/01-noir-director.patch` oppure quello del recorder in `patches/02-headless-playback.patch`, copiando qui gli scenari e la documentazione di Noir aggiornati. Controllare che le patch si applichino alla revisione di base prima del push. Pubblicare solo le modifiche, gli strumenti diagnostici e la documentazione di Noir. Conservare il checkout completo, i dati di gioco, le build, le registrazioni e i salvataggi in locale.
