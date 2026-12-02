-- SERUMAP: tabla compartida de reseñas para Supabase
-- Ejecuta este archivo completo en Supabase > SQL Editor > New query.

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 80),
  region text not null check (region in (
    'Amazonas','Áncash','Apurímac','Arequipa','Ayacucho','Cajamarca',
    'Callao','Cusco','Huancavelica','Huánuco','Ica','Junín','La Libertad',
    'Lambayeque','Lima','Loreto','Madre de Dios','Moquegua','Pasco',
    'Piura','Puno','San Martín','Tacna','Tumbes','Ucayali'
  )),
  cat text not null default '' check (char_length(cat) <= 20),
  rating integer not null check (rating between 1 and 5),
  text text not null default '' check (char_length(text) <= 800),
  created_at timestamptz not null default now()
);

alter table public.reviews enable row level security;

grant select, insert on public.reviews to anon, authenticated;

drop policy if exists "Anyone can read reviews" on public.reviews;
create policy "Anyone can read reviews"
on public.reviews for select
to anon, authenticated
using (true);

drop policy if exists "Anyone can add valid reviews" on public.reviews;
create policy "Anyone can add valid reviews"
on public.reviews for insert
to anon, authenticated
with check (
  char_length(trim(name)) between 2 and 80
  and char_length(text) <= 800
  and rating between 1 and 5
);

-- Add the table to Realtime only if it is not already published.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'reviews'
  ) then
    alter publication supabase_realtime add table public.reviews;
  end if;
end $$;

-- No public UPDATE or DELETE policy is created:
-- visitors can read and submit reviews, but cannot edit or delete others' reviews.
