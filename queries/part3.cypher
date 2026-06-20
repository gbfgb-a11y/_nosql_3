/// 01

MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre),
      (m)<-[r:RATED]-()

WHERE g.name = "Thriller"

WITH 
    m,
    avg(r.rating) AS avgRating,
    count(r) AS ratingsCount

WHERE avgRating > 4.0

RETURN
    m.title AS movie,
    avgRating,
    ratingsCount

ORDER BY avgRating DESC;


/// 02

MATCH (u:User)-[r:RATED]->()

WHERE r.rating = 5

WITH
    u,
    count(r) AS fiveRatings

WHERE fiveRatings > 50

RETURN
    u.userId,
    fiveRatings

ORDER BY fiveRatings DESC;


/// 03

MATCH (u1:User {userId:1})
      -[r1:RATED]->(m:Movie)<-
      [r2:RATED]-(u2:User {userId:2})

WHERE r1.rating >=4
AND r2.rating >=4

RETURN 
    m.title,
    r1.rating AS user1_rating,
    r2.rating AS user2_rating;


/// 04

MATCH (g:Genre)<-[:HAS_GENRE]-(m:Movie)
      <-[r:RATED]-()

WITH
    g,
    avg(r.rating) AS avgRating,
    count(r) AS ratingsCount

RETURN
    g.name AS genre,
    avgRating,
    ratingsCount

ORDER BY avgRating DESC;


/// 05

MATCH 
(user:User {userId:1})
-[r1:RATED]->(movie:Movie)


MATCH 
(other:User)-[r2:RATED]->(movie)

WHERE 
r2.rating >=4
AND other <> user


WITH 
user,
other,
count(movie) AS similarity


ORDER BY similarity DESC
LIMIT 10


MATCH 
(other)-[r3:RATED]->(recommended:Movie)


WHERE 
r3.rating >=4


AND NOT EXISTS {
    MATCH (user)-[:RATED]->(recommended)
}


RETURN
recommended.title,
count(other) AS recommendedBy


ORDER BY recommendedBy DESC
LIMIT 20;


/// 06

MATCH path =
shortestPath((u1:User {userId:1})-[:RATED*]-(u2:User {userId:2}))
RETURN path;