-- Check-in "oggi niente": un giorno segnato come "senza sessioni" dall'utente.
-- Serve alla streak del diario (Home): un giorno conta se ha almeno una sessione, un
-- check-in qui, oppure cade dentro una tolerance break. Cosi' la serie premia il TENERE
-- il diario, non il consumo, e chi non fuma non perde la streak.
--
-- Migration solo additiva: nuova tabella, nessuna modifica a tabelle/funzioni esistenti.
-- I client vecchi la ignorano. Nessuna funzione SECURITY DEFINER: ognuno legge e scrive
-- solo le proprie righe via RLS.
create table public.day_checkins (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date date not null,
  created_at timestamptz not null default now(),
  constraint day_checkins_user_date_key unique (user_id, date)
);

alter table public.day_checkins enable row level security;

create policy "Users can view own day checkins"
  on public.day_checkins for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can insert own day checkins"
  on public.day_checkins for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can delete own day checkins"
  on public.day_checkins for delete
  to authenticated
  using ((select auth.uid()) = user_id);

comment on table public.day_checkins is
  'Giorni segnati "oggi niente" dall''utente: contano per la streak del diario (Home) insieme ai giorni con sessioni e ai giorni di pausa. Una riga per (utente, giorno).';
