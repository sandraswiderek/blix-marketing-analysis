# Blix Marketing Analysis

## Cel projektu

Celem projektu jest ocena efektywności kanałów marketingowych pod kątem kosztu pozyskania użytkowników oraz ich późniejszej aktywności w aplikacji.

Analiza koncentruje się nie tylko na liczbie i koszcie instalacji, ale przede wszystkim na tym, czy pozyskani użytkownicy faktycznie korzystają z aplikacji.

## Technologie

Python · SQL · Google BigQuery · Looker Studio · Git · GitHub

## Źródła danych

| Plik | Zawartość | Liczba rekordów |
|---|---|---:|
| installs.csv | Instalacje przypisane przez MMP do kanałów i kampanii | 218 316 |
| events.csv | Zdarzenia wykonywane przez użytkowników aplikacji | 1 515 585 |
| ad_network_downloads.csv | Pobrania deklarowane przez sieci reklamowe | 269 334 |
| spend.csv | Wydatki reklamowe w PLN | 3 649 |

Analiza obejmuje okres od stycznia do listopada 2026 roku.

## Architektura projektu

Dane w BigQuery podzielono na trzy warstwy:

- **raw** – oryginalne dane źródłowe.
- **staging** – dane oczyszczone i ujednolicone.
- **marts** – tabele przygotowane na potrzeby analizy i dashboardu.

Takie podejście pozwala zachować oryginalne dane, kontrolować kolejne etapy przetwarzania i łatwiej weryfikować otrzymywane wyniki.

## Jakość danych

Przed rozpoczęciem analizy zidentyfikowano kilka problemów:

- 29 720 identycznych, nadmiarowych rekordów w tabeli zdarzeń.
- 56 identycznych, nadmiarowych rekordów w danych sieci reklamowych.
- 187 instalacji z nieprawidłowym identyfikatorem urządzenia.
- Około 40% instalacji bez prawidłowego identyfikatora reklamowego.
- Różnice w liczbie pobrań deklarowanych przez sieci reklamowe i instalacji przypisanych przez MMP.

Instalacji bez prawidłowego identyfikatora urządzenia nie usunięto całkowicie, ponieważ nadal dostarczają informacji o liczbie instalacji i ich źródle. Wykluczono je jedynie z analizy zaangażowania.

Sprawdzono również poprawność powiązania zdarzeń z instalacjami oraz wysokość i kompletność wydatków reklamowych.

## Podejście do analizy

1. Weryfikacja struktury, jakości i możliwości połączenia danych.
2. Oczyszczenie danych oraz konwersja dat do strefy Europe/Warsaw.
3. Analiza zachowania użytkowników w pierwszych siedmiu dniach po instalacji.
4. Agregacja instalacji, wydatków i zaangażowania według dnia, kanału i kampanii.
5. Porównanie efektywności kanałów, kampanii oraz systemów operacyjnych.
6. Analiza zmian wyników w kolejnych miesiącach.
7. Weryfikacja istotności statystycznej różnic między kanałami.
8. Porównanie danych MMP z deklaracjami sieci reklamowych.

Instalacje, wydatki i zaangażowanie zagregowano przed ich połączeniem, aby uniknąć powielania kosztów.

## Założenia biznesowe

Za zaangażowanego użytkownika uznano osobę, która w ciągu pierwszych siedmiu dni po instalacji wykonała przynajmniej jedno wyszukiwanie lub wyświetliła przynajmniej jedną treść.

Ukończenie onboardingu analizowano osobno, ponieważ samo przejście konfiguracji nie świadczy jeszcze o korzystaniu z głównych funkcji aplikacji.

Aby zapewnić wszystkim użytkownikom taki sam okres obserwacji, w analizie zaangażowania uwzględniono instalacje do 23 listopada. Instalacje i wydatki analizowano do 30 listopada.

Kanał Organic wykorzystano jako punkt odniesienia przy ocenie zaangażowania, bez uwzględniania go w kosztach pozyskania płatnych użytkowników.

