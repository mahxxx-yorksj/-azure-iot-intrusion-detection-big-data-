
USE IoTIDS;
GO

-- 1. Count by attack type.
SELECT TOP 20 label, COUNT_BIG(*) AS record_count
FROM dbo.v_iot_clean
GROUP BY label
ORDER BY record_count DESC;
GO

-- 2. Benign vs attack traffic.
SELECT traffic_binary, COUNT_BIG(*) AS record_count,
       CAST(100.0 * COUNT_BIG(*) / SUM(COUNT_BIG(*)) OVER() AS DECIMAL(10,2)) AS percentage
FROM dbo.v_iot_clean
GROUP BY traffic_binary
ORDER BY record_count DESC;
GO

-- 3. Protocol distribution.
SELECT 'TCP' AS protocol, SUM(CASE WHEN tcp > 0 THEN 1 ELSE 0 END) AS record_count FROM dbo.v_iot_clean
UNION ALL SELECT 'UDP', SUM(CASE WHEN udp > 0 THEN 1 ELSE 0 END) FROM dbo.v_iot_clean
UNION ALL SELECT 'ICMP', SUM(CASE WHEN icmp > 0 THEN 1 ELSE 0 END) FROM dbo.v_iot_clean
UNION ALL SELECT 'HTTP', SUM(CASE WHEN http > 0 THEN 1 ELSE 0 END) FROM dbo.v_iot_clean
UNION ALL SELECT 'HTTPS', SUM(CASE WHEN https > 0 THEN 1 ELSE 0 END) FROM dbo.v_iot_clean
UNION ALL SELECT 'DNS', SUM(CASE WHEN dns > 0 THEN 1 ELSE 0 END) FROM dbo.v_iot_clean;
GO

-- 4. Top DDoS, DoS and Mirai classes.
SELECT label, attack_family, COUNT_BIG(*) AS record_count,
       AVG(rate) AS avg_rate, AVG(tot_size) AS avg_total_size, AVG(flow_duration) AS avg_flow_duration
FROM dbo.v_iot_clean
WHERE attack_family IN ('DDoS','DoS','Mirai Botnet')
GROUP BY label, attack_family
ORDER BY record_count DESC;
GO

-- 5. Average packet/rate statistics by label.
SELECT TOP 20 label,
       COUNT_BIG(*) AS record_count,
       AVG(rate) AS avg_rate,
       AVG(avg_value) AS avg_packet_metric,
       AVG(std_value) AS avg_std_metric,
       AVG(tot_size) AS avg_total_size,
       AVG(flow_duration) AS avg_flow_duration
FROM dbo.v_iot_clean
GROUP BY label
ORDER BY record_count DESC;
GO

-- 6. Decision-support query: high-volume high-rate attack families.
SELECT attack_family,
       COUNT_BIG(*) AS record_count,
       AVG(rate) AS avg_rate,
       MAX(rate) AS max_rate,
       AVG(tot_size) AS avg_total_size
FROM dbo.v_iot_clean
WHERE traffic_binary = 'Attack'
GROUP BY attack_family
ORDER BY record_count DESC;
GO
