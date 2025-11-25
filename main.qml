import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12

import SnakeGame 1.0  // Добавляем импорт нашего модуля

ApplicationWindow {
    width: 600
    height: 700
    visible: true
    title: "Snake Game"

    // Фокус при запуске приложения
    onActiveChanged: {
        if (active) {
            gameBoard.forceActiveFocus()
        }
    }

    GameEngine {
        id: gameEngine
        gridSize: 30

        onSnakeChanged: {
            console.log("Snake changed signal received in QML")
            snakeRepeater.model = gameEngine.getSnakeBody() // Обновляем модель
        }
        onFoodChanged: {
                console.log("Food changed! New position:", JSON.stringify({
                    x: gameEngine.getFoodPosition().x,
                    y: gameEngine.getFoodPosition().y
                }))
                // Обновляем позицию еды на экране
                foodItem.x = gameEngine.getFoodPosition().x * (gameBoard.width / gameEngine.gridSize)
                foodItem.y = gameEngine.getFoodPosition().y * (gameBoard.height / gameEngine.gridSize)
            }
//        onGameOverChanged: console.log("GameOver changed:", gameOver)
//        onScoreChanged: console.log("Score changed:", score)
        Component.onCompleted: {
            console.log("Snake body data:", JSON.stringify(gameEngine.getSnakeBody()))
        }
    }

    Column {
        anchors.fill: parent
        spacing: 10

        // Header with score
        Rectangle {
            width: parent.width
            height: 80
            color: "#2c3e50"

            Row {
                anchors.centerIn: parent
                spacing: 30

                Text {
                    text: "Score: " + gameEngine.score
                    font.pixelSize: 24
                    color: "white"
                    font.bold: true
                }

                Button {
                    text: gameEngine.gameOver ? "New Game" : "Restart"
                    onClicked: gameEngine.startGame()
                    background: Rectangle {
                        color: "#3498db"
                        radius: 5
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        // Game board
        Rectangle {
            id: gameBoard
            width: parent.width
            height: parent.height - 150
            color: "#34495e"
            focus: true

            Component.onCompleted: forceActiveFocus()

               // При клике на любое место доски - фокус
               MouseArea {
                   anchors.fill: parent
                   onClicked: {
                       gameBoard.forceActiveFocus()
                       console.log("Game board clicked, focus:", gameBoard.activeFocus)
                   }
               }

            Keys.onPressed: {
                switch(event.key) {
                case Qt.Key_W:
                case Qt.Key_Up:
                    gameEngine.moveSnake(0)
                    break
                case Qt.Key_D:
                case Qt.Key_Right:
                    gameEngine.moveSnake(1)
                    break
                case Qt.Key_S:
                case Qt.Key_Down:
                    gameEngine.moveSnake(2)
                    break
                case Qt.Key_A:
                case Qt.Key_Left:
                    gameEngine.moveSnake(3)
                    break
                case Qt.Key_Space:
                    gameEngine.startGame()
                    break
                }
            }

            // Draw grid
            Repeater {
                model: gameEngine.gridSize * gameEngine.gridSize
                Rectangle {
                    readonly property int row: Math.floor(index / gameEngine.gridSize)
                    readonly property int col: index % gameEngine.gridSize
                    x: col * (gameBoard.width / gameEngine.gridSize)
                    y: row * (gameBoard.height / gameEngine.gridSize)
                    width: gameBoard.width / gameEngine.gridSize - 1
                    height: gameBoard.height / gameEngine.gridSize - 1
                    color: "transparent"
                    border.color: "#2c3e50"
                    border.width: 1
                }
            }

            // Draw snake
            Repeater {
                id: snakeRepeater
                model: gameEngine.getSnakeBody()
                delegate: Rectangle {
                    property var segmentData: modelData // Получаем данные сегмента

                    x: segmentData.x * (gameBoard.width / gameEngine.gridSize)
                    y: segmentData.y * (gameBoard.height / gameEngine.gridSize)
                    width: gameBoard.width / gameEngine.gridSize - 2
                    height: gameBoard.height / gameEngine.gridSize - 2
                    color: index === 0 ? "#27ae60" : "#2ecc71"
                    radius: index === 0 ? 5 : 3
                }
            }

            // Draw food
            Rectangle {
                id: foodItem
                x: gameEngine.getFoodPosition().x * (gameBoard.width / gameEngine.gridSize)
                y: gameEngine.getFoodPosition().y * (gameBoard.height / gameEngine.gridSize)
                width: gameBoard.width / gameEngine.gridSize - 4
                height: gameBoard.height / gameEngine.gridSize - 4
                color: "#e74c3c"
                radius: width / 2

                // Привязка позиции через Binding
//                Binding on x {
//                    value: gameEngine.getFoodPosition().x * (gameBoard.width / gameEngine.gridSize)
//                }

//                Binding on y {
//                    value: gameEngine.getFoodPosition().y * (gameBoard.height / gameEngine.gridSize)
//                }

                // Animation for food
                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 2000
                    loops: Animation.Infinite
                    running: !gameEngine.gameOver
                }
            }

            // Game over overlay
            Rectangle {
                anchors.fill: parent
                color: "#80000000"
                visible: gameEngine.gameOver

                Column {
                    anchors.centerIn: parent
                    spacing: 20

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Game Over!"
                        color: "white"
                        font.pixelSize: 32
                        font.bold: true
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Final Score: " + gameEngine.score
                        color: "white"
                        font.pixelSize: 24
                    }

                    Button {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Play Again"
                        onClicked: gameEngine.startGame()
                        background: Rectangle {
                            color: "#27ae60"
                            radius: 5
                        }
                        contentItem: Text {
                            text: parent.text
                            color: "white"
                            font.pixelSize: 18
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }

        // Controls info
        Rectangle {
            width: parent.width
            height: 60
            color: "#ecf0f1"

            Text {
                anchors.centerIn: parent
                text: "Controls: WASD or Arrow Keys • Space: Restart"
                font.pixelSize: 16
                color: "#2c3e50"
            }
        }
    }
}
