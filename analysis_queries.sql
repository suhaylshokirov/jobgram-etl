-- Active: 1774932688464@@127.0.0.1@5432@jobgram@public


-- top 5 in-demand skills
SELECT skill, COUNT(*) AS demand
FROM dim_skills
GROUP BY skill
ORDER BY demand DESC LIMIT 5;


-- salaries percent difference between capital and regions
SELECT 
    MAX(CASE WHEN location_group = 'Tashkent' THEN avg_salary END) AS tashkent_avg,
    MAX(CASE WHEN location_group = 'Regions' THEN avg_salary END) AS regions_avg,
    ROUND(
        (MAX(CASE WHEN location_group = 'Tashkent' THEN avg_salary END) - 
         MAX(CASE WHEN location_group = 'Regions' THEN avg_salary END)) /
        MAX(CASE WHEN location_group = 'Regions' THEN avg_salary END) * 100, 2
    ) AS pct_difference
FROM (
    SELECT 
        CASE WHEN dl.city IN ('Toshkent', 'Tashkent') THEN 'Tashkent'
             ELSE 'Regions'
        END AS location_group,
        AVG(fj.salary_uzs)::numeric AS avg_salary
    FROM fact_jobs fj
    JOIN dim_locations dl ON fj.id = dl.job_id
    GROUP BY location_group
) AS salary_groups;


SELECT dio.occupation, AVG(fj.salary_uzs) as avg_salary, COUNT(dio.occupation) as occ_count 
FROM fact_jobs fj
JOIN dim_occupations dio ON
fj.id = dio.job_id
GROUP BY dio.occupation
ORDER BY occ_count, avg_salary DESC LIMIT 5;


SELECT 
    dc.username,
    COUNT(fj.id) AS vacancy_count,
    AVG(fj.salary_uzs) AS avg_salary,
    COUNT(fj.job_descriptions) AS has_description
FROM fact_jobs fj
JOIN dim_messages dm ON fj.message_id = dm.id
JOIN dim_channels dc ON dm.chat_id = dc.chat_id
WHERE fj.job_descriptions IS NOT NULL
GROUP BY dc.username
ORDER BY avg_salary DESC, vacancy_count DESC
LIMIT 10;