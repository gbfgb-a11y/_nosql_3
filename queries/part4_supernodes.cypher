/// 01

MATCH (n)
WITH n, count { (n)--() } AS connections

WHERE connections > 1000

RETURN
labels(n) AS type,
n,
connections

ORDER BY connections DESC;


/// 02

MATCH (g:Genre)<-[:HAS_GENRE]-()
WITH g,count(*) AS movies

RETURN
g.name,
movies

ORDER BY movies DESC;