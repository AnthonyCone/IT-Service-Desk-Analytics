# IT Service Desk Analytics

**SQL | SQLite | Power BI | DAX | Data Modeling**

## Project overview

I wanted to build a project that combined my interest in IT with my interest in data analysis. Having a background in technical troubleshooting and customer support, I was interested in understanding what happens behind the scenes when an IT department handles a large number of support requests.

For this project, I worked with 500 simulated help desk tickets and approached the data from the perspective of an IT operations analyst. My goal was to understand which issues were reported most often, how efficiently teams resolved tickets, and where the department was falling short of its service targets.

I started by answering business questions in SQL, then used Power BI to turn those results into a two-page interactive report. I wanted the report to be useful, not just visually appealing. Someone reviewing it should be able to identify a problem, filter the data, and investigate where that problem is coming from.

## Dashboard preview

### Executive Overview

![Executive Overview](screenshots/executive_overview.png)

This page provides a high-level view of ticket volume, resolution performance, outstanding tickets, and SLA compliance. It also includes a daily ticket trend with a seven-day rolling average, a breakdown of ticket categories and statuses, and a comparison of resolved and unresolved tickets across departments.

### SLA & Team Performance

![SLA and Team Performance](screenshots/sla_performance.png)

This page takes a closer look at service quality. It compares each team's SLA compliance against the assumed performance target, compares actual resolution times with SLA targets by priority, and provides a detailed team performance matrix with conditional formatting.

The report includes date, department, IT team, and priority slicers, along with page navigation and a button to clear slicer selections.

## Dataset

The dataset contains 500 synthetic IT support tickets opened between September 1 and November 30, 2026, across six departments and four IT teams. It is simulated practice data, not data from a real employer.

| Field | Description |
| --- | --- |
| `ticket_id` | Unique ticket identifier |
| `opened_at` | Date and time the ticket was opened |
| `department` | Department that reported the issue |
| `category` | Type of technical issue |
| `priority` | Ticket priority |
| `status` | Open, In Progress, or Resolved |
| `assigned_team` | IT team responsible for the ticket |
| `resolved_at` | Resolution timestamp; blank for unresolved tickets |
| `sla_hours` | Maximum target resolution time in hours |

For this project, I used a hypothetical overall SLA compliance target of 90%. A resolved ticket is considered compliant when its actual resolution time is less than or equal to its assigned SLA hours.

## My approach

### 1. SQL analysis

I used SQLite to work through ten business questions covering ticket frequency, department demand, critical issues, team resolution rates, backlog, SLA targets, actual resolution times, and SLA compliance.

The queries in `analysis.sql` demonstrate grouping, aggregate functions, `WHERE` and `HAVING`, conditional aggregation with `CASE WHEN`, common table expressions (CTEs), date arithmetic with `JULIANDAY()`, and percentage calculations.

One of the more challenging parts was calculating SLA compliance. Instead of comparing a team's average resolution time to a deadline, I needed to evaluate each individual ticket against its own SLA and then aggregate the results. I used a CTE to calculate the counts before calculating the final percentage.

### 2. Data modeling and preparation

I imported the CSV into Power BI, created calculated columns for resolution hours and SLA status, and created a dedicated calendar table with a one-to-many relationship to the ticket opening date. Unresolved tickets were excluded from average resolution time and the resolved-ticket SLA compliance calculation.

### 3. DAX and report development

I created measures for ticket counts, backlog, average resolution time, SLA compliance, SLA breaches, target variance, and the seven-day rolling average. I also used a DAX measure to drive conditional colors based on SLA performance.

I designed both report pages around a consistent layout, with the main KPIs at the top and more detailed breakdowns below. The goal was to make the data easy to understand without having to search through the underlying ticket records.

## Key findings

The following results represent the full simulated dataset with no filters applied.

| Metric | Result |
| --- | ---: |
| Total tickets | 500 |
| Resolved tickets | 407 |
| Unresolved tickets | 93 |
| Resolution rate | 81.40% |
| Average resolution time | 11.37 hours |
| Tickets resolved within SLA | 348 |
| Resolved tickets that breached SLA | 59 |
| SLA compliance | 85.50% |
| Assumed SLA compliance target | 90.00% |
| Variance from target | -4.50 percentage points |

### SLA performance by team

| IT team | Tickets | Resolved | Backlog | SLA breaches | SLA compliance |
| --- | ---: | ---: | ---: | ---: | ---: |
| Service Desk | 315 | 256 | 59 | 11 | 95.70% |
| Desktop Support | 109 | 89 | 20 | 27 | 69.66% |
| Network Operations | 60 | 48 | 12 | 17 | 64.58% |
| Security Operations | 16 | 14 | 2 | 4 | 71.43% |

What stood out to me was that the team with the highest workload was not necessarily the team with the biggest SLA problem. Service Desk handled 63% of all tickets while exceeding the 90% compliance target. Desktop Support, on the other hand, accounted for 27 of the 59 SLA breaches (45.8%). Network Operations had the lowest compliance rate at 64.58%.

Account Access was the most common issue, representing 156 tickets (31.2% of the total). Operations had the largest departmental backlog with 27 unresolved tickets. Critical tickets took an average of 6.33 hours to resolve, compared with a four-hour SLA.

## Recommendations

Based on these findings, I would prioritize the following:

- **Investigate Desktop Support and Network Operations:** Review ticket complexity, escalation patterns, staffing, and recurring issues to understand why these teams miss their deadlines. The current dataset identifies the problem but does not establish its cause.
- **Improve critical ticket escalation:** Review the process for routing and prioritizing critical incidents, since their average resolution time exceeds the assigned target.
- **Reduce repetitive Account Access requests:** Evaluate self-service password resets and clearer access-request documentation as potential ways to reduce ticket demand.
- **Monitor the backlog:** Focus on outstanding ticket volume and add ticket aging and overdue open-ticket tracking in a future version.

## Project files

| File | Purpose |
| --- | --- |
| `IT Service Desk Analytics.pbix` | Interactive Power BI report |
| `helpdesk_tickets.csv` | Original simulated dataset |
| `analysis.sql` | Ten documented SQLite analysis queries |
| `screenshots/` | Static previews of both report pages |

To explore the report, open the `.pbix` file in Power BI Desktop. If you need to refresh the dataset, update the CSV source path to its location on your computer. To reproduce the SQL analysis, import the CSV into SQLite as a table named `tickets` using the original headers, preserve numeric fields as numbers and missing resolution timestamps as NULL, then execute the queries in `analysis.sql`.

## What I learned

This project helped me understand how SQL and Power BI work together in a real analytical workflow. Writing a query to get a number is one thing, but understanding what that number means and how to present it in a way that helps someone make a decision is another.

I also became more comfortable with CTEs, conditional aggregation, DAX measures, date-based relationships, rolling averages, and interactive report design. The experience reinforced why I enjoy working with data: I like being able to take a large amount of information, break it down logically, and turn it into something useful.

## Limitations

This is a portfolio project built with simulated data, so the findings are illustrative rather than conclusions about a real organization. SLA compliance is based on completed tickets only; open tickets that may already be overdue are not counted as breaches in the current report. The dataset does not contain staffing levels, escalation history, or incident complexity, so the proposed improvements would need further investigation before implementation.
