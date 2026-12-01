show databases;
create database tv_show;
use tv_show;
-- Joins Practice (TV Series Database)

-- Setup: 3 tables
-- series -> all the shows
-- reviewers -> people who rate the shows
-- reviews -> the link table, each row is one rating given by one reviewer to one series
-- (reviews has two foreign keys, series_id and reviewer_id, that is how all three tables connect)

CREATE TABLE reviewers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL
);

CREATE TABLE series (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100),
    released_year YEAR,
    genre VARCHAR(100)
);

CREATE TABLE reviews (
    id INT PRIMARY KEY AUTO_INCREMENT,
    rating DECIMAL(2 , 1 ), -- 2 digits in total, 1 after the decimal point, so max is 9.9
    series_id INT,
    reviewer_id INT,
    FOREIGN KEY (series_id)
        REFERENCES series (id),
    FOREIGN KEY (reviewer_id)
        REFERENCES reviewers (id)
);

INSERT INTO series (title, released_year, genre) VALUES
    ('Archer', 2009, 'Animation'),
    ('Arrested Development', 2003, 'Comedy'),
    ("Bob's Burgers", 2011, 'Animation'),
    ('Bojack Horseman', 2014, 'Animation'),
    ("Breaking Bad", 2008, 'Drama'),
    ('Curb Your Enthusiasm', 2000, 'Comedy'),
    ("Fargo", 2014, 'Drama'),
    ('Freaks and Geeks', 1999, 'Comedy'),
    ('General Hospital', 1963, 'Drama'),
    ('Halt and Catch Fire', 2014, 'Drama'),
    ('Malcolm In The Middle', 2000, 'Comedy'),
    ('Pushing Daisies', 2007, 'Comedy'),
    ('Seinfeld', 1989, 'Comedy'),
    ('Stranger Things', 2016, 'Drama');

INSERT INTO reviewers (first_name, last_name) VALUES
    ('Thomas', 'Stoneman'),
    ('Wyatt', 'Skaggs'),
    ('Kimbra', 'Masters'),
    ('Domingo', 'Cortes'),
    ('Colt', 'Steele'),
    ('Pinkie', 'Petit'),
    ('Marlon', 'Crafford');

INSERT INTO reviews(series_id, reviewer_id, rating) VALUES
    (1,1,8.0),(1,2,7.5),(1,3,8.5),(1,4,7.7),(1,5,8.9),
    (2,1,8.1),(2,4,6.0),(2,3,8.0),(2,6,8.4),(2,5,9.9),
    (3,1,7.0),(3,6,7.5),(3,4,8.0),(3,3,7.1),(3,5,8.0),
    (4,1,7.5),(4,3,7.8),(4,4,8.3),(4,2,7.6),(4,5,8.5),
    (5,1,9.5),(5,3,9.0),(5,4,9.1),(5,2,9.3),(5,5,9.9),
    (6,2,6.5),(6,3,7.8),(6,4,8.8),(6,2,8.4),(6,5,9.1),
    (7,2,9.1),(7,5,9.7),
    (8,4,8.5),(8,2,7.8),(8,6,8.8),(8,5,9.3),
    (9,2,5.5),(9,3,6.8),(9,4,5.8),(9,6,4.3),(9,5,4.5),
    (10,5,9.9),
    (13,3,8.0),(13,4,7.2),
    (14,2,8.5),(14,3,8.9),(14,4,8.9);

select * from series;
select * from reviewers;
select * from reviews;

-- 1. Title and rating of every review
-- inner join, so only series that have at least one review will show up
-- a series with 5 reviews appears 5 times, once per rating
SELECT title, rating
FROM series
JOIN reviews ON series.id = reviews.series_id;

-- 2. Average rating of each series
-- join first, then group by title so every series becomes one row
-- ROUND(value, 2) keeps only 2 digits after the decimal point
-- ordering by the alias works because order by runs after select
SELECT title, ROUND(AVG(rating), 2) AS avg_rating
FROM series
JOIN reviews ON series.id = reviews.series_id
GROUP BY title
ORDER BY avg_rating; -- lowest rating first, add desc for highest first

-- 3. Every rating given by each reviewer
-- here reviewers is the first table and reviews is joined to it
SELECT first_name, last_name, rating
FROM reviewers
JOIN reviews ON reviews.reviewer_id = reviewers.id;

-- 4. Series that have no reviews at all
-- left join keeps ALL the series, even the ones with no match in reviews
-- for those series the rating column comes as NULL
-- so we filter with where rating is null to keep only the unreviewed ones
-- use IS NULL, not = NULL, because = never works with NULL
SELECT title AS unreviewed_series
FROM series
LEFT JOIN reviews ON series.id = reviews.series_id
WHERE rating IS NULL;
-- output -> Malcolm In The Middle, Pushing Daisies

-- same thing with a right join, we just swap the table order
-- the table written after right join is the one that keeps all its rows
SELECT title AS unreviewed_series
FROM reviews
RIGHT JOIN series ON series.id = reviews.series_id
WHERE rating IS NULL;
-- same output as above, that is why left join is used more often

-- 5. Average rating of each genre
-- genre is in the series table and rating is in the reviews table, so we need a join
-- every review of every show in that genre goes into the average
SELECT genre, ROUND(AVG(rating), 2) AS avg_rating
FROM series
JOIN reviews ON series.id = reviews.series_id
GROUP BY genre;
-- output -> Animation 7.86, Comedy 8.16, Drama 8.04

-- Things to remember
-- inner join drops rows with no match, left join keeps them with NULL
-- to find rows that have no match -> left join + where column is null
-- when data sits in 3 tables, keep joining one table at a time using the link table

show tables;
desc reviewers;
desc series;
desc reviews;

-- 6. TV Challenge series 6
select first_name, 
       last_name, 
       count(*) as COUNT, 
       min(rating) as MIN, 
       max(rating) as MAX, 
       ifnull(round(avg(rating), 2), 0) as AVG,
           case
              when ifnull(round(avg(rating), 2), 0) > 0 then 'ACTIVE'
              else 'UNACTIVE' 
           end as STATUS from reviewers
left join reviews 
on reviews.reviewer_id = reviewers.id
group by first_name, last_name;

-- 7. TV Challenge series 
select title, rating, concat(first_name, ' ', last_name) as reviewer from series
join reviews
on series.id = reviews.series_id
join reviewers
on reviewers.id = reviews.reviewer_id;

