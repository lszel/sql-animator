USE animator;

DELIMITER //
CREATE OR REPLACE PROCEDURE plasma_for(IN seconds_to_run INT)
SQL SECURITY INVOKER
BEGIN
    DECLARE pixels VARBINARY(2432);
    DECLARE phase, cx, cy, wave_y DOUBLE;
    DECLARE picture MEDIUMTEXT CHARACTER SET utf8mb4;
    DECLARE esc CHAR(1) DEFAULT CHAR(27);
    DECLARE upper_half CHAR(1) CHARACTER SET utf8mb4 DEFAULT CONVERT(0xE29680 USING utf8mb4);
    DECLARE x, y, pos, level, fg, bg, old_fg, old_bg INT;
    DECLARE tick INT DEFAULT 0;
    DECLARE started, frame_start DATETIME(6);

    IF seconds_to_run IS NULL OR seconds_to_run < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Duration must be positive';
    END IF;
    SET started = SYSDATE(6);
    animate: WHILE TIMESTAMPDIFF(SECOND,started,SYSDATE(6)) < seconds_to_run DO
        SET frame_start = SYSDATE(6);
        -- Interference between two travelling waves and a moving ripple.
        -- One full cycle takes 12 seconds, independent of rendering speed.
        SET phase = 2*PI()*TIMESTAMPDIFF(MICROSECOND,started,frame_start)/12000000;
        SET cx = 38 + 25*COS(phase), cy = 16 + 12*SIN(2*phase);
        SET pixels = '', y = 0;
        WHILE y < 32 DO
            SET wave_y = SIN(y*0.25 + 2*phase), x = 0;
            WHILE x < 76 DO
                SET level = MOD(ROUND(96 + phase*24/PI() + 5*(
                    SIN(x*0.16 + wave_y - 3*phase) +
                    COS(x*0.09 + y*0.19 + 2*phase) +
                    SIN(0.27*SQRT(POW(x-cx,2)+POW(y-cy,2)) - 4*phase)
                )),24);
                SET pixels = CONCAT(pixels,CHAR(ELT(1+level,
                    17,18,19,20,27,33,39,45,51,87,123,159,
                    195,189,183,177,171,165,201,200,163,126,90,54)));
                SET x = x+1;
            END WHILE;
            SET y = y+1;
        END WHILE;

        -- Clear once, then repaint in place. Emit only changed ANSI colors.
        SET picture = CONCAT(IF(tick=0,CONCAT(esc,'[2J'),''),esc,'[H');
        SET old_fg = -1, old_bg = -1, y = 0;
        WHILE y < 32 DO
            SET pos = y*76+1;
            WHILE pos <= (y+1)*76 DO
                SET fg = ORD(SUBSTR(pixels,pos,1));
                SET bg = ORD(SUBSTR(pixels,pos+76,1));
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
            LEAVE animate;
        END IF;
    END WHILE;
END//

CREATE OR REPLACE PROCEDURE plasma()
SQL SECURITY INVOKER
BEGIN
    CALL plasma_for(30);
END//
DELIMITER ;
