-- 1) DIMENSIONS

CREATE TABLE IF NOT EXISTS dim_date (
  date_id      INT PRIMARY KEY,          -- e.g. 20240517
  full_date    DATE UNIQUE NOT NULL,
  year         SMALLINT NOT NULL,
  month        SMALLINT NOT NULL,
  day          SMALLINT NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_artist (
  artist_id    BIGSERIAL PRIMARY KEY,
  artist_name  TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS dim_album (
  album_id        BIGSERIAL PRIMARY KEY,
  album_name      TEXT NOT NULL,
  release_date_id INT NULL REFERENCES dim_date(date_id),
  UNIQUE (album_name, release_date_id)
);

CREATE TABLE IF NOT EXISTS dim_track (
  track_id       BIGSERIAL PRIMARY KEY,
  track_name     TEXT NOT NULL,
  isrc           VARCHAR(15),
  artist_id      BIGINT NOT NULL REFERENCES dim_artist(artist_id),
  album_id       BIGINT NULL REFERENCES dim_album(album_id),
  explicit_track BOOLEAN,
  UNIQUE (isrc),
  UNIQUE (track_name, artist_id, album_id)
);

-- 2) FACT (SNAPSHOT)
CREATE TABLE IF NOT EXISTS fact_track_metrics (
  track_id         BIGINT NOT NULL REFERENCES dim_track(track_id),

  all_time_rank    INT,
  track_score      NUMERIC(8,2),

  spotify_streams BIGINT,
  spotify_playlist_count INT,
  spotify_playlist_reach BIGINT,
  spotify_popularity INT,

  youtube_views BIGINT,
  youtube_likes BIGINT,
  youtube_playlist_reach BIGINT,

  tiktok_posts BIGINT,
  tiktok_likes BIGINT,
  tiktok_views BIGINT,

  apple_music_playlist_count INT,

  amazon_playlist_count INT,
  shazam_counts BIGINT,

  PRIMARY KEY (track_id, snapshot_date_id)
);

-- Drop columns 
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS tidal_popularity;
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS pandora_streams;
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS pandora_track_stations;
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS deezer_playlist_count;
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS deezer_playlist_reach;
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS siriusxm_spins;
ALTER TABLE spotify_tracks DROP COLUMN IF EXISTS airplay_spins;
ALTER TABLE spotify_tracks ADD COLUMN IF NOT EXISTS IsCorrupted boolean;

-- Mark corrupted rows
UPDATE spotify_tracks
SET iscorrupted =
  CASE
    WHEN track      LIKE '%ý%' OR
         album_name LIKE '%ý%' OR
         artist     LIKE '%ý%' OR
		 track      LIKE '%½%' OR
         album_name LIKE '%½%' OR
         artist     LIKE '%½%' 
    THEN true
    ELSE false
  END;



--INSERT DIM_DATE
INSERT INTO dim_date(date_id, full_date, year, month, day)
SELECT DISTINCT
  (EXTRACT(YEAR FROM release_date)::int * 10000
 + EXTRACT(MONTH FROM release_date)::int * 100
 + EXTRACT(DAY FROM release_date)::int) AS date_id,
  release_date,
  EXTRACT(YEAR FROM release_date)::smallint,
  EXTRACT(MONTH FROM release_date)::smallint,
  EXTRACT(DAY FROM release_date)::smallint
FROM spotify_tracks
WHERE release_date IS NOT NULL
ON CONFLICT (full_date) DO NOTHING;

--INSERT DIM_ARTIST
INSERT INTO dim_artist(artist_name)
SELECT DISTINCT artist
FROM spotify_tracks
WHERE artist IS NOT NULL AND artist <> ''
ON CONFLICT (artist_name) DO NOTHING;

--INSERT DIM_ALBUM
INSERT INTO dim_album(album_name, release_date_id)
SELECT DISTINCT
  s.album_name,
  (EXTRACT(YEAR FROM s.release_date)::int * 10000
 + EXTRACT(MONTH FROM s.release_date)::int * 100
 + EXTRACT(DAY FROM s.release_date)::int) AS release_date_id
FROM spotify_tracks s
WHERE s.album_name IS NOT NULL AND s.album_name <> ''
  AND s.release_date IS NOT NULL
ON CONFLICT (album_name, release_date_id) DO NOTHING;

--INSERT DIM_TRACK
INSERT INTO dim_track(track_name, isrc, artist_id, album_id, explicit_track)
SELECT DISTINCT
  s.track,
  s.isrc,
  a.artist_id,
  al.album_id,
  s.explicit_track
FROM spotify_tracks s
JOIN dim_artist a
  ON a.artist_name = s.artist
LEFT JOIN dim_album al
  ON al.album_name = s.album_name
 AND al.release_date_id =
    (EXTRACT(YEAR FROM s.release_date)::int * 10000
   + EXTRACT(MONTH FROM s.release_date)::int * 100
   + EXTRACT(DAY FROM s.release_date)::int)
ON CONFLICT DO NOTHING;

--LOAD FACT_TRACK_METRICS
INSERT INTO fact_track_metrics (
  track_id,
  all_time_rank, track_score,
  spotify_streams, spotify_playlist_count, spotify_playlist_reach, spotify_popularity,
  youtube_views, youtube_likes, youtube_playlist_reach,
  tiktok_posts, tiktok_likes, tiktok_views,
  apple_music_playlist_count,
  amazon_playlist_count,
  shazam_counts
)
SELECT
  t.track_id,
  s.all_time_rank, s.track_score,
  s.spotify_streams, s.spotify_playlist_count, s.spotify_playlist_reach, s.spotify_popularity,
  s.youtube_views, s.youtube_likes, s.youtube_playlist_reach,
  s.tiktok_posts, s.tiktok_likes, s.tiktok_views,
  s.apple_music_playlist_count,
  s.amazon_playlist_count,
  s.shazam_counts
FROM spotify_tracks s
JOIN dim_track t
  ON t.isrc = s.isrc
WHERE s.iscorrupted IS DISTINCT FROM true
ON CONFLICT (track_id) DO NOTHING;

select * from fact_track_metrics;


ALTER USER postgres WITH PASSWORD '1234';
