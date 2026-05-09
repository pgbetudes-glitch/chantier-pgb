# 🏗 Coordinateur Chantier v10

Application PWA de coordination de chantier avec synchronisation Supabase en temps réel, code PIN et déploiement GitHub Pages.

---

## 📋 Fichiers du projet

| Fichier | Description |
|---------|-------------|
| `index.html` | Application complète (React sans JSX, ~200 KB) |
| `manifest.json` | Manifest PWA |
| `sw.js` | Service Worker (cache offline) |
| `README.md` | Ce fichier |

---

## 🗄️ Création des tables Supabase

Copiez-collez ce SQL dans **Supabase → SQL Editor** :

```sql
-- ═══════════════════════════════════════════════════════════════
--  COORDINATEUR CHANTIER v10 — Schéma Supabase
--  À exécuter dans Supabase Dashboard > SQL Editor
-- ═══════════════════════════════════════════════════════════════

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

-- ── Activer Row Level Security ──
alter table chantiers enable row level security;
alter table avancements enable row level security;
alter table points_bloquants enable row level security;
alter table taches enable row level security;
alter table intervenants enable row level security;
alter table reunions enable row level security;

-- ── Policies permissives (accès via clé publique) ──
create policy "public_all" on chantiers for all using (true) with check (true);
create policy "public_all" on avancements for all using (true) with check (true);
create policy "public_all" on points_bloquants for all using (true) with check (true);
create policy "public_all" on taches for all using (true) with check (true);
create policy "public_all" on intervenants for all using (true) with check (true);
create policy "public_all" on reunions for all using (true) with check (true);
```

---

## 🚀 Déploiement sur GitHub Pages

### Étape 1 — Créer le dépôt GitHub

```bash
# Depuis le dossier chantier-pgb
git init
git add .
git commit -m "🏗 Coordinateur Chantier v10"
git branch -M main
git remote add origin https://github.com/VOTRE-USER/chantier-pgb.git
git push -u origin main
```

### Étape 2 — Activer GitHub Pages

1. Aller sur votre dépôt GitHub → **Settings**
2. Section **Pages** → Source : **Deploy from a branch**
3. Branche : **main**, dossier : **/ (root)**
4. Cliquer **Save**
5. L'URL sera : `https://VOTRE-USER.github.io/chantier-pgb/`

### Étape 3 — Accéder depuis votre téléphone

Ouvrez l'URL GitHub Pages dans Chrome sur votre téléphone, puis :
- **Android** : Menu → "Ajouter à l'écran d'accueil"
- **iPhone** : Bouton Partager → "Sur l'écran d'accueil"

---

## 🔐 Code PIN

### PIN par défaut : `1234`

**Pour changer le PIN :**
- Dans l'application → Sidebar → bouton **🔐 Changer le PIN**
- Entrez l'ancien PIN, puis le nouveau (2 fois)

**Règles de sécurité :**
- 5 tentatives maximum → blocage 5 minutes
- Session active 8 heures → déverrouillage automatique expiré
- PIN hashé en SHA-256 → jamais stocké en clair

**Réinitialiser le PIN (en cas d'oubli) :**

Ouvrez la console du navigateur (F12) et tapez :
```javascript
// Réinitialiser au PIN 1234
crypto.subtle.digest('SHA-256', new TextEncoder().encode('1234'))
  .then(buf => {
    const hash = Array.from(new Uint8Array(buf)).map(b=>b.toString(16).padStart(2,'0')).join('');
    localStorage.setItem('cdt_v10_pin_hash', hash);
    localStorage.removeItem('cdt_v10_attempts');
    localStorage.removeItem('cdt_v10_blocked_until');
    alert('PIN réinitialisé à 1234');
  });
```

---

## 📱 Accès depuis le téléphone (réseau local)

Si vous voulez tester localement :

```bash
# Dans le dossier chantier-pgb, lancez un serveur HTTP
python -m http.server 8080

# Depuis votre téléphone (même réseau WiFi) :
# http://[IP-DE-VOTRE-PC]:8080/
```

Pour trouver votre IP : `ipconfig` (Windows) ou `ifconfig` (Mac/Linux)

---

## 🔄 Synchronisation Supabase

| Indicateur | Signification |
|-----------|---------------|
| 🟢 Vert | Connecté et synchronisé |
| 🟠 Orange | Hors ligne — données en local |
| 🔵 Bleu clignotant | Synchronisation en cours |

**Mode hors ligne :** Toutes les modifications sont sauvegardées localement et synchronisées automatiquement quand la connexion est rétablie.

---

## 📦 Supabase — Clés de connexion

```
URL     : https://yqlopcarezagtklcjunf.supabase.co
Clé     : sb_publishable_lVMYqpQv030R34ZCkKkUpw_P4BsLLVG
```

---

## 🗂️ Fonctionnalités

- **Dashboard** — Vue d'ensemble, statistiques, alertes livraisons
- **Avancement** — Observations travaux avec photos
- **Points bloquants** — Suivi des blocages par priorité
- **Tâches** — Bureau et chantier, avec statuts (Réalisé/Retard)
- **Intervenants** — Annuaire global des sous-traitants
- **Réunions** — Compte-rendus et participants
- **Planning** — Gantt avec dates de livraison
- **Plans & Annotations** — Import PDF, annotations, pins
- **CR Architecte** — Import et extraction automatique
- **Signaux rapides** ⚡ — Alerte urgente depuis chantier
- **Export CR** — Compte rendu global multi-chantiers (PDF)

---

*Coordinateur Chantier v10 — Omrane PGB — Mai 2026*
