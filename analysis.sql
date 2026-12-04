-- ============================================================================
-- IT SERVICE DESK ANALYTICS | SQL PORTFOLIO
-- Database: helpdesk_portfolio.sqlite (SQLite)
-- Source: 500 simulated help desk tickets, September–November 2026
-- Purpose: Analyze demand, backlog, resolution efficiency and SLA compliance.
-- Each query can be executed independently. No source data is modified.
-- Resolution is identified by a non-NULL resolved_at timestamp; the original
-- dataset has matching status and timestamp indicators for resolved tickets.
-- ============================================================================

-- Q01 | Ticket volume by issue category
-- Which technical issues are reported most frequently?
SELECT category,
       COUNT(ticket_id) AS total_tickets
FROM tickets
GROUP BY category
ORDER BY total_tickets DESC;

-- Q02 | Departments generating more than 50 tickets
SELECT department,
       COUNT(ticket_id) AS total_tickets
FROM tickets
GROUP BY department
HAVING COUNT(ticket_id) > 50
ORDER BY total_tickets DESC;

-- Q03 | Critical tickets by issue category
SELECT category,
       COUNT(ticket_id) AS critical_tickets
FROM tickets
WHERE priority = 'Critical'
GROUP BY category
ORDER BY critical_tickets DESC;

-- Q04 | Resolved tickets by IT team (minimum 30)
-- COUNT(resolved_at) excludes NULL timestamps.
SELECT assigned_team,
       COUNT(resolved_at) AS resolved_tickets
FROM tickets
GROUP BY assigned_team
HAVING COUNT(resolved_at) >= 30
ORDER BY resolved_tickets DESC;

-- Q05 | Resolution rate by IT team
-- Multiplying by 100.0 before division preserves fractional values in SQLite.
SELECT assigned_team,
       COUNT(ticket_id) AS total_tickets,
       COUNT(resolved_at) AS resolved_tickets,
       ROUND(COUNT(resolved_at) * 100.0 / COUNT(ticket_id), 2)
           AS resolution_percentage
FROM tickets
GROUP BY assigned_team
ORDER BY resolution_percentage DESC;

-- Q06 | Unresolved ticket backlog by department
-- Conditional aggregation retains resolved tickets in the percentage denominator.
SELECT department,
       COUNT(ticket_id) AS total_tickets,
       COUNT(CASE WHEN status != 'Resolved' THEN 1 END) AS unresolved_tickets,
       ROUND(
           COUNT(CASE WHEN status != 'Resolved' THEN 1 END)
           * 100.0 / COUNT(ticket_id), 2
       ) AS unresolved_percentage
FROM tickets
GROUP BY department
ORDER BY unresolved_percentage DESC;

-- Q07 | SLA target hours by IT team
SELECT assigned_team,
       COUNT(ticket_id) AS total_tickets,
       ROUND(AVG(sla_hours), 2) AS average_sla_hours,
       MIN(sla_hours) AS minimum_sla_hours,
       MAX(sla_hours) AS maximum_sla_hours
FROM tickets
GROUP BY assigned_team
ORDER BY average_sla_hours DESC;

-- Q08 | Average actual resolution time by IT team
-- JULIANDAY returns a day value; multiplying elapsed days by 24 gives hours.
-- AVG ignores NULL values, so unresolved tickets do not affect this average.
SELECT assigned_team,
       COUNT(resolved_at) AS resolved_tickets,
       ROUND(AVG(JULIANDAY(resolved_at) - JULIANDAY(opened_at)) * 24, 2)
           AS avg_resolution_hours
FROM tickets
GROUP BY assigned_team
ORDER BY avg_resolution_hours DESC;

-- Q09 | SLA compliance by IT team
-- Only resolved tickets enter the denominator. A ticket meets its SLA when
-- its elapsed resolution time is at or below its individual target.
-- Rounding elapsed hours to 8 decimals avoids floating-point boundary errors.
-- The CTE makes the aggregate aliases available to the outer SELECT.
WITH sla_stats AS (
    SELECT assigned_team,
           COUNT(resolved_at) AS resolved_tickets,
           COUNT(CASE WHEN
               ROUND((JULIANDAY(resolved_at) - JULIANDAY(opened_at)) * 24, 8)
               <= sla_hours THEN 1 END) AS tickets_within_sla
    FROM tickets
    GROUP BY assigned_team
)
SELECT assigned_team,
       resolved_tickets,
       tickets_within_sla,
       ROUND(tickets_within_sla * 100.0 / NULLIF(resolved_tickets, 0), 2)
           AS sla_compliance_percentage
FROM sla_stats
ORDER BY sla_compliance_percentage DESC;

-- Q10 | Resolution time and SLA targets by ticket priority
-- SLA target averages here cover all tickets, as in the original exercise;
-- actual resolution averages cover resolved tickets only. For a like-for-like
-- comparison in Power BI, restrict the SLA average to resolved tickets as well.
SELECT priority,
       COUNT(ticket_id) AS total_tickets,
       COUNT(CASE WHEN status = 'Resolved' THEN 1 END) AS resolved_tickets,
       ROUND(AVG(JULIANDAY(resolved_at) - JULIANDAY(opened_at)) * 24, 2)
           AS avg_resolution_hours,
       ROUND(AVG(sla_hours), 2) AS avg_sla_hours
FROM tickets
GROUP BY priority
ORDER BY avg_resolution_hours ASC;
