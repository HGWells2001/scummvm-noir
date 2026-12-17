# Noir: A Shadowy Thriller per ScummVM

Il modulo [engines/noir](engines/noir) supporta l’edizione Windows italiana. Incorpora il runtime Director di ScummVM e registra il gioco con l’identificatore `noir:noir`. Servono i file originali del gioco.

## Compilazione su Windows

In un terminale MSYS2 MinGW64 con le dipendenze di compilazione di ScummVM installate, eseguire questi comandi da una nuova cartella.

```bash
git clone https://github.com/scummvm/scummvm.git
git clone https://github.com/HGWells2001/scummvm-noir.git
git -C scummvm checkout 7c2a0aaef6c540dcdde624d207cfde4f47cce15a
bash scummvm-noir/install-noir.sh scummvm
mkdir scummvm/noir-build
cd scummvm/noir-build
../configure --disable-all-engines --enable-engine=noir --disable-detection-full --disable-updates
make -j8
```

Lo script installa i sorgenti in `engines/noir` e applica le modifiche condivise alla gestione delle finestre e al selettore dei salvataggi. Per includere gli altri motori, configurare ScummVM con la propria selezione di motori e aggiungere `--enable-engine=noir`.

Per aggiungere esplicitamente la voce del modulo Noir al launcher, usare l’eseguibile appena compilato e sostituire il percorso con quello dei dati originali.

```bash
./scummvm.exe --add --game=noir:noir --path='D:/Giochi scumm/Noir'
```

Una voce aggiunta in precedenza con la versione integrata in Director conserva il suo identificatore di motore `director`. Se si usa un nuovo nome di destinazione nel launcher, il prefisso dei salvataggi segue quel nome.

## Provenienza e verifiche

Il runtime incorporato deriva dal checkout Director di ScummVM alla revisione di sviluppo `6f6b9b099cd`. Il modulo ha una registrazione separata e una tabella di rilevamento per l’edizione italiana. Per le prove in background, il pacchetto contiene gli scenari e la patch opzionale di Event Recorder.

Le patch in [patches](patches) conservano il percorso di compilazione precedente, in cui il gioco viene eseguito dal motore Director generico. Le verifiche e le attività aperte sono documentate in [TESTING.md](TESTING.md) e [TODO.md](TODO.md). [Attribuzioni](COPYRIGHT) · [Licenza](COPYING)
