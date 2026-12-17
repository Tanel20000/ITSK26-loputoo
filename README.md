# CSV-andmete töötlemine (Python ja PowerShell)

Projekt sisaldab kahte skripti CSV-andmete järjestikuseks töötlemiseks:

1. **`tanel_filter.py`** (Python 3) – loeb algandmete faili `Persons_2026.csv`, filtreerib kirjed veeru `Asukoht` põhjal täpse asula või maakonna nime järgi tähe suurust arvestamata ning salvestab tulemuse faili `filtered_persons.csv`.
2. **`tanel_usernames.ps1`** (PowerShell) – loeb käsurealt etteantud CSV-faili (nt esimese skripti loodud `filtered_persons.csv`), moodustab igale isikule kasutajanime kujul `eesnimi.perenimi` (väiketähtedes, ilma tühikute, sidekriipsude ja täpitähtedeta), kuvab üle 20 märgi pikkuste kasutajanimede korral hoiatuse ning salvestab tulemuse faili `usernames.csv`.

## Eeldused

- **Python 3** – skript kasutab ainult Pythoni standardteeki (`csv`, `pathlib`, `sys`), ühtegi lisamoodulit (`pip install`) paigaldada ei ole vaja.
- **PowerShell 7** (`pwsh`).
- Skriptid ja algandmete fail `Persons_2026.csv` peavad asuma samas kaustas.

## Käivitamine

Ava terminal kaustas, kus asuvad skriptid ja `Persons_2026.csv`.

### 1. Filtreerimine (`tanel_filter.py`)

Anna skriptile käsurealt üks otsingusõna (täpne asula või maakonna nimi):

```powershell
python tanel_filter.py Tartu
```

või maakonna järgi (otsing on tõstutundetu):

```powershell
python tanel_filter.py tartumaa
```

Liitkohanimed sisestatakse sidekriipsuga:

```powershell
python tanel_filter.py Kohtla-Järve
```

Skript loob samasse kausta faili `filtered_persons.csv`, kus on säilitatud kõik algfaili veerud (`Eesnimi;Perenimi;Sünniaeg;Sugu;Isikukood;Asukoht`).

### 2. Kasutajanimede moodustamine (`tanel_usernames.ps1`)

Anna teisele skriptile käsurealt esimese skripti loodud CSV-faili nimi:

```powershell
pwsh .\tanel_usernames.ps1 filtered_persons.csv
```

või juba PowerShell 7 terminalis olles otse:

```powershell
.\tanel_usernames.ps1 filtered_persons.csv
```

Skript loob samasse kausta faili `usernames.csv` veergudega:

```text
Isikukood;Nimi;Kasutajanimi;Sobiv
```

Kui genereeritud kasutajanimi on pikem kui 20 märki, kuvab skript ekraanile hoiatuse, et selle kasutajanimega kontot ei saaks teha, ning märgib veerus `Sobiv` väärtuseks `Ei` (muidu `Jah`).
