# prox_chat

## Opis projektu

`prox_chat` to aplikacja mobilna napisana we Flutterze, która umożliwia wyszukiwanie oraz wymianę wiadomości z urządzeniami znajdującymi się w pobliskiej sieci lokalnej.

## Jak to działa

- Peer rozgłasza swoją obecność w sieci lokalnej przy użyciu protokołu UDP.
- Każdy peer wysyła okresowo wiadomość `HELLO` na adres broadcast, dzięki czemu inne urządzenia mogą go wykryć.
- Po wykryciu peerów, nawiązywana jest komunikacja tekstowa przez krótkie połączenia TCP.
- Wiadomości są przesyłane jako pojedyncze zapytania TCP: połączenie jest otwierane, wiadomość wysyłana, a następnie połączenie jest zamykane.

## Architektura

- `DiscoveryService` odpowiada za wykrywanie peerów z wykorzystaniem UDP broadcast.
- `ChatService` nasłuchuje przychodzących połączeń TCP i wysyła wiadomości do wybranego peer-a.
- `ChatScreen` wyświetla czat w formie dymków oraz przechowuje historię rozmów w lokalnym magazynie urządzenia.
- `ProximityScreen` pokazuje listę znalezionych peerów oraz umożliwia odświeżenie odkrywania sieci.

## Funkcje

- Wykrywanie peerów przez UDP broadcast.
- Wysyłanie i odbieranie wiadomości przez TCP (krótkie połączenia).
- Lokalna pamięć historii wiadomości na urządzeniu.
- Informowanie o rozłączonym peerze w widoku czatu.
- Ciemny motyw UI z widokiem dymków jak w komunikatorach.
- Ręczne odświeżanie discovery (reset UDP).

## Instrukcja uruchomienia

1. Pobierz plik `prox_chat.app` z odpowiedniego folderu.
2. Zainstaluj go na urządzeniu.
3. Uruchom aplikację z urządzenia.

## Uruchomienie dla deweloperów

1. Zainstaluj Flutter oraz skonfiguruj środowisko zgodnie z dokumentacją Flutter.
2. Przejdź do katalogu projektu.

3. Pobierz zależności:

```bash
flutter pub get
```

4. Uruchom aplikację na emulatorze lub urządzeniu:

```bash
flutter run
```

## Licencja

Projekt jest objęty licencją MIT.

### Treść licencji MIT

```
MIT License

Copyright (c) 2026 prox_chat

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Uwagi dla wykładowcy

Projekt demonstruje prosty mechanizm P2P discovery w sieci lokalnej oraz aplikację czatu opartą na krótkich połączeniach TCP.

- Opracowane rozwiązanie jest prototypowe i przeznaczone do działania w sieci lokalnej.
- Aplikacja używa `shared_preferences` do przechowywania historii rozmów po stronie urządzenia.
- Obecna implementacja nie uwzględnia zaawansowanego szyfrowania ani uwierzytelniania.
- Można rozszerzyć projekt o mechanizmy NAT traversal, szyfrowanie oraz trwałą bazę danych.

## AI Notice:

Narzędzia sztucznej inteligencji zostały wykorzystane w projekcie jako asystent programistyczny do:

- Weryfikacji zgodności kodu z konwencjami języka Dart.

- Szybszego wyszukiwania rozwiązań w dokumentacji Flutter.

- Korekty i formatowania dokumentacji technicznej (README.md).
