-- =====================================================================
-- HIDDENGEMS — MVP safeguarding and verification hardening
-- Esegui dopo 07_security_hardening.sql e 08_verification_hardening.sql.
-- =====================================================================

create extension if not exists pgcrypto;

create table if not exists public.registration_consents (
  user_id uuid primary key references auth.users(id) on delete cascade,
  terms_accepted boolean not null default false,
  privacy_acknowledged boolean not null default false,
  terms_version text not null,
  privacy_version text not null,
  consented_at timestamptz not null default now(),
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
  v_terms_version text := nullif(btrim(v_consents->>'termini_versione'), '');
  v_privacy_version text := nullif(btrim(v_consents->>'privacy_versione'), '');
begin
  if v_tipo is not null then
    if not v_terms or not v_privacy or v_terms_version is null or v_privacy_version is null then
      raise exception 'Accettazione dei termini e riconoscimento privacy obbligatori';
    end if;

    insert into public.registration_consents (
      user_id, terms_accepted, privacy_acknowledged,
      terms_version, privacy_version, consented_at
    ) values (
      new.id, v_terms, v_privacy, v_terms_version, v_privacy_version, pg_catalog.now()
    )
    on conflict (user_id) do update set
      terms_accepted = excluded.terms_accepted,
      privacy_acknowledged = excluded.privacy_acknowledged,
      terms_version = excluded.terms_version,
      privacy_version = excluded.privacy_version,
      consented_at = pg_catalog.now();
  end if;
  return new;
end;
$$;

drop trigger if exists trg_capture_registration_consent on auth.users;
create trigger trg_capture_registration_consent
  after insert on auth.users
  for each row execute function public.capture_registration_consent();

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
