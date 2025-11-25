#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "backend/gameengine.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // Register C++ type
    qmlRegisterType<GameEngine>("SnakeGame", 1, 0, "GameEngine");

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));

    return app.exec();
}
