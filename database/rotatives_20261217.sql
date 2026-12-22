CREATE TABLE IF NOT EXISTS tools_migrations (
    version VARCHAR(100) PRIMARY KEY,
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

START TRANSACTION;
INSERT INTO corridor_rules (corridor, route_prefix, tab_start, tab_end)
SELECT new_corridor, 'LINEA 19', first_tab, last_tab
FROM (
    SELECT 'Quevedo' AS new_corridor, 1 AS first_tab, 4 AS last_tab
    UNION ALL SELECT 'Santa Martha', 5, 8
) AS ranges19
WHERE NOT EXISTS (
    SELECT 1 FROM tools_migrations WHERE version = '20261217_rotatives_line19'
)
ON DUPLICATE KEY UPDATE tab_start = first_tab, tab_end = last_tab;

INSERT IGNORE INTO tools_migrations (version) VALUES ('20261217_rotatives_line19');
COMMIT;
