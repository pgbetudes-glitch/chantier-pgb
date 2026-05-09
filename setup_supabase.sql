-- COORDINATEUR CHANTIER v10 -- Script SQL Supabase
-- Coller et executer en entier dans Supabase > Editeur SQL

create table if not exists chantiers (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  nom text not null,
  client text,
  date_debut date,
  date_fin date,
  statut text default 'en_cours',
  data jsonb default '{}'::jsonb
);

create table if not exists avancements (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  chantier_id uuid references chantiers(id) on delete cascade,
  date date not null,
  lot text not null,
  description text,
  pourcentage integer default 0,
  observations text,
  data jsonb default '{}'::jsonb
);

create table if not exists points_bloquants (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  chantier_id uuid references chantiers(id) on delete cascade,
  titre text not null,
  description text,
  priorite text default 'normale',
  statut text default 'ouvert',
  responsable text,
  date_limite date,
  data jsonb default '{}'::jsonb
);

create table if not exists taches (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  chantier_id uuid references chantiers(id) on delete cascade,
  titre text not null,
  description text,
  priorite text default 'normale',
  statut text default 'a_faire',
  assignee text,
  date_echeance date,
  data jsonb default '{}'::jsonb
);

create table if not exists intervenants (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  chantier_id uuid references chantiers(id) on delete cascade,
  nom text not null,
  entreprise text,
  role text,
  telephone text,
  email text,
  data jsonb default '{}'::jsonb
);

create table if not exists reunions (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  chantier_id uuid references chantiers(id) on delete cascade,
  date date not null,
  type text,
  participants text[],
  compte_rendu text,
  decisions text[],
  data jsonb default '{}'::jsonb
);

alter table chantiers enable row level security;
alter table avancements enable row level security;
alter table points_bloquants enable row level security;
alter table taches enable row level security;
alter table intervenants enable row level security;
alter table reunions enable row level security;

create policy "acces_public" on chantiers for all using (true) with check (true);
create policy "acces_public" on avancements for all using (true) with check (true);
create policy "acces_public" on points_bloquants for all using (true) with check (true);
create policy "acces_public" on taches for all using (true) with check (true);
create policy "acces_public" on intervenants for all using (true) with check (true);
create policy "acces_public" on reunions for all using (true) with check (true);
