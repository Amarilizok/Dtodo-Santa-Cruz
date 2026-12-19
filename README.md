# D'Todo Santa Cruz · Tienda WhatsApp

Tienda online basada en el HTML que compartiste, rediseñada con el logo DSC y los colores azul marino, dorado y beige. El flujo de compra termina en WhatsApp.

## Incluye
- Catálogo adaptable a celular y computadora.
- Búsqueda y filtros por Mujer, Hombre, Hogar, Ofertas y Otros.
- Carrito con cantidades por unidad (cada pulsación agrega una unidad).
- Formulario de nombre, dirección y notas del pedido.
- Preparación del mensaje y apertura de WhatsApp al número configurado.
- Catálogo real conectado a Supabase cuando se configura.
- Panel privado con login y comprobación del rol `admin`.
- Alta y eliminación de productos, con SKU, precio, costo, stock, categoría, etiqueta y URL de foto.
- Base de datos con clientes, productos, categorías, pedidos, inventario, proveedores, compras, gastos, envíos, cupones y auditoría.
- Logo adjunto en `public/logo-dtodo.png`.

## Requisitos
Node.js 20+ y una cuenta de Supabase.

## Instalación
```bash
npm install
```
Copiá `.env.example` a `.env.local` y completá:
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `NEXT_PUBLIC_WHATSAPP_NUMBER` (Bolivia: 591 + número, sin + ni espacios)

Luego ejecutá:
```bash
npm run dev
```
Abrí http://localhost:3000.

## Conectar base de datos
1. Creá un proyecto en https://supabase.com.
2. Copiá URL y anon key desde Project Settings → API.
3. En Supabase → SQL Editor, ejecutá todo `supabase/schema.sql`.
4. Reiniciá Next.js.

## Habilitar panel de dueña
1. Registrá un usuario en `/registro`.
2. En Supabase → Authentication → Users, copiá el UUID de ese usuario.
3. En SQL Editor ejecutá:
```sql
update public.profiles set role='admin' where id='UUID-DE-TU-USUARIO';
```
4. Iniciá sesión en `/login` y abrí `/admin`.

No uses una clave fija dentro del HTML. La autorización se verifica con Supabase Auth y el rol del perfil. Las políticas RLS del SQL restringen las operaciones administrativas.

## Cambiar el WhatsApp
Editá `NEXT_PUBLIC_WHATSAPP_NUMBER` en `.env.local`. Formato: `59161500650`. Reiniciá el servidor después del cambio.

## Importante antes de publicar
Esta versión está pensada para recibir consultas y pedidos por WhatsApp. El carrito arma el mensaje y abre el chat; no confirma pagos ni registra por sí solo la venta en la base de datos. La sección de administración gestiona el catálogo. El módulo de pedidos/finanzas de la base de datos queda preparado para una siguiente integración.
Para operar en producción:
- Subir imágenes a Supabase Storage en vez de usar URLs externas.
- Definir stock real, reserva y actualización del inventario al confirmar ventas.
- Confirmar disponibilidad y precio final por WhatsApp.
- Configurar políticas de privacidad, cambios, devoluciones y envíos.
- Revisar RLS, autenticación y pruebas de seguridad antes de publicar.
- Desplegar en Vercel y conectar un dominio propio.

No se incluye una clave de administración predefinida ni datos bancarios inventados.