## Główne metryki

| Metryka | Definicja |
|---|---|
| CPI | Koszt pozyskania instalacji |
| Engagement Rate | Odsetek zaangażowanych użytkowników |
| CPEU | Koszt pozyskania zaangażowanego użytkownika |
| Onboarding Rate | Odsetek użytkowników, którzy ukończyli onboarding |
| High Engagement | Co najmniej trzy wyświetlenia treści |

Za główną metrykę efektywności kosztowej przyjęto CPEU, ponieważ niska cena instalacji nie zawsze przekłada się na pozyskanie wartościowego użytkownika.

## Najważniejsze obserwacje

- **Niski CPI nie zawsze oznacza wysoką efektywność.** Kampania META_AND_Advantage osiągnęła CPI na poziomie 2,62 zł, jednak koszt pozyskania zaangażowanego użytkownika wyniósł aż 40,68 zł.

- **Wyniki kanałów zależą również od systemu operacyjnego.** W przypadku Meta Ads zaangażowanie użytkowników iOS wyniosło 81%, podczas gdy dla Androida było to jedynie 19,60%.

- **Zmiany w strukturze kampanii wpływają na wyniki całego kanału.** Engagement Rate Meta Ads spadł z 73,19% w maju do 60,26% w czerwcu. W tym samym okresie pojawiła się kampania META_AND_Advantage, charakteryzująca się bardzo niskim zaangażowaniem.

- **Dane sieci reklamowych wymagają ostrożnej interpretacji.** TikTok Ads zadeklarował 104 996 pobrań, podczas gdy MMP przypisał temu kanałowi 27 750 instalacji. Dodatkowo 27,43% prawidłowych, unikalnych identyfikatorów reklamowych występowało w raportach więcej niż jednej sieci.

- **Wielkość próby ma znaczenie.** Pomimo obiecujących wyników Samsung Ads, zaledwie 16 instalacji nie pozwala na sformułowanie wiarygodnej rekomendacji dotyczącej zwiększenia budżetu.

- **Ranking efektywności kosztowej pozostał bez zmian** po zastosowaniu bardziej wymagającej definicji zaangażowania, opartej na co najmniej trzech wyświetleniach treści.

## Analiza statystyczna

Do porównania zaangażowania użytkowników wykorzystano test chi-kwadrat oraz test dwóch proporcji z korektą Holma.

Wykazano istotne statystycznie różnice pomiędzy wszystkimi parami czterech głównych płatnych kanałów: Meta Ads, Google Ads, Apple Ads i TikTok Ads.

Dodatkowo wyznaczono 95% przedziały ufności, pozwalające ocenić niepewność wyników, szczególnie w przypadku kanałów o niewielkiej liczbie instalacji.

## Struktura repozytorium

| Plik | Przeznaczenie |
|---|---|
| load_data.py | Wczytanie danych do BigQuery |
| sql/00_setup.sql | Utworzenie datasetów |
| sql/01_data_quality.sql | Kontrola jakości danych |
| sql/02_staging.sql | Czyszczenie i przygotowanie danych |
| sql/03_user_engagement.sql | Analiza zaangażowania użytkowników |
| sql/04_marketing_performance.sql | Obliczenie efektywności marketingowej |
| sql/05_exploratory_analysis.sql | Analiza trendów, kampanii i systemów operacyjnych |
| sql/06_attribution_analysis.sql | Analiza różnic w atrybucji |
| notebooks/01_statistical_analysis.ipynb | Analiza statystyczna |
| requirements.txt | Zależności środowiska Python |

## Ograniczenia analizy

Dostępne dane nie zawierają informacji o przychodach ani długoterminowej retencji, dlatego aktywność w pierwszych siedmiu dniach stanowi przybliżoną miarę wartości użytkownika.

Zaobserwowane różnice między kanałami nie stanowią dowodu związku przyczynowo-skutkowego. Na wyniki mogą wpływać również rodzaje kampanii, systemy operacyjne i charakterystyka pozyskanych użytkowników.