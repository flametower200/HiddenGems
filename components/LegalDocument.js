const DOCUMENTS = {
  privacy: {
    title: 'Informativa privacy',
    intro: 'Bozza operativa della presente informativa ai sensi del Regolamento UE 2016/679 (GDPR).',
    sections: [
      ['Titolare del trattamento', 'Il titolare è HiddenGemsCalcio, reperibile via hiddengemsitaly2026@gmail.com. Sede legale e dati fiscali saranno integrati prima del lancio definitivo.'],
      ['Dati trattati', 'Email, nome e cognome o denominazione della società, genere, data di nascita, regione e provincia, ruolo calcistico, dati fisici, carriera, preferenze, contenuti caricati e metadati tecnici necessari alla sessione.'],
      ['Finalità e basi giuridiche', 'I dati sono trattati per creare e gestire l’account, fornire ricerca e messaggistica, mostrare profili, garantire sicurezza e tutelare utenti minorenni. La base è l’esecuzione del servizio e l’adempimento delle richieste dell’utente; il consenso esplicito è richiesto per termini, privacy e, quando applicabile, tutela dei minori.'],
      ['Minorenni', 'Possono registrarsi solo giocatori di almeno 14 anni. Per i 14-17enni sono richiesti dati limitati, localizzazione non esatta per gli utenti generali e comunicazioni riservate ai professionisti verificati o alle società collegate.'],
      ['Fornitori', 'I dati sono archiviati tramite Supabase e i contenuti multimediali possono essere gestiti tramite Cloudinary. Ciascun fornitore tratta i dati secondo i propri termini e in conformità alle istruzioni del titolare.'],
      ['Conservazione', 'I dati dell’account restano memorizzati finché l’account è attivo. Dopo l’eliminazione richiesta, profilo, messaggi, contenuti e dati correlati sono cancellati o anonimizzati entro tempi tecnici ragionevoli e comunque entro 30 giorni, salvo obblighi di conservazione.'],
      ['Diritti', 'L’utente può chiedere accesso, rettifica, cancellazione, limitazione, opposizione e portabilità scrivendo a hiddengemsitaly2026@gmail.com. Può proporre reclamo al Garante italiano per la protezione dei dati personali.'],
      ['Diritto all’oblio', 'Elimina definitivamente il tuo account dalla sezione Impostazioni. La cancellazione richiede conferma esplicita e rimuove i dati collegati ammessi dai vincoli del database e dai sistemi multimediali integrati.'],
    ],
  },
  terms: {
    title: 'Termini di servizio',
    intro: 'Bozza operativa dei termini di utilizzo della piattaforma MVP.',
    sections: [
      ['Utenti ammessi', 'Possono usare il servizio persone idonee a fornire dati propri o autorizzati a usarli. Giocatori, allenatori, scout e società devono selezionare il proprio ruolo reale. I giocatori devono avere almeno 14 anni.'],
      ['Condotta', 'È vietato fornire identità o dati falsi, molestare altri utenti, pubblicare contenuti illegali o lesivi, aggirare le protezioni della piattaforma o usare account altrui.'],
      ['Contenuti', 'L’utente mantiene i diritti sui contenuti caricati e concede a HiddenGems le autorizzazioni tecniche necessarie a mostrarli nel servizio. Video e immagini devono riguardare l’attività calcistica e avere autorizzazione alla pubblicazione.'],
      ['Verifica', 'Badge e verifiche sono assegnati solo a seguito di revisione amministrativa. Le informazioni sono indicative e non costituiscono garanzia di qualità, disponibilità o affidabilità.'],
      ['Moderazione e sospensione', 'HiddenGems può sospendere o rimuovere account e contenuti per violazioni, sicurezza dei minori, richieste legali o rischio tecnico.'],
      ['Responsabilità', 'Il servizio MVP viene fornito con attenzione alla sicurezza, senza garanzie implicite di continuità o assenza di errori. L’utente resta responsabile delle proprie interazioni.'],
    ],
  },
  cookies: {
    title: 'Informativa cookie',
    intro: 'Informazione sugli strumenti di archiviazione utilizzati da HiddenGems.',
    sections: [
      ['Tecnici essenziali', 'Supabase Auth usa cookie o storage del browser necessari alla sessione autenticata. Le preferenze cookie sono salvate localmente con la chiave hiddengems-cookie-consent-v1.'],
      ['Durata', 'La sessione resta valida secondo le impostazioni Supabase; il record delle preferenze locale resta finché non viene modificato o cancellato dal browser.'],
      ['Strumenti facoltativi', 'Al momento non sono implementati analytics o marketing. Eventuali nuovi strumenti richiederanno una scelta preventiva e l’aggiornamento della presente informativa.'],
      ['Controllo', 'Puoi cambiare le preferenze dal pulsante “Preferenze cookie” nel footer o cancellare i dati del sito dalle impostazioni del browser.'],
    ],
  },
  notice: {
    title: 'Note legali / Chi siamo',
    intro: 'HiddenGems mette in contatto giocatori, allenatori, scout e società calcistiche.',
    details: [
      ['Paese operativo', 'Italia'],
      ['Ragione sociale', 'HiddenGemsCalcio'],
      ['Sede legale', 'Da integrare'],
      ['Partita IVA / codice fiscale', 'Da integrare'],
      ['Contatto legale e privacy', 'hiddengemsitaly2026@gmail.com'],
    ],
  },
  refunds: {
    title: 'Rimborsi e cancellazioni',
    intro: 'La policy su rimborsi e cancellazioni non è ancora stata completata e approvata.',
    pending: [
      'Confermare se esistono acquisti, abbonamenti o servizi a pagamento.',
      'Definire le modalità di cancellazione e gli eventuali diritti di rimborso.',
    ],
  },
};

