# Zdalny dostęp do komputerów przy maszynach (RustDesk)

Własny serwer RustDesk na tym samym VPS co BusBar CAD (Hetzner 2.31.1.120). Przez niego łączysz się
z komputerami przy wycinarkach z PC albo z telefonu. RustDesk jest darmowy także w firmie, a
połączenia nie idą przez cudze serwery.

```
telefon / PC ──► VPS 2.31.1.120 (RustDesk: porty 21115–21117) ◄── komputery przy maszynach
```

Serwer ma własny folder `/opt/rustdesk` i własny projekt Compose `rustdesk`, więc **nie dotyka
Friendcorda ani BusBar CAD**.

## 1. Instalacja serwera (raz, z PC)

Z folderu tego repozytorium, ten sam klucz SSH co przy wdrożeniu CAD-a:

```powershell
powershell -ExecutionPolicy Bypass -File deploy\deploy-rustdesk.ps1 -Ip 2.31.1.120
```

Na końcu skrypt wypisze:

```
>>>   Serwer ID:          2.31.1.120
>>>   Serwer przekaznika: 2.31.1.120
>>>   Klucz:              AbC123...=
```

**Zapisz klucz** (np. w menedżerze haseł). Odczytasz go też później:

```powershell
ssh root@2.31.1.120 "cat /opt/rustdesk/data/id_ed25519.pub"
```

Ponowne uruchomienie skryptu aktualizuje serwer. Klucz zostaje.

## 2. Zapora

Serwer potrzebuje otwartych portów:

| Port | Protokół |
|---|---|
| 21115–21117 | TCP |
| 21116 | UDP |

- **ufw** na serwerze: skrypt otwiera porty sam, jeśli zapora jest włączona.
- **Firewall w panelu Hetzner Cloud** (Firewalls): jeśli jest przypisany do serwera, dodaj tam
  te reguły ręcznie (Inbound, źródło: Any IPv4 / Any IPv6).

## 3. Komputery przy maszynach (Windows)

1. Pobierz RustDesk z **https://rustdesk.com** i zainstaluj (opcja „Zainstaluj”, nie tylko
   uruchomienie, żeby działał jako usługa i łączył się także bez nikogo przy komputerze).
2. **Ustawienia → Sieć → Serwer ID/przekaźnika** (najpierw „Odblokuj ustawienia sieci”):
   - Serwer ID: `2.31.1.120`
   - Serwer przekaźnika: `2.31.1.120`
   - Klucz: klucz z kroku 1
   - Serwer API: zostaw puste
3. **Ustawienia → Bezpieczeństwo → Hasło**: wybierz „Użyj hasła stałego” i ustaw długie hasło.
4. Zapisz **ID** komputera z okna głównego i podpisz je, np. „Wycinarka 1”, „Wycinarka 2”.

Na dole okna RustDeska powinno być „Gotowy” (zielona kropka). Jeśli jest błąd połączenia, sprawdź
klucz i porty w zaporze.

## 4. Twój PC i telefon

To samo ustawienie serwera co w kroku 3.2:

- **PC:** Ustawienia → Sieć → Serwer ID/przekaźnika.
- **Telefon (Android / iPhone):** aplikacja RustDesk → Ustawienia → Serwer ID/przekaźnika.

Potem wpisz ID komputera, połącz się i podaj hasło stałe. Na telefonie przydaje się tryb myszy
(dokładniejszy) i zoom dwoma palcami.

## Utrzymanie

- **Logi:** `ssh root@2.31.1.120 "docker logs --tail=50 rustdesk-hbbs"`
- **Kopia klucza:** folder `/opt/rustdesk/data`. Jeśli klucz zginie, trzeba wpisać nowy na każdym
  urządzeniu.
- **Wyłączenie serwera:** `ssh root@2.31.1.120 "cd /opt/rustdesk && docker compose -p rustdesk down"`
