create table if not exists public.folders (user_id uuid not null references auth.users on delete cascade, name text not null, primary key(user_id,name));
create table if not exists public.posts (user_id uuid not null references auth.users on delete cascade, url text not null, author text not null default '', content text not null default '', images text[] not null default '{}', folder text not null default '未分類', tags text[] not null default '{}', note text not null default '', favorite boolean not null default false, created_at timestamptz not null default now(), primary key(user_id,url));
alter table public.posts enable row level security;
alter table public.folders enable row level security;
create policy "own posts" on public.posts for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy "own folders" on public.folders for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
revoke all on public.posts,public.folders from anon;
grant select,insert,update,delete on public.posts,public.folders to authenticated;
create unique index if not exists posts_shortcode_unique on public.posts (user_id, (substring(url from '/post/([A-Za-z0-9_-]+)')));
