create table public.menu_state (
  id integer primary key check (id = 1),
  data jsonb not null
);

insert into public.menu_state (id, data)
values (
  1,
  $menu$
  {
    "name": "Café Esquina",
    "subtitle": "Buen café, algo rico y un ratito para ti.",
    "currency": "USD",
    "items": [
      {"id":"espresso","name":"Espresso","description":"Corto, intenso y recién molido.","category":"Cafés","price":2,"available":true},
      {"id":"cappuccino","name":"Capuchino","description":"Espresso doble con leche cremosa y cacao.","category":"Cafés","price":3.5,"available":true},
      {"id":"iced-latte","name":"Latte frío","description":"Espresso, leche y hielo.","category":"Cafés","price":4,"available":true},
      {"id":"avocado-toast","name":"Tostada de aguacate","description":"Pan de masa madre, aguacate, limón y semillas.","category":"Para comer","price":6,"available":true},
      {"id":"croissant","name":"Croissant de mantequilla","description":"Horneado cada mañana.","category":"Para comer","price":3,"available":true},
      {"id":"chicken-sandwich","name":"Sándwich de pollo","description":"Pollo a la plancha, hojas verdes y aderezo de la casa.","category":"Para comer","price":8,"available":true},
      {"id":"brownie","name":"Brownie de chocolate","description":"Hecho en casa; pregunta por el de hoy.","category":"Algo dulce","price":3.5,"available":true},
      {"id":"lemon-cake","name":"Queque de limón","description":"Suave, con glaseado cítrico.","category":"Algo dulce","price":3,"available":false},
      {"id":"ice-cream","name":"Helado artesanal","description":"Dos bolas; pregunta por los sabores del día.","category":"Helados","price":4.5,"available":true}
    ]
  }
  $menu$::jsonb
)
on conflict (id) do nothing;

create table public.menu_admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.menu_state enable row level security;
alter table public.menu_admins enable row level security;

revoke all on public.menu_state from anon, authenticated;
revoke all on public.menu_admins from anon, authenticated;

grant select on public.menu_state to anon, authenticated;
grant update on public.menu_state to authenticated;
grant select on public.menu_admins to authenticated;

create policy "Anyone can read the public menu"
on public.menu_state
for select
to anon, authenticated
using (id = 1);

create policy "Authorized owners can update the menu"
on public.menu_state
for update
to authenticated
using (
  exists (
    select 1
    from public.menu_admins
    where user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1
    from public.menu_admins
    where user_id = (select auth.uid())
  )
);

create policy "Owners can read their own authorization"
on public.menu_admins
for select
to authenticated
using (user_id = (select auth.uid()));
