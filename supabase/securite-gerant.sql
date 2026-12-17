-- Sécurité de la base GN&M (projet Supabase gnm-devis-app), appliquée le 17/12/2026.
--
-- Avant : la clé publique de l'appli (visible dans le code de la page) suffisait
-- pour lire, modifier ou effacer toutes les demandes de devis et tous les avis.
-- Après :
--   * un visiteur peut seulement ENVOYER une demande de devis ou un avis ;
--   * seul le compte gérant connecté (gabonnettoyage@gmail.com) peut lire,
--     modifier ou supprimer ces données.
--
-- Le compte gérant est un utilisateur Supabase Auth. Pour changer son mot de
-- passe : tableau de bord Supabase > Authentication > Users.

create or replace function public.est_gerant()
returns boolean
language sql
stable
set search_path = ''
as $$
  select auth.uid() = '22c24e9f-28d8-4978-be56-c4982fae6f7d'::uuid
$$;

-- Demandes de devis ---------------------------------------------------------
drop policy if exists "Allow public access" on public.quotes;

create policy "visiteur : envoyer une demande" on public.quotes
  for insert to anon, authenticated
  with check (status = 'Demande');

create policy "gerant : tout" on public.quotes
  for all to authenticated
  using (public.est_gerant())
  with check (public.est_gerant());

-- Avis clients --------------------------------------------------------------
drop policy if exists "allow anon select" on public.client_reviews;
drop policy if exists "allow anon update" on public.client_reviews;
-- « allow anon insert » est conservée : c'est le formulaire /avis/.

create policy "gerant : tout" on public.client_reviews
  for all to authenticated
  using (public.est_gerant())
  with check (public.est_gerant());

-- Demandes d'avis (table vide, pas utilisée par les pages publiques) ---------
drop policy if exists "allow anon insert review_requests" on public.review_requests;
drop policy if exists "allow anon select review_requests" on public.review_requests;
drop policy if exists "allow anon update review_requests" on public.review_requests;

create policy "gerant : tout" on public.review_requests
  for all to authenticated
  using (public.est_gerant())
  with check (public.est_gerant());
