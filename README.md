# Analiza efektywności marketingu

## Cel projektu

Celem projektu jest sprawdzenie, które kanały i kampanie reklamowe pozyskują użytkowników najniższym kosztem, a jednocześnie przyciągają osoby, które faktycznie korzystają z aplikacji.

Analiza obejmuje również zmiany wyników w czasie, istotność statystyczną różnic między kanałami oraz rozbieżności w danych raportowanych przez sieci reklamowe.

## Technologie

Python · SQL · Google BigQuery · Data Studio · Jupyter Notebook · Git · GitHub

## Dashboard

[Przejdź do interaktywnego dashboardu w Data Studio](https://datastudio.google.com/reporting/c2b851fa-0b89-435e-b9b4-d8d2cf7b41f2)

### Strona 1 – Efektywność kanałów

Porównanie wydatków reklamowych, liczby instalacji, zaangażowania użytkowników oraz kosztów ich pozyskania.

![Efektywność kanałów](images/01_efektywnosc_kanalow.png)

### Strona 2 – Jakość pozyskania

Analiza zaangażowania w kolejnych miesiącach, skuteczności kampanii, różnic w atrybucji oraz wyników testów statystycznych.

![Jakość pozyskania](images/02_jakosc_pozyskania.png)

Dashboard umożliwia filtrowanie wyników według daty, kanału i kampanii. Analiza atrybucji oraz wyniki testów statystycznych dotyczą całego analizowanego okresu i są niezależne od filtrów.

## Źródła danych

| Plik | Zawartość | Liczba rekordów |
|---|---|---:|
| `installs.csv` | Instalacje przypisane przez MMP | 218 316 |
| `events.csv` | Zdarzenia wykonywane w aplikacji | 1 515 585 |
| `ad_network_downloads.csv` | Pobrania raportowane przez sieci reklamowe | 269 334 |
| `spend.csv` | Wydatki reklamowe w PLN | 3 649 |

Okres analizy: **1 stycznia – 30 listopada 2026 roku**.

## Architektura projektu

Dane w BigQuery podzielono na trzy warstwy:

- **raw** – oryginalne dane źródłowe.
- **staging** – dane po oczyszczeniu i ujednoliceniu.
- **marts** – dane przygotowane do analizy i dashboardu.

```text
Pliki CSV → Python → BigQuery (raw → staging → marts) → Data Studio
```

## Wybór technologii

SQL wykorzystano do czyszczenia, łączenia i agregowania danych oraz obliczania metryk marketingowych. Ponieważ dane znajdowały się w BigQuery, nie było potrzeby pobierania ich do Pythona w celu wykonania tych operacji.

Pythona wykorzystano do wczytania plików CSV oraz analizy statystycznej.

Projekt można byłoby rozbudować o dodatkowe rozwiązania:

- Automatyczny pipeline do wczytywania nowych danych do BigQuery.
- Google Dataform do zarządzania transformacjami SQL, kolejnością ich wykonywania i zależnościami między tabelami.
- Automatyczne kontrole jakości danych, np. sprawdzanie duplikatów, wartości NULL i unikalności kluczy.
- Harmonogram uruchamiania procesów i monitorowanie błędów.

Ponieważ projekt opiera się na dostarczonym zbiorze danych, który nie wymaga regularnej aktualizacji, nie było potrzeby automatyzowania całego procesu.

## Jakość danych

Przed rozpoczęciem analizy sprawdzono jakość danych i zidentyfikowano następujące problemy:

- 29 720 nadmiarowych, identycznych rekordów w danych o zdarzeniach (`events.csv`).
- 56 nadmiarowych, identycznych rekordów w raportach sieci reklamowych (`ad_network_downloads.csv`).
- 187 instalacji z nieprawidłowym identyfikatorem urządzenia (`installs.csv`).
- 39,73% instalacji bez prawidłowego identyfikatora reklamowego (`installs.csv`).
- Rozbieżności między pobraniami raportowanymi przez sieci reklamowe (`ad_network_downloads.csv`) a instalacjami przypisanymi przez MMP (`installs.csv`).

Usunięto identyczne duplikaty, ujednolicono dane oraz przeliczono daty i godziny na strefę czasową `Europe/Warsaw`.

## Przyjęte założenia i podejście do analizy

### Definicja zaangażowania

Za zaangażowanego użytkownika uznano osobę, która w ciągu pierwszych siedmiu dni po instalacji wykonała przynajmniej jedno wyszukiwanie (`search_completed`) lub wyświetliła przynajmniej jedną treść (`content_view`).

Wybrano te zdarzenia, ponieważ pokazują, że użytkownik korzysta z głównych funkcji aplikacji. Samo ukończenie onboardingu nie zostało uznane za zaangażowanie.

### Powiązanie instalacji ze zdarzeniami

Podczas łączenia instalacji (`installs.csv`) ze zdarzeniami (`events.csv`) sprawdzano:

- Czy zdarzenie można przypisać do instalacji za pomocą identyfikatora urządzenia?
- Czy zdarzenie nie wystąpiło przed instalacją?
- Czy zdarzenie wystąpiło w ciągu pierwszych siedmiu dni po instalacji?

Każda instalacja była liczona jako zaangażowana tylko raz, niezależnie od liczby zdarzeń.

### Nieprawidłowe identyfikatory

W danych występują dwa rodzaje identyfikatorów:

- **Identyfikator urządzenia** (`device_key` w `installs.csv` oraz `user_ref` w `events.csv`) – służy do powiązania instalacji z późniejszą aktywnością w aplikacji.

- **Identyfikator reklamowy** (`ad_id` w `installs.csv` oraz `advertising_id` w `ad_network_downloads.csv`) – pozwala sprawdzić, czy różne sieci reklamowe zgłaszają pobrania dla tego samego identyfikatora.

Za nieprawidłowe identyfikatory uznano puste wartości, NULL oraz wartości `000000`.

Instalacje bez poprawnego identyfikatora urządzenia uwzględniono przy obliczaniu liczby i kosztu instalacji, ale pominięto w analizie zaangażowania.

Przy sprawdzaniu, czy ten sam identyfikator reklamowy pojawia się w raportach kilku sieci, uwzględniono wyłącznie poprawne identyfikatory reklamowe.

### Okres obserwacji

Dane obejmują okres od 1 stycznia do 30 listopada 2026 roku. Przyjęto jednak dwa zakresy analizy:

- **Do 30 listopada** – przy obliczaniu liczby instalacji, wydatków reklamowych i kosztu instalacji (CPI).
- **Do 23 listopada** – przy obliczaniu zaangażowania i kosztu pozyskania zaangażowanego użytkownika (CPEU).

Instalacje po 23 listopada pominięto w analizie zaangażowania, ponieważ użytkownicy nie mieli pełnych siedmiu dni na skorzystanie z aplikacji. Uwzględnienie tych instalacji mogłoby zaniżyć wskaźnik zaangażowania.

### Unikanie powielania kosztów

Przed połączeniem danych instalacje, zaangażowanie i wydatki zagregowano osobno według dnia, kanału i kampanii. Dzięki temu koszty reklamowe nie zostały wielokrotnie naliczone podczas łączenia tabel.

### Kanały Organic i Samsung Ads

- **Organic** – wykorzystano jako punkt odniesienia, aby porównać zaangażowanie użytkowników pozyskanych z reklam z użytkownikami pozyskanymi organicznie. Kanału nie uwzględniono przy obliczaniu CPI i CPEU, ponieważ w danych źródłowych nie ma przypisanych do niego wydatków reklamowych.
- **Samsung Ads** – kanał pozyskał jedynie 16 instalacji. Pozostawiono go w tabelach, ale pominięto w głównych wykresach porównujących efektywność i testach statystycznych ze względu na małą próbę.

### Alternatywna definicja zaangażowania

Aby sprawdzić, czy wyniki zależą od przyjętej definicji zaangażowania, przeprowadzono dodatkową analizę (`sql/05_exploratory_analysis.sql`).

Za zaangażowanego użytkownika uznano osobę, która wyświetliła co najmniej trzy treści w ciągu pierwszych siedmiu dni.

Pomimo bardziej wymagającej definicji ranking efektywności kosztowej czterech głównych płatnych kanałów pozostał bez zmian.

## Główne metryki

| Metryka | Sposób obliczenia |
|---|---|
| CPI (koszt pozyskania instalacji) | Wydatki reklamowe / liczba instalacji przypisanych do płatnych kanałów |
| Engagement Rate (wskaźnik zaangażowania) | Liczba zaangażowanych instalacji / liczba instalacji z poprawnym identyfikatorem urządzenia i pełnym okresem obserwacji × 100% |
| CPEU (koszt pozyskania zaangażowanego użytkownika) | Wydatki reklamowe z odpowiadającego okresu / liczba zaangażowanych instalacji przypisanych do płatnych kanałów |

Za najważniejszą metrykę kosztową przyjęto CPEU, ponieważ niska cena instalacji nie oznacza, że użytkownik będzie korzystać z aplikacji.

Wskaźniki obliczano na podstawie sum, a nie średniej z dziennych wyników.

## Wyniki analizy

| Kanał | Instalacje | CPI | Zaangażowanie | CPEU |
|---|---:|---:|---:|---:|
| Meta Ads | 59 200 | 5,02 zł | 65,66% | 7,66 zł |
| Google Ads | 53 650 | 4,45 zł | 52,00% | 8,55 zł |
| Apple Ads | 11 100 | 9,07 zł | 73,86% | 12,27 zł |
| TikTok Ads | 27 750 | 5,16 zł | 24,74% | 20,85 zł |
| Samsung Ads | 16 | 3,69 zł | 68,75% | 5,37 zł |

### Najważniejsze obserwacje

- Meta Ads i Google Ads pozyskały najwięcej zaangażowanych użytkowników (odpowiednio 37 063 i 26 916), a jednocześnie osiągnęły najniższy koszt ich pozyskania spośród czterech głównych płatnych kanałów (7,66 zł i 8,55 zł).

- W kampanii Meta Android Advantage instalacja kosztowała tylko 2,62 zł, ale pozyskanie zaangażowanego użytkownika kosztowało aż 40,68 zł.

- W Meta Ads zaangażowanie użytkowników iOS wyniosło 81%, a Androida jedynie 19,6%. Pokazuje to, dlaczego kampanie należy analizować osobno dla obu systemów.

- W czerwcu zaangażowanie w Meta spadło z 73,19% do 60,26%. Uruchomiona wtedy kampania Android Advantage osiągała aż do listopada zaangażowanie na poziomie zaledwie 6–7%, podczas gdy pozostałe kampanie Meta łącznie osiągały około 74–79%. Wskazuje to, że kampania Android Advantage przez cały okres swojego działania obniżała wskaźnik zaangażowania dla Meta Ads.

- Apple Ads pozyskiwał najbardziej zaangażowanych użytkowników spośród głównych płatnych kanałów, ale koszt ich pozyskania był wyższy niż w Meta Ads i Google Ads.

## Analiza statystyczna

Analizę wykonano w Pythonie (`notebooks/01_statistical_analysis.ipynb`), aby sprawdzić, czy różnice w zaangażowaniu użytkowników można wyjaśnić przypadkiem.

Wykorzystano:

- Test chi-kwadrat niezależności – sprawdzenie, czy istnieje zależność między kanałem pozyskania a zaangażowaniem.
- Testy dwóch proporcji – porównanie zaangażowania pomiędzy poszczególnymi parami kanałów.
- Korektę Holma – ograniczenie ryzyka błędnych wniosków przy wykonywaniu wielu testów.
- 95% przedziały ufności metodą Wilsona – ocena niepewności wyników.

Testy objęły 145 320 instalacji z czterech głównych płatnych kanałów.

Wszystkie sześć porównań wykazało istotne statystycznie różnice przy poziomie istotności 5%. Największa różnica wystąpiła między Apple Ads a TikTok Ads i wyniosła 49,11 punktu procentowego.

Wyniki potwierdzają różnice w zaangażowaniu, ale nie dowodzą, że sam kanał reklamowy jest ich przyczyną.

## Analiza atrybucji

Porównano pobrania zgłoszone przez sieci reklamowe (`ad_network_downloads.csv`) z instalacjami przypisanymi przez MMP (`installs.csv`).

| Kanał | Rozbieżność względem MMP |
|---|---:|
| TikTok Ads | +278,36% |
| Meta Ads | +45,48% |
| Google Ads | +24,54% |
| Apple Ads | +2,01% |
| Samsung Ads | 0,00% |

Największą różnicę odnotowano w TikTok Ads, który zgłosił 104 996 pobrań, podczas gdy MMP przypisał mu 27 750 instalacji.

Dodatkowo 27,43% poprawnych, unikalnych identyfikatorów reklamowych pojawiło się w raportach co najmniej dwóch różnych sieci.

Wyniki pokazują, że raportów poszczególnych sieci nie należy traktować jako jednego, spójnego źródła informacji o liczbie instalacji.

## Rekomendacje

Na podstawie wyników przygotowano rekomendacje dotyczące podziału budżetu dla wszystkich 13 kampanii reklamowych.

[Rekomendacje dotyczące działań marketingowych (PDF)](rekomendacje.pdf)

## Struktura repozytorium

| Plik | Przeznaczenie |
|---|---|
| `load_data.py` | Wczytanie danych do BigQuery |
| `sql/00_setup.sql` | Utworzenie datasetów |
| `sql/01_data_quality.sql` | Kontrola jakości danych |
| `sql/02_staging.sql` | Czyszczenie danych |
| `sql/03_user_engagement.sql` | Analiza zaangażowania |
| `sql/04_marketing_performance.sql` | Obliczenie metryk marketingowych |
| `sql/05_exploratory_analysis.sql` | Analiza trendów, kampanii i systemów operacyjnych |
| `sql/06_attribution_analysis.sql` | Analiza atrybucji |
| `notebooks/01_statistical_analysis.ipynb` | Analiza statystyczna |
| `requirements.txt` | Biblioteki Python |
| `images/` | Zrzuty ekranu dashboardu |
| `rekomendacje.pdf` | Rekomendacje biznesowe |

## Ograniczenia analizy

- Brak danych pozwalających ocenić, jakie przychody generują pozyskani użytkownicy oraz czy regularnie korzystają z aplikacji w dłuższym okresie, np. po 30 lub 90 dniach.
- Brak części poprawnych identyfikatorów.
- Mała liczba instalacji w Samsung Ads.

Zaangażowanie w pierwszych siedmiu dniach pozwala ocenić początkową aktywność użytkownika, ale nie jego długoterminową wartość.

## Wykorzystanie AI

Claude wspierał planowanie analizy, tworzenie kodu SQL i Python oraz sprawdzanie jego poprawności. ChatGPT 6.2 Sol pomógł zebrać i uporządkować informacje potrzebne do przygotowania dokumentacji projektu w README.
