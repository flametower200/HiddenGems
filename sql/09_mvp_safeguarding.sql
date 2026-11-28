-- =====================================================================
-- HIDDENGEMS — MVP safeguarding and verification hardening
-- Esegui dopo 07_security_hardening.sql e 08_verification_hardening.sql.
-- =====================================================================

create extension if not exists pgcrypto;

create table if not exists public.registration_consents (
  user_id uuid primary key references auth.users(id) on delete cascade,
  terms_accepted boolean not null default false,
  privacy_acknowledged boolean not null default false,
  guardian_consent boolean not null default false,
  consented_at timestamptz not null,
  created_at timestamptz not null default now()
);

alter table public.registration_consents enable row level security;
revoke all privileges on table public.registration_consents from public, anon, authenticated;

create or replace function public.capture_registration_consent()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  v_tipo text := v_meta->>'tipo_account';
  v_consents jsonb := coalesce(v_meta->'consensi', '{}'::jsonb);
  v_terms boolean := coalesce((v_consents->>'termini')::boolean, false);
  v_privacy boolean := coalesce((v_consents->>'privacy')::boolean, false);
  v_guardian boolean := coalesce((v_meta->'dettagli'->>'consenso_tutore')::boolean, false);
  v_consent_at timestamptz;
begin
  if v_tipo is not null then
    if not v_terms or not v_privacy then
      raise exception 'Accettazione dei termini e riconoscimento privacy obbligatori';
    end if;

    begin
      v_consent_at := (v_consents->>'registrato_il')::timestamptz;
    exception when others then
      v_consent_at := pg_catalog.now();
    end;

    insert into public.registration_consents (
      user_id, terms_accepted, privacy_acknowledged, guardian_consent, consented_at
    ) values (
      new.id, v_terms, v_privacy, v_guardian, coalesce(v_consent_at, pg_catalog.now())
    )
    on conflict (user_id) do update set
      terms_accepted = excluded.terms_accepted,
      privacy_acknowledged = excluded.privacy_acknowledged,
      guardian_consent = excluded.guardian_consent,
      consented_at = excluded.consented_at;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_capture_registration_consent on auth.users;
create trigger trg_capture_registration_consent
  after insert on auth.users
  for each row execute function public.capture_registration_consent();

alter table public.player_details
  add column if not exists consenso_tutore boolean not null default false,
  add column if not exists consenso_tutore_verificato boolean not null default false;

create or replace function public.capture_guardian_consent()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_consent boolean;
begin
  select coalesce(
    (u.raw_user_meta_data->'dettagli'->>'consenso_tutore')::boolean,
    false
  )
  into v_consent
  from auth.users u
  where u.id = new.profile_id;

  new.consenso_tutore := v_consent;
  new.consenso_tutore_verificato := false;
  return new;
end;
$$;

drop trigger if exists trg_capture_guardian_consent on public.player_details;
create trigger trg_capture_guardian_consent
  before insert on public.player_details
  for each row execute function public.capture_guardian_consent();

create table if not exists public.verification_submissions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  account_type text not null check (account_type in ('giocatore','allenatore','scout','societa')),
  fiscal_code_hash text,
  license_number_hash text,
  pec_address_hash text,
  region text,
  country text,
  team_category text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  reviewer_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(profile_id)
);

alter table public.verification_submissions enable row level security;
revoke all privileges on table public.verification_submissions from public, anon, authenticated;

