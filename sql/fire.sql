USE animator;

DELIMITER //
CREATE OR REPLACE PROCEDURE fire_for(IN seconds_to_run INT)
SQL SECURITY INVOKER
BEGIN
    -- 76 x 32 heat cells, two pixels per terminal character.
    DECLARE heat VARBINARY(2432) DEFAULT REPEAT(0x00,2432);
    DECLARE next_heat VARBINARY(2432);
    DECLARE below_row VARBINARY(80);
    DECLARE picture MEDIUMTEXT CHARACTER SET utf8mb4;
    DECLARE esc CHAR(1) DEFAULT CHAR(27);
    DECLARE upper_half CHAR(1) CHARACTER SET utf8mb4 DEFAULT CONVERT(0xE29680 USING utf8mb4);
    DECLARE x, y, pos, wind, level, fg, bg, old_fg, old_bg INT;
    DECLARE tick INT DEFAULT 0;
    DECLARE started, frame_start DATETIME(6);

    IF seconds_to_run IS NULL OR seconds_to_run < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Duration must be positive';
    END IF;
    SET started = SYSDATE(6);
    burn: WHILE TIMESTAMPDIFF(SECOND,started,SYSDATE(6)) < seconds_to_run DO
        SET frame_start = SYSDATE(6);
        SET next_heat = '';
        SET y = 0;
        WHILE y < 32 DO
            -- Wrap the sides so a gust can carry heat across either edge.
            SET below_row = SUBSTR(heat,(y+1)*76+1,76);
            SET below_row = CONCAT(RIGHT(below_row,2),below_row,LEFT(below_row,2));
            SET wind = ROUND(SIN(tick/11 + y/8)*0.8);
            SET x = 1;
            WHILE x <= 76 DO
                IF y = 31 THEN
                    -- Moving fuel pockets break up the flame front.
                    SET level = LEAST(255, ROUND(173 + 72*SIN(x/3 + tick/7)
                              + 48*SIN(x/1.7 - tick/5) + 35*RAND()));
                ELSE
                    SET pos = x + 2 + wind + ROUND(RAND()*1.4 - 0.7);
                    SET level = GREATEST(0, FLOOR((
                        ORD(SUBSTR(below_row,pos-1,1)) +
                        4*ORD(SUBSTR(below_row,pos,1)) +
                        ORD(SUBSTR(below_row,pos+1,1)))/6 - RAND()*19));
                END IF;
                SET next_heat = CONCAT(next_heat,CHAR(level));
                SET x = x+1;
            END WHILE;
            SET y = y+1;
        END WHILE;
        SET heat = next_heat;

        -- Clear once, then repaint in place. Emit only changed ANSI colors.
        SET picture = CONCAT(IF(tick=0,CONCAT(esc,'[2J'),''),esc,'[H');
        SET old_fg = -1, old_bg = -1, y = 0;
        WHILE y < 32 DO
            SET pos = y*76+1;
            WHILE pos <= (y+1)*76 DO
                SET fg = ELT(1+(ORD(SUBSTR(heat,pos,1)) DIV 16),
                    16,52,88,124,160,196,202,208,214,220,226,227,228,229,230,231);
                SET bg = ELT(1+(ORD(SUBSTR(heat,pos+76,1)) DIV 16),
                    16,52,88,124,160,196,202,208,214,220,226,227,228,229,230,231);
                SET picture = CONCAT(picture,
                    IF(fg=old_fg,'',CONCAT(esc,'[38;5;',fg,'m')),
                    IF(bg=old_bg,'',CONCAT(esc,'[48;5;',bg,'m')),upper_half);
                SET old_fg = fg, old_bg = bg, pos = pos+1;
            END WHILE;
            SET y = y+2;
            IF y < 32 THEN SET picture = CONCAT(picture,CHAR(10)); END IF;
        END WHILE;
        SELECT CONCAT(picture,esc,'[0m') AS screen;
        SET tick = tick+1;
        IF SLEEP(GREATEST(0, 0.066667 -
            TIMESTAMPDIFF(MICROSECOND,frame_start,SYSDATE(6))/1000000.000000)) THEN
            LEAVE burn;
        END IF;
    END WHILE;
END//

CREATE OR REPLACE PROCEDURE fire()
SQL SECURITY INVOKER
BEGIN
    CALL fire_for(30);
END//
DELIMITER ;
