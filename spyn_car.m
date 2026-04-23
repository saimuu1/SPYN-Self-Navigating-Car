% SPYN - Self Navigating Car
% -------------------------------------------------------------------------
% MATLAB control script for a LEGO EV3 robot ("SPYN") that autonomously
% navigates its environment using color, touch and ultrasonic sensors,
% with an optional manual keyboard-controlled mode.
%
% Hardware setup
%   Port 1  (COLOR_PORT)   -> Color sensor
%   Port 2  (TOUCH_PORT_2) -> Touch sensor (secondary bumper)
%   Port 3  (TOUCH_PORT)   -> Touch sensor (primary bumper)
%   Port 4  (ULTRA_PORT)   -> Ultrasonic distance sensor
%   Motor A                -> Left drive motor
%   Motor D                -> Right drive motor
%   Motor C                -> Auxiliary / arm motor (manual mode only)
%
% Color code behavior
%   RED          -> Brake briefly, then nudge forward
%   BLUE / GREEN -> Switch to manual (keyboard) mode
%   YELLOW       -> Continue in autonomous mode
%
% Manual mode keybindings (activated on BLUE/GREEN)
%   up / down arrows -> Drive forward / backward
%   left / right     -> Steer left / right
%   w / s            -> Raise / lower auxiliary motor
%   q                -> Return to autonomous mode
%
% Requires the EV3 brick object `brick` to already be connected in the
% workspace (e.g. via `brick = ConnectBrick('SPYN')`).
% -------------------------------------------------------------------------

% --- Port configuration ---
COLOR_PORT    = 1;
TOUCH_PORT    = 3;
TOUCH_PORT_2  = 2;
ULTRA_PORT    = 4;

% --- Speed tuning ---
FORWARD_SPEED = 35;
TURN_SPEED    = 40;

% --- Color sensor codes ---
RED    = 5;
BLUE   = 2;
GREEN  = 3;
YELLOW = 4;

% Put the color sensor into color-code mode (mode 2)
brick.SetColorMode(COLOR_PORT, 2);

autonomous = true;

while true
    if autonomous
        % --- Read all sensors ---
        dist   = brick.UltrasonicDist(ULTRA_PORT);
        touch  = brick.TouchPressed(TOUCH_PORT);
        touch2 = brick.TouchPressed(TOUCH_PORT_2);
        col    = brick.ColorCode(COLOR_PORT);

        % --- Bumper hit on either touch sensor: back up and turn right ---
        if touch == 1 || touch2 == 1
            fprintf("Touch -> TURN RIGHT\n");
            backUpAndTurnRight(brick, FORWARD_SPEED, TURN_SPEED);
            continue;
        end

        % --- Big gap detected ahead: curve left to follow wall ---
        if dist > 55
            fprintf("Gap -> TURN LEFT\n");
            curveThenTurnLeft(brick, TURN_SPEED);
            continue;
        end

        % --- React to color sensor ---
        if col == RED
            fprintf("RED -> STOP\n");
            brick.StopAllMotors('Brake');
            pause(0.5);
            brick.MoveMotor('A', 49);
            brick.MoveMotor('D', 35);
            pause(1);
            continue;
        end

        if col == BLUE || col == GREEN
            fprintf("BLUE/GREEN -> MANUAL MODE\n");
            autonomous = false;
            brick.StopAllMotors('Brake');
            pause(0.1);
            continue;
        end

        if col == YELLOW
            fprintf("YELLOW -> continue autonomous\n");
            brick.StopAllMotors;
        end

        pause(0.05);
    end

    % --- Manual (keyboard) control mode ---
    if ~autonomous
        global key
        InitKeyboard();
        fprintf("Keyboard mode active... q to exit\n");

        while ~autonomous
            switch key
                case 'uparrow'
                    disp('Up Arrow Pressed!');
                    brick.MoveMotor('A', 27);
                    brick.MoveMotor('D', 38);
                    pause(0.2);
                    brick.StopAllMotors('Coast');

                case 'downarrow'
                    disp('Down Arrow Pressed!');
                    brick.MoveMotor('A', -27);
                    brick.MoveMotor('D', -38);
                    pause(0.2);
                    brick.StopAllMotors('Coast');

                case 'leftarrow'
                    disp('Left Arrow Pressed!');
                    brick.MoveMotorAngleRel('D', 25, -10, 'Coast');

                case 'rightarrow'
                    disp('Right Arrow Pressed!');
                    brick.MoveMotorAngleRel('D', 25, 10, 'Coast');

                case 'q'
                    % Hand control back to the autonomous loop
                    brick.StopAllMotors('Brake');
                    brick.MoveMotor('A', 27);
                    brick.MoveMotor('D', 38);
                    pause(1);
                    brick.StopAllMotors('Coast');
                    autonomous = true;
                    break;

                case 's'
                    disp('S Pressed!');
                    brick.MoveMotor('C', 18);
                    pause(0.1);
                    brick.StopAllMotors('Brake');

                case 'w'
                    disp('W Pressed!');
                    brick.MoveMotor('C', -18);
                    pause(0.1);
                    brick.StopAllMotors('Brake');
            end
            pause(0.05);
        end
    end
end

% =========================================================================
% Helper functions
% =========================================================================

function backUpAndTurnRight(brick, forwardSpeed, turnSpeed)
    % Reverse briefly, pivot right, then resume forward motion.
    brick.StopAllMotors('Brake');
    pause(1);

    brick.MoveMotor('D', -forwardSpeed);
    brick.MoveMotor('A', -forwardSpeed);
    pause(1);

    brick.MoveMotor('D',  turnSpeed);
    brick.MoveMotor('A', -turnSpeed);
    pause(0.7);

    brick.StopAllMotors('Brake');
    pause(1);

    brick.MoveMotor('A', 30);
    brick.MoveMotor('D', 25);
    pause(2);
end

function curveThenTurnLeft(brick, turnSpeed)
    % Roll forward into the gap, pivot left, then continue forward.
    brick.MoveMotor('A', 40);
    brick.MoveMotor('D', 35);
    pause(1);

    brick.StopAllMotors('Brake');
    pause(1);

    brick.MoveMotor('D', -turnSpeed);
    brick.MoveMotor('A',  turnSpeed);
    pause(0.7);

    brick.StopAllMotors('Brake');
    pause(1);

    brick.MoveMotor('A', 40);
    brick.MoveMotor('D', 35);
    pause(2);
end
