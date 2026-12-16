-- MySQL 8.0+ | Marketing Campaign Analytics
-- Run section 1 first. Import the original CSV into marketing_raw using
-- Workbench Table Data Import Wizard (existing table; map columns by position).
-- Then run sections 2 onward. Do not re-import into a populated raw table.
CREATE DATABASE IF NOT EXISTS marketing_analytics;
USE marketing_analytics;
CREATE TABLE IF NOT EXISTS marketing_raw (
    `Date` VARCHAR(100),
    `Facebook Ad Campaign` VARCHAR(100),
    `Facebook Ad Views` VARCHAR(100),
    `Facebook Ad Clicks` VARCHAR(100),
    `Facebook Ad Conversions` VARCHAR(100),
    `Cost per Facebook Ad` VARCHAR(100),
    `Facebook Click-Through Rate (Clicks / View)` VARCHAR(100),
    `Facebook Conversion Rate (Conversions / Clicks)` VARCHAR(100),
    `Facebook Cost per Click (Ad Cost / Clicks)` VARCHAR(100),
    `AdWords Ad Campaign` VARCHAR(100),
    `AdWords Ad Views` VARCHAR(100),
    `AdWords Ad Clicks` VARCHAR(100),
    `AdWords Ad Conversions` VARCHAR(100),
    `Cost per AdWords Ad` VARCHAR(100),
    `AdWords Click-Through Rate (Clicks / View)` VARCHAR(100),
    `AdWords Conversion Rate (Conversions / Click)` VARCHAR(100),
    `AdWords Cost per Click (Ad Cost / Clicks)` VARCHAR(100)
);

-- SECTION 2: Profile raw data
SELECT COUNT(*) AS raw_rows FROM marketing_raw;
SELECT `Date`, COUNT(*) AS row_count FROM marketing_raw GROUP BY `Date` HAVING COUNT(*) > 1;
SELECT SUM(CASE WHEN `Date` IS NULL OR TRIM(`Date`) = '' THEN 1 ELSE 0 END) AS missing_campaign_date,
       SUM(CASE WHEN `Facebook Ad Campaign` IS NULL OR TRIM(`Facebook Ad Campaign`) = '' THEN 1 ELSE 0 END) AS missing_fb_campaign,
       SUM(CASE WHEN `Facebook Ad Views` IS NULL OR TRIM(`Facebook Ad Views`) = '' THEN 1 ELSE 0 END) AS missing_fb_views,
       SUM(CASE WHEN `Facebook Ad Clicks` IS NULL OR TRIM(`Facebook Ad Clicks`) = '' THEN 1 ELSE 0 END) AS missing_fb_clicks,
       SUM(CASE WHEN `Facebook Ad Conversions` IS NULL OR TRIM(`Facebook Ad Conversions`) = '' THEN 1 ELSE 0 END) AS missing_fb_conversions,
       SUM(CASE WHEN `Cost per Facebook Ad` IS NULL OR TRIM(`Cost per Facebook Ad`) = '' THEN 1 ELSE 0 END) AS missing_fb_cost,
       SUM(CASE WHEN `Facebook Click-Through Rate (Clicks / View)` IS NULL OR TRIM(`Facebook Click-Through Rate (Clicks / View)`) = '' THEN 1 ELSE 0 END) AS missing_fb_ctr,
       SUM(CASE WHEN `Facebook Conversion Rate (Conversions / Clicks)` IS NULL OR TRIM(`Facebook Conversion Rate (Conversions / Clicks)`) = '' THEN 1 ELSE 0 END) AS missing_fb_cvr,
       SUM(CASE WHEN `Facebook Cost per Click (Ad Cost / Clicks)` IS NULL OR TRIM(`Facebook Cost per Click (Ad Cost / Clicks)`) = '' THEN 1 ELSE 0 END) AS missing_fb_cpc,
       SUM(CASE WHEN `AdWords Ad Campaign` IS NULL OR TRIM(`AdWords Ad Campaign`) = '' THEN 1 ELSE 0 END) AS missing_aw_campaign,
       SUM(CASE WHEN `AdWords Ad Views` IS NULL OR TRIM(`AdWords Ad Views`) = '' THEN 1 ELSE 0 END) AS missing_aw_views,
       SUM(CASE WHEN `AdWords Ad Clicks` IS NULL OR TRIM(`AdWords Ad Clicks`) = '' THEN 1 ELSE 0 END) AS missing_aw_clicks,
       SUM(CASE WHEN `AdWords Ad Conversions` IS NULL OR TRIM(`AdWords Ad Conversions`) = '' THEN 1 ELSE 0 END) AS missing_aw_conversions,
       SUM(CASE WHEN `Cost per AdWords Ad` IS NULL OR TRIM(`Cost per AdWords Ad`) = '' THEN 1 ELSE 0 END) AS missing_aw_cost,
       SUM(CASE WHEN `AdWords Click-Through Rate (Clicks / View)` IS NULL OR TRIM(`AdWords Click-Through Rate (Clicks / View)`) = '' THEN 1 ELSE 0 END) AS missing_aw_ctr,
       SUM(CASE WHEN `AdWords Conversion Rate (Conversions / Click)` IS NULL OR TRIM(`AdWords Conversion Rate (Conversions / Click)`) = '' THEN 1 ELSE 0 END) AS missing_aw_cvr,
       SUM(CASE WHEN `AdWords Cost per Click (Ad Cost / Clicks)` IS NULL OR TRIM(`AdWords Cost per Click (Ad Cost / Clicks)`) = '' THEN 1 ELSE 0 END) AS missing_aw_cpc
