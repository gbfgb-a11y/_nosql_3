/// PageRank

// Крок 1: матеріалізуємо ребра фільм-фільм через спільних користувачів
MATCH (m1:Movie)<-[r1:RATED]-(u:User)-[r2:RATED]->(m2:Movie)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND id(m1) < id(m2)
WITH m1, m2, count(u) AS weight
WHERE size([(m1)<-[:RATED]-() | 1]) > 20
  AND size([(m2)<-[:RATED]-() | 1]) > 20
WITH m1, m2, weight
ORDER BY weight DESC
LIMIT 50000
MERGE (m1)-[co:CO_RATED]-(m2)
SET co.weight = weight;

// Крок 2: створюємо проєкцію на основі матеріалізованих ребер
CALL gds.graph.project(
  'movieGraph',
  'Movie',
  { CO_RATED: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

// Крок 3: запускаємо PageRank та виводимо результати
CALL gds.pageRank.stream('movieGraph', {
  maxIterations: 20,
  dampingFactor: 0.85,
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS m, score
RETURN m.title AS title,
       round(score * 10000) / 10000 AS pagerank,
       size([(m)<-[:RATED]-() | 1]) AS ratingCount
ORDER BY score DESC
LIMIT 20;

// Крок 4: видаляємо проєкцію та тимчасові ребра
CALL gds.graph.drop('movieGraph');
MATCH ()-[co:CO_RATED]-() DELETE co;



/// Louvain 5.2

// Крок 1 матеріалізація ребер:
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating = 5 AND r2.rating = 5 AND id(u1) < id(u2)
WITH u1, u2, count(m) AS weight
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 5000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight;

// Крок 2 проєкція:
CALL gds.graph.project(
  'userSimilarity',
  'User',
  { SIMILAR: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

// Крок 3 запуск Louvain:
CALL gds.louvain.write('userSimilarity', {
  writeProperty: 'communityId',
  relationshipWeightProperty: 'weight'
})
YIELD communityCount, modularity, modularities;

// Крок 4а розміри кластерів:
MATCH (u:User)
RETURN u.communityId AS community,
       count(u) AS size
ORDER BY size DESC
LIMIT 10;



// Крок 4б топ-3 жанри для кожного кластера:
MATCH (u:User)-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WHERE r.rating >= 4 AND u.communityId IN [1284, 3390, 5099, 4488]
WITH u.communityId AS community, g.name AS genre, count(*) AS cnt
ORDER BY community, cnt DESC
WITH community, collect({genre: genre, cnt: cnt})[0..3] AS topGenres
RETURN community, topGenres
ORDER BY community;

// Крок 5 очищення:
CALL gds.graph.drop('userSimilarity');
MATCH ()-[sim:SIMILAR]-() DELETE sim;


/// 5.3 Проєкція потрібна та сама, що і для Louvain — пересотворіть, якщо видалили
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND id(u1) < id(u2)
WITH u1, u2, count(m) AS weight
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 5000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight;

CALL gds.graph.project(
  'userGraph',
  'User',
  { SIMILAR: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

// Крок 3 Дейкстра для конкретной пари
MATCH (source:User {userId: 10}), (target:User {userId: 5100})
CALL gds.shortestPath.dijkstra.stream('userGraph', {
  sourceNode: source,
  targetNode: target,
  relationshipWeightProperty: 'weight'
})
YIELD nodeIds, totalCost
RETURN
  size(nodeIds) - 1 AS hops,
  totalCost,
  [nodeId IN nodeIds | gds.util.asNode(nodeId).userId] AS pathUserIds;

// Крок 4 Середня довжина по вибірці
MATCH (u:User)
WHERE u.userId IN [10, 3539, 5100, 4048, 4277, 3391, 4500, 2500, 3000, 1500]
WITH collect(u) AS users
UNWIND range(0, 8) AS i
UNWIND range(i+1, 9) AS j
WITH users[i] AS source, users[j] AS target
CALL gds.shortestPath.dijkstra.stream('userGraph', {
  sourceNode: source,
  targetNode: target,
  relationshipWeightProperty: 'weight'
})
YIELD nodeIds
RETURN
  avg(size(nodeIds) - 1) AS avgHops,
  min(size(nodeIds) - 1) AS minHops,
  max(size(nodeIds) - 1) AS maxHops;



CALL gds.graph.drop('userGraph');
MATCH ()-[sim:SIMILAR]-() DELETE sim;