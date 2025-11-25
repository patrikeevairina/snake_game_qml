#include "gameengine.h"

#include <QRandomGenerator>
#include <QVariant>
#include <QDebug>

GameEngine::GameEngine(QObject* parent)
    :QObject(parent), m_direction(1), m_score(0), m_gameOver(false), m_gridSize(30)
{
    m_gameTimer = new QTimer(this);
    connect(m_gameTimer, &QTimer::timeout, this, &GameEngine::updateGame);

    resetGame();
}

int GameEngine::score() const
{
    return m_score;
}

bool GameEngine::gameOver() const
{
    return m_gameOver;
}

int GameEngine::gridSize() const
{
    return m_gridSize;
}

void GameEngine::startGame()
{
    resetGame();
    m_gameTimer->start(150);
    qDebug() << "Game started, timer running:" << m_gameTimer->isActive();
}

void GameEngine::moveSnake(int direction)
{
    if ((m_direction == 0 && direction == 2)||
            (m_direction == 2 && direction == 0) ||
            (m_direction == 1 && direction == 3) ||
            (m_direction == 3 && direction == 1))
    {
        return;
    }
    m_direction = direction;
}

QVariantList GameEngine::getSnakeBody() const
{
    QVariantList list;
    for (const QPoint &point : m_snake) {
        QVariantMap segment;
        segment["x"] = point.x();
        segment["y"] = point.y();
        list.append(segment);
    }
    return list;
}

QPoint GameEngine::getFoodPosition() const
{
    return m_food;
}

void GameEngine::setGridSize(int size)
{
    if (m_gridSize != size) {
        m_gridSize = size;
        emit gridSizeChanged();
    }
}

void GameEngine::updateGame()
{
    if (m_gameOver) return;

    qDebug() << "Update game, direction:" << m_direction;

    // Calculate new head position
    QPoint newHead = m_snake.first();
    switch (m_direction) {
        case 0: newHead.ry()--;
//        qDebug() << "Moving UP";
        break;
        case 1: newHead.rx()++;
//        qDebug() << "Moving RIGHT";
        break;
        case 2: newHead.ry()++;
//        qDebug() << "Moving DOWN";
        break;
        case 3: newHead.rx()--;
//        qDebug() << "Moving LEFT";
        break;
        }

    // Check wall collision
    if (newHead.x() < 0 || newHead.x() >= m_gridSize ||
            newHead.y() < 0 || newHead.y() >= m_gridSize) {
        m_gameOver = true;
        m_gameTimer->stop();
        emit gameOverChanged();
        return;
    }

    // Check self collision
    for (int i = 0; i < m_snake.size(); ++i) {
        if (m_snake[i] == newHead) {
            endGame();
            return;
        }
    }

    // Move snake
    m_snake.prepend(newHead);
    qDebug() << "Snake moved. New snake size:" << m_snake.size()
             << "Food pos: " << m_food;

    // Check food collision
    if (newHead == m_food) {
        m_score += 10;
        generateFood();
        emit scoreChanged();
        qDebug() << "Food eaten! Score:" << m_score;
    } else {
        m_snake.removeLast();
    }
    emit snakeChanged();
}

void GameEngine::generateFood()
{
    do {
        m_food.setX(QRandomGenerator::global()->bounded(m_gridSize));
        m_food.setY(QRandomGenerator::global()->bounded(m_gridSize));
    } while (m_snake.contains(m_food));

    emit foodChanged();
}

void GameEngine::resetGame()
{
    m_snake.clear();
    m_snake.append(QPoint(5, 10));
    m_snake.append(QPoint(4, 10));
    m_snake.append(QPoint(3, 10));

    m_direction = 1;
    m_score = 0;
    m_gameOver = false;

    generateFood();

    emit scoreChanged();
    emit gameOverChanged();
    emit snakeChanged();
    emit foodChanged();
}

void GameEngine::endGame()
{
    m_gameOver = true;
    m_gameTimer->stop();
    emit gameOverChanged();
}


