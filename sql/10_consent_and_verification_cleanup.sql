-- =====================================================================
-- HIDDENGEMS — Registration consent and verification-flow cleanup
-- Esegui dopo 09_mvp_safeguarding.sql.
-- Stops unreviewable in-app credential submissions and records consent
-- versions/timestamps using database time.
-- =====================================================================

alter table public.registration_consents
  add column if not exists terms_version text,
  add column if not exists privacy_version text;

update public.registration_consents
set terms_version = coalesce(terms_version, 'legacy-unversioned'),
    privacy_version = coalesce(privacy_version, 'legacy-unversioned');

alter table public.registration_consents
  alter column terms_version set not null,
  alter column privacy_version set not null;

drop trigger if exists trg_capture_guardian_consent on public.player_details;
drop function if exists public.capture_guardian_consent();

drop function if exists public.submit_verification(text,text,text,text,text,text);

create or replace function public.enforce_minimum_profile_age()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_minimum_age integer;
  v_age integer;
begin
  v_minimum_age := case tg_table_name
    when 'player_details' then 14
    when 'coach_details' then 18
    when 'scout_details' then 18
    else null
  end;
  if v_minimum_age is null then
    raise exception 'Tabella profilo non supportata.';
  end if;
  if new.data_nascita is null or new.data_nascita > current_date then
    raise exception 'Data di nascita non valida.';
  end if;

  v_age := extract(year from age(current_date, new.data_nascita))::integer;
  if v_age < v_minimum_age then
    raise exception 'Età minima richiesta: % anni.', v_minimum_age;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_minimum_player_age on public.player_details;
create trigger trg_minimum_player_age
  before insert or update of data_nascita on public.player_details
  for each row execute function public.enforce_minimum_profile_age();

drop trigger if exists trg_minimum_coach_age on public.coach_details;
create trigger trg_minimum_coach_age
  before insert or update of data_nascita on public.coach_details
  for each row execute function public.enforce_minimum_profile_age();

drop trigger if exists trg_minimum_scout_age on public.scout_details;
create trigger trg_minimum_scout_age
  before insert or update of data_nascita on public.scout_details
  for each row execute function public.enforce_minimum_profile_age();

create or replace function public.capture_registration_consent()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  v_type text := v_meta->>'tipo_account';
  v_consents jsonb := coalesce(v_meta->'consensi', '{}'::jsonb);
  v_terms_version text := nullif(btrim(v_consents->>'termini_versione'), '');
  v_privacy_version text := nullif(btrim(v_consents->>'privacy_versione'), '');
begin
  if v_type is not null then
    if coalesce((v_consents->>'termini')::boolean, false) is not true
      or coalesce((v_consents->>'privacy')::boolean, false) is not true
      or v_terms_version is null
      or v_privacy_version is null then
      raise exception 'Accettazione dei termini e riconoscimento privacy obbligatori';
    end if;

    insert into public.registration_consents (
      user_id, terms_accepted, privacy_acknowledged, terms_version,
      privacy_version, consented_at
    ) values (
      new.id, true, true, v_terms_version, v_privacy_version, pg_catalog.now()
    )
    on conflict (user_id) do update set
      terms_accepted = true,
      privacy_acknowledged = true,
      terms_version = excluded.terms_version,
      privacy_version = excluded.privacy_version,
      consented_at = pg_catalog.now();
  end if;
  return new;
end;
$$;

-- Existing hashed submissions are deliberately retained: deleting historical
-- user data requires an approved retention/deletion decision by the controller.
