#!/usr/bin/env python3
"""
1. skript – filtreerimine (Python, ainult standardteek).
Loeb algfaili Persons_2026.csv ja filtreerib kirjed Asukoht veeru põhjal
täpse asula või maakonna nime järgi (tõstutundetult).
"""

import csv
from pathlib import Path
import sys

BASE_DIR = Path(__file__).resolve().parent
INPUT_FILE = BASE_DIR / "Persons_2026.csv"
OUTPUT_FILE = BASE_DIR / "filtered_persons.csv"


def main() -> None:
    # Kontrolli, et käsurealt oleks otsingusõna antud
    if len(sys.argv) < 2 or not sys.argv[1].strip():
        print(
            f"Viga: Käsurealt tuleb anda otsingusõna (asula või maakond).\n"
            f"Kasutamine: python {Path(sys.argv[0]).name} <asula_või_maakond>",
            file=sys.stderr,
        )
        sys.exit(1)

    if len(sys.argv) > 2:
        print(
            f"Viga: Anna käsurealt täpselt üks otsingusõna (liitkohanimed kirjuta sidekriipsuga, nt Kohtla-Järve).\n"
            f"Kasutamine: python {Path(sys.argv[0]).name} <asula_või_maakond>",
            file=sys.stderr,
        )
        sys.exit(1)

    search_term = sys.argv[1].strip()
    search_cf = search_term.casefold()

    # Kontrolli, et algne CSV-fail oleks olemas
    if not INPUT_FILE.is_file():
        print(
            f"Viga: Algandmete faili '{INPUT_FILE.name}' ei leitud kaustast '{BASE_DIR}'.",
            file=sys.stderr,
        )
        sys.exit(1)

    # Loe algfail ja filtreeri kirjed täpse asula või maakonna nime järgi
    matched_rows = []
    with INPUT_FILE.open(mode="r", encoding="utf-8-sig", newline="") as infile:
        reader = csv.DictReader(infile, delimiter=";")
        fieldnames = reader.fieldnames

        if not fieldnames or "Asukoht" not in fieldnames:
            print(
                f"Viga: Failis '{INPUT_FILE.name}' puudub nõutud veerg 'Asukoht'.",
                file=sys.stderr,
            )
            sys.exit(1)

        for row in reader:
            asukoht = (row.get("Asukoht") or "").strip()
            if not asukoht:
                continue

            # Asukoht on kujul "Asula, Maakond" – võrdleme iga osa täpselt ja tõstutundetult
            parts = [part.strip() for part in asukoht.split(",") if part.strip()]
            if any(part.casefold() == search_cf for part in parts):
                matched_rows.append(row)

    # Kirjuta sobivad kirjed uude CSV-faili ja säilita algsed veerud
    with OUTPUT_FILE.open(mode="w", encoding="utf-8", newline="") as outfile:
        writer = csv.DictWriter(
            outfile,
            fieldnames=fieldnames,
            delimiter=";",
            lineterminator="\n",
        )
        writer.writeheader()
        writer.writerows(matched_rows)

    print(
        f"Leiti {len(matched_rows)} kirjet otsingusõnale '{search_term}'. "
        f"Tulemus kirjutati faili '{OUTPUT_FILE.name}'."
    )


if __name__ == "__main__":
    main()
