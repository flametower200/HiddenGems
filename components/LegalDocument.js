const DOCUMENTS = {
  privacy: {
    title: 'Informativa privacy',
    intro: 'Bozza operativa della presente informativa ai sensi del Regolamento UE 2016/679 (GDPR).',
    sections: [
      ['Titolare del trattamento', 'Il titolare è HiddenGemsCalcio, reperibile via hiddengemsitaly2026@gmail.com. Sede legale e dati fiscali saranno integrati prima del lancio definitivo.'],
      ['Dati trattati', 'Email, nome e cognome o denominazione della società, genere, data di nascita, regione e provincia, ruolo calcistico, dati fisici, carriera, preferenze, contenuti caricati e metadati tecnici necessari alla sessione.'],
      ['Finalità e basi giuridiche', 'I dati sono trattati per creare e gestire l’account, fornire ricerca e messaggistica, mostrare profili e garantire sicurezza. Le basi giuridiche e le finalità specifiche per ciascuna categoria devono essere confermate dal titolare e dal consulente privacy prima del lancio. La presa visione dell’informativa non è presentata come consenso generale al trattamento.'],
      ['Minorenni', 'La registrazione è prevista per giocatori di almeno 14 anni. Per i 14-17enni l’età è richiesta alla registrazione; provincia e posizione sono limitate nei profili visibili agli utenti generali. Le chat che coinvolgono minori sono consentite solo con professionisti verificati o società collegate. La capacità del minore di accettare condizioni contrattuali e l’eventuale necessità di intervento del titolare della responsabilità genitoriale devono essere confermate da un legale prima del lancio.'],
      ['Fornitori', 'Il progetto utilizza Supabase per autenticazione e dati applicativi e Cloudinary per video. Ruoli privacy, localizzazione dei dati, sub-responsabili, trasferimenti internazionali e garanzie contrattuali devono essere verificati nei contratti e nelle impostazioni effettive prima del lancio.'],
      ['Conservazione', 'L’account resta attivo fino alla cancellazione richiesta o alla chiusura del servizio. I periodi applicabili a ciascuna categoria e agli eventuali backup/log non sono ancora stati definiti dal titolare: questa informativa resta una bozza e non deve essere pubblicata come definitiva.'],
      ['Diritti', 'L’utente può chiedere accesso, rettifica, cancellazione, limitazione, opposizione e portabilità scrivendo a hiddengemsitaly2026@gmail.com. Può proporre reclamo al Garante italiano per la protezione dei dati personali.'],
      ['Diritto all’oblio', 'Elimina definitivamente il tuo account dalla sezione Impostazioni. La cancellazione richiede conferma esplicita e rimuove i dati collegati ammessi dai vincoli del database e dai sistemi multimediali integrati.'],
    ],
  },
  terms: {
    title: 'Termini di servizio',
    intro: 'Bozza operativa dei termini di utilizzo della piattaforma MVP.',
    sections: [
      ['Utenti ammessi', 'Giocatori, allenatori, scout e società devono selezionare il proprio ruolo reale. I giocatori devono avere almeno 14 anni. Le condizioni applicabili ai minori e l’eventuale autorizzazione del tutore devono essere confermate da un legale prima dell’attivazione del servizio.'],
      ['Condotta', 'È vietato fornire identità o dati falsi, molestare altri utenti, pubblicare contenuti illegali o lesivi, aggirare le protezioni della piattaforma o usare account altrui.'],
      ['Contenuti', 'L’utente mantiene i diritti sui contenuti caricati e concede a HiddenGems le autorizzazioni tecniche necessarie a mostrarli nel servizio. Video e immagini devono riguardare l’attività calcistica e avere autorizzazione alla pubblicazione.'],
      ['Verifica', 'Badge e verifiche sono assegnati solo a seguito di revisione amministrativa. Le informazioni sono indicative e non costituiscono garanzia di qualità, disponibilità o affidabilità.'],
      ['Moderazione e sospensione', 'HiddenGems può sospendere o rimuovere account e contenuti per violazioni, sicurezza dei minori, richieste legali o rischio tecnico.'],
      ['Responsabilità', 'Il servizio MVP viene fornito con attenzione alla sicurezza, senza garanzie implicite di continuità o assenza di errori. L’utente resta responsabile delle proprie interazioni.'],
      ['Servizio gratuito', 'La versione MVP non offre pagamenti, abbonamenti o pubblicità. Eventuali servizi a pagamento richiederanno condizioni aggiornate prima di essere introdotti.'],
    ],
  },
  cookies: {
    title: 'Informativa cookie',
    intro: 'Informazione sugli strumenti di archiviazione utilizzati da HiddenGems.',
    sections: [
      ['Tecnici essenziali', 'L’app configura Supabase Auth per usare sessionStorage del browser per la sessione. Le preferenze del banner cookie sono salvate in localStorage con la chiave hiddengems-cookie-consent-v1. Il comportamento effettivo va verificato sui browser supportati.'],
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
    intro: 'La versione MVP non offre pagamenti, abbonamenti o acquisti tramite la piattaforma.',
    sections: [
      ['Rimborsi', 'Non essendo disponibili pagamenti o acquisti, al momento non vengono addebitati importi tramite HiddenGems e non ci sono pagamenti della piattaforma da rimborsare.'],
      ['Modifiche future', 'Se saranno introdotti servizi a pagamento, le condizioni di vendita, cancellazione e rimborso saranno pubblicate prima dell’attivazione.'],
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
        Bozza da verificare con un professionista. Identità legale, basi giuridiche, conservazione e accordi con i fornitori non sono ancora confermati.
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
