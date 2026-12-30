<h1 align="center">Is the Bank Answering on Time?</h1>

<p align="center">
  <strong>75,513 bank complaints, taken from a raw CSV to a star schema in SQL Server and a Power BI report.</strong><br>
  Python loads the file, SQL checks it and builds the model, and the report shows when and where answers were late, and how the complaints ended.
</p>

<p align="center">
  <img src="docs/media/walkthrough.webp" width="860" alt="Walkthrough of the Power BI report: the On time page, with a close-up of late answers jumping from 46 in 2015 to 463 in 2016; the States page, where the tooltip over Georgia shows 3.24% late, 98 late answers and 3,027 complaints; the Outcome page, where 72% of complaints got only an explanation; and the About page, which explains every number">
</p>

<p align="center">
  <sub>The four pages of the report. Coral marks where to look first: the main number of each page and the highest values.</sub>
</p>

<p align="center">
  <a href="#what-the-data-shows">What the data shows</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#run-it">Run it</a> ·
  <a href="powerbi/cx-complaints.pbix">Download the report</a>
</p>

---

## What the data shows

| Complaints | Answered on time | Late answers | Money back | Answer disputed |
| :---: | :---: | :---: | :---: | :---: |
| 75,513 | 98.05% | 1,469 | 15.48% | 19.09% |

- **Late answers jumped in 2016.** They went from 46 to 463 in one year, while complaints only grew 9%. The share of late answers went from 0.7% to 6.5%, so more complaints can't explain it.
- **Most of them are about bank accounts.** Bank accounts are 31% of the complaints and 60% of the late answers. In 2016, about one in seven bank account complaints got a late answer.
- **Vehicle loans have the worst rate.** 12% of their answers were late, but there are only 1,070 complaints, so they are easy to miss in the totals.
- **Some states wait more than others.** New York and Florida have almost the same number of complaints (6,841 and 6,750), but Florida has twice as many late answers (130 against 61).
- **Most customers got only an explanation.** That's how 72% of the complaints ended, and 15% got money back. When customers were asked, 22% disputed an explanation, but only 10% disputed getting money back.

The data shows where the late answers are. It doesn't say why they were late.

---

## Screenshots

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/media/on-time.png" alt="On time page: five KPI cards, late answers by year with 2016 and 2017 in coral, late answers by product with bank account in coral, and a table with the KPIs of each product">
      <br><sub><b>On time.</b> Is the bank answering on time? With filters for year and product.</sub>
    </td>
    <td width="50%" valign="top">
      <img src="docs/media/states.png" alt="States page: map of the United States colored by share of late answers, the ten highest states led by Alabama, Minnesota and Georgia, and a table with the three states that have the most complaints">
      <br><sub><b>States.</b> Which states get late answers more often? Only states with 500 or more complaints are compared.</sub>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <img src="docs/media/outcome.png" alt="Outcome page: a donut with the four types of answer, columns with how often each one was disputed, and a table with the 16 issue groups">
      <br><sub><b>Outcome.</b> How were the complaints resolved? With filters for state and product.</sub>
    </td>
    <td valign="top">
      <img src="docs/media/about.png" alt="About page: what each number means, good to know, what the checks found, and how the data gets here">
      <br><sub><b>About.</b> What each number means, what the checks found and what the data can't say.</sub>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="docs/media/state-tooltip.png" width="60%" alt="Close-up of the map with a custom tooltip over Georgia: 3.24% late, 98 late answers, 3,027 complaints">
      <br><sub><b>Custom tooltip.</b> Every state shows its own numbers, including the ones that are too small to compare.</sub>
    </td>
  </tr>
</table>

---

## How it works

```mermaid
graph LR
    CSV["CSV file<br/>75,513 complaints"] -->|"load.py<br/>(pandas)"| Raw[("raw.complaints<br/>everything as text")]
    Raw --> Checks["SQL checks<br/>rows, duplicates, dates"]
    Checks --> Star[("Star schema<br/>1 fact, 4 dimensions")]
    Star --> Report["Power BI report<br/>15 DAX measures"]
```

1. **Load.** Python copies the CSV into SQL Server without changing anything. Every column stays as text, so the original data is always there to compare with.
2. **Check.** Four queries look at the raw table: number of rows, duplicate IDs, dates that can't be read, and complaints received before they were submitted.
3. **Build.** SQL converts the dates, groups similar products, issues and answers, and fills the star schema.
4. **Report.** Power BI reads only the star schema. Every number is a DAX measure, so it stays correct with any filter.

### The star schema

One row in the fact table is one complaint.

