-- Database voor de leerdoelenchecker.
-- Plak dit hele bestand in Supabase: SQL Editor > New query > Run.
-- Pas eerst op de regel met 'KIES-HIER-EEN-LANGE-DOCENTCODE' de docentcode aan.

-- 1. Tabel met de voortgang per leerling (één rij per leerling per browser).
create table if not exists public.voortgang (
  id          uuid primary key,
  naam        text not null check (char_length(naam) between 1 and 60),
  klas        text not null check (char_length(klas) between 1 and 20),
  thema       text not null check (char_length(thema) between 1 and 40),
  data        jsonb not null,
  bijgewerkt  timestamptz not null default now()
);
create index if not exists voortgang_thema_idx on public.voortgang (thema, klas, naam);

-- 2. Tabel met de docentcode.
create table if not exists public.instellingen (
  sleutel text primary key,
  waarde  text not null
);
insert into public.instellingen (sleutel, waarde)
values ('docentcode', 'KIES-HIER-EEN-LANGE-DOCENTCODE')
on conflict (sleutel) do update set waarde = excluded.waarde;

-- 3. Niemand mag de tabellen direct lezen of schrijven via de publieke sleutel.
--    Alles gaat via de functies hieronder.
alter table public.voortgang   enable row level security;
alter table public.instellingen enable row level security;
revoke all on public.voortgang, public.instellingen from anon, authenticated;

-- 4. Leerling slaat voortgang op (of werkt die bij).
create or replace function public.opslaan(p_id uuid, p_naam text, p_klas text, p_thema text, p_data jsonb)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if pg_column_size(p_data) > 20000 then
    raise exception 'Te veel gegevens';
  end if;
  insert into voortgang (id, naam, klas, thema, data, bijgewerkt)
  values (p_id, left(trim(p_naam), 60), upper(left(trim(p_klas), 20)), left(p_thema, 40), p_data, now())
  on conflict (id) do update
    set naam = excluded.naam, klas = excluded.klas, thema = excluded.thema,
        data = excluded.data, bijgewerkt = now();
end;
$$;

-- 5. Docent haalt het overzicht op (alleen met de juiste docentcode).
create or replace function public.docent_overzicht(p_code text, p_thema text)
returns table (id uuid, naam text, klas text, data jsonb, bijgewerkt timestamptz)
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_code is null or p_code <> (select waarde from instellingen where sleutel = 'docentcode') then
    perform pg_sleep(1);
    raise exception 'Onjuiste docentcode';
  end if;
  return query
    select v.id, v.naam, v.klas, v.data, v.bijgewerkt
    from voortgang v
    where v.thema = p_thema
    order by v.klas, v.naam;
end;
$$;

-- 6. Docent verwijdert een leerling (bijvoorbeeld een dubbele of foute naam).
create or replace function public.docent_verwijder(p_code text, p_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_code is null or p_code <> (select waarde from instellingen where sleutel = 'docentcode') then
    perform pg_sleep(1);
    raise exception 'Onjuiste docentcode';
  end if;
  delete from voortgang where id = p_id;
end;
$$;

revoke all on function public.opslaan(uuid, text, text, text, jsonb) from public;
revoke all on function public.docent_overzicht(text, text) from public;
revoke all on function public.docent_verwijder(text, uuid) from public;
grant execute on function public.opslaan(uuid, text, text, text, jsonb) to anon, authenticated;
grant execute on function public.docent_overzicht(text, text) to anon, authenticated;
grant execute on function public.docent_verwijder(text, uuid) to anon, authenticated;
