-- Magazyn kolagenów – tabela ruchów magazynowych
-- Wklej całość w Supabase: SQL Editor -> New query -> Run

create table if not exists public.moves (
  id   text primary key,
  p    text    not null check (p in ('matcha','malina')),   -- produkt
  t    text    not null check (t in ('wyd','dost','kor')),  -- wydanie / dostawa / korekta
  d    integer not null,                                    -- zmiana stanu (+/-)
  note text,                                                -- notatka
  at   bigint  not null,                                    -- czas w ms (automatycznie)
  by   uuid    default auth.uid() references auth.users on delete set null
);

-- Tylko zalogowani użytkownicy (Ty i wspólnicy) widzą i zmieniają dane
alter table public.moves enable row level security;

drop policy if exists "zalogowani czytaja"  on public.moves;
drop policy if exists "zalogowani dodaja"   on public.moves;
drop policy if exists "zalogowani zmieniaja" on public.moves;
drop policy if exists "zalogowani usuwaja"  on public.moves;

create policy "zalogowani czytaja"   on public.moves for select to authenticated using (true);
create policy "zalogowani dodaja"    on public.moves for insert to authenticated with check (true);
create policy "zalogowani zmieniaja" on public.moves for update to authenticated using (true) with check (true);
create policy "zalogowani usuwaja"   on public.moves for delete to authenticated using (true);

-- Synchronizacja na żywo między urządzeniami
alter publication supabase_realtime add table public.moves;

-- Uprawnienia do tabeli tylko dla zalogowanych (anonimowi nie mają żadnych)
grant select, insert, update, delete on public.moves to authenticated;
