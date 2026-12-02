<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="test1.aspx.cs" Inherits="MRACS.test1" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="downloaded_scripts/fontawesome/css/all.css" rel="stylesheet" />
    <title>Spaceship Game</title>
    <style>
        body { margin: 0; overflow: hidden; }
        #gameCanvas { background: black; display: block; width: 100vw; height: 100vh; position: relative; }
        .spaceship { width: 50px; height: 50px; background: white; position: absolute; bottom: 10px; left: 50%; transform: translateX(-50%); }
        .bullet { width: 5px; height: 20px; background: red; position: absolute; }
        .bullet1 { width: 5px; height: 20px; background: #0AFFBB; position: absolute; }
        .enemy { width: 50px; height: 50px; background: green; position: absolute; }
        .boss { width: 100px; height: 100px; background: purple; position: absolute; }
        .explosion { width: 50px; height: 50px; background: url('explosion.png') no-repeat center center; background-size: cover; position: absolute; }
        #lives { position: absolute; top: 10px; left: 10px; color: white; font-size: 20px; }
    </style>
</head>
<body>
    <div id="gameCanvas">
        <div class="spaceship"></div>
        <div>Space bar to shoot and arrow left and right to move</div>
        <div id="lives">Lives: 3</div>
        
    </div>
    <script src="downloaded_scripts/jquery-3.7.1.min.js"></script>
   
    <script src="downloaded_scripts/fontawesome/js/all.js"></script>
</body>
<script>
    //$(document).ready(function () {
    //    const $gameCanvas = $('#gameCanvas');
    //    const $spaceship = $('.spaceship');
    //    const spaceshipSpeed = 10;
    //    const bulletSpeed = 5;
    //    const bullets = [];

    //    $(document).on('keydown', function (e) {
    //        const spaceshipLeft = parseInt($spaceship.css('left'));

    //        switch (e.which) {
    //            case 37: // left arrow key
    //                $spaceship.css('left', Math.max(0, spaceshipLeft - spaceshipSpeed) + 'px');
    //                break;
    //            case 39: // right arrow key
    //                $spaceship.css('left', Math.min($gameCanvas.width() - $spaceship.width(), spaceshipLeft + spaceshipSpeed) + 'px');
    //                break;
    //            case 32: // space bar
    //                fireBullet();
    //                break;
    //        }
    //    });

    //    function fireBullet() {
    //        const spaceshipLeft = parseInt($spaceship.css('left'));

    //        const $bullet = $('<div class="bullet"></div>');
    //        $bullet.css({
    //            left: spaceshipLeft + ($spaceship.width() / 2) - ($bullet.width() / 2) + 'px', // Center the bullet
    //            bottom: $spaceship.height() + 10 + 'px'
    //        });
    //        $gameCanvas.append($bullet);
    //        bullets.push($bullet);
    //    }

    //    function updateBullets() {
    //        for (let i = 0; i < bullets.length; i++) {
    //            const $bullet = bullets[i];
    //            $bullet.css('bottom', parseInt($bullet.css('bottom')) + bulletSpeed + 'px');
    //            if (parseInt($bullet.css('bottom')) > $gameCanvas.height()) {
    //                $bullet.remove();
    //                bullets.splice(i, 1);
    //                i--;
    //            }
    //        }
    //    }

    //    function gameLoop() {
    //        updateBullets();
    //        requestAnimationFrame(gameLoop);
    //    }

    //    gameLoop();
    //});
    $(document).ready(function () {
        const $gameCanvas = $('#gameCanvas');
        const $spaceship = $('.spaceship');
        const $livesDisplay = $('#lives');
        const spaceshipSpeed = 10;
        const bulletSpeed = 5;
        const enemySpeed = 2; // Vertical speed
        const horizontalSpeed = 0.5; // Horizontal speed
        const bullets = [];
        const enemyBullets = [];
        const enemies = [];
        let enemyCount = 5;
        let wave = 1;
        let kills = 0;
        let bossKillsRequired = 10;
        let bossHp = 10;
        let spaceshipLives = 3;
        let firing = false;
        let fireInterval;
        let bossBulletCount = 1;
        let bossAttackSpeed = 100;
        const keys = {};

        $(document).on('keydown', function (e) {
            keys[e.which] = true;

            if (e.which === 32 && !firing) { // space bar
                firing = true;
                fireBullet();
                fireInterval = setInterval(fireBullet, 200); // Fire every 200ms
            }
        });

        $(document).on('keyup', function (e) {
            keys[e.which] = false;

            if (e.which === 32) { // space bar
                firing = false;
                clearInterval(fireInterval);
            }
        });

        function fireBullet() {
            const spaceshipLeft = parseInt($spaceship.css('left'));

            const $bullet = $('<div class="bullet"></div>');
            $bullet.css({
                left: spaceshipLeft + ($spaceship.width() / 2) - 2.5 + 'px',
                bottom: $spaceship.height() + 10 + 'px'
            });
            $gameCanvas.append($bullet);
            bullets.push($bullet);
        }

        function createEnemy() {
            const $enemy = $('<div class="enemy"></div>');
            $enemy.css({
                left: Math.random() * ($gameCanvas.width() - 50) + 'px',
                top: 0
            });
            $gameCanvas.append($enemy);
            enemies.push({ element: $enemy, pattern: getRandomPattern(), step: 0 });
        }

        function createBoss() {
            const $boss = $('<div class="boss"></div>');
            const $bossHpBar = $('<div class="boss-hp-bar"></div>');
            $boss.css({
                left: Math.random() * ($gameCanvas.width() - 100) + 'px',
                top: 0
            });
            $bossHpBar.css({
                width: '100%',
                height: '10px',
                background: 'red',
                position: 'absolute',
                top: '-15px',
                left: '0'
            });
            $boss.append($bossHpBar);
            $gameCanvas.append($boss);
            enemies.push({ element: $boss, hpBar: $bossHpBar, pattern: 'boss', step: 0, hp: bossHp });
        }

        function getRandomPattern() {
            const patterns = ['zigzag', 'circle', 'diagonal', 'random'];
            return patterns[Math.floor(Math.random() * patterns.length)];
        }

        function updateBullets() {
            for (let i = 0; i < bullets.length; i++) {
                const $bullet = bullets[i];
                $bullet.css('bottom', parseInt($bullet.css('bottom')) + bulletSpeed + 'px');
                if (parseInt($bullet.css('bottom')) > $gameCanvas.height()) {
                    $bullet.remove();
                    bullets.splice(i, 1);
                    i--;
                }
            }
        }

        function updateEnemyBullets() {
            for (let i = 0; i < enemyBullets.length; i++) {
                const $bullet = enemyBullets[i];
                const angle = $bullet.data('angle');
                $bullet.css({
                    top: parseInt($bullet.css('top')) + Math.sin(angle) * bulletSpeed + 'px',
                    left: parseInt($bullet.css('left')) + Math.cos(angle) * bulletSpeed + 'px'
                });
                if (parseInt($bullet.css('top')) > $gameCanvas.height() ||
                    parseInt($bullet.css('top')) < 0 ||
                    parseInt($bullet.css('left')) > $gameCanvas.width() ||
                    parseInt($bullet.css('left')) < 0) {
                    $bullet.remove();
                    enemyBullets.splice(i, 1);
                    i--;
                }
            }
        }

        function updateEnemies() {
            for (let i = 0; i < enemies.length; i++) {
                const enemy = enemies[i];
                const $enemy = enemy.element;
                const pattern = enemy.pattern;
                let step = enemy.step;

                switch (pattern) {
                    case 'zigzag':
                        $enemy.css('top', parseInt($enemy.css('top')) + enemySpeed + 'px');
                        $enemy.css('left', parseInt($enemy.css('left')) + Math.sin(step / 20) * 10 * horizontalSpeed + 'px');
                        break;
                    case 'circle':
                        $enemy.css('top', parseInt($enemy.css('top')) + enemySpeed + 'px');
                        $enemy.css('left', parseInt($enemy.css('left')) + Math.cos(step / 20) * 10 * horizontalSpeed + 'px');
                        break;
                    case 'diagonal':
                        $enemy.css('top', parseInt($enemy.css('top')) + enemySpeed + 'px');
                        $enemy.css('left', parseInt($enemy.css('left')) + horizontalSpeed + 'px');
                        break;
                    case 'random':
                        if (step % 50 === 0) {
                            $enemy.data('direction', Math.random() * 2 * Math.PI);
                        }
                        const direction = $enemy.data('direction');
                        $enemy.css('top', parseInt($enemy.css('top')) + Math.sin(direction) * enemySpeed + 'px');
                        $enemy.css('left', parseInt($enemy.css('left')) + Math.cos(direction) * horizontalSpeed + 'px');
                        break;
                    case 'boss':
                        if (step % 50 === 0) {
                            $enemy.data('direction', Math.random() * 2 * Math.PI);
                        }
                        const bossDirection = $enemy.data('direction');
                        let newTop = parseInt($enemy.css('top')) + Math.sin(bossDirection) * enemySpeed;
                        let newLeft = parseInt($enemy.css('left')) + Math.cos(bossDirection) * horizontalSpeed;

                        if (newTop < 0 || newTop > $gameCanvas.height() - $enemy.height()) {
                            $enemy.data('direction', Math.PI - bossDirection);
                        }
                        if (newLeft < 0 || newLeft > $gameCanvas.width() - $enemy.width()) {
                            $enemy.data('direction', -bossDirection);
                        }

                        $enemy.css('top', Math.max(0, Math.min($gameCanvas.height() - $enemy.height(), newTop)));
                        $enemy.css('left', Math.max(0, Math.min($gameCanvas.width() - $enemy.width(), newLeft)));

                        if (step % bossAttackSpeed === 0) {
                            for (let k = 0; k < bossBulletCount; k++) {
                                fireEnemyBullet($enemy);
                            }
                        }
                        if (step % 500 === 0) {
                            fireSpecialMove($enemy);
                        }
                        break;
                }

                enemy.step++;

                if (parseInt($enemy.css('top')) > $gameCanvas.height() ||
                    parseInt($enemy.css('left')) > $gameCanvas.width() ||
                    parseInt($enemy.css('left')) < 0) {
                    $enemy.remove();
                    enemies.splice(i, 1);
                    i--;
                }
            }
        }

        function fireEnemyBullet($enemy) {
            const enemyLeft = parseInt($enemy.css('left'));
            const enemyTop = parseInt($enemy.css('top'));
            const spaceshipLeft = parseInt($spaceship.css('left'));
            const spaceshipTop = parseInt($spaceship.css('top'));

            const angle = Math.atan2(spaceshipTop - enemyTop, spaceshipLeft - enemyLeft);

            const $bullet = $('<div class="bullet1"></div>');
            $bullet.css({
                left: enemyLeft + ($enemy.width() / 2) - 2.5 + 'px',
                top: enemyTop + $enemy.height() + 'px'
            });
            $bullet.data('angle', angle);
            $gameCanvas.append($bullet);
            enemyBullets.push($bullet);
        }

        function fireSpecialMove($enemy) {
            const enemyLeft = parseInt($enemy.css('left'));
            const enemyTop = parseInt($enemy.css('top'));

            for (let i = 0; i < 360; i += 30) {
                const angle = i * (Math.PI / 180);
                const $bullet = $('<div class="bullet1"></div>');
                $bullet.css({
                    left: enemyLeft + ($enemy.width() / 2) - 2.5 + 'px',
                    top: enemyTop + $enemy.height() + 'px'
                });
                $bullet.data('angle', angle);
                $gameCanvas.append($bullet);
                enemyBullets.push($bullet);
            }
        }

        function checkCollisions() {
            for (let i = 0; i < bullets.length; i++) {
                const $bullet = bullets[i];
                const bulletPos = $bullet.position();

                for (let j = 0; j < enemies.length; j++) {
                    const enemy = enemies[j];
                    const $enemy = enemy.element;
                    const enemyPos = $enemy.position();

                    if (bulletPos.left < enemyPos.left + $enemy.width() &&
                        bulletPos.left + $bullet.width() > enemyPos.left &&
                        bulletPos.top < enemyPos.top + $enemy.height() &&
                        bulletPos.top + $bullet.height() > enemyPos.top) {

                        createExplosion(enemyPos.left, enemyPos.top);
                        $bullet.remove();
                        bullets.splice(i, 1);
                        i--;

                        if (enemy.pattern === 'boss') {
                            enemy.hp--;
                            enemy.hpBar.css('width', (enemy.hp / bossHp) * 100 + '%');
                            if (enemy.hp <= 0) {
                                $enemy.remove();
                                enemies.splice(j, 1);
                                j--;
                                kills++;
                                if (kills >= bossKillsRequired) {
                                    wave++;
                                    bossKillsRequired += 5;
                                    bossHp += 10;
                                    bossBulletCount++;
                                    bossAttackSpeed = Math.max(50, bossAttackSpeed - 10);
                                    kills = 0;
                                    spawnEnemies();
                                }
                            }
                        } else {
                            $enemy.remove();
                            enemies.splice(j, 1);
                            j--;
                            kills++;
                        }
                        break;
                    }
                }
            }

            for (let i = 0; i < enemyBullets.length; i++) {
                const $bullet = enemyBullets[i];
                const bulletPos = $bullet.position();
                const spaceshipPos = $spaceship.position();

                if (bulletPos.left < spaceshipPos.left + $spaceship.width() &&
                    bulletPos.left + $bullet.width() > spaceshipPos.left &&
                    bulletPos.top < spaceshipPos.top + $spaceship.height() &&
                    bulletPos.top + $bullet.height() > spaceshipPos.top) {

                    createExplosion(spaceshipPos.left, spaceshipPos.top);
                    $bullet.remove();
                    enemyBullets.splice(i, 1);
                    i--;

                    spaceshipLives--;
                    $livesDisplay.text(`Lives: ${spaceshipLives}`);
                    if (spaceshipLives <= 0) {
                        alert('Game Over!');
                        location.reload();
                    }
                }
            }
        }

        function createExplosion(left, top) {
            const $explosion = $('<div class="explosion"></div>');
            $explosion.css({ left: left + 'px', top: top + 'px' });
            $gameCanvas.append($explosion);
            setTimeout(() => $explosion.remove(), 500); // Remove explosion after 500ms
        }

        function updateSpaceship() {
            const spaceshipLeft = parseInt($spaceship.css('left'));

            if (keys[37]) { // left arrow key
                $spaceship.css('left', Math.max(0, spaceshipLeft - spaceshipSpeed) + 'px');
            }
            if (keys[39]) { // right arrow key
                $spaceship.css('left', Math.min($gameCanvas.width() - $spaceship.width(), spaceshipLeft + spaceshipSpeed) + 'px');
            }
        }

        function gameLoop() {
            updateSpaceship();
            updateBullets();
            updateEnemyBullets();
            updateEnemies();
            checkCollisions();
            requestAnimationFrame(gameLoop);
        }

        function spawnEnemies() {
            for (let i = 0; i < enemyCount; i++) {
                createEnemy();
            }
            if (kills >= bossKillsRequired) {
                createBoss();
            } else {
                setTimeout(spawnEnemies, 3000); // Increase enemy count every 3 seconds
            }
        }

        gameLoop();
        spawnEnemies();
    });
</script>
</html>