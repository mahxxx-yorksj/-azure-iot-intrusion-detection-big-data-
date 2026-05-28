
USE IoTIDS;
GO

CREATE OR ALTER VIEW dbo.v_iot_clean AS
WITH deduped AS (
    SELECT *,
           ROW_NUMBER() OVER (
              PARTITION BY [flow_duration],[Header_Length],[Protocol Type],[Duration],[Rate],[Srate],[Drate],
                           [fin_flag_number],[syn_flag_number],[rst_flag_number],[psh_flag_number],[ack_flag_number],
                           [HTTP],[HTTPS],[DNS],[TCP],[UDP],[ICMP],[Tot size],[IAT],[Variance],[Weight],[label]
              ORDER BY [label]
           ) AS rn
    FROM dbo.v_iot_raw
    WHERE label IS NOT NULL AND TRIM(label) <> ''
)
SELECT

    COALESCE([flow_duration],0) AS flow_duration,
    COALESCE([Header_Length],0) AS header_length,
    COALESCE([Protocol Type],0) AS protocol_type,
    COALESCE([Duration],0) AS duration,
    COALESCE([Rate],0) AS rate,
    COALESCE([Srate],0) AS srate,
    COALESCE([Drate],0) AS drate,
    COALESCE([fin_flag_number],0) AS fin_flag_number,
    COALESCE([syn_flag_number],0) AS syn_flag_number,
    COALESCE([rst_flag_number],0) AS rst_flag_number,
    COALESCE([psh_flag_number],0) AS psh_flag_number,
    COALESCE([ack_flag_number],0) AS ack_flag_number,
    COALESCE([ece_flag_number],0) AS ece_flag_number,
    COALESCE([cwr_flag_number],0) AS cwr_flag_number,
    COALESCE([ack_count],0) AS ack_count,
    COALESCE([syn_count],0) AS syn_count,
    COALESCE([fin_count],0) AS fin_count,
    COALESCE([urg_count],0) AS urg_count,
    COALESCE([rst_count],0) AS rst_count,
    COALESCE([HTTP],0) AS http,
    COALESCE([HTTPS],0) AS https,
    COALESCE([DNS],0) AS dns,
    COALESCE([Telnet],0) AS telnet,
    COALESCE([SMTP],0) AS smtp,
    COALESCE([SSH],0) AS ssh,
    COALESCE([IRC],0) AS irc,
    COALESCE([TCP],0) AS tcp,
    COALESCE([UDP],0) AS udp,
    COALESCE([DHCP],0) AS dhcp,
    COALESCE([ARP],0) AS arp,
    COALESCE([ICMP],0) AS icmp,
    COALESCE([IPv],0) AS ipv,
    COALESCE([LLC],0) AS llc,
    COALESCE([Tot sum],0) AS tot_sum,
    COALESCE([Min],0) AS min_value,
    COALESCE([Max],0) AS max_value,
    COALESCE([AVG],0) AS avg_value,
    COALESCE([Std],0) AS std_value,
    COALESCE([Tot size],0) AS tot_size,
    COALESCE([IAT],0) AS iat,
    COALESCE([Number],0) AS number_value,
    COALESCE([Magnitue],0) AS magnitude,
    COALESCE([Radius],0) AS radius,
    COALESCE([Covariance],0) AS covariance,
    COALESCE([Variance],0) AS variance,
    COALESCE([Weight],0) AS weight,
    TRIM([label]) AS label,
    CASE WHEN TRIM([label])='BenignTraffic' THEN 'Benign' ELSE 'Attack' END AS traffic_binary,
    CASE
        WHEN TRIM([label]) LIKE 'DDoS%' THEN 'DDoS'
        WHEN TRIM([label]) LIKE 'DoS%' THEN 'DoS'
        WHEN TRIM([label]) LIKE 'Mirai%' THEN 'Mirai Botnet'
        WHEN TRIM([label]) LIKE 'Recon%' THEN 'Reconnaissance'
        WHEN TRIM([label]) IN ('DNS_Spoofing','MITM-ArpSpoofing') THEN 'Spoofing/MITM'
        WHEN TRIM([label]) IN ('SqlInjection','XSS','CommandInjection','Backdoor_Malware','Uploading_Attack','BrowserHijacking','DictionaryBruteForce','VulnerabilityScan') THEN 'Application/Credential Attack'
        WHEN TRIM([label])='BenignTraffic' THEN 'Benign'
        ELSE 'Other Attack'
    END AS attack_family

FROM deduped
WHERE rn = 1;
GO

-- Missing value check after cleaning.
SELECT
  SUM(CASE WHEN label IS NULL OR label = '' THEN 1 ELSE 0 END) AS missing_label_rows,
  SUM(CASE WHEN rate IS NULL THEN 1 ELSE 0 END) AS missing_rate_rows,
  SUM(CASE WHEN protocol_type IS NULL THEN 1 ELSE 0 END) AS missing_protocol_rows
FROM dbo.v_iot_clean;
GO

-- Validate labels and attack families.
SELECT attack_family, label, COUNT_BIG(*) AS record_count
FROM dbo.v_iot_clean
GROUP BY attack_family, label
ORDER BY attack_family, record_count DESC;
GO
