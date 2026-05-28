
USE IoTIDS;
GO

--confirms that Synapse can read all CSV partition files.
SELECT TOP 20 *
FROM OPENROWSET(
    BULK '<folder>/part-*.csv',
    DATA_SOURCE = 'IoTDataLake',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW = TRUE
) AS rows;
GO

-- Raw typed view. This also fixes headers with spaces by enclosing them in square brackets.
CREATE OR ALTER VIEW dbo.v_iot_raw AS
SELECT *
FROM OPENROWSET(
    BULK '<folder>/part-*.csv',
    DATA_SOURCE = 'IoTDataLake',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW = TRUE
)
WITH (

    [flow_duration] FLOAT,
    [Header_Length] FLOAT,
    [Protocol Type] FLOAT,
    [Duration] FLOAT,
    [Rate] FLOAT,
    [Srate] FLOAT,
    [Drate] FLOAT,
    [fin_flag_number] FLOAT,
    [syn_flag_number] FLOAT,
    [rst_flag_number] FLOAT,
    [psh_flag_number] FLOAT,
    [ack_flag_number] FLOAT,
    [ece_flag_number] FLOAT,
    [cwr_flag_number] FLOAT,
    [ack_count] FLOAT,
    [syn_count] FLOAT,
    [fin_count] FLOAT,
    [urg_count] FLOAT,
    [rst_count] FLOAT,
    [HTTP] FLOAT,
    [HTTPS] FLOAT,
    [DNS] FLOAT,
    [Telnet] FLOAT,
    [SMTP] FLOAT,
    [SSH] FLOAT,
    [IRC] FLOAT,
    [TCP] FLOAT,
    [UDP] FLOAT,
    [DHCP] FLOAT,
    [ARP] FLOAT,
    [ICMP] FLOAT,
    [IPv] FLOAT,
    [LLC] FLOAT,
    [Tot sum] FLOAT,
    [Min] FLOAT,
    [Max] FLOAT,
    [AVG] FLOAT,
    [Std] FLOAT,
    [Tot size] FLOAT,
    [IAT] FLOAT,
    [Number] FLOAT,
    [Magnitue] FLOAT,
    [Radius] FLOAT,
    [Covariance] FLOAT,
    [Variance] FLOAT,
    [Weight] FLOAT,
    [label] VARCHAR(100)

) AS r;
GO

-- Header/schema validation.
SELECT TOP 10 * FROM dbo.v_iot_raw;
GO

SELECT COUNT_BIG(*) AS total_rows FROM dbo.v_iot_raw;
GO

SELECT label, COUNT_BIG(*) AS rows_per_label
FROM dbo.v_iot_raw
GROUP BY label
ORDER BY rows_per_label DESC;
GO