create or replace function public.submit_verification(
  p_region text default null,
  p_country text default null,
  p_fiscal_code text default null,
  p_license_number text default null,
  p_team_category text default null,
  p_pec_address text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile_id uuid := auth.uid();
  v_type text;
  v_submission_id uuid;
begin
  if v_profile_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select tipo_account into v_type from public.profiles where id = v_profile_id;
  if v_type is null then
    raise exception 'Profilo non trovato';
  end if;

  insert into public.verification_submissions (
    profile_id, account_type, fiscal_code_hash, license_number_hash,
    pec_address_hash, region, country, team_category, status
  )
  values (
    v_profile_id,
    v_type,
    case when btrim(coalesce(p_fiscal_code,'')) = '' then null
         else crypt(btrim(lower(p_fiscal_code)), gen_salt('bf', 10)) end,
    case when btrim(coalesce(p_license_number,'')) = '' then null
         else crypt(btrim(lower(p_license_number)), gen_salt('bf', 10)) end,
    case when btrim(coalesce(p_pec_address,'')) = '' then null
         else crypt(btrim(lower(p_pec_address)), gen_salt('bf', 10)) end,
    nullif(btrim(coalesce(p_region,'')), ''),
    nullif(btrim(coalesce(p_country,'')), ''),
    nullif(btrim(coalesce(p_team_category,'')), ''),
    'pending'
  )
  on conflict (profile_id) do update set
    account_type = excluded.account_type,
    fiscal_code_hash = excluded.fiscal_code_hash,
    license_number_hash = excluded.license_number_hash,
    pec_address_hash = excluded.pec_address_hash,
    region = excluded.region,
    country = excluded.country,
    team_category = excluded.team_category,
    status = 'pending',
    reviewer_notes = null,
    updated_at = now()
  returning id into v_submission_id;

  return v_submission_id;
end;
$$;

revoke all privileges on function public.submit_verification(text,text,text,text,text,text) from public, anon;
grant execute on function public.submit_verification(text,text,text,text,text,text) to authenticated;

-- HiddenGems minors: 14-17 players have protected profile details.
drop policy if exists "player_details: lettura pubblica autenticati" on public.player_details;
drop policy if exists "player_details: lettura protetta minorenni" on public.player_details;
create policy "player_details: lettura protetta minorenni"
  on public.player_details for select
  using (
    auth.uid() = profile_id
    or extract(year from age(data_nascita)) >= 18
    or exists (
      select 1
      from public.coach_details c
      where c.profile_id = auth.uid() and c.verificato = true
    )
    or exists (
      select 1
      from public.scout_details s
      where s.profile_id = auth.uid() and s.verificato = true
    )
    or exists (
      select 1
      from public.club_details cl
      where cl.profile_id = auth.uid() and cl.verificato = true
    )
    or exists (
      select 1
      from public.club_roster r
      where r.club_id = auth.uid() and r.member_id = player_details.profile_id
    )
  );

-- Safe chat entry point. Revoke direct chat inserts and enforce restrictions in SQL.
revoke insert on table public.chats from public, anon, authenticated;

create or replace function public.avvia_chat_sicuro(p_receiver_id uuid)
returns public.chats
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_sender_id uuid := auth.uid();
  v_sender_minor boolean;
  v_receiver_minor boolean;
  v_sender_verified_professional boolean;
  v_receiver_verified_professional boolean;
  v_linked_to_sender_club boolean;
  v_linked_to_receiver_club boolean;
  v_chat public.chats;
begin
  if v_sender_id is null then
    raise exception 'Devi effettuare l''accesso.' using errcode = '42501';
  end if;
  if v_sender_id = p_receiver_id then
    raise exception 'Non puoi avviare una chat con te stesso.';
  end if;

  select exists (
    select 1 from public.player_details
    where profile_id = v_sender_id
      and extract(year from age(data_nascita)) between 14 and 17
  ) into v_sender_minor;

  select exists (
    select 1 from public.player_details
    where profile_id = p_receiver_id
      and extract(year from age(data_nascita)) between 14 and 17
  ) into v_receiver_minor;

  select exists (
    select 1
    where exists (select 1 from public.coach_details c where c.profile_id = v_sender_id and c.verificato)
       or exists (select 1 from public.scout_details s where s.profile_id = v_sender_id and s.verificato)
       or exists (select 1 from public.club_details cl where cl.profile_id = v_sender_id and cl.verificato)
  ) into v_sender_verified_professional;

  select exists (
    select 1
    where exists (select 1 from public.coach_details c where c.profile_id = p_receiver_id and c.verificato)
       or exists (select 1 from public.scout_details s where s.profile_id = p_receiver_id and s.verificato)
       or exists (select 1 from public.club_details cl where cl.profile_id = p_receiver_id and cl.verificato)
  ) into v_receiver_verified_professional;

  select exists (
    select 1 from public.club_roster r
    where r.club_id = v_sender_id and r.member_id = p_receiver_id
  ) into v_linked_to_sender_club;

  select exists (
    select 1 from public.club_roster r
    where r.club_id = p_receiver_id and r.member_id = v_sender_id
  ) into v_linked_to_receiver_club;

  if v_sender_minor and not (v_receiver_verified_professional or v_linked_to_receiver_club) then
    raise exception 'I minori possono avviare chat solo con professionisti verificati o società collegata.';
  end if;
  if v_receiver_minor and not (v_sender_verified_professional or v_linked_to_sender_club) then
    raise exception 'Questo profilo minorenne accetta chat solo da professionisti verificati o società collegata.';
  end if;

  insert into public.chats (sender_id, receiver_id, status)
  values (v_sender_id, p_receiver_id, 'pending')
  on conflict (sender_id, receiver_id) do nothing
  returning * into v_chat;

  if v_chat.id is null then
    select * into v_chat
    from public.chats
    where sender_id = v_sender_id and receiver_id = p_receiver_id;
  end if;

  return v_chat;
end;
$$;

revoke all privileges on function public.avvia_chat_sicuro(uuid) from public, anon;
grant execute on function public.avvia_chat_sicuro(uuid) to authenticated;

create or replace function public.prevent_minor_chat_acceptance()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_sender_minor boolean;
  v_receiver_minor boolean;
  v_receiver_verified boolean;
  v_sender_verified boolean;
  v_linked_club boolean;
begin
  if new.status <> 'accepted' then
    return new;
  end if;

  select exists (
    select 1 from public.player_details
    where profile_id = new.sender_id
      and extract(year from age(data_nascita)) between 14 and 17
  ) into v_sender_minor;
  select exists (
    select 1 from public.player_details
    where profile_id = new.receiver_id
      and extract(year from age(data_nascita)) between 14 and 17
  ) into v_receiver_minor;

  select exists (
    select 1
    where exists (select 1 from public.coach_details c where c.profile_id = new.receiver_id and c.verificato)
       or exists (select 1 from public.scout_details s where s.profile_id = new.receiver_id and s.verificato)
       or exists (select 1 from public.club_details cl where cl.profile_id = new.receiver_id and cl.verificato)
  ) into v_receiver_verified;
  select exists (
    select 1
    where exists (select 1 from public.coach_details c where c.profile_id = new.sender_id and c.verificato)
       or exists (select 1 from public.scout_details s where s.profile_id = new.sender_id and s.verificato)
       or exists (select 1 from public.club_details cl where cl.profile_id = new.sender_id and cl.verificato)
  ) into v_sender_verified;
  select exists (
    select 1 from public.club_roster r
    where (r.club_id = new.sender_id and r.member_id = new.receiver_id)
       or (r.club_id = new.receiver_id and r.member_id = new.sender_id)
  ) into v_linked_club;

  if v_sender_minor and not (v_receiver_verified or v_linked_club) then
    raise exception 'Chat minorenne non autorizzata.';
  end if;
  if v_receiver_minor and not (v_sender_verified or v_linked_club) then
    raise exception 'Chat minorenne non autorizzata.';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_prevent_minor_chat_acceptance on public.chats;
create trigger trg_prevent_minor_chat_acceptance
  before update of status on public.chats
  for each row execute function public.prevent_minor_chat_acceptance();

create or replace function public.prevent_minor_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_sender_id uuid;
  v_receiver_id uuid;
  v_minor_present boolean;
  v_sender_verified boolean;
  v_receiver_verified boolean;
  v_linked_club boolean;
begin
  select c.sender_id, c.receiver_id
  into v_sender_id, v_receiver_id
  from public.chats c
  where c.id = new.chat_id;

  select exists (
    select 1 from public.player_details
    where profile_id in (v_sender_id, v_receiver_id)
      and extract(year from age(data_nascita)) between 14 and 17
  ) into v_minor_present;

  if not v_minor_present then
    return new;
  end if;

  select exists (
    select 1
    where exists (select 1 from public.coach_details c where c.profile_id = v_receiver_id and c.verificato)
       or exists (select 1 from public.scout_details s where s.profile_id = v_receiver_id and s.verificato)
       or exists (select 1 from public.club_details cl where cl.profile_id = v_receiver_id and cl.verificato)
  ) into v_receiver_verified;
  select exists (
    select 1
    where exists (select 1 from public.coach_details c where c.profile_id = v_sender_id and c.verificato)
       or exists (select 1 from public.scout_details s where s.profile_id = v_sender_id and s.verificato)
       or exists (select 1 from public.club_details cl where cl.profile_id = v_sender_id and cl.verificato)
  ) into v_sender_verified;
  select exists (
    select 1 from public.club_roster r
    where (r.club_id = v_sender_id and r.member_id = v_receiver_id)
       or (r.club_id = v_receiver_id and r.member_id = v_sender_id)
  ) into v_linked_club;

  if not (
    v_sender_verified or v_receiver_verified or v_linked_club
  ) then
    raise exception 'Messaggio non autorizzato per il profilo minorenne.';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_prevent_minor_message on public.messages;
create trigger trg_prevent_minor_message
  before insert on public.messages
  for each row execute function public.prevent_minor_message();
