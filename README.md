# Overview:
This app is an incident tracker for logging hypothetical service outages for an imaginary corporation. Incidents can include a timestamp, the service affected, a title, and an assignee. Incidents support creation, updates, and deletion. There is also a report screen to see incident summaries. Users can filter incidents by timestamp ranges, services, severities, and assignees.

# AI Usage:
Claude was used.
Generating seed data, assist with debugging (mostly Angular, but as we build out indexes and concurrency, some SpringBoot debugging as well).
Generated snippets were verified by hand-testing the UI (Angular), and using logging statements to determine if the snippet breaks any Postgres I've written.
Also used to explain Postgres documentation (concurrency and how to apply it).

# Database Schema:
--this is the services table. an engineer would need to know which service to work on in their organization; this holds all options
CREATE TABLE services (
    id   SERIAL PRIMARY KEY,                   -- eg ecs, eks, etc
    name VARCHAR(100) NOT NULL UNIQUE
);

--engineers’ employee id and name. used to assign incidents to whoever’s fixing them
CREATE TABLE engineers (
    id   SERIAL PRIMARY KEY,                   -- employees
    name VARCHAR(100) NOT NULL UNIQUE
);

--each issue has its own urgency/severity level to it. id + name, with a goal of when it should be fixed by that’s determined by the level. id is fixed, not serial, because each level/id always means the same thing
CREATE TABLE severity_levels (
    id          INT PRIMARY KEY,               -- 1 = catastrophic, 4 = minor
    name        VARCHAR(10) NOT NULL UNIQUE,
    sla_minutes INT NOT NULL                   -- fix within this many minutes
);

--this table represents each support ticket filed. each support ticket gets its own id, title, foreign key referencing the service to fix, foreign key referencing the severity level, foreign key referencing the employee that’s assigned to fix this, a status, and two timestamps for opened and resolved.
CREATE TABLE incidents (
    id          SERIAL PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    service_id  INT NOT NULL REFERENCES services(id),
    severity_id INT NOT NULL REFERENCES severity_levels(id),
    assignee_id INT REFERENCES engineers(id),            -- NULL = nobody has claimed it yet
    status      VARCHAR(20) NOT NULL DEFAULT 'open'
                CHECK (status IN ('open', 'in_progress', 'resolved')),
    opened_at   TIMESTAMP NOT NULL DEFAULT now(),
    resolved_at TIMESTAMP                                -- NULL until resolved
);
