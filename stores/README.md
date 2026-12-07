# Recursos para as tendas

Todo o necesario para publicar **Isto é Galego** en Google Play e na App Store. Creador e titular: **CUAC FM** (Colectivo de Universitarios Activos).

```
stores/
  android/
    icona-512.png                  Icona da tenda (512×512, PNG)
    grafico-destacado-1024x500.png Gráfico destacado (1024×500, sen alfa)
    capturas/                      Teléfono, 1080×1920 (9:16), 4 capturas
  ios/
    icona-1024.png                 Icona da App Store (1024×1024, sen alfa)
    capturas-6.3/                  iPhone 6,1"/6,3" (1206×2622), 4 capturas
    capturas-6.9/                  iPhone 6,9" (1320×2868), 4 capturas
    capturas-6.5/                  iPhone 6,5" (1284×2778), 4 capturas
  textos/
    google-play-gl.md              Ficha de Google Play en galego
    google-play-es.md              Ficha de Google Play en castelán
    app-store-es.md                Ficha da App Store (castelán; a App Store non ten galego)
  orixinais/                       Capturas sen tratar dos emuladores
  xerar/                           HTML co que se compoñen as capturas
```

As iconas da propia app xa están nos proxectos (`app/android/.../mipmap-*`, icona adaptativa, e `app/ios/.../AppIcon.appiconset`).

## Enderezos que piden as tendas

| Campo | Valor |
|---|---|
| Política de privacidade | https://istoegalego.org/privacidade.html |
| Aviso legal / condicións | https://istoegalego.org/aviso-legal.html |
| Web / soporte | https://istoegalego.org |
| Correo de contacto | comunicacion@cuacfm.org |

Estas páxinas están en `web/`, así que só existen en liña cando se publique a web nova en istoegalego.org.

## Google Play

- **Paquete:** `com.cuacfm.istoegalego.org` (o mesmo da app de 2016, para que saia como actualización). Hai que asinar coa mesma chave de entón ou ter activada a sinatura de apps de Google Play.
- **Categoría:** Educación. **Prezo:** gratuíta. **Anuncios:** non.
- **Clasificación de contido:** cuestionario IARC. Respostas: sen violencia, sen contido sexual, sen xogos de azar, sen compras, sen interacción entre usuarios. Agárdase «PEGI 3».
- **Público obxectivo:** maiores de 13 anos (evita os requisitos da política de familias). Se se quere incluír menores, revisar o programa «Deseñado para familias».
- **Seguridade dos datos:** «A app non recolle nin comparte datos de usuario». O progreso gárdase só no dispositivo.
- **Recursos gráficos:** icona 512, gráfico destacado 1024×500 e as 4 capturas de `android/capturas/`.

## App Store

- **Bundle ID:** `org.cuacfm.istoegalego` (o da app existente na App Store, id 553877905, para que saia como actualización). Hai que asinar co equipo de CUAC FM que ten esa app en App Store Connect.
- **Dispositivos:** só iPhone (`TARGETED_DEVICE_FAMILY = 1`), así que non fan falla capturas de iPad. No iPad funciona en modo compatibilidade.
- **Categoría:** Educación. **Prezo:** gratuíta.
- **Clasificación por idades:** todas as respostas «Ningún» → 4+.
- **Privacidade da app:** «Non se recollen datos».
- **Cifrado (export compliance):** só usa HTTPS do sistema → «Non» ao cifrado propio. Podes engadir `ITSAppUsesNonExemptEncryption = NO` en `Info.plist` para non responder en cada versión.
- **Capturas:** usa a carpeta que corresponda ao tamaño que pida App Store Connect: `ios/capturas-6.3/` (iPhone 6,1"/6,3", 1206×2622), `ios/capturas-6.9/` (1320×2868) ou `ios/capturas-6.5/` (1284×2778).
- **Copyright:** © 2026 CUAC FM.

## Antes de enviar

- [ ] Publicar a web nova en istoegalego.org (para que funcionen as URL de privacidade).
- [ ] Revisar o NIF de CUAC FM nas páxinas legais: a web de CUAC FM usa G15526734 no aviso legal e V15526734 na política de privacidade.
- [ ] Android: `flutter build appbundle --release` coa chave de sinatura.
- [ ] iOS: `flutter build ipa` co equipo de CUAC FM en Xcode.
