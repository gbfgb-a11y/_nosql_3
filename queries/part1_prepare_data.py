# convert.py — запустіть один раз перед завантаженням
import csv

# movies.dat: MovieID::Title::Genres
with open(r'Карцев_nosql_3\import\movies.dat', encoding='latin-1') as f_in:
    with open(r'Карцев_nosql_3\import\movies.csv', 'w', newline='', encoding='utf-8') as f_out:
        writer = csv.writer(f_out)
        writer.writerow(['movieId', 'title', 'genres'])
        for line in f_in:
            parts = line.strip().split('::')
            writer.writerow(parts)

# ratings.dat: UserID::MovieID::Rating::Timestamp
with open(r'Карцев_nosql_3\import\ratings.dat', encoding='latin-1') as f_in:
    with open(r'Карцев_nosql_3\import\ratings.csv', 'w', newline='', encoding='utf-8') as f_out:
        writer = csv.writer(f_out)
        writer.writerow(['userId', 'movieId', 'rating', 'timestamp'])
        for line in f_in:
            parts = line.strip().split('::')
            writer.writerow(parts)

# users.dat: UserID::Gender::Age::Occupation::Zip
with open(r'Карцев_nosql_3\import\users.dat', encoding='latin-1') as f_in:
    with open(r'Карцев_nosql_3\import\users.csv', 'w', newline='', encoding='utf-8') as f_out:
        writer = csv.writer(f_out)
        writer.writerow(['userId', 'gender', 'age', 'occupation'])
        for line in f_in:
            parts = line.strip().split('::')
            writer.writerow(parts[:4])  # zip не потрібен
