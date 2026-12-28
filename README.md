# app_cliente

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Pendientes

Anotados el 28/12/2026. Marcar con `[x]` al terminarlos.

### Incoherencias para el usuario

- [ ] Dice "No pagas nada hasta que el trabajo esté hecho", pero cobra 30 % de adelanto si pasa de S/ 300.
- [ ] El adelanto con Yape o Plin no muestra QR ni número.
- [ ] Dice "Boletas enviadas a tu correo", pero la app nunca pide un correo.
- [ ] El RUC se guarda, pero ni el pago ni el historial lo usan.
- [ ] "Volvió a fallar" es motivo de disputa, pero solo se puede disputar antes de pagar. Falta el reclamo de garantía.
- [ ] La recomendada dice ser "la mejor por precio y llegada", pero solo se ordena por precio.
- [ ] Si nadie oferta en 15 minutos, no hay botón para volver a pedir.

### Antes de conectar con Chamba Pro

- [ ] Faltan repositorios de órdenes, perfil, billetera y notificaciones. Solo login y publicar tienen interfaz.
- [ ] `publish()` no devuelve nada y el ID se inventa en el celular. Debe devolver la orden creada por el servidor.
- [ ] Falta un estado "verificando pago". Hoy "Ya pagué" cierra la orden sin comprobar nada, y `pay()` no recibe qué tarjeta se usó.
- [ ] El servidor debe validar precios, etapas y cancelaciones.
- [ ] `orders`, `home`, `profile` y `request` se importan entre sí. Conviene separarlos antes de que crezca.

### Antes de publicar

- [ ] El release de Android se firma con la clave debug.
- [ ] El nombre en Android es `app_cliente` y el ícono es el de Flutter.
- [ ] Falta el español en los textos propios de Flutter, como copiar y pegar.
- [ ] Los campos de tarjeta deben ser los del SDK de la pasarela.
- [ ] Validar con el contador los textos de pensión y Nuevo RUS.
