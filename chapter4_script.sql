-- 1.  How many rows are in the athletes table? How many distinct athlete ids?

-- No. of rows in athletes table - 4216
select count(*)
from athletes;

-- No. of distinct athlete ids - 4215
select count(distinct id)
from athletes;



-- 2.  Which years are represented in the summer_games, winter_games, and country_stats tables?

-- Which years are represented in the summer_games, winter_games, and country_stats tables?

select distinct year
from summer_games;

select distinct year
from winter_games;

select distinct year
from country_stats;

-- Can also do it like:

select distinct summer_games.year as summer, winter_games.year as winter, country_stats.year as cs_year
from summer_games
full join winter_games
using (year)
full join country_stats
on winter_games.year = country_stats.year::date;


-- 3.  How many distinct countries are represented in the countries and country_stats table?
select 
	count(distinct country)
From countries;
-- 
select 
	count(distinct country_id)
From country_stats;
-- 
select 
	count(distinct country) as country,
	count (distinct country_id) as cs_id
From countries as c
inner join country_stats as cs
on cs.country_id = c.id;


-- 4.  How many distinct events are in the winter_games and summer_games table?
-- 
select
	count(distinct event)
from summer_games;

-- 
select
	count(distinct event)
from winter_games;


-- 5.  Count the number of athletes who participated in the summer games for each country. Your output should have country name and number of athletes in their own columns. Did any country have no athletes?
select
	distinct count(a.name) as athletes,
	c.country
from summer_games as sg
inner join countries as c
on sg.country_id = c.id
inner join athletes as a
on sg.athlete_id = a.id
group by c.country
order by athletes asc;

select
	country,
	count(distinct athlete_id) as total_athletes
from countries
left join summer_games
on countries.id = summer_games.country_id
group by country
order by total_athletes;


-- 6.  Write a query to list countries by total bronze medals, with the highest totals at the top and nulls at the bottom.
-- Adjust the query to only return the country with the most bronze medals
select
	sg.bronze,
	wg.bronze,
	c.country
from summer_games as sg
inner join winter_games as wg
	on sg.bronze = wg.bronze
inner join countries as c
	on wg.country_id = c.id
group by c.country
order by sq.bronze, wg.bronze;

-- 
-- select
-- 	(select(count(bronze) from sg) + (select(count(bronze) from wg) as bronze_medals,
-- 	c.country
-- from summer_games as sg
-- inner join winter_games as wg
-- 	on sg.bronze = wg.bronze
-- inner join countries as c
-- 	on wg.country_id = c.id
-- group by c.country
-- order by bronze_medals;

select
	country,
	sum(bronze) as total_bronze
from countries
left join summer_games
on countries.id = summer_games.country_id
group by country
order by total_bronze desc nulls last
limit 1;



-- 7.  Calculate the average population in the country_stats table for countries in the winter_games. This will require 2 joins.
-- First query gives you country names and the average population
-- Second query returns only countries that participated in the winter_games
select
	country,
	avg(pop_in_millions::numeric) as avg_pop
-- :: casts as another data set type
from winter_games
inner join countries
-- inner join where order doesn't matter
on winter_games.country_id = countries.id
inner join country_stats
on countries.id = country_stats.country_id
group by country
order by avg_pop desc;


-- 8.  Identify countries where the population decreased from 2000 to 2006.
select
	country,
	a.year,
	a.pop_in_millions,
	b.year,
	b.pop_in_millions
from country_stats as a
-- joining to self 
inner join country_stats as b
-- since same 
using(country_id)
inner join countries
on a.country_id = countries.id
-- cast to numeric with ::
where a.year = '2000-01-01' and b.year = '2006-01-01' and a.pop_in_millions::numeric > b.pop_in_millions::numeric;

