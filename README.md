# HiddenGems — Setup completo

## Struttura finale del progetto

```
.env.local.example      → copialo in .env.local e compila i valori
lib/
  supabase.js            client Supabase (usa NEXT_PUBLIC_...)
  registration.js        Modulo 2 — validazione + registrazione/accesso
  search.js               Modulo 3 — ricerca con filtri
  chat.js                  Modulo 4 — chat a due fasi
  accountSettings.js       Modulo 5 — password + eliminazione account
  social.js                 supplementare — follow/preferiti
app/
  page.js                pagina login/registrazione/bacheca
sql/
  01_schema.sql          esegui PRIMO nel Query Editor Supabase
  02_functions.sql       esegui SECONDO
  07_security_hardening.sql  limita i privilegi client e mette in sicurezza gli upload
  08_verification_hardening.sql  disattiva badge senza revisione credenziali
  09_mvp_safeguarding.sql  protegge i dati dei minori e limita le chat
  10_consent_and_verification_cleanup.sql  registra consensi/versioni e richiede età lato DB
  03_diagnostica.sql     query di controllo se qualcosa non torna
supabase/functions/delete-account/index.ts   Edge Function eliminazione account
```

## Checklist da zero (segui in ordine)

1. **Database**: nel Query Editor Supabase esegui in ordine `sql/01_schema.sql`, `sql/02_functions.sql`, `sql/07_security_hardening.sql`, `sql/08_verification_hardening.sql`, `sql/09_mvp_safeguarding.sql` e `sql/10_consent_and_verification_cleanup.sql`. La migrazione `08` rimuove le verifiche attribuite alla sola conferma email e impedisce agli utenti di assegnarsi da soli il badge; l’email confermata non equivale alla verifica di una qualifica professionale.
2. **Utente di test**: se hai già un account di prova registrato PRIMA di eseguire `02_functions.sql` (sembra il tuo caso), cancellalo da Supabase → Authentication → Users. Il trigger crea il profilo solo per le registrazioni fatte DOPO che esiste.
3. **Variabili d'ambiente**: copia `.env.local.example` in `.env.local` (stessa cartella di `package.json`) e inserisci URL e anon key da Supabase → Project Settings → API. **Riavvia `npm run dev`** dopo averlo salvato.
4. **File**: metti `lib/*.js` nella cartella `lib/` del progetto e `app/page.js` in `app/page.js` (sovrascrivi quello attuale).
5. **Registrati di nuovo** con l'account di test da zero, scegliendo un tipo account (es. giocatore) e compilando tutti i campi.
6. **Conferma email**: il progetto richiede conferma email in Supabase Auth. Controlla la casella e clicca il link prima di fare login.
7. **Verifica**: in Supabase → Table Editor apri `profiles` — dovresti vedere la tua riga. Se non c'è, esegui `sql/03_diagnostica.sql` e segui i tre casi descritti nei commenti.
8. Ricarica la bacheca in localhost: ora dovresti vedere il tuo profilo nell'elenco.

## Requisiti ancora da completare prima del lancio

Le pagine Privacy, Termini, Cookie e Note legali sono bozze e non sostituiscono una revisione legale. Prima del lancio vanno completati i dati societari (inclusi sede e identificativo fiscale), confermati basi giuridiche e periodi di conservazione, verificati i contratti/trasferimenti dei fornitori e approvate le condizioni applicabili ai minori. L’email confermata non assegna badge professionali: la verifica professionale resta amministrativa. Il flusso elimina l’account e i media gestiti; distribuisci e configura la Edge Function prima di dichiarare disponibile la cancellazione completa. Non sono presenti strumenti analytics/pubblicitari né un sistema email promozionale da cui attivare la disiscrizione.

## Sessioni di accesso

La sessione di HiddenGems resta salvata nella scheda/finestra del browser in cui accedi. Finché quella scheda è aperta, un aggiornamento della pagina mantiene l'accesso; una nuova finestra richiede invece un accesso separato. Chiudendo la scheda, la sessione viene eliminata.

## Nota sulla Edge Function

`supabase/functions/delete-account/index.ts` serve solo per l'eliminazione account (Modulo 5) — non è necessaria per far funzionare login/registrazione/bacheca. Deployala solo quando arrivi a implementare le impostazioni account: `supabase functions deploy delete-account`.
