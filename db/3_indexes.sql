-- postgres unclustered b+, date ranges
CREATE INDEX idx_incidents_opened ON incidents (opened_at);

-- postgres unclustered b+, a service's incidents w/ date ranges
CREATE INDEX idx_incidents_service_opened ON incidents (service_id, opened_at);

-- postgres hash, an engineer's incident history
CREATE INDEX idx_incidents_assignee_hash ON incidents USING hash (assignee_id);

-- Already indexed by constraints in 01_schema.sql:
--   PRIMARY KEY on every table        -> load / edit / delete one incident by id
--   UNIQUE(name) on lookup tables     -> dropdowns: SELECT id, name ... ORDER BY name
