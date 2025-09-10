use imdb;

-- 1.Count the total number of records in each table of the database.


SELECT SUM(TOTAL) AS GRAND_TOTAL
FROM(SELECT COUNT(*) AS TOTAL FROM DIRECTOR_MAPPING
UNION ALL
SELECT COUNT(*) AS TOTAL FROM GENRE
union ALL
SELECT COUNT(*) AS TOTAL FROM MOVIE
UNION ALL
SELECT COUNT(*) AS TOTAL FROM NAMES
UNION ALL
SELECT COUNT(*) AS TOTAL FROM RATINGS
UNION ALL
SELECT COUNT(*) FROM ROLE_MAPPING) COMBINED_COUNTS;

-- 2.Identify which columns in the movie table contain null values


SELECT * FROM MOVIE 
WHERE ID IS NULL OR TITLE IS NULL OR YEAR IS NULL OR DATE_PUBLISHED IS NULL OR DURATION IS NULL OR COUNTRY IS NULL
 OR LANGUAGES IS NULL OR PRODUCTION_COMPANY IS NULL;
 

-- 3. Determine the total number of movies released each year, and analyze how the trend changes month-wise.
-- year movie count
SELECT YEAR(date_published) AS release_year,
 MONTH(date_published) AS release_month, COUNT(*) AS total_movies
 FROM movie
WHERE date_published IS NOT NULL
 GROUP BY release_year, release_month
 ORDER BY release_year, release_month;
 
-- 4.How many movies were produced in either the USA or India in the year 2019 --


select * from movie;
SELECT country, COUNT(*) as movie_count
FROM movie
WHERE year = 2019
AND country IN ('USA', 'India')
GROUP BY country;

-- 5. List the unique genres in the dataset, and count how many movies belong exclusively to one genre.


WITH GenreCounts AS (
    SELECT movie_id, COUNT(genre) as genre_count
    FROM genre
    GROUP BY movie_id
    HAVING COUNT(genre) = 1
)
SELECT g.genre, COUNT(g.movie_id) as single_genre_movie_count
FROM genre g
JOIN GenreCounts gc ON g.movie_id = gc.movie_id
GROUP BY g.genre;


-- 6. Which genre has the highest total number of movies produced?

select * from genre;
select * from movie;
SELECT genre, COUNT(movie_id) AS movie_count
FROM genre
GROUP BY genre
ORDER BY movie_count DESC
LIMIT 1;


-- 7. Calculate the average movie duration for each genre.

SELECT g.genre, AVG(m.duration) AS avg_duration
FROM genre g
JOIN movie m ON g.movie_id = m.id
GROUP BY g.genre;


-- 8. Identify actors or actresses who have appeared in more than three movies with an average rating below 5.

SELECT n.name, COUNT(rm.movie_id) AS MovieCount
 FROM role_mapping rm JOIN names n
 ON rm.name_id = n.id JOIN ratings r 
ON rm.movie_id = r.movie_id
 WHERE rm.category = 'actor'
 AND r.avg_rating < 5 
 GROUP BY n.name HAVING COUNT(rm.movie_id) > 3;
 
 
-- 9. Find the minimum and maximum values for each column in the ratings table, excluding the movie_id column.

select * from ratings;
SELECT 
    MIN(avg_rating) AS min_avg_rating,
    MAX(avg_rating) AS max_avg_rating,
    MIN(total_votes) AS min_votes,
    MAX(total_votes) AS max_votes,
    MIN(median_rating) AS min_median_rating,
    MAX(median_rating) AS max_median_rating
FROM ratings;


-- 10 Which are the top 10 movies based on their average rating?

SELECT 
    movie_id,
    avg_rating
FROM ratings
ORDER BY avg_rating DESC
LIMIT 10;

-- 11.Summarize the ratings table by grouping movies based on their median ratings.

SELECT 
    median_rating,
    COUNT(movie_id) AS movie_count,
    AVG(avg_rating) AS avg_of_avg_rating,
    SUM(total_votes) AS total_votes_sum
FROM ratings
GROUP BY median_rating;


-- 12.How many movies, released in March 2017 in the USA within a specific genre, had more than 1,000 votes?


select * from movie;
select * from genre;
select * from ratings;
SELECT COUNT(*) AS MovieCount 
FROM movie m JOIN ratings r
 ON m.id = r.movie_id WHERE year = 2017 