```mermaid
erDiagram
    dim_date    ||--o{ fact_complaints : "submitted on"
    dim_product ||--o{ fact_complaints : "about"
    dim_issue   ||--o{ fact_complaints : "because of"
    dim_state   ||--o{ fact_complaints : "from"

    fact_complaints {
        int complaint_id PK
        date date_key FK
        int product_key FK
        int issue_key FK
        int state_key FK
        varchar submitted_via
        varchar timely
        varchar disputed
        varchar company_response
        varchar answer_type
        int days_to_receive
    }
    dim_date {
        date date_key PK
        int year_number
        int month_number
        varchar month_name
    }
    dim_product {
        int product_key PK
        varchar product
        varchar product_group
    }
    dim_issue {
        int issue_key PK
        varchar issue
        varchar issue_group
    }
    dim_state {
        int state_key PK
        varchar state
        varchar state_name
    }
```

### Problems found in the source data

- **Products that changed their name.** In April 2017, "Credit card" became "Credit card or prepaid card", and "Bank account or service" became "Checking or savings account". Without grouping them, both would look like they disappear and new ones start.
- **508 impossible dates.** These complaints were received one day *before* they were submitted. They are still counted, and the checks report them.
- **2,893 complaints without a state.** They are kept as "Unknown" instead of being dropped, so the totals still match the file.
- **Eight types of answer.** Three of them cover 96% of the complaints. The other five are very small, so the report shows them together as "Other".
- **A question that stopped.** After April 2017, customers were no longer asked if they disputed the answer. *Disputed %* only counts the 38,566 who were asked.

---

## Run it

**To see the report,** download [`cx-complaints.pbix`](powerbi/cx-complaints.pbix) and open it in [Power BI Desktop](https://www.microsoft.com/power-platform/products/power-bi/desktop) (Windows). The data is inside the file, so you don't need the database.

**To build everything,** you need [Docker](https://www.docker.com/), [uv](https://docs.astral.sh/uv/getting-started/installation/) (which also installs Python 3.12) and a SQL client such as DBeaver.

**1. Get the code and the data.**

```bash
git clone https://github.com/GabGP/cx-complaints.git
cd cx-complaints
cp .env-example .env      # then write your own password in .env
```

Create a `data/` folder and put `Financial Consumer Complaints.csv` in it, from [Real World Fake Data](https://github.com/MBradbourne/real-world-fake-data).

**2. Start SQL Server.**

```bash
docker compose -f docker/compose.yaml --env-file .env up -d
```

Connect to `localhost:1433` with the user `sa` and your password, and run `sql/01_setup.sql` one statement at a time.

**3. Load the raw data.**

```bash
uv sync
uv run load.py
```

**4. Check it and build the star schema.** Run these in order. The expected results are written as comments in the files.

```
sql/02_checks.sql
sql/03_create_tables.sql
sql/04_load_dimensions.sql
sql/05_load_fact.sql
```

**5. Refresh the report.** Open the `.pbix` and press **Refresh**.

---

## Reference

### Main measures

| Measure | Definition |
| :--- | :--- |
| Complaints | Rows in `fact_complaints` |
| On time % | Complaints with a timely answer ÷ all complaints |
| Late % | Late answers ÷ all complaints |
| Money back % | Complaints closed with monetary relief ÷ all complaints |
| Disputed % | Disputed answers ÷ customers who were asked |
| Late % by state | Late %, but blank for states with fewer than 500 complaints |
| Highest state · Lowest state | `MAXX` and `MINX` of *Late % by state* over every state |
| Complaints bar | Draws the small bar of each issue group in the table, as an SVG image |

**Why 500?** In a state with 81 complaints, one more late answer changes the result by 1.2 points. With 500, it changes by 0.2.

### Checks

| Check | Result |
| :--- | :--- |
| Rows loaded | 75,513, the same as the file |
| Duplicate complaint IDs | None |
| Dates that can't be read | None |
| Received before submitted | 508 complaints, all by one day |

### Files

```
load.py                    CSV to SQL Server, without changes
docker/
  compose.yaml             SQL Server 2025
sql/
  01_setup.sql             database and raw schema
  02_checks.sql            four data checks
  03_create_tables.sql     star schema tables
  04_load_dimensions.sql   date, product, issue and state
  05_load_fact.sql         one row per complaint
powerbi/
  cx-complaints.pbix       the report, with its data
  snail-mail-theme.json    colors, fonts and card styles
  snail-mail-drawings/     icons and headers
```

---

## Limitations and next steps

- **One command.** The steps are run by hand and in order. Next: a `run_pipeline.py` that runs all of them, stops if a check fails and saves the date of the last load.
- **Full reload.** Every run loads the whole file again. With new data every day, it would make more sense to load only the new complaints.
- **No target.** The report highlights the highest values, because the data doesn't include the bank's own goal for answering on time.

---

## The data

**Financial Consumer Complaints**: 75,513 complaints about one fictional bank, from December 2011 to October 2020, with product, issue, state, dates and how the bank answered. From [Real World Fake Data](https://sonsofhierarchies.com/real-world-fake-data/) by Mark Bradbourne ([GitHub](https://github.com/MBradbourne/real-world-fake-data)). They are customers' claims, not proven facts.

---

Made by [@GabGP](https://github.com/GabGP). Built with Python, SQL Server, Docker and Power BI.
