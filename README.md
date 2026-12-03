# Cuatro Retos

| # | Reto | API | ¿Clave? |
|---|---|---|---|
| 🚀 1 | Recomendador de películas del fin de semana | [TMDB](https://www.themoviedb.org/) | Sí (gratis) |
| 🐱 2 | Generador de memes de gatos con filtros | [Cataas](https://cataas.com) | No |
| 🌦️ 3 | Clima minimalista (+ geolocalización) | [OpenWeatherMap](https://openweathermap.org/api) | Sí (gratis) |
| 🪙 4 | Convertidor de criptomonedas | [CoinGecko](https://www.coingecko.com/en/api) | No |

## 🔑 Claves de las APIs

1. Copia `claves.ejemplo.json` y nómbralo `claves.json`.
2. Pega tus claves:
   - **TMDB**: crea una cuenta en themoviedb.org → *Settings → API*. Sirve la **API Key** o el **API Read Access Token**.
   - **OpenWeatherMap**: crea una cuenta en openweathermap.org → *API keys*. Una clave nueva puede tardar hasta 2 horas en activarse.
3. `claves.json` está en `.gitignore`, así que **nunca se sube a GitHub**.

Los retos 2 y 4 funcionan sin claves.

## ▶️ Cómo ejecutar

```bash
flutter pub get
flutter run --dart-define-from-file=claves.json
flutter test
```

En VS Code basta con **F5**: `.vscode/launch.json` ya agrega las claves.

## 🗂️ Estructura

```
lib/
  main.dart                      menú con los 4 retos
  config/claves.dart             lee las claves de claves.json
  comun/                         errores y widgets compartidos
  retos/
    peliculas/                   pelicula.dart · servicio_tmdb.dart · pantalla_peliculas.dart
    gatos/                       url_gato.dart · pantalla_gatos.dart
    clima/                       clima.dart · servicio_clima.dart · ubicacion.dart · pantalla_clima.dart
    cripto/                      cripto.dart · servicio_coingecko.dart · pantalla_cripto.dart
test/
  peliculas_test.dart · gatos_test.dart · clima_test.dart · cripto_test.dart · widget_test.dart
```

Cada reto separa el **servicio** (habla con la API) de la **pantalla** (muestra los datos). Así las pruebas usan `MockClient` y no necesitan internet.
