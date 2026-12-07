# Noir: A Shadowy Thriller per ScummVM

Supporto sperimentale dell’edizione Windows italiana del 1996. Noir usa il runtime Director 5. La patch aggiunge il riconoscimento dell’edizione e adatta il caricamento dei filmati, l’input e i salvataggi al runtime ScummVM esistente. Per giocare servono i dati originali.

## Compilazione

Da Git Bash o MSYS2, clonare ScummVM e selezionare la revisione di base verificata.

```sh
git clone https://github.com/scummvm/scummvm.git
git -C scummvm checkout 7c2a0aaef6c540dcdde624d207cfde4f47cce15a
```

Da questa directory, verificare e applicare la patch al checkout di ScummVM. Sostituire `../scummvm` con il percorso effettivo.

```sh
git -C ../scummvm apply --check "$PWD/patches/01-noir-director.patch"
git -C ../scummvm apply "$PWD/patches/01-noir-director.patch"
```

Compilare con il motore `director`. Per le prove in background applicare anche `patches/02-headless-playback.patch` e abilitare Event Recorder con `--enable-eventrecorder`. Le procedure e gli scenari sono in [TESTING.md](TESTING.md).

[Stato di sviluppo](PROGRESS.md) · [Formati e runtime](REVERSE_ENGINEERING.md) · [Attività aperte](TODO.md) · [Licenza](COPYING)
