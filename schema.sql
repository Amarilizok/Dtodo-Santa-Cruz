-- D'Todo Santa Cruz: esquema inicial PostgreSQL / Supabase
create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  role text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique not null,
  parent_id uuid references public.categories(id),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  sku text unique,
  name text not null,
  description text,
  category_id uuid references public.categories(id),
  price numeric(12,2) not null check(price >= 0),
  cost numeric(12,2) not null default 0 check(cost >= 0),
  stock integer not null default 0 check(stock >= 0),
  image_url text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);


alter table public.products add column if not exists category text not null default 'Otros';
alter table public.products add column if not exists badge text;

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references auth.users(id),
  customer_name text not null,
  phone text not null,
  email text,
  department text not null,
  city text not null,
  address text not null,
  notes text,
  payment_method text not null check(payment_method in ('qr','transferencia')),
  shipping_method text not null default 'por_confirmar',
  subtotal numeric(12,2) not null default 0,
  shipping_cost numeric(12,2) not null default 0,
  discount numeric(12,2) not null default 0,
  total numeric(12,2) not null default 0,
  status text not null default 'pendiente_pago',
  payment_status text not null default 'pendiente',
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  product_name text not null,
  quantity integer not null check(quantity > 0),
  unit_price numeric(12,2) not null,
  line_total numeric(12,2) not null
);

create table if not exists public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id),
  movement_type text not null check(movement_type in ('entrada','salida','ajuste','reserva','liberacion')),
  quantity integer not null,
  reason text,
  order_id uuid references public.orders(id),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.suppliers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text,
  email text,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.purchases (
  id uuid primary key default gen_random_uuid(),
  supplier_id uuid references public.suppliers(id),
  reference text,
  total numeric(12,2) not null default 0,
  status text not null default 'registrada',
  created_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  description text not null,
  category text not null,
  amount numeric(12,2) not null check(amount >= 0),
  expense_date date not null default current_date,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.shipments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  carrier text,
  tracking_code text,
  shipping_cost numeric(12,2) not null default 0,
  status text not null default 'por_coordinar',
  shipped_at timestamptz,
  delivered_at timestamptz
);

create table if not exists public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  discount_type text not null check(discount_type in ('fixed','percent')),
  discount_value numeric(12,2) not null,
  active boolean not null default true,
  expires_at timestamptz
);

create table if not exists public.audit_log (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id),
  action text not null,
  entity text not null,
  entity_id text,
  details jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin'); $$;

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.inventory_movements enable row level security;
alter table public.suppliers enable row level security;
alter table public.purchases enable row level security;
alter table public.expenses enable row level security;
alter table public.shipments enable row level security;
alter table public.coupons enable row level security;
alter table public.audit_log enable row level security;

-- Perfiles: cada cliente ve y actualiza su propio perfil; admin ve todos.
create policy "profile read own or admin" on public.profiles for select using (id=auth.uid() or public.is_admin());
create policy "profile update own" on public.profiles for update using (id=auth.uid()) with check (id=auth.uid());
create policy "profile insert self" on public.profiles for insert with check (id=auth.uid());

-- Catálogo público de lectura; solo administradores escriben.
create policy "public read active categories" on public.categories for select using (active=true or public.is_admin());
create policy "admin manage categories" on public.categories for all using (public.is_admin()) with check (public.is_admin());
create policy "public read active products" on public.products for select using (active=true or public.is_admin());
create policy "admin manage products" on public.products for all using (public.is_admin()) with check (public.is_admin());

-- Los pedidos pueden crearse como invitado; clientes autenticados ven sus pedidos y admin todos.
create policy "guest create order" on public.orders for insert with check (customer_id is null or customer_id=auth.uid());
create policy "customer read own orders" on public.orders for select using (customer_id=auth.uid() or public.is_admin());
create policy "admin update orders" on public.orders for update using (public.is_admin()) with check (public.is_admin());
create policy "guest create order items" on public.order_items for insert with check (
  exists(select 1 from public.orders o where o.id=order_id and (o.customer_id is null or o.customer_id=auth.uid()))
);
create policy "customer read own items" on public.order_items for select using (
  exists(select 1 from public.orders o where o.id=order_id and (o.customer_id=auth.uid() or public.is_admin()))
);
create policy "admin manage order items" on public.order_items for all using (public.is_admin()) with check (public.is_admin());