FROM marketing_raw;

-- SECTION 3: Standardize types; remove exact duplicates only.
CREATE OR REPLACE VIEW marketing_typed AS
SELECT DISTINCT
    STR_TO_DATE(NULLIF(TRIM(`Date`), ''), '%m/%d/%Y') AS campaign_date,
    NULLIF(TRIM(`Facebook Ad Campaign`), '') AS fb_campaign,
    CAST(NULLIF(TRIM(`Facebook Ad Views`), '') AS SIGNED) AS fb_views,
    CAST(NULLIF(TRIM(`Facebook Ad Clicks`), '') AS SIGNED) AS fb_clicks,
    CAST(NULLIF(TRIM(`Facebook Ad Conversions`), '') AS SIGNED) AS fb_conversions,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`Cost per Facebook Ad`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS fb_cost,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`Facebook Click-Through Rate (Clicks / View)`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS fb_ctr,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`Facebook Conversion Rate (Conversions / Clicks)`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS fb_cvr,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`Facebook Cost per Click (Ad Cost / Clicks)`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS fb_cpc,
    NULLIF(TRIM(`AdWords Ad Campaign`), '') AS aw_campaign,
    CAST(NULLIF(TRIM(`AdWords Ad Views`), '') AS SIGNED) AS aw_views,
    CAST(NULLIF(TRIM(`AdWords Ad Clicks`), '') AS SIGNED) AS aw_clicks,
    CAST(NULLIF(TRIM(`AdWords Ad Conversions`), '') AS SIGNED) AS aw_conversions,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`Cost per AdWords Ad`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS aw_cost,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`AdWords Click-Through Rate (Clicks / View)`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS aw_ctr,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`AdWords Conversion Rate (Conversions / Click)`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS aw_cvr,
    CAST(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(`AdWords Cost per Click (Ad Cost / Clicks)`), ''), '$', ''), '%', ''), ',', '') AS DECIMAL(14,4)) AS aw_cpc
FROM marketing_raw;

-- SECTION 4: Validate; flag rather than silently impute or delete.
CREATE OR REPLACE VIEW marketing_quality AS
SELECT t.*, CASE
    WHEN campaign_date IS NULL OR fb_campaign IS NULL OR fb_views IS NULL OR fb_clicks IS NULL OR fb_conversions IS NULL OR fb_cost IS NULL OR fb_ctr IS NULL OR fb_cvr IS NULL OR fb_cpc IS NULL OR aw_campaign IS NULL OR aw_views IS NULL OR aw_clicks IS NULL OR aw_conversions IS NULL OR aw_cost IS NULL OR aw_ctr IS NULL OR aw_cvr IS NULL OR aw_cpc IS NULL THEN 'MISSING'
    WHEN fb_views < 0 OR fb_clicks < 0 OR fb_conversions < 0 OR fb_cost < 0 OR fb_clicks > fb_views OR fb_conversions > fb_clicks OR fb_ctr NOT BETWEEN 0 AND 100 OR fb_cvr NOT BETWEEN 0 AND 100 OR fb_cpc < 0 THEN 'INVALID'
    WHEN aw_views < 0 OR aw_clicks < 0 OR aw_conversions < 0 OR aw_cost < 0 OR aw_clicks > aw_views OR aw_conversions > aw_clicks OR aw_ctr NOT BETWEEN 0 AND 100 OR aw_cvr NOT BETWEEN 0 AND 100 OR aw_cpc < 0 THEN 'INVALID'
    ELSE 'VALID' END AS quality_status
FROM marketing_typed t;
SELECT quality_status, COUNT(*) AS rows_count FROM marketing_quality GROUP BY quality_status;
SELECT * FROM marketing_quality WHERE quality_status <> 'VALID';
SELECT campaign_date, COUNT(*) AS rows_count FROM marketing_typed GROUP BY campaign_date HAVING COUNT(*) > 1;
-- Resolve any conflicting dates before continuing.
CREATE OR REPLACE VIEW marketing_clean AS
SELECT campaign_date, fb_campaign, fb_views, fb_clicks, fb_conversions, fb_cost, fb_ctr, fb_cvr, fb_cpc, aw_campaign, aw_views, aw_clicks, aw_conversions, aw_cost, aw_ctr, aw_cvr, aw_cpc FROM marketing_quality WHERE quality_status = 'VALID';

