"""Compare selected ranks with the earlier namesakes research release."""

import hashlib
from pathlib import Path

import pandas as pd

ROOT = Path("../candidate_namesakes/data/release/tcpd")


def read(name, sha):
    path = ROOT / (name + ".parquet")
    assert hashlib.sha256(path.read_bytes()).hexdigest() == sha
    return pd.read_parquet(path)


contests = read(
    "contests",
    "e7a461ca96d5653ee8357ffe53773d7ad4758b1b9651b55ead518b46b6cce456",
)
pairs = read(
    "name_pairs",
    "d874cd1fa7e50f70f4d01d252e266824e6d1619ebfcfcbb06e323d40702f1946",
)
delhi = contests.query("state == 'Delhi' and election == 'assembly'")
pairs = delhi.merge(pairs.query("level == 'exact'"), on="row_id")
for side in ("a", "b"):
    pairs[side] = (
        pairs["candidate_id_" + side].str.split("|").str[1].astype(int)
    )
state = pd.read_csv("data/tcpd.csv")
state = state.query("Year >= 2008 and Poll_No == 0")
state = state[
    ["Year", "Constituency_No", "Constituency_Name"]
].drop_duplicates()
state.columns = ["year", "ac", "constituency"]
r = pd.read_csv("findings/f020_namesakes/results/namesakes.csv").query(
    "same_state_key"
)
r = r.rename(columns={"y": "year", "pos": "b", "rival_rank": "a"})
r = r[["year", "ac", "a", "b"]].drop_duplicates()
r = r.merge(state, how="left", validate="many_to_one")
r = r.merge(
    pairs,
    on=["year", "constituency", "a", "b"],
    how="left",
    validate="many_to_one",
)
print(r[["year", "constituency", "a", "b", "row_id", "candidate_name_a"]])
assert len(r) == 12 and r.row_id.notna().all()
r = r[
    [
        "year",
        "ac",
        "constituency",
        "row_id",
        "a",
        "b",
        "candidate_name_a",
        "candidate_name_b",
    ]
]
returns = pd.read_csv("data/tcpd.csv").query("Poll_No == 0")
for side in ("a", "b"):
    fields = returns[
        ["Year", "Constituency_No", "Position", "Party", "Votes"]
    ].copy()
    fields.columns = ["year", "ac", side, "party_" + side, "votes_" + side]
    r = r.merge(fields, how="left", validate="many_to_one")
assert r.party_b.eq("IND").all() and (r.votes_a > r.votes_b).all()
r.to_csv("findings/f020_namesakes/results/prior_pairs.csv", index=False)
