USE animator;

-- ANSI clear + home. The source contains 13 lines per frame.
CREATE OR REPLACE SQL SECURITY INVOKER VIEW screen_frames AS
SELECT frame_id, start_tick, duration_ticks,
       CONCAT(CHAR(27), '[2J', CHAR(27), '[H', frame_text) AS screen
FROM frames;

DELIMITER //
CREATE OR REPLACE PROCEDURE play_starwars()
SQL SECURITY INVOKER
BEGIN
    DECLARE finished BOOL DEFAULT FALSE;
    DECLARE picture TEXT;
    DECLARE end_tick INT;
    DECLARE started DATETIME(6);
    DECLARE movie CURSOR FOR
        SELECT screen, start_tick + duration_ticks
        FROM screen_frames ORDER BY frame_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET finished = TRUE;

    OPEN movie;
    SET started = SYSDATE(6);
    playback: LOOP
        FETCH movie INTO picture, end_tick;
        IF finished THEN LEAVE playback; END IF;
        SELECT picture AS screen;
        -- Absolute deadlines compensate for query and rendering overhead.
        DO SLEEP(GREATEST(0, end_tick / 15.000000 -
            TIMESTAMPDIFF(MICROSECOND, started, SYSDATE(6)) / 1000000.000000));
    END LOOP;
    CLOSE movie;
END//
DELIMITER ;

-- Single-result streaming for the CLI. NUL padding forces buffered writes
-- past the server and client buffers. Never use this view for data export.
CREATE OR REPLACE ALGORITHM=MERGE SQL SECURITY INVOKER VIEW starwars AS
SELECT frame_id,
       IF(SLEEP(GREATEST(0, start_tick / 15.000000 -
          TIMESTAMPDIFF(MICROSECOND, NOW(6), SYSDATE(6)) / 1000000.000000)),
          NULL, CONCAT(screen, CHAR(10), REPEAT(CHAR(0), 32768))) AS screen
FROM screen_frames ORDER BY frame_id;
