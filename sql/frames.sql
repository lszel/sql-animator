USE animator;
CREATE TABLE IF NOT EXISTS frames (
 frame_id INT UNSIGNED PRIMARY KEY,
 start_tick INT UNSIGNED NOT NULL UNIQUE,
 duration_ticks INT UNSIGNED NOT NULL CHECK(duration_ticks > 0),
 frame_text TEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
