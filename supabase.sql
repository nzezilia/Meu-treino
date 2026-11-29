-- Meu Treino: rode uma vez no SQL Editor do Supabase.
-- 1 linha por usuário com todos os dados do app (JSON), protegida por RLS.
create table if not exists public.ftrack (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.ftrack enable row level security;
grant select, insert, update, delete on public.ftrack to authenticated;
create policy "ftrack: ler a própria linha" on public.ftrack for select to authenticated using ((select auth.uid()) = user_id);
create policy "ftrack: criar a própria linha" on public.ftrack for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "ftrack: alterar a própria linha" on public.ftrack for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "ftrack: apagar a própria linha" on public.ftrack for delete to authenticated using ((select auth.uid()) = user_id);

-- Fotos de progresso: bucket privado; cada usuário só acessa a pasta <user_id>/.
insert into storage.buckets (id, name, public) values ('fotos', 'fotos', false) on conflict (id) do nothing;
create policy "fotos: ler as próprias" on storage.objects for select to authenticated using (bucket_id = 'fotos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "fotos: enviar as próprias" on storage.objects for insert to authenticated with check (bucket_id = 'fotos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "fotos: substituir as próprias" on storage.objects for update to authenticated using (bucket_id = 'fotos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "fotos: apagar as próprias" on storage.objects for delete to authenticated using (bucket_id = 'fotos' and (storage.foldername(name))[1] = (select auth.uid())::text);
