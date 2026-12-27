USE animator;
CREATE TABLE IF NOT EXISTS ascii_clips (
 clip VARCHAR(40) NOT NULL,
 seq INT UNSIGNED NOT NULL,
 delay_ms INT UNSIGNED NOT NULL,
 art TEXT CHARACTER SET ascii NOT NULL,
 PRIMARY KEY(clip,seq)
);
DELIMITER //
CREATE OR REPLACE PROCEDURE play_clip(IN title VARCHAR(40))
SQL SECURITY INVOKER
BEGIN
 DECLARE done BOOL DEFAULT FALSE;
 DECLARE frame_data TEXT;
 DECLARE ms, elapsed_ms INT DEFAULT 0;
 DECLARE started DATETIME(6);
 DECLARE frames_cursor CURSOR FOR
   SELECT art, delay_ms FROM ascii_clips WHERE clip=title ORDER BY seq;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
 OPEN frames_cursor;
 SET started=SYSDATE(6);
 playback: LOOP
   FETCH frames_cursor INTO frame_data,ms;
   IF done THEN LEAVE playback; END IF;
   SELECT CONCAT(CHAR(27),'[H',CHAR(27),'[2J',frame_data,CHAR(27),'[0m') AS screen;
   SET elapsed_ms=elapsed_ms+ms;
   IF SLEEP(GREATEST(0,(elapsed_ms*1000-TIMESTAMPDIFF(MICROSECOND,started,SYSDATE(6)))/1000000.000000)) THEN
     LEAVE playback;
   END IF;
 END LOOP;
 CLOSE frames_cursor;
END//
CREATE OR REPLACE PROCEDURE play_shining() SQL SECURITY INVOKER
BEGIN CALL play_clip('shining'); END//
DELIMITER ;
