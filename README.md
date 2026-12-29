# Il setup di Herdr del video

![Herdr con gli assistenti sotto il loro coordinatore, ognuno nel suo riquadro](immagini/herdr.png)

La versione di [Herdr](https://herdr.dev/tui) che uso nel video: gli assistenti in ordine sotto il loro coordinatore, un colore per progetto e un occhio per nascondere quello che adesso non ti serve.
Per Mac e Linux (su Windows, dentro WSL).

## Installazione

Apri il terminale e incolla queste due righe, una alla volta:

```bash
curl -fsSL https://herdr.dev/install.sh | sh
curl -fsSL https://github.com/paolopagliarini/herdr-kit/releases/latest/download/install.sh | sh
```

La prima installa Herdr, la seconda ci mette sopra il kit.
Poi scrivi `herdr` e premi Invio.
Se il terminale risponde che non trova il comando, incolla la riga che ti ha dato l'installazione, poi chiudi e riapri il terminale.

Se Herdr lo usavi già, la tua versione e la tua configurazione vengono salvate.
Per tornare indietro:

```bash
curl -fsSL https://github.com/paolopagliarini/herdr-kit/releases/latest/download/install.sh | sh -s -- --torna
```

## Aprire gli assistenti

Metti queste righe nel file `CLAUDE.md` del tuo progetto, apri `claude` dentro Herdr e chiedigli il lavoro:

```markdown
Quando un lavoro si divide in parti indipendenti, apri un assistente per parte con il comando `assistente <nome> "cosa deve fare"` (`--con codex` per usare Codex).
Tu non fai il lavoro: scrivi a ognuno un compito completo, perché non vede questa conversazione, e poi riporti a me solo le decisioni importanti.
Per vedere come vanno: `herdr agent list`, e `herdr pane read <riquadro>` per leggere cosa ha scritto uno.
```

Gli assistenti compaiono sotto di lui nella lista.
La prima volta in una cartella ti chiedono se ti fidi: rispondi nella scheda "assistenti" e partono.

## Da sapere

- **I colori:** in `~/.config/herdr/config.toml` cambia `progetto-uno` e `progetto-due` con una parola del nome dei tuoi progetti, poi lancia `herdr server reload-config`.
- **Gli aggiornamenti:** `herdr update` rimette la versione ufficiale. Per aggiornare il kit, rilancia la seconda riga dell'installazione.
- **Se Herdr era già aperto:** chiudilo con `herdr server stop` e riaprilo. Chiude anche gli agenti, quindi fallo quando hanno finito.
- **L'aspetto di Ghostty:** in [`ghostty/`](ghostty) ci sono i colori e le scorciatoie del video, facoltativi. Con un altro terminale, per vedere le icone serve un [Nerd Font](https://www.nerdfonts.com).
- **`assistente` usa `jq`:** sui Mac recenti c'è già, altrimenti si installa da [jqlang.org](https://jqlang.org/download/).

## Licenza

[Apache 2.0](LICENSE), la stessa di [Herdr](https://github.com/herdrdev/herdr), che è fatto da altri: questo non è un prodotto ufficiale.
Il kit parte da Herdr 0.9.5 e le modifiche al codice sono tutte in [`patch/`](patch).