AND MONTH(date_published) = 3 
AND country = 'USA'
 AND r.total_votes > 1000;
 
 -- 13. Find movies from each genre that begin with the word “The” and have an average rating greater than 8.
 
SELECT m.title, g.genre, r.avg_rating 
FROM movie m JOIN genre g
ON m.id = g.movie_id 
JOIN ratings r ON m.id = r.movie_id
WHERE m.title LIKE 'The%' AND r.avg_rating > 8;

-- 14. Of the movies released between April 1, 2018, and April 1, 2019, how many received a median rating of 8?

SELECT COUNT(*) AS MovieCount
 FROM movie m JOIN ratings r 
 ON m.id = r.movie_id 
 WHERE date_published 
BETWEEN '2018-04-01' AND '2019-04-01' AND r.median_rating = 8;

-- 15. Do German movies receive more votes on average than Italian movies?

SELECT country, AVG(r.total_votes) AS AvgVotes
FROM movie m JOIN ratings r 
ON m.id = r.movie_id 
WHERE country IN ('Germany', 'Italy')
GROUP BY country;

-- 16. Identify the columns in the names table that contain null values.

SELECT 'name' AS ColumnName, COUNT(*) AS NullCount 
FROM names 
WHERE name IS NULL
UNION ALL SELECT 'height', COUNT(*) FROM names WHERE height IS NULL
UNION ALL SELECT 'date_of_birth', COUNT(*) FROM names WHERE date_of_birth IS NULL
UNION ALL SELECT 'known_for_movies', COUNT(*) FROM names WHERE known_for_movies IS NULL;

-- 17. Who are the top two actors whose movies have a median rating of 8 or higher?

SELECT n.name, COUNT(rm.movie_id) AS MovieCount 
FROM role_mapping rm JOIN names n 
ON rm.name_id = n.id JOIN ratings r 
ON rm.movie_id = r.movie_id 
WHERE r.median_rating >= 8
AND rm.category = 'actor'
GROUP BY n.name 
ORDER BY MovieCount DESC LIMIT 2 ;

-- 18. Which are the top three production companies based on the total number of votes their movies received?

SELECT  m.production_company, SUM(r.total_votes) AS TotalVotes
FROM movie m JOIN ratings r
ON m.id = r.movie_id 
GROUP BY m.production_company
ORDER BY TotalVotes DESC LIMIT 3 ;

-- 19. How many directors have worked on more than three movies?

SELECT dm.name_id, n.name, COUNT(dm.movie_id) AS MovieCount
FROM director_mapping dm JOIN names n
ON dm.name_id = n.id 
GROUP BY dm.name_id, n.name
HAVING COUNT(dm.movie_id) > 3;

-- 20. Calculate the average height of actors and actresses separately.
SELECT rm.category, AVG(n.height) AS AvgHeight
FROM role_mapping rm JOIN names n 
ON rm.name_id = n.id
WHERE rm.category IN ('actor', 'actress')
GROUP BY rm.category;
 
-- 21. List the 10 oldest movies in the dataset along with their title, country, and director.
SELECT  m.title, m.country, n.name 
AS Director FROM movie m JOIN director_mapping dm 
ON m.id = dm.movie_id 
JOIN names n ON dm.name_id = n.id limit 10;

-- 22. List the top 5 movies with the highest total votes, along with their genres.

SELECT  m.title, g.genre, r.total_votes 
FROM movie m JOIN ratings r ON 
m.id = r.movie_id JOIN genre g ON 
m.id = g.movie_id  limit 5;

-- 23. Identify the movie with the longest duration, along with its genre and production company.

select m.title as Movie_Name,m.duration,m.production_company,group_concat(g.genre) 
as Genre from movie m inner join genre g on m.id = g.movie_id 
group by m.title,m.duration,m.production_company having m.duration = (select max(m.duration) from movie m);

-- 24. Determine the total number of votes for each movie released in 2018.

SELECT  m.title, g.genre, m.production_company, m.duration
 FROM movie m JOIN 
genre g ON m.id = g.movie_id 
ORDER BY m.production_company DESC limit 3;

-- 25. What is the most common language in which movies were produced?
  
 select Languages, COUNT(*) as Movie_count
 from (select TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(languages, ',', n.n), ',', -1)) as Languages 
 from movie inner join ( SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) n
 on CHAR_LENGTH(languages) - CHAR_LENGTH(replace(languages, ',', '')) >= n.n - 1) 
 sub group by languages order by movie_count desc;
 
 
 
 