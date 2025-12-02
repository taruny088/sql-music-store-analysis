create database music_store;

use music_store;

-- 1. Genre and MediaType
CREATE TABLE Genre (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(120)
);

CREATE TABLE MediaType (
    media_type_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(120)
);

-- 2. Employee
CREATE TABLE Employee (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    last_name VARCHAR(120),
    first_name VARCHAR(120),
    title VARCHAR(120),
    reports_to INT,
    levels VARCHAR(255),
    birthdate DATE,
    hire_date DATE,
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    phone VARCHAR(50),
    fax VARCHAR(50),
    email VARCHAR(100)
);

-- 3. Customer
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(120),
    last_name VARCHAR(120),
    company VARCHAR(120),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    phone VARCHAR(50),
    fax VARCHAR(50),
    email VARCHAR(100),
    support_rep_id INT,
    FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 4. Artist
CREATE TABLE Artist (
    artist_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(120)
);

-- 5. Album
CREATE TABLE Album (
    album_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(160),
    artist_id INT,
    FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 6. Track
CREATE TABLE Track (
    track_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200),
    album_id INT,
    media_type_id INT,
    genre_id INT,
    composer VARCHAR(220),
    milliseconds INT,
    bytes INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (album_id) REFERENCES Album(album_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 7. Invoice
CREATE TABLE Invoice (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    invoice_date DATE,
    billing_address VARCHAR(255),
    billing_city VARCHAR(100),
    billing_state VARCHAR(100),
    billing_country VARCHAR(100),
    billing_postal_code VARCHAR(20),
    total DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 8. InvoiceLine
CREATE TABLE InvoiceLine (
    invoice_line_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_id INT,
    track_id INT,
    unit_price DECIMAL(10,2),
    quantity INT,
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (track_id) REFERENCES Track(track_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 9. Playlist
CREATE TABLE Playlist (
    playlist_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255)
);

-- 10. PlaylistTrack
CREATE TABLE PlaylistTrack (
    playlist_id INT,
    track_id INT,
    PRIMARY KEY (playlist_id, track_id),
    FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (track_id) REFERENCES Track(track_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/track.csv'
INTO TABLE Track
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);


insert into Employee(employee_id,last_name,first_name,title,levels,birthdate,hire_date,address,city,state,country,postal_code,phone,fax,email) 
values(9,'Madan','Mohan','Senior General Manager','L7','1961-01-26','2016-01-14','1008 Vrinda Ave MT','Edmonton','AB','Canada','T5K 2N1','+1 (780) 428-9482','+1 (780) 428-3457','madan.mohan@chinookcorp.com'); 


select * from employee;

-- 1. Who is the senior most employee based on job title? 

select concat(first_name,' ', last_name) as full_name, title
from employee
order by levels desc
limit 1;


-- 2. Which countries have the most Invoices?

select distinct billing_country, invoice_count
from (
select billing_country,count(*) as invoice_count, 
		rank() over(order by count(*) desc) as rnk
from invoice
group by billing_country) as ranked
where rnk=1;



-- 3. What are the top 3 values of total invoice?

select  distinct total
from invoice
order by total desc
limit 3;


-- 4. Which city has the best customers? 
-- We would like to throw a promotional Music Festival in the city we made the most money. Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals

select billing_city , total_amount
from (select billing_city, sum(total) as total_amount, 
		rank() over(order by sum(total) desc) as rnk
	from invoice
	group by billing_city) ranked
where rnk=1;


-- 5. Who is the best customer? - The customer who has spent the most money will be declared the best customer. 
-- Write a query that returns the person who has spent the most money

select c.customer_id,concat(first_name,'  ', last_name) customer_name, s.spent
from customer c
join (
	select customer_id, sum(total) as spent
	from invoice
	group by customer_id) s
using(customer_id)
order by s.spent desc
limit 1;


-- 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners.
-- Return your list ordered alphabetically by email starting with A

select distinct email,first_name,last_name,gen.`name` as genre_name
from customer
join invoice using (customer_id)
join invoiceline using (invoice_id)
join track using (track_id)
join genre gen using (genre_id)
where gen.name='rock' 
order by email;

-- 7. Let's invite the artists who have written the most rock music in our dataset. 
-- Write a query that returns the Artist name and total track count of the top 10 rock bands 

select a.`name` as artist_name, a.artist_id, count(*) track_count
from artist as a
join album using (artist_id)
join track using (album_id)
join genre as ge using (genre_id)
where ge.name='rock'
group by a.artist_id, a.`name`
order by track_count desc
limit 10;


-- 8. Return all the track names that have a song length longer than the average song length.
-- Return the Name and Milliseconds for each track. Order by the song length, with the longest songs listed first

with avg_length as (select avg(milliseconds) as avg_len
from track)

select `name`, milliseconds
from track, avg_length
where milliseconds > avg_len
order by milliseconds desc;


-- 9. Find how much amount is spent by each customer on artists? 
-- Write a query to return customer name, artist name and total spent 

select c.customer_id,
		concat(c.first_name,' ',c.last_name) as customer_name,
		a.artist_id ,a.name as artist_name, 
        sum(il.unit_price*il.quantity) as spent
from customer c
join invoice using (customer_id)
join invoiceline as il using (invoice_id)
join track as t using (track_id)
join album using (album_id)
join artist a using (artist_id)
group by c.customer_id, a.artist_id;


-- 10. We want to find out the most popular music Genre for each country. 
-- We determine the most popular genre as the genre with the highest amount of purchases. 
-- Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared, return all Genres

with  cte1 as (
select 	c.country, gen.name 
from customer c
join invoice using (customer_id)
join invoiceline il using (invoice_id)
join track using (track_id)
join genre gen using (genre_id)),

cte2 as (select country, name , count(*) as pcount
from cte1
group by country,name),

cte3 as (select country, name, pcount, 
		dense_rank() over(partition by country order by pcount desc) as rnk
from cte2)

select  country , name , pcount as purchases from cte3
where rnk=1
order by country;



-- 11. Write a query that determines the customer that has spent the most on music for each country. 
-- Write a query that returns the country along with the top customer and how much they spent. 
-- For countries where the top amount spent is shared, provide all customers who spent this amount

with cte1 as (select c.country, 
				concat(first_name,' ', last_name) as customer_name, 
                sum(il.unit_price*il.quantity) as pcount
from customer c
join invoice
using (customer_id)
join invoiceline il
using (invoice_id)
group by c.customer_id,c.country,customer_name)

select *
from (select country, customer_name, pcount , 
		dense_rank() over (partition by country order by pcount desc) as rnk
from cte1)  ranked
where rnk =1
order by country;