export default function LegalDocument({ documentKey }) {
  if (documentKey === 'notice') {
    return (
      <main className="legal-document">
        <p className="page-eyebrow">HIDDENGEMS / INFORMAZIONI</p>
        <h1>Note legali / Chi siamo</h1>
        <p className="legal-document__intro">
          HiddenGems mette in contatto giocatori, allenatori, scout e società calcistiche.
          I dati societari qui sotto devono essere forniti e verificati dal titolare prima della pubblicazione.
        </p>
        <dl className="legal-document__details">
          <div><dt>Paese operativo</dt><dd>Italia</dd></div>
          <div><dt>Ragione sociale</dt><dd>HiddenGemsCalcio</dd></div>
          <div><dt>Sede legale</dt><dd>Da integrare</dd></div>
          <div><dt>Partita IVA / codice fiscale</dt><dd>Da integrare</dd></div>
          <div><dt>Contatto legale e privacy</dt><dd>hiddengemsitaly2026@gmail.com</dd></div>
        </dl>
        <p className="legal-document__notice" role="status">
          Questa pagina è incompleta: non rappresenta un’imprint legale definitivo.
        </p>
      </main>
    );
  }

  const document = DOCUMENTS[documentKey];
  if (!document) return null;

  return (
    <main className="legal-document">
      <p className="page-eyebrow">HIDDENGEMS / INFORMAZIONI</p>
      <h1>{document.title}</h1>
      <p className="legal-document__intro">{document.intro}</p>
      <p className="legal-document__notice" role="status">
        Documento in preparazione. Questa pagina non costituisce una policy completa né consulenza legale.
      </p>
      {document.pending && (
        <section aria-labelledby="legal-pending-title">
          <h2 id="legal-pending-title">Informazioni necessarie per completarla</h2>
          <ul>{document.pending.map((item) => <li key={item}>{item}</li>)}</ul>
        </section>
      )}
      {document.sections && (
        <section className="legal-document__sections">
          {document.sections.map(([heading, text]) => (
            <div key={heading}>
              <h2>{heading}</h2>
              <p>{text}</p>
            </div>
          ))}
        </section>
      )}
    </main>
  );
}
