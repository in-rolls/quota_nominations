"""Extract general-election age evidence from the later TCPD release."""

import csv
import gzip
import hashlib
import sys
from pathlib import Path

SOURCE = "6159e090d7d0d0e15531ff76b8429457121d7611b7752864d5123a8d75e01fc7"
FIELDS = "Year Constituency_No Position Candidate Party Votes Age".split()


def main():
    path = Path(sys.argv[1])
    assert hashlib.sha256(path.read_bytes()).hexdigest() == SOURCE
    with gzip.open(path, "rt", encoding="utf-8-sig") as f:
        rows = [
            {k: r[k] for k in FIELDS}
            for r in csv.DictReader(f)
            if r["State_Name"] == "Delhi"
            and r["Year"] in {"2008", "2013", "2015", "2020"}
            and r["Poll_No"] == "0"
            and r["Party"] != "NOTA"
        ]
    assert len(rows) == 3030 and all(r["Age"].isdigit() for r in rows)
    with open("data/state_ages.csv", "w", newline="") as out:
        writer = csv.DictWriter(out, FIELDS)
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
