"""Screen candidate links for competitors on the same ballot."""

import csv
from collections import Counter, defaultdict

from candidate_namesakes.names import exact_key, fold
from candidate_namesakes.pairs import score


def read_rows(path):
    with open(path, encoding="utf-8-sig") as stream:
        return list(csv.DictReader(stream))


def tier(left, right):
    if not left or not right:
        return None
    if left == right:
        return "exact"
    same, initials, contained, similarity, shared = score(
        fold(left), fold(right)
    )
    if same:
        return "spelling"
    if initials or contained:
        return "subset"
    if shared and similarity is not None and similarity >= 0.7:
        return "similar"
    return None


def main():
    ballots = defaultdict(dict)
    for row in read_rows("data/tcpd.csv"):
        if int(row["Year"]) < 2008 or row["Party"] == "NOTA":
            continue
        ballot = ballots[row["Year"], row["Constituency_No"]]
        assert row["Position"] not in ballot
        ballot[row["Position"]] = row["Candidate"]
    links = read_rows("data/linked_names.csv")
    assert len({row["i"] for row in links}) == 390
    risks = []
    counts = Counter()
    for row in links:
        ballot = ballots[row["y"], row["ac"]]
        assert ballot[row["pos"]] == row["Candidate"]
        local = exact_key(row["local"], numbering=False)
        chosen = exact_key(row["Candidate"], numbering=False)
        others = []
        for rank, name in ballot.items():
            if rank == row["pos"]:
                continue
            key = exact_key(name, numbering=False)
            signal = tier(chosen, key) or tier(local, key)
            if signal:
                others.append((rank, name, signal, chosen == key))
        group = "single" if len(local.split()) == 1 else "multiple"
        counts[group, bool(others)] += 1
        for rank, name, signal, same in others:
            risks.append(
                dict(
                    row,
                    rival_rank=rank,
                    rival=name,
                    signal=signal,
                    same_state_key=same,
                )
            )
    exact = [r for r in risks if r["same_state_key"]]
    races = {(r["y"], r["ac"], r["pos"]) for r in exact}
    assert len(links) == 505 and len(races) == 11
    assert all(int(r["pos"]) > int(r["rival_rank"]) for r in exact)
    print(len(links), counts)
    print("Ballot selections with namesakes", len(races))
    print("Municipal links", len({(r["i"], r["y"]) for r in exact}))
    print(
        "Distinct literal",
        len(
            {
                (r["y"], r["ac"], r["pos"])
                for r in exact
                if r["Candidate"] == r["rival"]
            }
        ),
    )
    with open(
        "findings/f020_namesakes/results/namesakes.csv", "w", newline=""
    ) as out:
        writer = csv.DictWriter(out, risks[0].keys(), lineterminator="\n")
        writer.writeheader()
        writer.writerows(risks)


if __name__ == "__main__":
    main()