-- SECTION 5: Notebook-compatible export. Preserve original column names and
-- currency/percentage formatting because the existing notebook strips symbols.
CREATE OR REPLACE VIEW marketing_python_export AS
SELECT
    campaign_date AS `Date`,
    fb_campaign AS `Facebook Ad Campaign`,
    fb_views AS `Facebook Ad Views`,
    fb_clicks AS `Facebook Ad Clicks`,
    fb_conversions AS `Facebook Ad Conversions`,
    CONCAT('$', fb_cost) AS `Cost per Facebook Ad`,
    CONCAT(fb_ctr, '%') AS `Facebook Click-Through Rate (Clicks / View)`,
    CONCAT(fb_cvr, '%') AS `Facebook Conversion Rate (Conversions / Clicks)`,
    CONCAT('$', fb_cpc) AS `Facebook Cost per Click (Ad Cost / Clicks)`,
    aw_campaign AS `AdWords Ad Campaign`,
    aw_views AS `AdWords Ad Views`,
    aw_clicks AS `AdWords Ad Clicks`,
    aw_conversions AS `AdWords Ad Conversions`,
    CONCAT('$', aw_cost) AS `Cost per AdWords Ad`,
    CONCAT(aw_ctr, '%') AS `AdWords Click-Through Rate (Clicks / View)`,
    CONCAT(aw_cvr, '%') AS `AdWords Conversion Rate (Conversions / Click)`,
    CONCAT('$', aw_cpc) AS `AdWords Cost per Click (Ad Cost / Clicks)`
FROM marketing_clean;
SELECT * FROM marketing_python_export ORDER BY `Date`;
-- Export this result grid as marketing_campaign_cleaned.csv with headers.

-- SECTION 6: Reshape into one row per platform per date.
CREATE OR REPLACE VIEW campaign_daily AS
SELECT campaign_date, 'Facebook' AS platform, fb_campaign AS campaign, fb_views AS views, fb_clicks AS clicks, fb_conversions AS conversions, fb_cost AS spend FROM marketing_clean
UNION ALL
SELECT campaign_date, 'AdWords' AS platform, aw_campaign AS campaign, aw_views AS views, aw_clicks AS clicks, aw_conversions AS conversions, aw_cost AS spend FROM marketing_clean;

-- Recalculate KPIs from counts rather than averaging supplied daily ratios.
SELECT platform, COUNT(*) AS days, SUM(views) AS total_views,
       SUM(clicks) AS total_clicks, SUM(conversions) AS total_conversions,
       SUM(spend) AS total_spend,
       ROUND(AVG(conversions), 2) AS avg_daily_conversions,
       ROUND(100 * SUM(clicks)/NULLIF(SUM(views),0),2) AS ctr_pct,
       ROUND(100 * SUM(conversions)/NULLIF(SUM(clicks),0),2) AS conversion_rate_pct,
       ROUND(SUM(spend)/NULLIF(SUM(clicks),0),2) AS cpc,
       ROUND(SUM(spend)/NULLIF(SUM(conversions),0),2) AS cpa
FROM campaign_daily GROUP BY platform;

-- Monthly performance and month-over-month conversion growth.
WITH monthly AS (
    SELECT platform, DATE_FORMAT(campaign_date,'%Y-%m') AS campaign_month,
           SUM(conversions) AS conversions, SUM(spend) AS spend
    FROM campaign_daily GROUP BY platform, DATE_FORMAT(campaign_date,'%Y-%m')
), trends AS (
    SELECT monthly.*, LAG(conversions) OVER (PARTITION BY platform ORDER BY campaign_month) AS previous_conversions
    FROM monthly
)
SELECT *, ROUND(spend/NULLIF(conversions,0),2) AS cpa,
       ROUND(100*(conversions-previous_conversions)/NULLIF(previous_conversions,0),2) AS mom_growth_pct
FROM trends ORDER BY platform, campaign_month;

-- Weekday performance.
SELECT platform, WEEKDAY(campaign_date) AS weekday_order, DAYNAME(campaign_date) AS weekday_name,
       ROUND(AVG(conversions),2) AS avg_conversions
FROM campaign_daily GROUP BY platform, WEEKDAY(campaign_date), DAYNAME(campaign_date)
ORDER BY platform, weekday_order;

-- Conversion segmentation.
SELECT platform, CASE WHEN conversions < 6 THEN 'Under 6'
                      WHEN conversions <= 10 THEN '6-10'
                      WHEN conversions <= 15 THEN '11-15'
                      ELSE '16+' END AS conversion_band,
       COUNT(*) AS days
FROM campaign_daily GROUP BY platform, conversion_band;
