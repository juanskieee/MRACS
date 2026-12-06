<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Multiplayer Snake Game</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <style>
        body {
    text-align: center;
    font-family: Arial, sans-serif;
}

canvas {
    border: 1px solid black;
}

label {
    display: block;
    margin-top: 10px;
}
    </style>
    <h1>Multiplayer Snake Game</h1>
    <canvas id="gameCanvas" width="600" height="400"></canvas>
    <div>
        <label style="color: green">Player 1 Score: <span id="score1">0</span></label>
        <label style="color: blue">Player 2 Score: <span id="score2">0</span></label>
    </div>
    <script src="Scripts/Vendors/jquery/jquery-3.7.1.min.js"></script>
    <script >

        //$(document).ready(function () {
        //    const canvas = $('#gameCanvas')[0];
        //    const ctx = canvas.getContext('2d');
        //    const gridSize = 20;
        //    let snake1 = [{ x: 40, y: 40 }];
        //    let snake2 = [{ x: 560, y: 360 }];
        //    let direction1 = 'right';
        //    let direction2 = 'left';
        //    let food = { x: 300, y: 200 };
        //    let score1 = 0;
        //    let score2 = 0;
        //    let gameOver1 = false;
        //    let gameOver2 = false;

        //    function draw() {
        //        ctx.clearRect(0, 0, canvas.width, canvas.height);

        //        if (gameOver1) {
        //            ctx.fillStyle = 'black';
        //            ctx.font = '24px serif';
        //            ctx.fillText('Player 1 Game Over', 10, 30);
        //        } else {
        //            // Draw snake1
        //            ctx.fillStyle = 'green';
        //            snake1.forEach(segment => ctx.fillRect(segment.x, segment.y, gridSize, gridSize));
        //            moveSnake(snake1, direction1);
        //        }

        //        if (gameOver2) {
        //            ctx.fillStyle = 'black';
        //            ctx.font = '24px serif';
        //            ctx.fillText('Player 2 Game Over', 10, 60);
        //        } else {
        //            // Draw snake2
        //            ctx.fillStyle = 'blue';
        //            snake2.forEach(segment => ctx.fillRect(segment.x, segment.y, gridSize, gridSize));
        //            moveSnake(snake2, direction2);
        //        }

        //        // Draw food
        //        ctx.fillStyle = 'red';
        //        ctx.fillRect(food.x, food.y, gridSize, gridSize);

        //        // Check for collisions
        //        checkCollisions();

        //        // Check for food
        //        checkFood();

        //        // Update scores
        //        $('#score1').text(score1);
        //        $('#score2').text(score2);
        //    }

        //    function moveSnake(snake, direction) {
        //        const head = { ...snake[0] };
        //        switch (direction) {
        //            case 'up': head.y -= gridSize; break;
        //            case 'down': head.y += gridSize; break;
        //            case 'left': head.x -= gridSize; break;
        //            case 'right': head.x += gridSize; break;
        //        }
        //        snake.unshift(head);
        //        snake.pop();
        //    }

        //    function checkCollisions() {
        //        // Check for self-collision and wall collision
        //        checkSelfCollision(snake1, 'Player 1');
        //        checkSelfCollision(snake2, 'Player 2');
        //        checkWallCollision(snake1, 'Player 1');
        //        checkWallCollision(snake2, 'Player 2');
        //    }

        //    function checkSelfCollision(snake, player) {
        //        const head = snake[0];
        //        for (let i = 1; i < snake.length; i++) {
        //            if (head.x === snake[i].x && head.y === snake[i].y) {
        //                if (player === 'Player 1') {
        //                    gameOver1 = true;
        //                } else {
        //                    gameOver2 = true;
        //                }
        //            }
        //        }
        //    }

        //    function checkWallCollision(snake, player) {
        //        const head = snake[0];
        //        if (head.x < 0 || head.x >= canvas.width || head.y < 0 || head.y >= canvas.height) {
        //            if (player === 'Player 1') {
        //                gameOver1 = true;
        //            } else {
        //                gameOver2 = true;
        //            }
        //        }
        //    }

        //    function checkFood() {
        //        if (snake1[0].x === food.x && snake1[0].y === food.y) {
        //            score1++;
        //            snake1.push({}); // Grow snake
        //            spawnFood();
        //        }
        //        if (snake2[0].x === food.x && snake2[0].y === food.y) {
        //            score2++;
        //            snake2.push({}); // Grow snake
        //            spawnFood();
        //        }
        //    }

        //    function spawnFood() {
        //        food.x = Math.floor(Math.random() * (canvas.width / gridSize)) * gridSize;
        //        food.y = Math.floor(Math.random() * (canvas.height / gridSize)) * gridSize;
        //    }

        //    $(document).keydown(function (e) {
        //        if (!gameOver1) {
        //            switch (e.which) {
        //                case 87: if (direction1 !== 'down') direction1 = 'up'; break; // W
        //                case 83: if (direction1 !== 'up') direction1 = 'down'; break; // S
        //                case 65: if (direction1 !== 'right') direction1 = 'left'; break; // A
        //                case 68: if (direction1 !== 'left') direction1 = 'right'; break; // D
        //            }
        //        }
        //        if (!gameOver2) {
        //            switch (e.which) {
        //                case 37: if (direction2 !== 'right') direction2 = 'left'; break; // Left arrow
        //                case 38: if (direction2 !== 'down') direction2 = 'up'; break; // Up arrow
        //                case 39: if (direction2 !== 'left') direction2 = 'right'; break; // Right arrow
        //                case 40: if (direction2 !== 'up') direction2 = 'down'; break; // Down arrow
        //            }
        //        }
        //    });

        //    setInterval(draw, 100);
        //});
        $(document).ready(function () {
            const canvas = $('#gameCanvas')[0];
            const ctx = canvas.getContext('2d');
            const gridSize = 20;
            let snake1 = [{ x: 40, y: 40 }];
            let snake2 = [{ x: 560, y: 360 }];
            let direction1 = 'right';
            let direction2 = 'left';
            let food = { x: 300, y: 200 };
            let score1 = 0;
            let score2 = 0;
            let gameOver1 = false;
            let gameOver2 = false;

            function draw() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);

                if (gameOver1) {
                    ctx.fillStyle = 'black';
                    ctx.font = '24px serif';
                    ctx.fillText('Player 1 Game Over', 10, 30);
                } else {
                    // Draw snake1
                    drawSnake(snake1, 'green');
                    moveSnake(snake1, direction1);
                }

                if (gameOver2) {
                    ctx.fillStyle = 'black';
                    ctx.font = '24px serif';
                    ctx.fillText('Player 2 Game Over', 10, 60);
                } else {
                    // Draw snake2
                    drawSnake(snake2, 'blue');
                    moveSnake(snake2, direction2);
                }

                // Draw food
                ctx.fillStyle = 'red';
                ctx.fillRect(food.x, food.y, gridSize, gridSize);

                // Check for collisions
                checkCollisions();

                // Check for food
                checkFood();

                // Update scores
                $('#score1').text(score1);
                $('#score2').text(score2);
            }

            function drawSnake(snake, color) {
                ctx.fillStyle = color;
                // Draw head
                drawHead(snake[0], color);
                // Draw body
                for (let i = 1; i < snake.length - 1; i++) {
                    ctx.fillRect(snake[i].x, snake[i].y, gridSize, gridSize);
                }
                // Draw tail
                if (snake.length > 1) {
                    const tail = snake[snake.length - 1];
                    const beforeTail = snake[snake.length - 2];
                    const tailDirection = getTailDirection(beforeTail, tail);
                    drawTail(tail, tailDirection, color);
                }
            }

            function drawHead(head, color) {
                ctx.fillStyle = color;
                ctx.beginPath();
                ctx.moveTo(head.x, head.y);
                switch (direction1) {
                    case 'up':
                        ctx.arc(head.x + gridSize / 2, head.y + gridSize / 2, gridSize / 2, Math.PI, 0);
                        ctx.lineTo(head.x + gridSize, head.y + gridSize);
                        ctx.lineTo(head.x, head.y + gridSize);
                        break;
                    case 'down':
                        ctx.arc(head.x + gridSize / 2, head.y + gridSize / 2, gridSize / 2, 0, Math.PI);
                        ctx.lineTo(head.x, head.y);
                        ctx.lineTo(head.x + gridSize, head.y);
                        break;
                    case 'left':
                        ctx.arc(head.x + gridSize / 2, head.y + gridSize / 2, gridSize / 2, Math.PI / 2, -Math.PI / 2);
                        ctx.lineTo(head.x + gridSize, head.y);
                        ctx.lineTo(head.x + gridSize, head.y + gridSize);
                        break;
                    case 'right':
                        ctx.arc(head.x + gridSize / 2, head.y + gridSize / 2, gridSize / 2, -Math.PI / 2, Math.PI / 2);
                        ctx.lineTo(head.x, head.y + gridSize);
                        ctx.lineTo(head.x, head.y);
                        break;
                }
                ctx.fill();
            }

            function getTailDirection(beforeTail, tail) {
                if (beforeTail.x < tail.x) return 'right';
                if (beforeTail.x > tail.x) return 'left';
                if (beforeTail.y < tail.y) return 'down';
                if (beforeTail.y > tail.y) return 'up';
            }

            function drawTail(tail, direction, color) {
                ctx.fillStyle = color;
                ctx.beginPath();
                switch (direction) {
                    case 'left':
                        ctx.moveTo(tail.x + gridSize, tail.y);
                        ctx.lineTo(tail.x, tail.y + gridSize / 2);
                        ctx.lineTo(tail.x + gridSize, tail.y + gridSize);
                        break;
                    case 'right':
                        ctx.moveTo(tail.x, tail.y);
                        ctx.lineTo(tail.x + gridSize, tail.y + gridSize / 2);
                        ctx.lineTo(tail.x, tail.y + gridSize);
                        break;
                    case 'up':
                        ctx.moveTo(tail.x, tail.y + gridSize);
                        ctx.lineTo(tail.x + gridSize / 2, tail.y);
                        ctx.lineTo(tail.x + gridSize, tail.y + gridSize);
                        break;
                    case 'down':
                        ctx.moveTo(tail.x, tail.y);
                        ctx.lineTo(tail.x + gridSize / 2, tail.y + gridSize);
                        ctx.lineTo(tail.x + gridSize, tail.y);
                        break;
                }
                ctx.fill();
            }

            function moveSnake(snake, direction) {
                const head = { ...snake[0] };
                switch (direction) {
                    case 'up': head.y -= gridSize; break;
                    case 'down': head.y += gridSize; break;
                    case 'left': head.x -= gridSize; break;
                    case 'right': head.x += gridSize; break;
                }
                snake.unshift(head);
                snake.pop();
            }

            function checkCollisions() {
                // Check for self-collision and wall collision
                checkSelfCollision(snake1, 'Player 1');
                checkSelfCollision(snake2, 'Player 2');
                checkWallCollision(snake1, 'Player 1');
                checkWallCollision(snake2, 'Player 2');
            }

            function checkSelfCollision(snake, player) {
                const head = snake[0];
                for (let i = 1; i < snake.length; i++) {
                    if (head.x === snake[i].x && head.y === snake[i].y) {
                        if (player === 'Player 1') {
                            gameOver1 = true;
                        } else {
                            gameOver2 = true;
                        }
                    }
                }
            }

            function checkWallCollision(snake, player) {
                const head = snake[0];
                if (head.x < 0 || head.x >= canvas.width || head.y < 0 || head.y >= canvas.height) {
                    if (player === 'Player 1') {
                        gameOver1 = true;
                    } else {
                        gameOver2 = true;
                    }
                }
            }

            function checkFood() {
                if (snake1[0].x === food.x && snake1[0].y === food.y) {
                    score1++;
                    snake1.push({}); // Grow snake
                    spawnFood();
                }
                if (snake2[0].x === food.x && snake2[0].y === food.y) {
                    score2++;
                    snake2.push({}); // Grow snake
                    spawnFood();
                }
            }

            function spawnFood() {
                food.x = Math.floor(Math.random() * (canvas.width / gridSize)) * gridSize;
                food.y = Math.floor(Math.random() * (canvas.height / gridSize)) * gridSize;
            }

            $(document).keydown(function (e) {
                if (!gameOver1) {
                    switch (e.which) {
                        case 87: if (direction1 !== 'down') direction1 = 'up'; break; // W
                        case 83: if (direction1 !== 'up') direction1 = 'down'; break; // S
                        case 65: if (direction1 !== 'right') direction1 = 'left'; break; // A
                        case 68: if (direction1 !== 'left') direction1 = 'right'; break; // D
                    }
                }
                if (!gameOver2) {
                    switch (e.which) {
                        case 37: if (direction2 !== 'right') direction2 = 'left'; break; // Left arrow
                        case 38: if (direction2 !== 'down') direction2 = 'up'; break; // Up arrow
                        case 39: if (direction2 !== 'left') direction2 = 'right'; break; // Right arrow
                        case 40: if (direction2 !== 'up') direction2 = 'down'; break; // Down arrow
                    }
                }
            });

            setInterval(draw, 100);
        });
    </script>
</body>
</html>