-- Tablas operativas privadas.
create policy "admin inventory" on public.inventory_movements for all using (public.is_admin()) with check (public.is_admin());
create policy "admin suppliers" on public.suppliers for all using (public.is_admin()) with check (public.is_admin());
create policy "admin purchases" on public.purchases for all using (public.is_admin()) with check (public.is_admin());
create policy "admin expenses" on public.expenses for all using (public.is_admin()) with check (public.is_admin());
create policy "admin shipments" on public.shipments for all using (public.is_admin()) with check (public.is_admin());
create policy "public read active coupons" on public.coupons for select using (active=true);
create policy "admin manage coupons" on public.coupons for all using (public.is_admin()) with check (public.is_admin());
create policy "admin audit log" on public.audit_log for all using (public.is_admin()) with check (public.is_admin());

-- Categorías iniciales (editables desde Supabase).
insert into public.categories(name,slug) values
('Moda','moda'),('Belleza','belleza'),('Hogar','hogar'),
('Tecnología','tecnologia'),('Accesorios','accesorios'),('Papelería','papeleria')
on conflict(slug) do nothing;

-- Para otorgar administración a tu usuario después de registrarte:
-- update public.profiles set role='admin' where id='UUID-DE-TU-USUARIO';


-- Checkout seguro: calcula precios desde la base de datos, bloquea filas y
-- descuenta stock de forma atómica. No confía en precios enviados por el navegador.
create or replace function public.create_store_order(p_order jsonb)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order_id uuid := gen_random_uuid();
  v_customer_id uuid := auth.uid();
  v_item jsonb;
  v_product public.products%rowtype;
  v_qty integer;
  v_subtotal numeric(12,2) := 0;
begin
  if coalesce(trim(p_order->>'customer_name'),'') = '' or
     coalesce(trim(p_order->>'phone'),'') = '' or
     coalesce(trim(p_order->>'address'),'') = '' then
    raise exception 'Faltan datos obligatorios del comprador';
  end if;
  if p_order->>'payment_method' not in ('qr','transferencia') then
    raise exception 'Medio de pago no válido';
  end if;
  if jsonb_typeof(p_order->'items') <> 'array' or jsonb_array_length(p_order->'items') = 0 then
    raise exception 'El carrito está vacío';
  end if;

  -- Bloquea cada producto durante la validación para evitar sobreventa concurrente.
  for v_item in select value from jsonb_array_elements(p_order->'items')
  loop
    v_qty := (v_item->>'quantity')::integer;
    if v_qty < 1 then raise exception 'Cantidad no válida'; end if;
    select * into v_product from public.products
      where id=(v_item->>'product_id')::uuid and active=true
      for update;
    if not found then raise exception 'Uno de los productos ya no está disponible'; end if;
    if v_product.stock < v_qty then
      raise exception 'Stock insuficiente para: %', v_product.name;
    end if;
    v_subtotal := v_subtotal + (v_product.price * v_qty);
  end loop;

  insert into public.orders(
    id,customer_id,customer_name,phone,email,department,city,address,notes,
    payment_method,shipping_method,subtotal,shipping_cost,total,status,payment_status
  ) values (
    v_order_id,v_customer_id,p_order->>'customer_name',p_order->>'phone',
    nullif(p_order->>'email',''),p_order->>'department',p_order->>'city',
    p_order->>'address',p_order->>'notes',p_order->>'payment_method',
    coalesce(p_order->>'shipping_method','por_confirmar'),v_subtotal,0,v_subtotal,
    'pendiente_pago','pendiente'
  );

  for v_item in select value from jsonb_array_elements(p_order->'items')
  loop
    v_qty := (v_item->>'quantity')::integer;
    select * into v_product from public.products
      where id=(v_item->>'product_id')::uuid
      for update;
    insert into public.order_items(order_id,product_id,product_name,quantity,unit_price,line_total)
      values(v_order_id,v_product.id,v_product.name,v_qty,v_product.price,v_product.price*v_qty);
    update public.products set stock=stock-v_qty,updated_at=now() where id=v_product.id;
    insert into public.inventory_movements(product_id,movement_type,quantity,reason,order_id)
      values(v_product.id,'reserva',v_qty,'Reserva por pedido pendiente de pago',v_order_id);
  end loop;
  return v_order_id;
end;
$$;

revoke all on function public.create_store_order(jsonb) from public;
grant execute on function public.create_store_order(jsonb) to anon, authenticated;
