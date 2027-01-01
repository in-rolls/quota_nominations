# Reading the Delhi candidate records

[Promotion and retention in the published article, pp. 526–527](ajps.md)

## Which nominees appear in Figure 1?

Tanushree Goyal, [Local political representation as a pathway to power](https://doi.org/10.1111/ajps.12840). These excerpts show the men's panel and legend from `4_Output/Figure1.pdf` in the [V1 replication deposit](https://doi.org/10.7910/DVN/9XPV4I). They document the deposited output. The comparison uses the deposited chart.

![Men in the major-party and other-party groups](men.png)

![Legend with New in light gray](legend.png)

The major-party bar has no light gray segment. The archived code sums a field that is absent. In R that sum is zero. The [independent recount](../findings/f004_figure_one/results/exhibits_figure1.csv) finds **244 new nominees among 668 male major-party candidacies**. That is 36.5% within this group or 9.3% of all 2,619 male candidacies. The deposited chart uses all men as its denominator. The [recount chart](../findings/f004_figure_one/README.md) instead compares backgrounds within each party group. The women's counts agree.

## Do serials 659 and 660 show two constituencies?

Chief Electoral Officer, Delhi, [nomination summary of November 16, 2013](https://web.archive.org/web/20140115033534/http://www.ceodelhi.gov.in:80/OnlineERMS/WriteReadData/A02CandDtls.pdf#page=61), p. 61. The crop ends before the address columns.

![Two statewide serials with local numbers 7 and 8, both in constituency 20](filings.png)

Both filings list constituency 20, Chandni Chowk, and agree on name, party, sex and age. They show two papers in one constituency. They do not establish two candidates or a contest in two places. Across 1,748 filings, 1,124 distinct combinations of those five fields remain. That is a count of combinations, not a verified count of people. [Extraction and checks](../findings/f022_nomination_papers/README.md)

## Source files and crops

The images are rectangular excerpts rendered with Poppler at 144 dpi. The [crop commands](render.sh) use the local filenames in [the checksum list](sources.sha256). From a directory containing those PDFs, run `sh /path/to/evidence/render.sh` to render the images there. A different printing or edition will have different coordinates.
