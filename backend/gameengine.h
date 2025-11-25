#pragma once

#include <QObject>
#include <QList>
#include <QPoint>
#include <QVariantList>
#include <QTimer>
#include <QQmlListProperty>

class GameEngine: public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool gameOver READ gameOver NOTIFY gameOverChanged)
    Q_PROPERTY(int score READ score NOTIFY scoreChanged)
    Q_PROPERTY(int gridSize READ gridSize WRITE setGridSize NOTIFY gridSizeChanged)
    Q_PROPERTY(QVariantList snakeBody READ getSnakeBody NOTIFY snakeChanged)
    Q_PROPERTY(QPoint foodPosition READ getFoodPosition NOTIFY foodChanged)

public:
    explicit GameEngine(QObject* parent = nullptr);

    int score() const;
    bool gameOver() const;
    int gridSize() const;

    Q_INVOKABLE void startGame();
    Q_INVOKABLE void moveSnake(int direction);
    Q_INVOKABLE QVariantList getSnakeBody() const;
    Q_INVOKABLE QPoint getFoodPosition() const;

signals:
    void gameOverChanged();
    void scoreChanged();
    void gridSizeChanged();
    void snakeChanged();
    void foodChanged();

public slots:
    void setGridSize(int size);

private slots:
    void updateGame();

private:
    void generateFood();
    void resetGame();
    void endGame();

private:
    QList<QPoint> m_snake;
    QPoint m_food;
    int m_direction;
    int m_score;
    bool m_gameOver;
    int m_gridSize;
    QTimer* m_gameTimer;
};

