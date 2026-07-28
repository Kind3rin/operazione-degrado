# Operazione Degrado — direzione artistica MVP

## Identità

Mercato rionale italiano anni Novanta invaso dall'algoritmo: commedia arcade, degrado analogico e tecnologia fuori posto.

Riferimento temporale: videogioco arcade del 1996. Evitare sia l'interfaccia SaaS al neon sia l'imitazione diretta di giochi esistenti.

## Sistema visivo

- Melanzana `#24172D`: fondi, ombre, struttura.
- Crema `#F5DDA7`: testo principale e carta.
- Limone `#E7D73A`: azioni, accenti e identità di Gina.
- Pomodoro `#D9573F`: pericolo e danno.
- Petrolio `#23666D`: tecnologia ostile e Sparalimoni.
- Tipografia: Jersey 10 per titoli, Silkscreen per UI e dati.
- UI: cartelli prezzo, etichette da mercato e moduli stampati; testo sempre nativo e leggibile.

## Regole di generazione

1. Generare prima una sola prova di stile.
2. Valutare silhouette, leggibilità a 480×270 e coerenza della palette.
3. Approvare il personaggio statico prima delle animazioni.
4. Rifiutare output con pseudo-testo, dettagli incoerenti o armi deformate.
5. Integrare e verificare nel gioco prima di produrre un nuovo gruppo di asset.

## Registro PixelLab

| Asset | Esito | Seed | Costo indicativo |
| --- | --- | ---: | ---: |
| Mercato, prova di stile | Approvato | 19396 | ~$0,024 incl. rigenerazione tecnica |
| Gina v1 | Rifiutata: arma poco leggibile | — | incluso nel test |
| Gina v2 | Approvata | 57131 | ~$0,009 |
| UI generata | Rifiutata: estetica terminale e pseudo-testo | — | ~$0,012 |
| Idle Gina, 5 frame | Approvato | 57131 | ~$0,023 |
| Corsa Gina, 8 frame utili | Approvato | 57133 | ~$0,036 |
| Venditore Contaminato | Approvato | 62411 | ~$0,010 |
| Bilancia Truccata v1 | Rifiutata: sembrava un prop | 62412 | ~$0,007 |
| Bilancia Truccata v2 | Approvata | 62413 | ~$0,008 |
| Il Grossista | Approvato | 62414 | ~$0,011 |
| Banco mercato integro | Approvato | 63010 | ~$0,012 |
| Banco mercato distrutto | Approvato al secondo pass | 63013 | ~$0,014 incl. scarto |
| Ape corazzata | Approvata dopo confronto di tre silhouette | 63100/63104/63105 | ~$0,055 incl. scarti |
| Nico Centotrenta | Approvato; secondo tentativo scartato | 64130/64133 | ~$0,014 |
| Hackerino | Approvato | 64131 | ~$0,007 |
| Andonio | Approvato | 64132 | ~$0,007 |
| Proiettili roster | Approvati dopo verifica 32×32 | 73122/73123/73124 | credito REST |
| Animazioni roster, 21 sequenze | Approvate e integrate | 74120–74326 | ~$0,633 |

Il registro macchina leggibile con seed, job, frame e costo puntuale è in
`game/assets/generated/pixellab-manifest.json`.

## Production pass in corso

- Gina: idle, corsa, salto, sparo e danno approvati e integrati.
- Venditore: camminata e attacco approvati.
- Bilancia Truccata: locomozione, pugno, Timbro e distruzione approvati.
- Grossista: guida, tenaglia, Scanner, lancio casse, trasformazione in Ape corazzata, carica e KO ribaltato approvati.
- Sparalimoni: proiettile dedicato approvato; flash, impatto e polvere sono procedurali.
- Props: cassa limoni e banco mercato con stato distrutto approvati e integrati.
- Audio: undici WAV originali sintetizzati da `tools/generate_audio.mjs`, inclusi motore, clacson e frenata dell'Ape, senza sample di terzi.
- Fondale mercato riutilizzato nell'arena; il tileset è rinviato finché non serve varietà spaziale reale.
- Roster: quattro silhouette originali selezionabili; Nico, Hackerino e Andonio
  hanno idle, corsa, sparo, salto, danno, KO e speciale generati da statiche
  approvate, oltre ai VFX dedicati.

## Lotto MVP chiuso

Predizione, Ape corazzata e collaudo multipiattaforma sono integrati. Nuovi
asset richiedono un'esigenza di gameplay verificata, non semplice decorazione.
